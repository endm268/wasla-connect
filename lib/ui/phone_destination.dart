import '../l10n/language.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/transfers.dart';
import '../data/wire.dart';
import '../data/library.dart';
import 'common.dart';

typedef PhoneDestination = ({List<Entry> trail, List<Entry> contents});

class PhoneDestinationDialog extends StatefulWidget {
  const PhoneDestinationDialog({
    super.key,
    required this.wire,
    required this.source,
    required this.initial,
  });
  final Wire wire;
  final Entry? source;
  final List<Entry> initial;

  @override
  State<PhoneDestinationDialog> createState() => _PhoneDestinationDialogState();
}

class _PhoneDestinationDialogState extends State<PhoneDestinationDialog> {
  late final library = Library(widget.wire.profile);
  late List<Entry> trail = List.of(widget.initial);
  late Future<List<Entry>> listing = remoteFiles(
    widget.wire,
    trail.lastOrNull?.id,
  );
  late final StreamSubscription<void> disconnect;
  final folderName = TextEditingController();
  bool naming = false, saving = false;
  String? nameError;

  @override
  void initState() {
    super.initState();
    disconnect = widget.wire.closed.asStream().listen((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true)
        Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    unawaited(disconnect.cancel());
    folderName.dispose();
    super.dispose();
  }

  Future<void> createFolder() async {
    if (saving) return;
    final name = folderName.text.trim();
    if (name.isEmpty ||
        name == '.' ||
        name == '..' ||
        name.length > 250 ||
        name.startsWith('.wasla-part-') ||
        name.contains(RegExp(r'[\\/\x00-\x1f]'))) {
      setState(() => nameError = context.strings.nameValid);
      return;
    }
    setState(() => saving = true);
    try {
      final folder = Entry.remote(
        await widget.wire.call('mkdir', {'id': trail.last.id, 'name': name}),
      );
      if (!mounted) return;
      naming = false;
      browse([...trail, folder]);
    } catch (error) {
      if (mounted)
        setState(
          () => nameError = context.strings.createError(error.toString()),
        );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void browse(List<Entry> path) => setState(() {
    trail = path;
    listing = remoteFiles(widget.wire, path.lastOrNull?.id);
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Entry>>(
    future: listing,
    builder: (context, snapshot) {
      final ready =
          snapshot.connectionState == ConnectionState.done && snapshot.hasData;
      final entries = ready ? snapshot.data! : const <Entry>[];
      final folders = entries.where((entry) => entry.folder).toList();
      final path = [
        context.strings.phone,
        ...trail.map((item) => item.name),
      ].join(' / ');
      final canCopy =
          ready &&
          trail.isNotEmpty &&
          (widget.source == null || trail.last.canCreate);
      if (naming) {
        return AlertDialog(
          title: Text(context.strings.createOnPhone),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(path, maxLines: 2, overflow: TextOverflow.ellipsis),
              TextField(
                controller: folderName,
                autofocus: true,
                enabled: !saving,
                decoration: InputDecoration(
                  labelText: context.strings.folderName,
                  errorText: nameError,
                ),
                onSubmitted: (_) => createFolder(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => setState(() => naming = false),
              child: Text(context.strings.back),
            ),
            FilledButton(
              onPressed: saving ? null : createFolder,
              child: Text(
                saving ? context.strings.creating : context.strings.create,
              ),
            ),
          ],
        );
      }
      return AlertDialog(
        title: Text(
          widget.source == null
              ? context.strings.photoSource
              : context.strings.copyWhere,
        ),
        content: SizedBox(
          width: 460,
          height: (MediaQuery.sizeOf(context).height * .5).clamp(140.0, 380.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.source != null)
                Text(
                  context.strings.copyItem(
                    '\u2068${widget.source!.name}\u2069',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              if (widget.wire.enhanced && library.favorites.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final fav in library.favorites)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: InputChip(
                            avatar: const Icon(Icons.star, size: 16),
                            label: Text(fav.map((e) => e['name']).join(' / ')),
                            deleteButtonTooltipMessage:
                                context.strings.unpinFolder,
                            onDeleted: () => setState(
                              () => library.removeFavorite(
                                fav.last['id'] as String,
                              ),
                            ),
                            onPressed: () => act(context, () async {
                              final resolved = await resolveTrail(
                                widget.wire,
                                fav,
                              );
                              if (!mounted ||
                                  ModalRoute.of(context)?.isCurrent != true)
                                return;
                              if (widget.source == null ||
                                  !resolved.last.canCreate) {
                                browse(resolved);
                                return;
                              }
                              final contents = await remoteFiles(
                                widget.wire,
                                resolved.last.id,
                              );
                              if (mounted &&
                                  context.mounted &&
                                  ModalRoute.of(context)?.isCurrent == true)
                                Navigator.pop(context, (
                                  trail: resolved,
                                  contents: contents,
                                ));
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
              Row(
                children: [
                  IconButton(
                    tooltip: context.strings.parentFolder,
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: trail.isEmpty
                        ? null
                        : () => browse(trail.sublist(0, trail.length - 1)),
                  ),
                  Expanded(
                    child: Tooltip(
                      message: path,
                      child: Text(
                        path,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (widget.wire.enhanced &&
                      trail.isNotEmpty &&
                      trail.last.canCreate)
                    IconButton(
                      tooltip:
                          library.favorites.any(
                            (p) => p.last['id'] == trail.last.id,
                          )
                          ? context.strings.unpinFolder
                          : context.strings.pinFolder,
                      icon: Icon(
                        library.favorites.any(
                              (p) => p.last['id'] == trail.last.id,
                            )
                            ? Icons.star
                            : Icons.star_border,
                      ),
                      onPressed: () => setState(() => library.toggle(trail)),
                    ),
                  if (canCopy && trail.last.canCreate)
                    IconButton(
                      tooltip: context.strings.createHere,
                      icon: const Icon(Icons.create_new_folder_outlined),
                      onPressed: () => setState(() {
                        folderName.clear();
                        nameError = null;
                        naming = true;
                      }),
                    ),
                  IconButton(
                    tooltip: context.strings.refreshFolders,
                    icon: const Icon(Icons.refresh),
                    onPressed: () => browse(trail),
                  ),
                ],
              ),
              const Divider(height: 1),
              Expanded(
                child: !ready
                    ? Center(
                        child: snapshot.hasError
                            ? Text(
                                context.strings.openError(
                                  snapshot.error.toString(),
                                ),
                              )
                            : const CircularProgressIndicator(),
                      )
                    : folders.isEmpty
                    ? Center(
                        child: Text(
                          trail.isEmpty
                              ? context.strings.shareFirst
                              : context.strings.noSubfolders,
                        ),
                      )
                    : ListView.builder(
                        itemCount: folders.length,
                        itemBuilder: (_, i) {
                          final folder = folders[i];
                          return ListTile(
                            leading: const Icon(Icons.folder_outlined),
                            title: Text(folder.name),
                            trailing: const Icon(Icons.navigate_next),
                            onTap: () => browse([...trail, folder]),
                          );
                        },
                      ),
              ),
              if (trail.isEmpty && folders.isNotEmpty)
                Text(context.strings.shareAnother)
              else if (trail.isNotEmpty && !trail.last.canCreate)
                Text(context.strings.readOnly),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.strings.cancel),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.drive_file_move_outlined),
            label: Text(
              widget.source == null
                  ? context.strings.useFolder
                  : context.strings.copyHere,
            ),
            onPressed: canCopy
                ? () => Navigator.pop(context, (
                    trail: List<Entry>.of(trail),
                    contents: entries,
                  ))
                : null,
          ),
        ],
      );
    },
  );
}
