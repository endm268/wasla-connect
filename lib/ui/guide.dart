import 'package:material_ui/material_ui.dart';

import '../l10n/language.dart';

class UserGuide extends StatefulWidget {
  const UserGuide({super.key});
  @override
  State<UserGuide> createState() => _UserGuideState();
}

class _UserGuideState extends State<UserGuide> {
  int step = 0;
  String? destination;
  bool copied = false;

  @override
  Widget build(BuildContext context) {
    final t = context.strings;
    final titles = [t.guidePair, t.guideGrant, t.guideCopy, t.guideBack];
    final hints = [
      t.guidePairHint,
      t.guideGrantHint,
      t.guideCopyHint,
      t.guideBackHint,
    ];
    final icons = [
      Icons.qr_code_scanner,
      Icons.folder_shared_outlined,
      Icons.drive_folder_upload_outlined,
      Icons.notifications_outlined,
    ];
    final canAdvance =
        (step != 1 || destination != null) && (step != 2 || copied);
    return Scaffold(
      appBar: AppBar(title: Text(t.guide)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  t.stepCount((step + 1).toString(), titles.length.toString()),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: (step + 1) / titles.length),
                const SizedBox(height: 24),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Icon(
                    icons[step],
                    size: 36,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  titles[step],
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(hints[step], style: Theme.of(context).textTheme.bodyLarge),
                if (step == 1 || step == 2) ...[
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.demo,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 8),
                          if (step == 1)
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final name in ['Pictures', 'hero'])
                                  ChoiceChip(
                                    label: Text(name),
                                    selected: destination == name,
                                    onSelected: (_) => setState(() {
                                      if (destination != name) copied = false;
                                      destination = name;
                                    }),
                                  ),
                              ],
                            )
                          else ...[
                            Text(
                              'Screenshots → $destination/Screenshots',
                              textDirection: TextDirection.ltr,
                            ),
                            const SizedBox(height: 8),
                            if (!copied)
                              FilledButton.tonalIcon(
                                onPressed: () => setState(() => copied = true),
                                icon: const Icon(Icons.copy_outlined),
                                label: Text(t.copyHere),
                              )
                            else
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  t.sampleSaved('$destination/Screenshots'),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (step > 0)
                      TextButton(
                        onPressed: () => setState(() => step--),
                        child: Text(t.back),
                      ),
                    if (step == 3)
                      TextButton(
                        onPressed: () => setState(() {
                          step = 0;
                          destination = null;
                          copied = false;
                        }),
                        child: Text(t.restart),
                      ),
                    FilledButton(
                      onPressed: !canAdvance
                          ? null
                          : () {
                              if (step == 3) {
                                Navigator.pop(context);
                              } else {
                                setState(() => step++);
                              }
                            },
                      child: Text(step == 3 ? t.done : t.next),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
