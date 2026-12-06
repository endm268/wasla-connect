import '../l10n/language.dart';

import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';

import 'package:ffi/ffi.dart';

import 'package:path/path.dart' as p;

import 'wire.dart';
import 'library.dart';

import 'package:crypto/crypto.dart';

class Entry {
  const Entry(
    this.id,
    this.name,
    this.folder,
    this.size, {
    this.canCreate = true,
  });
  factory Entry.remote(Map data) => Entry(
    data['id'] as String,
    data['name'] as String,
    data['dir'] == true,
    (data['size'] as num?)?.toInt() ?? -1,
    canCreate: data['canCreate'] != false,
  );
  final String id, name;
  final bool folder;
  final bool canCreate;
  final int size;
}

List<Entry> sorted(Iterable<Entry> items) => items.toList()
  ..sort((a, b) {
    if (a.folder != b.folder) return a.folder ? -1 : 1;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });

Future<List<Entry>> localFiles(String path) async {
  final result = <Entry>[];
  await for (final item in Directory(path).list(followLinks: false)) {
    if (item is! File && item is! Directory) continue;
    final name = p.basename(item.path);
    if (name.startsWith('.wasla-part-')) continue;
    result.add(
      Entry(
        item.path,
        name,
        item is Directory,
        item is File ? await item.length() : 0,
      ),
    );
  }
  return sorted(result);
}

Future<List<Entry>> remoteFiles(Wire link, String? folder) async {
  final entries = <String, Entry>{};
  int? offset = 0;
  do {
    final reply = folder == null
        ? await link.call('roots')
        : await link.call('list', {'id': folder, 'offset': offset});
    for (final row in reply['items'] as List) {
      final entry = Entry.remote(row as Map);
      entries[entry.id] = entry;
    }
    final next = reply['next'] as int?;
    if (next != null && next <= offset!)
      throw StateError(appLanguage.strings.listFailed);
    offset = next;
  } while (offset != null);
  return sorted(entries.values);
}

String bytesLabel(int bytes) {
  if (bytes < 0) return '—';
  for (final unit in [(1073741824, 'GB'), (1048576, 'MB'), (1024, 'KB')]) {
    if (bytes >= unit.$1)
      return '${(bytes / unit.$1).toStringAsFixed(1)} ${unit.$2}';
  }
  return '$bytes B';
}

class FileTransfer {
  FileTransfer(this.wire, this.progress, {this.job, this.log});
  final String? job;
  final CopyLog? log;
  Map<String, dynamic> operation(String key) => job == null
      ? {}
      : {'job': job, 'item': sha256.convert(utf8.encode(key)).toString()};
  final Wire wire;
  final void Function(String name, int bytes, int total) progress;
  bool cancelled = false;

  final inventory = <String, List<Entry>>{};
  Future<int> inventoryFiles(
    Entry entry,
    bool fromPhone, [
    int depth = 0,
  ]) async {
    _check();
    if (!entry.folder) return 1;
    if (depth > 96) throw StateError(appLanguage.strings.folderDepth);
    final fresh = fromPhone
        ? await remoteFiles(wire, entry.id)
        : await localFiles(entry.id);
    final children = log?.children(entry.id, fresh) ?? fresh;
    inventory[entry.id] = children;
    var total = 0;
    for (final child in children) {
      total += await inventoryFiles(child, fromPhone, depth + 1);
    }
    return total;
  }

  void _check() {
    if (cancelled) throw StateError(appLanguage.strings.cancelled);
  }

