import '../l10n/language.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data/link.dart';
import '../data/transfers.dart';
import 'common.dart';

class PairingPage extends StatefulWidget {
  const PairingPage(this.link, {super.key});
  final DeviceLink link;
  @override
  State<PairingPage> createState() => _PairingPageState();
}

class _PairingPageState extends State<PairingPage> {
  List<Entry> roots = [];
  bool background = false, notices = false;
  Timer? clock;
  bool reading = false, staging = false, hasFolder = false;
  int sharesSelected = 0;
  @override
  void initState() {
    super.initState();
    if (!widget.link.desktop) {
      refresh();
      clock = Timer.periodic(const Duration(seconds: 2), (_) {
        if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed)
          refresh();
      });
    }
  }

  @override
  void dispose() {
    clock?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    if (reading || !mounted) return;
    reading = true;
    try {
      final state = await phone.invokeMapMethod('status') ?? {};
      final shares = await phone.invokeMapMethod('roots') ?? {};
      if (mounted)
        setState(() {
          background = state['backgroundPreferred'] == true;
          notices = state['notices'] == true;
          sharesSelected = state['selectedShares'] as int? ?? 0;
          hasFolder = state['hasFolder'] == true;
          roots = (shares['items'] as List? ?? [])
              .map((r) => Entry.remote(r as Map))
              .toList();
        });
    } catch (e) {
      if (mounted) message(context, e);
    } finally {
      reading = false;
    }
  }

  Future<void> scan() async {
    final raw = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _Scan()),
    );
    if (raw != null) await widget.link.pair(raw);
  }

  Widget phoneTools() {
    final link = widget.link;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sharesSelected > 0)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.strings.shareCount(sharesSelected.toString()),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (link.remembered) Text(link.rememberedName),
                Wrap(
                  children: [
                    FilledButton(
                      onPressed: staging || link.profile == null
                          ? null
                          : () => act(context, () async {
                              setState(() => staging = true);
                              try {
                                await phone.invokeMethod('approveShare', {
                                  'peer': link.profile,
                                });
                                if (mounted)
                                  message(context, context.strings.shareQueued);
                                await refresh();
                              } finally {
                                if (mounted) setState(() => staging = false);
                              }
                            }),
                      child: Text(context.strings.sendToPc),
                    ),
                    TextButton(
                      onPressed: staging
                          ? null
                          : () => act(context, () async {
                              await phone.invokeMethod('dismissShare');
                              await refresh();
                            }),
                      child: Text(context.strings.cancel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (hasFolder)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: () => act(
                context,
                () => phone.invokeMethod<void>('openLastFolder'),
              ),
              icon: const Icon(Icons.folder_open),
              label: Text(context.strings.openFolder),
            ),
          ),
        const SizedBox(height: 16),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.strings.sharedFolders,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (roots.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(context.strings.shareHint),
                ),
              for (final item in roots)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(item.name),
                  trailing: IconButton(
                    tooltip: context.strings.unshare,
                    icon: const Icon(Icons.link_off),
                    onPressed: () => act(context, () async {
                      await phone.invokeMethod('removeRoot', {'id': item.id});
                      await refresh();
                    }),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => act(context, () async {
                  await phone.invokeMethod('addRoot');
                  await refresh();
                }),
                icon: const Icon(Icons.create_new_folder_outlined),
                label: Text(context.strings.chooseFolder),
              ),
            ],
          ),
        ),
        if (link.remembered) ...[
          const SizedBox(height: 16),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.strings.fileTransfers,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.strings.background),
                  subtitle: Text(context.strings.backgroundHint),
                  value: background,
                  onChanged: (value) => act(context, () async {
                    await phone.invokeMethod('setBackground', {
                      'enabled': value,
                    });
                    await refresh();
                  }),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(context.strings.notices),
                  subtitle: Text(
                    notices
                        ? context.strings.noticesOn
                        : context.strings.noticesOff,
                  ),
                  trailing: const Icon(Icons.navigate_next),
                  onTap: () => act(context, () async {
                    await phone.invokeMethod('enableNotices');
                    await refresh();
                  }),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final link = widget.link;
    final colors = Theme.of(context).colorScheme;
    final qr = link.qr;
    final picture = link.desktop && !link.remembered && qr != null
        ? Semantics(
            label: context.strings.pairQr,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: QrImageView(
                data: qr,
                size: 202,
                backgroundColor: Colors.white,
              ),
            ),
          )
        : Icon(
            link.online ? Icons.devices_rounded : Icons.phonelink_rounded,
            size: 80,
            color: colors.onPrimaryContainer,
          );
    final description = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          link.online
              ? context.strings.onlineNow
              : link.remembered
              ? context.strings.waiting
              : context.strings.newDevice,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 12),
        Text(
          link.remembered ? link.rememberedName : context.strings.pairPhone,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(
          link.online
              ? context.strings.encryptedLocal
              : link.remembered
              ? context.strings.openPeer
              : link.desktop
              ? context.strings.scanFromPhone
              : context.strings.scanFromPc,
        ),
        const SizedBox(height: 18),
        if (link.remembered)
          OutlinedButton.icon(
            icon: const Icon(Icons.link_off),
            label: Text(context.strings.unpair),
            onPressed: () => act(context, () async {
              if (await confirm(
                context,
                context.strings.unpairAsk,
                context.strings.unpairHint,
                context.strings.unpair,
              ))
                await link.forget();
            }),
          )
        else if (!link.desktop)
          FilledButton.icon(
            onPressed: link.busy ? null : () => act(context, scan),
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(
              link.busy ? context.strings.pairing : context.strings.scanQr,
            ),
          )
        else if (qr != null)
          OutlinedButton.icon(
            onPressed: link.renew,
            icon: const Icon(Icons.refresh),
            label: Text(context.strings.renewQr),
          )
        else if (link.notice == null)
          const LinearProgressIndicator(),
      ],
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Panel(
                color: colors.primaryContainer,
                child: LayoutBuilder(
                  builder: (_, box) => box.maxWidth >= 570
                      ? Row(
                          children: [
                            Expanded(child: description),
                            const SizedBox(width: 24),
                            picture,
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(child: picture),
                            const SizedBox(height: 24),
                            description,
                          ],
                        ),
                ),
              ),
              if (link.notice != null && !link.online)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(link.notice!),
                ),
              if (!link.desktop) phoneTools(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Scan extends StatefulWidget {
  const _Scan();
  @override
  State<_Scan> createState() => _ScanState();
}

class _ScanState extends State<_Scan> {
  bool done = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.strings.scanPc)),
    body: MobileScanner(
      errorBuilder: (_, error) => Center(
        child: Text(context.strings.cameraError(error.errorCode.name)),
      ),
      onDetect: (capture) {
        if (done) return;
        for (final barcode in capture.barcodes) {
          final raw = barcode.rawValue;
          if (raw != null) {
            done = true;
            Navigator.pop(context, raw);
            break;
          }
        }
      },
    ),
  );
}
