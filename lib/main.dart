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
import 'ui/theme.dart';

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
  runApp(const IngUnMedia());
}

class IngUnMedia extends StatefulWidget {
  const IngUnMedia({super.key});
  @override
  State<IngUnMedia> createState() => _IngUnMediaState();
}

class _IngUnMediaState extends State<IngUnMedia> with WidgetsBindingObserver {
  final _all = Listenable.merge([app, engine, home]);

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
            home: const HomePage(),
          );
        },
      );
}