  Future<String> upload(Entry entry, String parent, [int depth = 0]) async {
    _check();
    if (depth > 96) throw StateError(appLanguage.strings.folderDepth);
    if (entry.folder) {
      final created = await wire.call('mkdir', {
        'id': parent,
        'name': entry.name,
        ...operation(entry.id),
      });
      final entries = inventory[entry.id] ?? await localFiles(entry.id);
      for (final child in log?.children(entry.id, entries) ?? entries) {
        await upload(child, created['id'] as String, depth + 1);
      }
      return created['name'] as String? ?? entry.name;
    }
    final source = File(entry.id);
    final size = await source.length();
    progress(entry.name, 0, size);
    final hash = job == null ? null : await fileDigest(source);
    _check();
    final result = await wire.call('openWrite', {
      'id': parent,
      'name': entry.name,
      'size': size,
      ...operation(entry.id),
      if (hash != null) 'hash': hash,
    });
    if (result['saved'] is Map) {
      log?.mark(entry.id);
      progress(entry.name, size, size);
      return result['saved']['name'] as String;
    }
    final handle = result['handle'] as String;
    try {
      var written = 0;
      progress(entry.name, 0, size);
      final stream = await source.open();
      try {
        while (true) {
          _check();
          final bytes = await stream.read(192 * 1024);
          if (bytes.isEmpty) break;
          await wire.call('write', {
            'handle': handle,
            'data': base64Encode(bytes),
          });
          written += bytes.length;
          progress(entry.name, written, size);
        }
      } finally {
        await stream.close();
      }
      _check();
      final saved = await wire.call('commit', {'handle': handle});
      log?.mark(entry.id);
      progress(entry.name, size, size);
      return saved['name'] as String? ?? entry.name;
    } catch (_) {
      try {
        await wire.call('cancel', {'handle': handle});
      } catch (_) {}
      rethrow;
    }
  }

  Future<String> download(
    Entry entry,
    String parent, [
    int depth = 0,
    String? verifiedHash,
  ]) async {
    _check();
    if (depth > 96) throw StateError(appLanguage.strings.folderDepth);
    final name = _windowsName(entry.name);
    if (!entry.folder) progress(name, 0, entry.size);
    final record = log?.records[entry.id];
    String? recorded = record?['path'] as String?;
    if (recorded != null && !p.equals(p.dirname(recorded), parent))
      recorded = null;
    String? hash = verifiedHash;
    if (!entry.folder && hash == null && log != null) {
      hash = (await wire.call('digest', {'id': entry.id}))['hash'] as String;
    }
    var target = recorded ?? await _available(parent, name);
    var type = await FileSystemEntity.type(target, followLinks: false);
    if (entry.folder) {
      if (type != FileSystemEntityType.directory || recorded == null) {
        if (type != FileSystemEntityType.notFound)
          target = await _available(parent, name);
        log?.remember(entry.id, target, 'directory');
        await Directory(target).create();
      }
      final entries = inventory[entry.id] ?? await remoteFiles(wire, entry.id);
      for (final child in log?.children(entry.id, entries) ?? entries) {
        await download(child, target, depth + 1);
      }
      return target;
    }
    if (type != FileSystemEntityType.notFound) {
      if (recorded != null &&
          type == FileSystemEntityType.file &&
          hash != null &&
          await fileDigest(File(target)) == hash) {
        log?.mark(entry.id);
        progress(name, entry.size, entry.size);
        return target;
      }
      target = await _available(parent, name);
    }
    log?.remember(entry.id, target, hash ?? '');
    final part = File(
      p.join(parent, '.wasla-part-${Random.secure().nextInt(1 << 32)}'),
    );
    await part.create(exclusive: true);
    String? handle;
    try {
      final share = entry.id.startsWith('share:');
      final open = await wire.call(share ? 'shareOpen' : 'openRead', {
        'id': entry.id,
      });
      handle = open['handle'] as String;
      var written = 0;
      progress(name, 0, entry.size);
      final sink = await part.open(mode: FileMode.write);
      try {
        while (true) {
          _check();
          final reply = await wire.call(share ? 'shareRead' : 'read', {
            'handle': handle,
          });
          final bytes = base64Decode(reply['data'] as String);
          if (bytes.isEmpty) break;
          await sink.writeFrom(bytes);
          written += bytes.length;
          progress(name, written, entry.size);
        }
        if (entry.size >= 0 && written != entry.size)
          throw StateError(appLanguage.strings.sizeChanged);
        await sink.flush();
      } finally {
        await sink.close();
      }
      _check();
      if (hash != null && await fileDigest(part) != hash)
        throw StateError(appLanguage.strings.sizeChanged);
      _check();
      _finishWindowsFile(part.path, target);
      log?.mark(entry.id);
      progress(name, written, written);
      return target;
    } finally {
      if (handle != null) {
        try {
          await wire.call(
            entry.id.startsWith('share:') ? 'shareClose' : 'closeRead',
            {'handle': handle},
          );
        } catch (_) {}
      }
      if (await part.exists()) await part.delete();
    }
  }
}

