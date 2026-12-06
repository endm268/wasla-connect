import '../l10n/language.dart';
import '../l10n/generated/wasla_strings.dart';

import 'dart:async';
import 'dart:io';

import '../data/library.dart';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../data/transfers.dart';
import '../data/wire.dart';
import 'common.dart';
import 'phone_destination.dart';

class FilesPage extends StatefulWidget {
  const FilesPage(this.wire, {super.key, required this.showFiles});
  final VoidCallback showFiles;
  final Wire wire;
  @override
  State<FilesPage> createState() => _FilesPageState();
}

class _FilesPageState extends State<FilesPage> {
  final local = <Entry>[], remote = <Entry>[];
  List<Entry> locals = [], remotes = [];
  int localLoad = 0, remoteLoad = 0;
  bool showPhone = true, choosing = false;
  late final library = Library(widget.wire.profile);
  static const desktop = MethodChannel('app.wasla/notifications');
  Json? pending;
  CopyLog? journal;
  Timer? poller;
  bool polling = false, scanning = false;
  String? shellPath, completedLocal;
  List<dynamic>? completedRemote;
  List<Json> shared = [];
  List<NewPhoto>? newPhotos;
  bool get busy => choosing || transfer != null || scanning;
  FileTransfer? transfer;
  String? taskName, localError, remoteError;
  int count = 0, total = 0;
  bool downloading = true, lastSucceeded = false;
  String Function(WaslaStrings)? lastResult;
  String get direction =>
      downloading ? context.strings.fromPhone : context.strings.fromComputer;

  Future<void> notifyCompleted(
    String name,
    bool fromPhone, {
    String? folder,
  }) async {
    final args = {
      'name': name,
      'toPhone': !fromPhone,
      if (!fromPhone && folder != null) 'folder': folder,
    };
    final wire = widget.wire;
    Future<void> deliver(Future<dynamic> operation) async {
      try {
        await operation;
      } catch (_) {
        // Notification settings and an older peer cannot invalidate a committed copy.
      }
    }

    await Future.wait([
      deliver(
        const MethodChannel('app.wasla/notifications')
            .invokeMethod('complete', {
              'name': name,
              if (fromPhone && folder != null) 'folder': folder,
              'title': fromPhone
                  ? context.strings.receivedPhone
                  : context.strings.sentPhone,
            }),
      ),
      if (wire.supportsTransferNotices)
        deliver(wire.call('transferComplete', args)),
    ]);
  }

