import 'dart:async';
import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

import 'engine.dart';
import 'i18n.dart';
import 'native.dart';
import 'setup/setup_page.dart';
import 'state.dart';
import 'ui/home.dart';
import 'ui/live.dart';
import 'ui/settings.dart' show appVersion;
import 'ui/theme.dart';
import 'ui/update.dart';
import 'update.dart';
import 'updates.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (args.contains('--setup') || (Platform.isMacOS && await Native.isSetup())) return runSetup(args);
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Anuphan'], await rootBundle.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks(['mpv', 'FFmpeg', 'libass', 'dav1d'], await rootBundle.loadString('assets/ENGINE.LICENSE'));
  });
  if (Platform.isAndroid) await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  MediaKit.ensureInitialized();
  await AppState.load();
  engine = Engine(canAccelerate: await Native.canAccelerate());
  await Native.init();
  final files = args.where((a) => !a.startsWith('--')).toList();
  if (files.isNotEmpty) Native.openRequests.add(files);
  await updates.start(app.dir, Version.parse(appVersion)!, () => app.lang);
  runApp(IngUnMedia(quiet: files.isNotEmpty || Native.askedEarly));
}

class IngUnMedia extends StatefulWidget {
  const IngUnMedia({super.key, this.quiet = false});

  /// Started to play something.
  final bool quiet;
  @override
  State<IngUnMedia> createState() => _IngUnMediaState();
}

class _IngUnMediaState extends State<IngUnMedia> with WidgetsBindingObserver {
  final _all = Listenable.merge([app, engine, home, updates]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeLocales(List<Locale>? locales) => app.touch();

  @override
  void didChangePlatformBrightness() => setState(() {});

  @override
  Future<AppExitResponse> didRequestAppExit() async {
    app.save();
    return AppExitResponse.exit;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final dark = app.theme == ThemeMode.dark || (app.theme == ThemeMode.system && WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark);
          unawaited(Native.titleBar(dark));
          return MaterialApp(
            title: 'IngUn Media',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: app.theme,
            themeAnimationDuration: Duration.zero,
            locale: Locale(app.lang),
            supportedLocales: [for (final l in languageNames.keys) Locale(l)],
            localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
            builder: (_, child) => Live(notifier: _all, child: child!),
            home: UpdatePrompts(quiet: widget.quiet, child: const HomePage()),
          );
        },
      );
}