Future<String> fileDigest(File file) async =>
    (await sha256.bind(file.openRead()).single).toString();

bool isImageName(String name) => const {
  '.jpg',
  '.jpeg',
  '.png',
  '.gif',
  '.heic',
  '.heif',
  '.webp',
  '.bmp',
  '.tif',
  '.tiff',
  '.dng',
  '.avif',
}.contains(p.extension(name).toLowerCase());

class NewPhoto {
  NewPhoto(this.entry, this.folders, this.hash);
  final Entry entry;
  final List<String> folders;
  final String hash;
}

Future<List<NewPhoto>> findNewPhotos(
  Wire wire,
  Entry source,
  Directory dest,
  bool Function() stopped,
) async {
  final known = <String>{};
  if (!await dest.exists())
    throw FileSystemException(appLanguage.strings.missingFolder, dest.path);
  await for (final f in dest.list(recursive: true, followLinks: false)) {
    if (stopped()) throw StateError(appLanguage.strings.cancelled);
    if (f is File && isImageName(f.path)) known.add(await fileDigest(f));
  }
  final result = <NewPhoto>[];
  Future<void> visit(Entry parent, List<String> parts) async {
    if (parts.length > 96) throw StateError(appLanguage.strings.folderDepth);
    for (final item in await remoteFiles(wire, parent.id)) {
      if (stopped()) throw StateError(appLanguage.strings.cancelled);
      if (item.folder) {
        await visit(item, [...parts, _windowsName(item.name)]);
      } else if (isImageName(item.name)) {
        final hash =
            (await wire.call('digest', {'id': item.id}))['hash'] as String;
        if (known.add(hash)) result.add(NewPhoto(item, parts, hash));
      }
    }
  }

  await visit(source, []);
  return result;
}

Future<String> photoDirectory(String base, List<String> parts) async {
  var target = base;
  for (final part in parts) {
    target = p.join(target, part);
    final type = await FileSystemEntity.type(target, followLinks: false);
    if (type == FileSystemEntityType.notFound)
      await Directory(target).create();
    else if (type != FileSystemEntityType.directory)
      throw FileSystemException(appLanguage.strings.saveFailed, target);
  }
  if (!p.equals(
    await Directory(target).resolveSymbolicLinks(),
    p.joinAll([await Directory(base).resolveSymbolicLinks(), ...parts]),
  ))
    throw FileSystemException(appLanguage.strings.saveFailed, target);
  return target;
}

// MoveFileW commits the complete file on the same volume and refuses to
// replace a destination created by another process during the transfer.
void _finishWindowsFile(String source, String target) {
  final kernel = DynamicLibrary.open('kernel32.dll');
  final move = kernel
      .lookupFunction<
        Int32 Function(Pointer<Utf16>, Pointer<Utf16>),
        int Function(Pointer<Utf16>, Pointer<Utf16>)
      >('MoveFileW');
  final from = source.toNativeUtf16();
  final to = target.toNativeUtf16();
  try {
    if (move(from, to) == 0)
      throw FileSystemException(appLanguage.strings.saveFailed, target);
  } finally {
    malloc.free(from);
    malloc.free(to);
  }
}

String _windowsName(String original) {
  var name = original
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f]'), '_')
      .replaceAll(RegExp(r'[ .]+$'), '');
  if (name.isEmpty) name = appLanguage.strings.file;
  if (RegExp(
    r'^(con|prn|aux|nul|com[1-9¹²³]|lpt[1-9¹²³])(\.|$)',
    caseSensitive: false,
  ).hasMatch(name)) {
    name = '_$name';
  }
  return name;
}

Future<String> _available(String parent, String name) async {
  var candidate = p.join(parent, name);
  for (
    var n = 2;
    await FileSystemEntity.type(candidate, followLinks: false) !=
        FileSystemEntityType.notFound;
    n++
  ) {
    candidate = p.join(
      parent,
      '${p.basenameWithoutExtension(name)} ($n)${p.extension(name)}',
    );
  }
  return candidate;
}
