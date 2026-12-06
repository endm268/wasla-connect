import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/link.dart';
import 'ui/common.dart';
import 'ui/files.dart';
import 'ui/pairing.dart';
import 'ui/guide.dart';
import 'l10n/language.dart';
import 'l10n/generated/wasla_strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appLanguage.restore();
  runApp(const WaslaApp());
}

class WaslaApp extends StatefulWidget {
  const WaslaApp({super.key});
  @override
  State<WaslaApp> createState() => _WaslaAppState();
}

class _WaslaAppState extends State<WaslaApp> {
  final link = DeviceLink();
  @override
  void initState() {
    super.initState();
    unawaited(link.start());
  }

  @override
  void dispose() {
    link.dispose();
    super.dispose();
  }

  ThemeData theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xff14766e),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale>(
    valueListenable: appLanguage,
    builder: (_, locale, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (ctx) => ctx.strings.brand,
      locale: locale,
      supportedLocales: WaslaStrings.supportedLocales,
      localizationsDelegates: const [
        WaslaStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: ListenableBuilder(
        listenable: link,
        builder: (_, _) => _Workspace(link),
      ),
    ),
  );
}

class _Workspace extends StatefulWidget {
  const _Workspace(this.link);
  final DeviceLink link;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  int selected = 0;
  static const icons = [Icons.devices_outlined, Icons.folder_outlined];
  @override
  Widget build(BuildContext context) {
    final labels = [context.strings.devices, context.strings.files];
    final link = widget.link;
    final desktop = link.desktop;
    final wire = link.peer;
    final color = Theme.of(context).colorScheme;
    final status = link.online
        ? context.strings.connected
        : link.remembered
        ? context.strings.offline
        : context.strings.unpaired;
    final contents = <Widget>[PairingPage(link)];
    if (desktop) {
      Widget offline() => Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Panel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.phonelink_off, size: 32),
                const SizedBox(height: 12),
                Text(context.strings.needPhone),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: () => setState(() => selected = 0),
                  child: Text(context.strings.openDevices),
                ),
              ],
            ),
          ),
        ),
      );
      contents.add(
        wire == null
            ? offline()
            : FilesPage(
                wire,
                key: ObjectKey(wire),
                showFiles: () => setState(() => selected = 1),
              ),
      );
    }
    final pages = IndexedStack(
      index: desktop ? selected : 0,
      children: contents,
    );
    return LayoutBuilder(
      builder: (_, box) {
        final wide = desktop && box.maxWidth >= 720;
        return Scaffold(
          appBar: AppBar(
            title: const Brand(),
            actions: [
              PopupMenuButton<String>(
                tooltip: context.strings.language,
                icon: const Icon(Icons.language),
                initialValue: appLanguage.value.languageCode,
                onSelected: (code) =>
                    act(context, () => appLanguage.select(code)),
                itemBuilder: (_) => [
                  for (final entry in languageNames.entries)
                    CheckedPopupMenuItem(
                      value: entry.key,
                      checked: entry.key == appLanguage.value.languageCode,
                      child: Text(entry.value),
                    ),
                ],
              ),
              IconButton(
                tooltip: context.strings.guide,
                icon: const Icon(Icons.help_outline),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const UserGuide())),
              ),
              Semantics(
                label: status,
                child: Row(
                  children: [
                    Icon(
                      link.online ? Icons.lock_outline : Icons.circle_outlined,
                      size: 16,
                      color: color.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(status),
                    const SizedBox(width: 24),
                  ],
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Row(
              children: [
                if (wide) ...[
                  NavigationRail(
                    selectedIndex: selected,
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: (i) => setState(() => selected = i),
                    destinations: List.generate(
                      labels.length,
                      (i) => NavigationRailDestination(
                        icon: Icon(icons[i]),
                        label: Text(labels[i]),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                ],
                Expanded(key: const ValueKey('workspace'), child: pages),
              ],
            ),
          ),
          bottomNavigationBar: desktop && !wide
              ? NavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: (i) => setState(() => selected = i),
                  destinations: List.generate(
                    labels.length,
                    (i) => NavigationDestination(
                      icon: Icon(icons[i]),
                      label: labels[i],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}
