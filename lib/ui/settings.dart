import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../i18n.dart';
import '../native.dart';
import '../state.dart';
import 'equalizer.dart' show CheckRow;
import 'live.dart';
import 'theme.dart';
import 'update.dart';

/// Must match pubspec.yaml; a test compares them.
const appVersion = '1.0.1';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});
  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> with WidgetsBindingObserver {
  /// Which kinds of files open with this app, by kind. Null where that can't be told.
  Map<String, bool?> _own = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_look());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The choice is often made in the system's own window; look again afterwards.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) unawaited(_look());
  }

  Future<void> _look() async {
    final m = {for (final k in ['music', 'video']) k: await Native.isDefault(k)};
    if (mounted) setState(() => _own = m);
  }

  /// Android only asks again once the app chosen before has let go.
  Future<bool> _giveUp(BuildContext context, String other) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr('defaultApp')),
          content: Text(tr('defaultOther').replaceAll('{app}', other)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr('openSettings'))),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final cs = Theme.of(context).colorScheme;
    Widget head(String t) => Padding(padding: const EdgeInsets.only(top: 22, bottom: 8), child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)));
    Widget line(String title, Widget end) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 16, runSpacing: 8, children: [Text(title, style: const TextStyle(fontSize: 14)), end]),
        );
    return Sheet(
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              head(tr('appearance')),
              line(
                tr('theme'),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.brightness_auto_outlined, size: 18), label: Text(tr('themeSystem'))),
                    ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode_outlined, size: 18), label: Text(tr('themeLight'))),
                    ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_outlined, size: 18), label: Text(tr('themeDark'))),
                  ],
                  selected: {app.theme},
                  onSelectionChanged: (t) {
                    app.theme = t.first;
                    app.touch();
                  },
                ),
              ),
              line(
                tr('language'),
                DropdownButton<String>(
                  value: app.language ?? '',
                  underline: const SizedBox(),
                  borderRadius: BorderRadius.circular(10),
                  items: [
                    DropdownMenuItem(value: '', child: Text(tr('languageSystem'))),
                    for (final e in languageNames.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) {
                    app.language = v!.isEmpty ? null : v;
                    app.touch();
                  },
                ),
              ),
              if (!Platform.isLinux) ...[
                head(tr('defaultApp')),
                Text(tr(Platform.isWindows ? 'defaultWindows' : (Platform.isMacOS ? 'defaultMac' : 'defaultAndroid')),
                    style: TextStyle(fontSize: 13, height: 1.5, color: cs.onSurfaceVariant)),
                const SizedBox(height: 6),
                for (final k in ['music', 'video'])
                  line(
                    tr('k_${k == 'music' ? 'music' : 'film'}'),
                    _own[k] == true
                        ? Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.check_circle, size: 20, color: cs.primary),
                            const SizedBox(width: 8),
                            Text(tr('isDefault')),
                          ])
                        : OutlinedButton(
                            onPressed: () async {
                              final other = await Native.defaultNow(k);
                              if (other != null && (!context.mounted || !await _giveUp(context, other))) return;
                              final ok = await Native.makeDefault(k);
                              await _look();
                              if (!ok && context.mounted) say(context, tr('defaultFailed'));
                            },
                            child: Text(tr('makeDefault')),
                          ),
                  ),
              ],
              head(tr('playback')),
              CheckRow(title: tr('resume'), info: tr('resumeInfo'), value: app.resume, onChanged: (v) {
                app.resume = v;
                app.touch();
              }),
              CheckRow(title: tr('hardware'), info: tr('hardwareInfo'), value: app.hardware, onChanged: (v) {
                app.hardware = v;
                app.touch();
              }),
              if (Platform.isAndroid)
                CheckRow(title: tr('videoInBackground'), value: app.videoInBackground, onChanged: (v) {
                  app.videoInBackground = v;
                  app.touch();
                }),
              head(tr('folders')),
              for (final f in app.folders)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.folder_rounded, color: Color(0xFFE5A93C)),
                  title: Text(f, style: const TextStyle(fontSize: 13.5)),
                  trailing: Tool(Icons.close, tr('remove'), () => app.removeFolder(f), size: 18),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final d = await Native.pickFolder();
                    if (d != null) app.addFolder(d);
                  },
                  icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                  label: Text(tr('addFolder')),
                ),
              ),
              if (app.recent.isNotEmpty || app.positions.isNotEmpty) ...[
                head(tr('privacy')),
                line(
                  tr('historyInfo'),
                  OutlinedButton(
                    onPressed: () {
                      app.recent.clear();
                      app.positions.clear();
                      app.touch();
                    },
                    child: Text(tr('clearHistory')),
                  ),
                ),
              ],
              if (!Platform.isAndroid) ...[
                head(tr('shortcuts')),
                const _Keys(),
              ],
              head(tr('about')),
              Row(children: [
                Image.asset('assets/icon.png', width: 44, height: 44, filterQuality: FilterQuality.medium),
                const SizedBox(width: 12),
                const Expanded(child: Text('IngUn Media $appVersion', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
                TextButton(
                  onPressed: () => showLicensePage(context: context, applicationName: 'IngUn Media', applicationVersion: appVersion, applicationIcon: Padding(padding: const EdgeInsets.all(8), child: Image.asset('assets/icon.png', width: 64))),
                  child: Text(tr('licenses')),
                ),
              ]),
              const UpdateSettings(),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Keys extends StatelessWidget {
  const _Keys();
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, c = Platform.isMacOS ? '⌘' : 'Ctrl+';
    final all = [
      ('Space', 'playPause'), ('← →', 'seek5'), ('Shift ← →', 'seek60'), ('↑ ↓', 'volume'), ('M', 'mute'), ('N', 'next'), ('P', 'previous'), ('F', 'fullscreen'), //
      ('[ ]', 'speed'), ('L', 'loopA'), (', .', 'frameStep'), ('S', 'snapshot'), ('T', 'onTop'), ('I', 'details'),
      ('${c}O', 'openFiles'), ('${c}U', 'openUrl'), ('${c}E', 'equalizer'), ('${c}L', 'library'),
    ];
    return Wrap(spacing: 24, runSpacing: 8, children: [
      for (final (k, t) in all)
        SizedBox(
          width: 280,
          child: Row(children: [
            Container(
              constraints: const BoxConstraints(minWidth: 84),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(6), border: Border.all(color: cs.outlineVariant)),
              child: Text(k, style: const TextStyle(fontSize: 12.5)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(tr(t), style: const TextStyle(fontSize: 13.5))),
          ]),
        ),
    ]);
  }
}
