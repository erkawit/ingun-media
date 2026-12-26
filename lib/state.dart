import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'dsp.dart';
import 'formats.dart';
import 'i18n.dart';
import 'lists.dart';
import 'native.dart';
import 'tags.dart';

late AppState app;

class MediaFile {
  const MediaFile(this.path, {this.changed = 0});
  final String path;

  /// Seconds since 1970.
  final int changed;
  bool get audio => isAudioName(path);
}

/// What is known about a file from playing it, or from Android's index.
class About {
  About({this.title = '', this.artist = '', this.album = '', this.ms = 0});
  final String title, artist, album;
  final int ms;
  List<Object> toJson() => [title, artist, album, ms];
  static About fromJson(List<dynamic> l) => About(title: l[0] as String, artist: l[1] as String, album: l[2] as String, ms: l[3] as int);
}

class SavedList {
  SavedList(this.name, this.paths);
  String name;
  List<String> paths;
}

class AppState extends ChangeNotifier {
  AppState(this.dir);
  final String dir;

  String? language;
  ThemeMode theme = ThemeMode.system;
  double volume = 80;
  bool muted = false;
  final sound = Sound();
  final myPresets = <SavedPreset>[];
  final folders = <String>[];
  final lists = <SavedList>[];
  final recent = <String>[];
  final about = <String, About>{};
  final positions = <String, int>{};
  bool resume = true, hardware = true, keepPitch = true, sidebar = true, videoInBackground = false;
  double subtitleSize = 34;
  bool showQueue = true;

  // Not saved.
  List<MediaFile> library = const [];
  bool scanning = false;

  String get lang => language ?? matchLanguage(WidgetsBinding.instance.platformDispatcher.locale) ?? 'en';

  static Future<void> load() async {
    final dir = Platform.environment['INGUN_DATA'] ?? (await getApplicationSupportDirectory()).path;
    for (final name in ['media.json', 'media.json.old']) {
      app = AppState(dir); // Without what a broken file had left in it.
      try {
        app._read(jsonDecode(await File(p.join(dir, name)).readAsString()) as Map<String, dynamic>);
        return;
      } catch (_) {
        // Missing, or cut off by a power loss: the copy before it is next.
      }
    }
    app = AppState(dir).._firstFolders();
  }

  void _firstFolders() {
    final home = Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
    if (home == null || Platform.isAndroid) return;
    for (final n in ['Music', Platform.isMacOS ? 'Movies' : 'Videos']) {
      final d = p.join(home, n);
      // Looking inside would make a Mac ask for permission, so only the name is taken.
      if (Directory(d).existsSync()) folders.add(d);
    }
  }

  void _read(Map<String, dynamic> j) {
    List<String> strings(Object? v) => v is List ? v.whereType<String>().toList() : [];
    language = languageNames.containsKey(j['language']) ? j['language'] as String : null;
    theme = ThemeMode.values.where((t) => t.name == j['theme']).firstOrNull ?? ThemeMode.system;
    volume = ((j['volume'] as num?)?.toDouble() ?? 80).clamp(0, 200);
    if (j['sound'] case final Map<String, dynamic> s) sound.read(s);
    for (final x in j['myPresets'] as List? ?? const []) {
      myPresets.add(SavedPreset.fromJson(x as Map<String, dynamic>));
    }
    folders.addAll(strings(j['folders']));
    for (final x in j['lists'] as List? ?? const []) {
      lists.add(SavedList((x as Map)['name'] as String, strings(x['paths'])));
    }
    recent.addAll(strings(j['recent']));
    (j['about'] as Map<String, dynamic>? ?? {}).forEach((k, v) => about[k] = About.fromJson(v as List));
    (j['positions'] as Map<String, dynamic>? ?? {}).forEach((k, v) => positions[k] = v as int);
    resume = j['resume'] != false;
    hardware = j['hardware'] != false;
    keepPitch = j['keepPitch'] != false;
    sidebar = j['sidebar'] != false;
    videoInBackground = j['videoInBackground'] == true;
    subtitleSize = ((j['subtitleSize'] as num?)?.toDouble() ?? 34).clamp(16, 80);
    showQueue = j['showQueue'] != false;
  }