  @override
  void initState() {
    super.initState();
    unawaited(load(true));
    if (widget.wire.enhanced) {
      pending = library.pending;
      if (pending != null)
        journal = CopyLog(library.file("${pending!['job']}.jsonl"));
      poller = Timer.periodic(const Duration(seconds: 3), (_) => pollShares());
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await pollShares();
        if (mounted && !busy && pending == null && library.photos != null)
          await act(context, scanPhotos);
      });
    }
  }

  @override
  void dispose() {
    poller?.cancel();
    transfer?.cancelled = true;
    super.dispose();
  }

  Future<void> load(bool isPhone) async {
    final seq = isPhone ? ++remoteLoad : ++localLoad;
    final trail = isPhone ? remote : local;
    final id = trail.lastOrNull?.id;
    try {
      final items = isPhone
          ? await remoteFiles(widget.wire, id)
          : id == null
          ? <Entry>[]
          : await localFiles(id);
      if (!mounted || seq != (isPhone ? remoteLoad : localLoad)) return;
      setState(() {
        if (isPhone) {
          remotes = items;
          remoteError = null;
        } else {
          locals = items;
          localError = null;
        }
      });
    } catch (e) {
      if (mounted && seq == (isPhone ? remoteLoad : localLoad))
        setState(() {
          if (isPhone) {
            remoteError = e.toString();
            remotes = [];
          } else {
            localError = e.toString();
            locals = [];
          }
        });
    }
  }

  Future<void> pick() async {
    final path = await getDirectoryPath();
    if (path == null || !mounted) return;
    setState(() {
      local
        ..clear()
        ..add(Entry(path, path, true, 0));
      locals = [];
    });
    await load(false);
  }

  Future<void> copy(
    Entry? source,
    bool fromPhone, {
    String? explorerPath,
  }) async {
    if (busy) return;
    if (pending != null) {
      message(context, context.strings.pendingCopy);
      return;
    }
    setState(() => choosing = true);
    try {
      if (source == null) {
        final selected = local.lastOrNull?.id ?? await getDirectoryPath();
        if (selected == null || !mounted) return;
        final name = p.windows.basename(p.windows.normalize(selected));
        if (name.isEmpty || name.contains(RegExp(r'[:\\/]'))) {
          message(context, context.strings.pickWithinDrive);
          return;
        }
        source = Entry(selected, name, true, 0);
      }
      final item = source;
      if (fromPhone && local.isEmpty) await pick();
      if (!mounted || (fromPhone && local.isEmpty)) return;
      late final String destination, destinationPath;
      late final List<Entry> existing;
      if (fromPhone) {
        destination = destinationPath = local.last.id;
        existing = locals;
      } else {
        final selected = await showDialog<PhoneDestination>(
          context: context,
          builder: (_) => PhoneDestinationDialog(
            wire: widget.wire,
            source: item,
            initial: remote,
          ),
        );
        if (selected == null || !mounted) return;
        destination = selected.trail.last.id;
        destinationPath = selected.trail.map((entry) => entry.name).join(' / ');
        existing = selected.contents;
        setState(() {
          ++remoteLoad;
          remote
            ..clear()
            ..addAll(selected.trail);
          remotes = existing;
          remoteError = null;
        });
      }
      if (existing.any(
        (other) => other.name.toLowerCase() == item.name.toLowerCase(),
      )) {
        if (!await confirm(
          context,
          context.strings.nameUsed,
          context.strings.keepBothHint,
          context.strings.keepBoth,
        ))
          return;
      }
      if (!mounted) return;
      if (widget.wire.enhanced) {
        pending = library.begin({
          'download': fromPhone,
          'name': item.name,
          'local': fromPhone ? destination : item.id,
          'folder': item.folder,
          'trail': bookmark(fromPhone ? [...remote, item] : remote),
        });
      }
      if (explorerPath != null) await consumeShell(explorerPath);
      if (mounted)
        await runTransfer(item, fromPhone, destination, destinationPath);
    } catch (e) {
      if (mounted) message(context, e);
    } finally {
      if (mounted) setState(() => choosing = false);
    }
  }

  Future<void> runTransfer(
    Entry item,
    bool fromPhone,
    String destination,
    String destinationPath,
  ) async {
    final plan = pending;
    final id = plan?['job'] as String?;
    final destinationTrail = bookmark(remote);
    journal = id == null ? null : CopyLog(library.file('$id.jsonl'));
    final job = FileTransfer(
      widget.wire,
      (name, size, limit) {
        if (mounted)
          setState(() {
            taskName = name;
            count = size;
            total = limit;
          });
      },
      job: id,
      log: journal,
    );
    setState(() {
      transfer = job;
      downloading = fromPhone;
      lastResult = null;
      taskName = item.name;
      count = 0;
      total = -1;
    });
    try {
      if (id != null) {
        final totalFiles = await job.inventoryFiles(item, fromPhone);
        journal!.setTotal(totalFiles);
        if (mounted) setState(() {});
      }
      var savedName = item.name;
      if (fromPhone) {
        savedName = p.basename(await job.download(item, destination));
      } else {
        savedName = await job.upload(item, destination);
      }
      if (id != null) {
        library.finish(id);
        if (!fromPhone)
          unawaited(
            widget.wire
                .call('finishJob', {'job': id})
                .then<void>((_) {}, onError: (Object _) {}),
          );
      }
      if (mounted) {
        setState(() {
          pending = null;
          completedLocal = fromPhone ? destination : null;
          completedRemote = fromPhone ? null : destinationTrail;
          lastSucceeded = true;
          lastResult = (t) => fromPhone
              ? t.completedTo(destinationPath, savedName)
              : t.completedPhone(destinationPath, savedName);
        });
        unawaited(notifyCompleted(savedName, fromPhone, folder: destination));
      }
    } catch (e) {
      if (mounted)
        setState(() {
          lastSucceeded = false;
          lastResult = (t) => job.cancelled
              ? t.cancelledItem(item.name)
              : t.failedItem(item.name, e.toString());
        });
    } finally {
      if (mounted) {
        setState(() {
          transfer = null;
          taskName = null;
        });
        await load(!fromPhone);
      }
    }
  }

  Future<void> resume() async {
    final plan = pending;
    if (plan == null || busy) return;
    if (plan['kind'] == 'share') {
      await receiveShares();
      return;
    }
    setState(() => choosing = true);
    try {
      final trail = await resolveTrail(widget.wire, plan['trail'] as List);
      if (!mounted || trail.isEmpty) return;
      final fromPhone = plan['download'] == true;
      final localPath = plan['local'] as String;
      final item = fromPhone
          ? trail.last
          : Entry(localPath, plan['name'] as String, plan['folder'] == true, 0);
      if (!fromPhone &&
          await FileSystemEntity.type(localPath, followLinks: false) !=
              (item.folder
                  ? FileSystemEntityType.directory
                  : FileSystemEntityType.file)) {
        throw FileSystemException(context.strings.missingFolder, localPath);
      }
      setState(() {
        ++remoteLoad;
        remote
          ..clear()
          ..addAll(fromPhone ? trail.take(trail.length - 1) : trail);
        if (fromPhone) {
          local
            ..clear()
            ..add(Entry(localPath, localPath, true, 0));
        }
      });
      await runTransfer(
        item,
        fromPhone,
        fromPhone ? localPath : trail.last.id,
        fromPhone ? localPath : trail.map((e) => e.name).join(' / '),
      );
      if (mounted) await load(true);
    } finally {
      if (mounted) setState(() => choosing = false);
    }
  }

  Future<void> discard() async {
    final plan = pending;
    if (plan == null ||
        !await confirm(
          context,
          context.strings.discardJob,
          context.strings.discardHint,
          context.strings.discardJob,
        ))
      return;
    if (!mounted) return;
    await widget.wire.call('finishJob', {'job': plan['job']});
    library.finish(plan['job'] as String);
    if (mounted) setState(() => pending = null);
  }

  Future<void> openCompleted() async {
    if (completedLocal != null) {
      await desktop.invokeMethod('openFolder', {'folder': completedLocal});
      return;
    }
    final target = await resolveTrail(widget.wire, completedRemote!);
    if (!mounted) return;
    setState(() {
      showPhone = true;
      remote
        ..clear()
        ..addAll(target);
    });
    await load(true);
  }

  Future<void> pollShares() async {
    if (!mounted || polling || busy) return;
    polling = true;
    try {
      final path = await desktop.invokeMethod<String>('peekShare', {});
      final entries = ((await widget.wire.call('shareList'))['items'] as List)
          .cast<Json>();
      if (!mounted) return;
      final next = path == null || path.isEmpty ? null : path;
      final reveal =
          next != null && next != shellPath ||
          entries.isNotEmpty && shared.isEmpty;
      if (next != shellPath ||
          entries.length != shared.length ||
          entries.firstOrNull?['id'] != shared.firstOrNull?['id']) {
        setState(() {
          shellPath = next;
          shared = entries;
        });
      }
      if (reveal) widget.showFiles();
    } catch (_) {
      /* Recheck when the paired connection is available. */
    } finally {
      polling = false;
    }
  }

  Future<void> consumeShell(String path) async {
    await desktop.invokeMethod('consumeShare', {'path': path});
    if (mounted) setState(() => shellPath = null);
  }

  Future<void> sendShell() async {
    final path = shellPath!;
    final type = await FileSystemEntity.type(path, followLinks: false);
    if (type != FileSystemEntityType.file &&
        type != FileSystemEntityType.directory) {
      await consumeShell(path);
      throw FileSystemException(appLanguage.strings.fileAccess, path);
    }
    if (!mounted) return;
    await copy(
      Entry(path, p.basename(path), type == FileSystemEntityType.directory, 0),
      false,
      explorerPath: path,
    );
  }

  Future<void> configurePhotos() async {
    if (busy) return;
    setState(() => choosing = true);
    try {
      final selected = await showDialog<PhoneDestination>(
        context: context,
        builder: (_) => PhoneDestinationDialog(
          wire: widget.wire,
          source: null,
          initial: remote,
        ),
      );
      if (selected == null || !mounted) return;
      final dest = await getDirectoryPath(
        confirmButtonText: context.strings.selectLocation,
      );
      if (dest == null || !mounted) return;
      library.photoPair({'trail': bookmark(selected.trail), 'local': dest});
      setState(() => newPhotos = null);
    } finally {
      if (mounted) setState(() => choosing = false);
    }
    if (mounted) await scanPhotos();
  }

  Future<void> scanPhotos() async {
    final pair = library.photos;
    if (busy || pair == null) return;
    setState(() => scanning = true);
    try {
      final trail = await resolveTrail(widget.wire, pair['trail'] as List);
      final found = await findNewPhotos(
        widget.wire,
        trail.last,
        Directory(pair['local'] as String),
        () => !mounted,
      );
      if (mounted) {
        setState(() => newPhotos = found);
        if (found.isNotEmpty)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.strings.photosReady(found.length.toString()),
              ),
              action: SnackBarAction(
                label: context.strings.files,
                onPressed: widget.showFiles,
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => scanning = false);
    }
  }

  FileTransfer batchTransfer({CopyLog? log}) =>
      FileTransfer(widget.wire, (name, bytes, limit) {
        if (mounted)
          setState(() {
            taskName = name;
            count = bytes;
            total = limit;
          });
      }, log: log);

  Future<void> copyPhotos() async {
    final pair = library.photos;
    if (busy || pair == null || newPhotos == null) return;
    final dest = pair['local'] as String;
    final selected = newPhotos!.map((e) => e.hash).toSet();
    final job = batchTransfer();
    setState(() {
      transfer = job;
      downloading = true;
      taskName = context.strings.checkingPhotos;
      count = 0;
      total = -1;
      lastResult = null;
    });
    try {
      final source = (await resolveTrail(
        widget.wire,
        pair['trail'] as List,
      )).last;
      final fresh = await findNewPhotos(
        widget.wire,
        source,
        Directory(dest),
        () => !mounted || job.cancelled,
      );
      var copied = 0;
      for (final photo in fresh.where((e) => selected.contains(e.hash))) {
        final folder = await photoDirectory(dest, photo.folders);
        await job.download(photo.entry, folder, 0, photo.hash);
        copied++;
      }
      if (mounted)
        setState(() {
          newPhotos = fresh.where((e) => !selected.contains(e.hash)).toList();
          completedLocal = dest;
          completedRemote = null;
          lastSucceeded = true;
          lastResult = (t) => t.photosDone(copied.toString());
        });
      if (mounted && copied > 0)
        unawaited(
          notifyCompleted(
            context.strings.photosDone(copied.toString()),
            true,
            folder: dest,
          ),
        );
    } finally {
      if (mounted) setState(() => transfer = null);
    }
  }

  Future<void> receiveShares() async {
    if (busy) return;
    setState(() => choosing = true);
    try {
      var plan = pending;
      if (plan == null) {
        final dest = await getDirectoryPath(
          confirmButtonText: context.strings.selectLocation,
        );
        if (dest == null || !mounted) return;
        final picked = <Json>[];
        String? cursor;
        do {
          final page = await widget.wire.call('shareList', {
            if (cursor != null) 'after': cursor,
          });
          picked.addAll((page['items'] as List).cast<Json>());
          cursor = page['next'] as String?;
        } while (cursor != null && mounted);
        if (!mounted || picked.isEmpty) return;
        plan = library.begin({
          'kind': 'share',
          'name': context.strings.shareFromApps,
          'local': dest,
          'items': picked,
        });
        pending = plan;
      }
      if (plan['kind'] != 'share') return;
      final id = plan['job'] as String;
      final dest = plan['local'] as String;
      final job = batchTransfer(log: CopyLog(library.file('$id.jsonl')));
      setState(() {
        transfer = job;
        lastResult = null;
        downloading = true;
        count = 0;
        total = -1;
      });
      final items = (plan['items'] as List).cast<Json>();
      for (final row in items) {
        await job.download(Entry.remote(row), dest, 0, row['hash'] as String);
        await widget.wire.call('shareAck', {'id': row['id']});
      }
      library.finish(id);
      if (mounted) {
        setState(() {
          pending = null;
          shared = [];
          completedLocal = dest;
          completedRemote = null;
          lastSucceeded = true;
          lastResult = (t) => t.completedTo(
            dest,
            items.length == 1
                ? items.first['name'] as String
                : t.shareCount(items.length.toString()),
          );
          local
            ..clear()
            ..add(Entry(dest, dest, true, 0));
        });
        unawaited(
          notifyCompleted(
            items.length == 1
                ? items.first['name'] as String
                : context.strings.shareCount(items.length.toString()),
            true,
            folder: dest,
          ),
        );
        await load(false);
      }
    } finally {
      if (mounted)
        setState(() {
          choosing = false;
          transfer = null;
        });
    }
  }

  Widget pane(bool isPhone, double paneWidth) {
    final trail = isPhone ? remote : local;
    final items = isPhone ? remotes : locals;
    final problem = isPhone ? remoteError : localError;
    final c = Theme.of(context).colorScheme;
    return DragTarget<(Entry, bool)>(
      onWillAcceptWithDetails: (d) => d.data.$2 != isPhone && !busy,
      onAcceptWithDetails: (d) => unawaited(copy(d.data.$1, d.data.$2)),
      builder: (_, incoming, _) => Panel(
        padding: 16,
        color: incoming.isEmpty ? c.surfaceContainerLow : c.primaryContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: isPhone
                      ? c.primaryContainer
                      : c.secondaryContainer,
                  foregroundColor: isPhone
                      ? c.onPrimaryContainer
                      : c.onSecondaryContainer,
                  child: Icon(
                    isPhone ? Icons.smartphone : Icons.computer,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isPhone ? context.strings.phone : context.strings.computer,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (isPhone &&
                    widget.wire.enhanced &&
                    trail.isNotEmpty &&
                    trail.last.canCreate)
                  IconButton(
                    tooltip:
                        library.favorites.any(
                          (path) => path.last['id'] == trail.last.id,
                        )
                        ? context.strings.unpinFolder
                        : context.strings.pinFolder,
                    icon: Icon(
                      library.favorites.any(
                            (path) => path.last['id'] == trail.last.id,
                          )
                          ? Icons.star
                          : Icons.star_border,
                    ),
                    onPressed: () => setState(() => library.toggle(trail)),
                  ),
                if (!isPhone && trail.isNotEmpty)
                  IconButton(
                    onPressed: () => act(context, pick),
                    tooltip: context.strings.chooseComputerFolder,
                    icon: const Icon(Icons.folder_open),
                  ),
                IconButton(
                  onPressed: () => load(isPhone),
                  tooltip: context.strings.refresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_upward),
                  tooltip: context.strings.parentFolder,
                  onPressed: trail.isEmpty || (!isPhone && trail.length == 1)
                      ? null
                      : () {
                          setState(() {
                            trail.removeLast();
                            if (isPhone) {
                              remotes = [];
                            } else {
                              locals = [];
                            }
                          });
                          load(isPhone);
                        },
                ),
                Expanded(
                  child: Text(
                    trail.isEmpty
                        ? (isPhone
                              ? context.strings.sharedFolders
                              : context.strings.choosePcDestination)
                        : trail.map((e) => e.name).join(' / '),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Divider(height: 1),
            Expanded(
              child: problem != null
                  ? Center(child: Text(problem))
                  : items.isEmpty
                  ? Center(
                      child: !isPhone && trail.isEmpty
                          ? FilledButton.tonalIcon(
                              onPressed: () => act(context, pick),
                              icon: const Icon(Icons.folder_open),
                              label: Text(context.strings.chooseComputerFolder),
                            )
                          : Text(
                              isPhone && trail.isEmpty
                                  ? context.strings.shareRefresh
                                  : context.strings.emptyFolder,
                            ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (ctx, i) {
                        final item = items[i];
                        final icon = item.folder
                            ? Icons.folder_rounded
                            : Icons.insert_drive_file_outlined;
                        final tile = ListTile(
                          leading: Icon(
                            icon,
                            color: item.folder ? c.primary : c.onSurfaceVariant,
                          ),
                          title: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: item.folder
                              ? null
                              : Text(
                                  bytesLabel(item.size),
                                  textDirection: TextDirection.ltr,
                                  textAlign: TextAlign.end,
                                ),
                          onTap: item.folder
                              ? () {
                                  setState(() {
                                    trail.add(item);
                                    if (isPhone) {
                                      remotes = [];
                                    } else {
                                      locals = [];
                                    }
                                  });
                                  load(isPhone);
                                }
                              : null,
                          trailing: paneWidth >= 410
                              ? TextButton.icon(
                                  icon: Icon(
                                    isPhone
                                        ? Icons.download_outlined
                                        : Icons.upload_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    isPhone
                                        ? context.strings.toComputer
                                        : context.strings.toPhone,
                                  ),
                                  onPressed: !busy
                                      ? () => copy(item, isPhone)
                                      : null,
                                )
                              : IconButton(
                                  tooltip: isPhone
                                      ? context.strings.copyToComputer
                                      : context.strings.copyToPhone,
                                  onPressed: busy
                                      ? null
                                      : () => copy(item, isPhone),
                                  icon: Icon(
                                    isPhone
                                        ? Icons.download_outlined
                                        : Icons.upload_outlined,
                                  ),
                                ),
                        );
                        return Draggable<(Entry, bool)>(
                          data: (item, isPhone),
                          maxSimultaneousDrags: busy ? 0 : 1,
                          feedback: Material(
                            borderRadius: BorderRadius.circular(12),
                            color: c.secondaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 260,
                                ),
                                child: Text(
                                  item.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          child: tile,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: LayoutBuilder(
      builder: (_, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              if (box.maxHeight >= 340)
                Text(
                  context.strings.fileTransfers,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              if (widget.wire.enhanced)
                PopupMenuButton<String>(
                  tooltip: context.strings.fileTools,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.photo_library_outlined),
                        const SizedBox(width: 6),
                        Text(context.strings.photoImport),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                  enabled: !busy,
                  onSelected: (option) => act(context, () async {
                    if (option == 'photos') {
                      if (library.photos == null) {
                        await configurePhotos();
                      } else {
                        await scanPhotos();
                      }
                    }
                    if (option == 'change') await configurePhotos();
                    if (option == 'unlink') {
                      library.photoPair(null);
                      setState(() => newPhotos = null);
                    }
                  }),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'photos',
                      child: Text(context.strings.photoImport),
                    ),
                    if (library.photos != null)
                      PopupMenuItem(
                        value: 'change',
                        child: Text(context.strings.changeFolders),
                      ),
                    if (library.photos != null)
                      PopupMenuItem(
                        value: 'unlink',
                        child: Text(context.strings.stopPhotoPair),
                      ),
                  ],
                ),
              FilledButton.icon(
                icon: const Icon(Icons.drive_folder_upload_outlined),
                label: Text(
                  local.isEmpty
                      ? context.strings.sendFolder
                      : context.strings.sendOpenFolder,
                ),
                onPressed: busy ? null : () => copy(null, false),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (pending != null && transfer == null ||
              shellPath != null ||
              shared.isNotEmpty ||
              newPhotos != null ||
              scanning)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (pending != null && transfer == null) ...[
                    TextButton.icon(
                      onPressed: busy ? null : () => act(context, resume),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(
                        '${context.strings.resumeCopy} · ${pending!['name']}${journal != null && journal!.total > 0 ? ' (${journal!.completed}/${journal!.total})' : ''}',
                      ),
                    ),
                    IconButton(
                      tooltip: context.strings.discardJob,
                      onPressed: busy ? null : () => act(context, discard),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                  if (shellPath != null) ...[
                    TextButton.icon(
                      onPressed: busy || pending != null
                          ? null
                          : () => act(context, sendShell),
                      icon: const Icon(Icons.send),
                      label: Text(
                        '${context.strings.explorerShare} · ${p.basename(shellPath!)}',
                      ),
                    ),
                    IconButton(
                      tooltip: context.strings.cancel,
                      onPressed: busy ? null : () => consumeShell(shellPath!),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                  if (shared.isNotEmpty)
                    TextButton.icon(
                      onPressed: busy || pending != null
                          ? null
                          : () => act(context, receiveShares),
                      icon: const Icon(Icons.download),
                      label: Text(context.strings.receiveShare),
                    ),
                  if (scanning)
                    Text(context.strings.checkingPhotos)
                  else if (newPhotos != null) ...[
                    Text(
                      context.strings.photosReady(newPhotos!.length.toString()),
                    ),
                    if (newPhotos!.isNotEmpty)
                      TextButton(
                        onPressed: busy || pending != null
                            ? null
                            : () => act(context, copyPhotos),
                        child: Text(context.strings.copyNow),
                      ),
                    IconButton(
                      tooltip: context.strings.checkPhotos,
                      onPressed: busy ? null : () => act(context, scanPhotos),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ],
              ),
            ),
          if (box.maxWidth < 680)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(context.strings.phone),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text(context.strings.computer),
                  ),
                ],
                selected: {showPhone},
                onSelectionChanged: (s) => setState(() => showPhone = s.first),
              ),
            ),
          Expanded(
            child: box.maxWidth < 680
                ? pane(showPhone, box.maxWidth)
                : Row(
                    children: [
                      Expanded(child: pane(true, (box.maxWidth - 12) / 2)),
                      const SizedBox(width: 12),
                      Expanded(child: pane(false, (box.maxWidth - 12) / 2)),
                    ],
                  ),
          ),
          if (transfer != null) ...[
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(
                downloading ? Icons.download_outlined : Icons.upload_outlined,
              ),
              title: Text(
                '$direction · ${taskName ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    total > 0
                        ? '${(100 * count / total).clamp(0, 100).floor()}% · ${bytesLabel(count)} / ${bytesLabel(total)}'
                        : bytesLabel(count),
                    textDirection: TextDirection.ltr,
                  ),
                  LinearProgressIndicator(
                    value: total <= 0 ? null : (count / total).clamp(0, 1),
                  ),
                ],
              ),
              trailing: TextButton(
                onPressed: () => transfer?.cancelled = true,
                child: Text(context.strings.cancelTransfer),
              ),
            ),
          ] else if (lastResult != null)
            Semantics(
              liveRegion: true,
              child: ListTile(
                leading: Icon(
                  lastSucceeded
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
                ),
                title: Text(
                  lastResult!(context.strings),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (lastSucceeded &&
                        (completedLocal != null || completedRemote != null))
                      TextButton.icon(
                        label: Text(context.strings.openFolder),
                        icon: const Icon(Icons.folder_open),
                        onPressed: () => act(context, openCompleted),
                      ),
                    IconButton(
                      tooltip: context.strings.hideResult,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => lastResult = null),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
