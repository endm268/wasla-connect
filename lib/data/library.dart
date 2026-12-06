import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import 'transfers.dart';
import 'wire.dart';
import '../l10n/language.dart';

List<Json> bookmark(List<Entry> trail) => [
  for (final item in trail) {'id': item.id, 'name': item.name},
];

Future<List<Entry>> resolveTrail(Wire wire, List<dynamic> saved) async {
  final trail = <Entry>[];
  for (final part in saved.cast<Map>()) {
    final children = await remoteFiles(wire, trail.lastOrNull?.id);
    final entry = children.where((e) => e.id == part['id']).firstOrNull;
    if (entry == null) throw StateError(appLanguage.strings.missingFolder);
    trail.add(entry);
  }
  return trail;
}

class Library {
  Library(String peer)
    : directory = Directory(
        p.join(
          Platform.environment['LOCALAPPDATA']!,
          'Wasla Connect',
          'library',
          peer,
        ),
      );
  final Directory directory;
  File file(String name) => File(p.join(directory.path, name));
  Json read(String key) {
    final f = file(key);
    if (!f.existsSync()) return {};
    return jsonDecode(f.readAsStringSync()) as Json;
  }

  void save(String key, Json data) {
    directory.createSync(recursive: true);
    final tmp = file('$key.tmp');
    tmp.writeAsStringSync(jsonEncode(data), flush: true);
    tmp.renameSync(file(key).path);
  }

  List<List<dynamic>> get favorites =>
      (read('settings.json')['favorites'] as List? ?? []).cast<List<dynamic>>();
  void toggle(List<Entry> trail) {
    final data = read('settings.json');
    final saved = favorites.toList();
    final wasSaved = saved.any((path) => path.last['id'] == trail.last.id);
    saved.removeWhere((path) => path.last['id'] == trail.last.id);
    if (!wasSaved) saved.add(bookmark(trail));
    data['favorites'] = saved;
    save('settings.json', data);
  }

  void removeFavorite(String id) {
    save('settings.json', {
      ...read('settings.json'),
      'favorites': favorites.where((p) => p.last['id'] != id).toList(),
    });
  }

  Json? get photos => read('settings.json')['photos'] as Json?;
  void photoPair(Json? pair) {
    final data = read('settings.json')..['photos'] = pair;
    save('settings.json', data);
  }

  Json? get pending {
    final data = read('pending.json');
    return data.isEmpty ? null : data;
  }

  Json begin(Json plan) {
    if (pending != null) throw StateError(appLanguage.strings.pendingCopy);
    final rng = Random.secure();
    final id = List.generate(
      16,
      (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final result = {...plan, 'job': id};
    save('pending.json', result);
    return result;
  }

  void finish(String job) {
    if (pending?['job'] != job) return;
    file('pending.json').deleteSync();
    final log = file('$job.jsonl');
    if (log.existsSync()) log.deleteSync();
  }
}

class CopyLog {
  CopyLog(this.file) {
    if (file.existsSync()) {
      for (final line in const LineSplitter().convert(
        file.readAsStringSync(),
      )) {
        if (line.isEmpty) continue;
        try {
          final row = jsonDecode(line) as Json;
          final key = row['key'] as String;
          if (key.startsWith('done:') && !records.containsKey(key)) completed++;
          records[key] = row;
        } on FormatException {
          /* A torn final record was never committed. */
        }
      }
    }
  }
  int completed = 0;
  int get total => records['total']?['value'] as int? ?? 0;
  void setTotal(int n) {
    if (total != n) append({'key': 'total', 'value': n});
  }

  void mark(String id) {
    final key = 'done:$id';
    if (!records.containsKey(key)) {
      append({'key': key});
      completed++;
    }
  }

  final File file;
  final records = <String, Json>{};
  List<Entry> children(String parent, List<Entry> current) {
    final key = 'children:$parent';
    final stored = records[key]?['ids'] as List?;
    if (stored == null) {
      append({
        'key': key,
        'ids': [for (final item in current) item.id],
      });
      return current;
    }
    final byId = {for (final item in current) item.id: item};
    return [
      for (final id in stored)
        byId[id] ?? (throw StateError(appLanguage.strings.fileAccess)),
    ];
  }

  void remember(String key, String path, String digest) =>
      append({'key': key, 'path': path, 'digest': digest});
  void append(Json record) {
    final key = record['key'] as String;
    // Separate records with a leading newline so a torn write cannot swallow the next entry.
    file.writeAsStringSync(
      '\n' + jsonEncode(record) + '\n',
      mode: FileMode.append,
      flush: true,
    );
    records[key] = record;
  }
}