  Map<String, Object?> _json() => {
        'language': language, 'theme': theme.name, 'volume': volume, 'sound': sound.toJson(), //
        'myPresets': [for (final x in myPresets) x.toJson()], 'folders': folders,
        'lists': [for (final l in lists) {'name': l.name, 'paths': l.paths}],
        'recent': recent, 'about': {for (final e in about.entries) e.key: e.value.toJson()}, 'positions': positions,
        'resume': resume, 'hardware': hardware, 'keepPitch': keepPitch, 'sidebar': sidebar, 'videoInBackground': videoInBackground,
        'subtitleSize': subtitleSize, 'showQueue': showQueue,
      };

  Timer? _timer;

  /// Something changed: redraw, and save soon.
  void touch() {
    notifyListeners();
    _timer ??= Timer(const Duration(seconds: 1), save);
  }

  void save() {
    _timer?.cancel();
    _timer = null;
    try {
      Directory(dir).createSync(recursive: true);
      final f = File(p.join(dir, 'media.json')), fresh = File('${f.path}.new');
      fresh.writeAsStringSync(jsonEncode(_json()), flush: true);
      if (f.existsSync()) f.renameSync('${f.path}.old');
      fresh.renameSync(f.path);
    } on FileSystemException catch (e) {
      debugPrint('save: $e');
    }
  }

  // ---- library

  Future<void> scan() async {
    if (scanning) return;
    scanning = true;
    notifyListeners();
    try {
      final found = <MediaFile>[];
      if (Platform.isAndroid && await Native.hasMediaAccess()) {
        for (final f in await Native.mediaIndex()) {
          found.add(MediaFile(f.path));
          about.putIfAbsent(f.path, () => About(title: f.title, artist: f.artist, ms: f.length.inMilliseconds));
        }
      }
      found.addAll(await compute(scanFolders, [...folders]));
      library = {for (final f in found) f.path: f}.values.toList();
    } finally {
      scanning = false;
      notifyListeners();
    }
    await _readTags();
  }

  /// Grows when names or artists of files become known.
  int known = 0;

  bool _reading = false;
  Future<void> _readTags() async {
    if (_reading) return;
    _reading = true;
    try {
      final todo = [for (final f in library) if (f.audio && !isUrl(f.path) && !about.containsKey(f.path)) f.path];
      for (var i = 0; i < todo.length && i < _mostKnown; i += 200) {
        final got = await compute(readTags, todo.sublist(i, min(i + 200, todo.length)));
        got.forEach((path, t) => about.putIfAbsent(path, () => About(title: t[0], artist: t[1], album: t[2])));
        known++;
        touch();
      }
    } finally {
      _reading = false;
    }
  }

  void addFolder(String path) {
    if (folders.contains(path)) return;
    folders.add(path);
    touch();
    unawaited(scan());
  }

  void removeFolder(String path) {
    folders.remove(path);
    touch();
    unawaited(scan());
  }

  // ---- what is known about files

  String titleOf(String path) {
    final t = about[path]?.title ?? '';
    return t.isNotEmpty ? t : nameOf(path);
  }

  static String nameOf(String path) {
    if (isUrl(path)) {
      final u = Uri.tryParse(path);
      final last = u?.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
      return last == null ? path : (last.contains('.') ? p.withoutExtension(last) : '${u!.host}/$last');
    }
    return p.basenameWithoutExtension(path);
  }

  static const _mostKnown = 30000;
  void learn(String path, About a) {
    final old = about.remove(path);
    if (old?.title != a.title || old?.artist != a.artist) known++;
    about[path] = a;
    while (about.length > _mostKnown) {
      about.remove(about.keys.first);
    }
    touch();
  }

  void remember(String path) {
    recent.remove(path);
    recent.insert(0, path);
    if (recent.length > 60) recent.length = 60;
    touch();
  }

  void setPosition(String path, Duration at, Duration length) {
    positions.remove(path);
    final left = length - at;
    if (at.inSeconds > 20 && left.inSeconds > 20 && length.inMinutes >= 8) positions[path] = at.inMilliseconds;
    while (positions.length > 300) {
      positions.remove(positions.keys.first);
    }
  }
}
