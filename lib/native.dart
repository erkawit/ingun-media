import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A file Android's own media index knows about.
class IndexedFile {
  IndexedFile(this.path, this.title, this.artist, this.length);
  final String path, title, artist;
  final Duration length;
}

/// Doorway to the parts only the operating system can do. The other half is
/// windows/runner/native.cpp, macos/Runner/Native.swift and
/// android/.../MainActivity.kt.
class Native {
  static const _ch = MethodChannel('ingun/native');

  /// Files another program asked for; ones that come early wait for the window.
  static final openRequests = StreamController<List<String>>();

  /// The app was started with files to play.
  static bool askedEarly = false;
  static final _drops = StreamController<List<String>>.broadcast();
  static Stream<List<String>> get drops => _drops.stream;

  /// Something is being held over the window.
  static final hovering = ValueNotifier(false);

  /// Buttons on the keyboard, the headset, the lock screen: play, pause,
  /// toggle, next, previous, stop, seek (with seconds).
  static final _buttons = StreamController<(String, double)>.broadcast();
  static Stream<(String, double)> get buttons => _buttons.stream;

  /// The person left full screen with the window's own button.
  static final fullscreenNow = StreamController<bool>.broadcast();

  /// Android shows the app in the small window over others.
  static final small = ValueNotifier(false);

  static bool supported = Platform.isWindows || Platform.isAndroid || Platform.isMacOS;

  static Future<void> init() async {
    if (!supported) return;
    _ch.setMethodCallHandler((c) async {
      final a = (c.arguments as Map?) ?? {};
      final paths = (a['paths'] as List?)?.cast<String>() ?? const <String>[];
      switch (c.method) {
        case 'openPaths':
          openRequests.add(paths);
        case 'dragOver':
          hovering.value = true;
        case 'dragLeave':
          hovering.value = false;
        case 'dragDrop':
          hovering.value = false;
          _drops.add(paths);
        case 'fullscreen':
          fullscreenNow.add(a['on'] == true);
        case 'pip':
          small.value = a['on'] == true;
        case 'button':
          _buttons.add((a['name'] as String, (a['at'] as num? ?? 0).toDouble()));
      }
    });
    // What the app was started with may have come before anyone listened.
    final early = await _call<List<dynamic>>('ready');
    if (early == null || early.isEmpty) return;
    askedEarly = true;
    openRequests.add(early.cast<String>());
  }

  static Future<T?> _call<T>(String m, [Map<String, Object?>? a]) async {
    if (!supported) return null;
    try {
      return await _ch.invokeMethod<T>(m, a);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('native $m: ${e.message}');
      return null;
    }
  }

  /// Asks for files; [ext] is what the window offers first.
  static Future<List<String>> pickFiles(Set<String> ext, {bool many = true}) async {
    if (Platform.isLinux) return _zenity(['--file-selection', '--multiple', '--separator=\n']);
    return (await _call<List<dynamic>>('pickFiles', {'ext': ext.toList(), 'many': many}) ?? []).cast<String>();
  }

  static Future<String?> pickFolder([String start = '']) async =>
      Platform.isLinux ? (await _zenity(['--file-selection', '--directory'])).firstOrNull : await _call<String>('pickFolder', {'path': start});

  static Future<String?> saveAs(String name) async =>
      Platform.isLinux ? (await _zenity(['--file-selection', '--save', '--filename=$name'])).firstOrNull : await _call<String>('saveAs', {'name': name});

  /// Android gives a place to write to instead of a path.
  static Future<bool> writeText(String where, String text) async {
    if (where.startsWith('content://')) return await _call<bool>('writeText', {'path': where, 'text': text}) ?? false;
    await File(where).writeAsString(text);
    return true;
  }

  static Future<String> readText(String where) async =>
      where.startsWith('content://') ? (await _call<String>('readText', {'path': where}) ?? '') : await File(where).readAsString();

  /// Name of a file that Android only gives an address for.
  static Future<String?> nameOf(String uri) => _call<String>('nameOf', {'path': uri});

  /// Development runs on Linux.
  static Future<List<String>> _zenity(List<String> args) async {
    try {
      final r = await Process.run('zenity', args);
      return '${r.stdout}'.trim().split('\n').where((s) => s.isNotEmpty).toList();
    } on ProcessException {
      return const [];
    }
  }

  /// Whether films can be drawn by the graphics card. The video plugin does not
  /// ask on a Mac, and would end the app where they cannot.
  static Future<bool> canAccelerate() async => !Platform.isMacOS || (await _call<bool>('canAccelerate') ?? true);

  /// Android: a file with the certificates that the phone trusts.
  static Future<String?> authorities() async => Platform.isAndroid ? await _call<String>('authorities') : null;

  static Future<bool> isSetup() async => await _call<bool>('isSetup') ?? false;
  static Future<void> setupWindow(Size s) => _call('setupWindow', {'width': s.width, 'height': s.height});
  static Future<void> dragWindow() => _call('dragWindow');
  static Future<void> minimizeWindow() => _call('minimizeWindow');
  static Future<void> titleBar(bool dark) async {
    if (!Platform.isAndroid) await _call('titleBar', {'dark': dark});
  }

  static Future<void> title(String text) async {
    if (!Platform.isAndroid) await _call('title', {'text': text});
  }

  static Future<void> fullscreen(bool on) async {
    if (Platform.isAndroid) {
      await SystemChrome.setEnabledSystemUIMode(on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
      return;
    }
    await _call('fullscreen', {'on': on});
  }

  static Future<void> onTop(bool on) => _call('onTop', {'on': on});

  /// Shows the file in File Explorer or Finder.
  static Future<void> reveal(String path) => _call('reveal', {'path': path});
  static Future<void> openUrl(String url) => _call('openUrl', {'url': url});

  /// Android: opens the system's installer for a downloaded version of this app.
  static Future<bool> installApk(String path) async => await _call<bool>('installApk', {'path': path}) ?? false;

  /// Android: the small window that stays over other apps.
  static Future<bool> pictureInPicture(int width, int height) async => await _call<bool>('pip', {'width': width, 'height': height}) ?? false;

  static Future<bool> hasMediaAccess() async => !Platform.isAndroid || (await _call<bool>('hasMedia') ?? false);
  static Future<bool> requestMediaAccess() async => await _call<bool>('requestMedia') ?? false;
  static Future<List<IndexedFile>> mediaIndex() async => [
        for (final m in (await _call<List<dynamic>>('mediaIndex') ?? []).cast<Map<dynamic, dynamic>>())
          IndexedFile(m['path'] as String, m['title'] as String? ?? '', m['artist'] as String? ?? '', Duration(milliseconds: (m['ms'] as num? ?? 0).toInt())),
      ];

  /// Whether files of a kind ("music" or "video") open with this app when
  /// double-clicked; null where the system does not say.
  static Future<bool?> isDefault(String kind) => _call<bool>('isDefault', {'kind': kind});

  /// Asks the system for that. Windows and Android let only the person choose,
  /// so there this opens the place to do it.
  static Future<bool> makeDefault(String kind) async => await _call<bool>('makeDefault', {'kind': kind}) ?? false;

  /// Android: the app that opens them without asking, which has to give that up first.
  static Future<String?> defaultNow(String kind) async => Platform.isAndroid ? await _call<String>('defaultNow', {'kind': kind}) : null;

  /// What the lock screen, the notification and the media keys show. Null when nothing is open.
  static Future<void> nowPlaying(Map<String, Object?>? what) => _call('nowPlaying', what);
}
