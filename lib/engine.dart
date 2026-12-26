import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as p;

import 'dsp.dart';
import 'formats.dart';
import 'frame.dart';
import 'lists.dart';
import 'native.dart';
import 'state.dart';

late Engine engine;

enum Repeat { off, all, one }

class Chapter {
  const Chapter(this.title, this.at);
  final String title;
  final Duration at;
}

/// Plays things: the queue, the sound filters and the picture. Everything goes
/// through libmpv, which brings FFmpeg's decoders along.
class Engine extends ChangeNotifier {
  /// [canAccelerate] is false on machines whose graphics cannot draw a film, such as many virtual ones.
  Engine({bool canAccelerate = true}) {
    player = Player(
      configuration: const PlayerConfiguration(
        title: 'IngUn Media',
        bufferSize: 48 * 1024 * 1024,
        protocolWhitelist: [
          'udp', 'rtp', 'rtmp', 'rtmps', 'rtsp', 'tcp', 'tls', 'data', 'file', 'fd', 'http', 'https', 'httpproxy', 'crypto', 'ftp', 'hls', 'srt', 'mms', 'mmsh', //
        ],
      ),
    );
    picture = VideoController(player, configuration: VideoControllerConfiguration(enableHardwareAcceleration: canAccelerate && app.hardware));
    final s = player.stream;
    _subs.addAll([
      s.playlist.listen(_onQueue),
      s.playing.listen((_) => _changed()),
      s.completed.listen((_) => _changed()),
      s.tracks.listen((_) => unawaited(_look())),
      s.track.listen((_) {
        _changed();
        unawaited(_drawnSubtitles());
      }),
      s.duration.listen(_onLength),
      s.audioParams.listen((a) {
        final rate = (a.sampleRate ?? 48000).toDouble(), channels = a.channelCount ?? 2;
        if (rate == _rate && channels == _channels) return;
        _rate = rate;
        _channels = channels;
        applySound();
      }),
      s.position.listen(_onPosition),
      s.error.listen((e) => unawaited(_onError(e))),
      Native.buttons.listen(_onButton),
    ]);
    ready = _start();
  }

  late final Player player;
  late final VideoController picture;
  late final Future<void> ready;
  final _subs = <StreamSubscription<void>>[];
  final errors = StreamController<String>.broadcast();
  NativePlayer get _mpv => player.platform as NativePlayer;

  Future<void> set(String name, String value) => _mpv.setProperty(name, value);
  Future<String> get(String name) => _mpv.getProperty(name);
  Future<void> command(List<String> args) => _mpv.command(args);

  Future<void> _start() async {
    await set('volume-max', '1000');
    // Development machines often have no sound card.
    if (Platform.isLinux && Platform.environment['INGUN_AO'] != null) await set('ao', Platform.environment['INGUN_AO']!);
    // Without a loudspeaker a film still runs, and music does not look like a broken file.
    await set('audio-fallback-to-null', 'yes');
    // Pictures inside music files are shown like a film of one frame.
    await set('audio-display', 'embedded-first');
    await set('audio-pitch-correction', app.keepPitch ? 'yes' : 'no');
    await set('gapless-audio', 'weak');
    await set('sub-auto', 'fuzzy');
    await set('audio-client-name', 'IngUn Media');
    // Addresses with https must prove who they are. The engine has no list of authorities of its own for Android.
    final authorities = await Native.authorities();
    if (authorities != null) await set('tls-ca-file', authorities);
    if (!Platform.isLinux) await set('tls-verify', 'yes');
    // The engine is built with different filters on each system.
    for (final f in const ['equalizer', 'lowshelf', 'highshelf', 'lowpass', 'highpass', 'bass', 'treble', 'dynaudnorm', 'acompressor', 'crossfeed', 'pan']) {
      await set('af', '@probe:$f');
      if ((await get('af')).contains('@probe:$f')) _filters.add(f);
      await set('af', '');
    }
    _probed = true;
    debugPrint('Sound filters: ${_filters.join(' ')}');
    applySound();
    notifyListeners();
  }

  // ---- the queue

  /// What was opened last. While the engine changes over it says the queue is
  /// empty, and it does not tell when the new one plays at the old one's place.
  Playlist _opened = const Playlist([]);
  Playlist get _list => player.state.playlist.medias.isEmpty ? _opened : player.state.playlist;
  List<Media> get queue => _list.medias;
  int get index => _list.index;
  static String pathOf(Media m) => m.extras?['path'] as String? ?? m.uri;
  String? get current => queue.isEmpty || index < 0 || index >= queue.length ? null : pathOf(queue[index]);
  bool get playing => player.state.playing;
  bool get hasMedia => current != null;

  Media _media(String path) {
    final at = app.resume ? app.positions[path] : null;
    return Media(path, extras: {'path': path}, start: at == null ? null : Duration(milliseconds: at));
  }

  /// Plays [paths] instead of what was in the queue.
  Future<void> open(List<String> paths, {int at = 0, bool play = true}) async {
    paths = [for (final x in paths) if (mayOpen(x)) x];
    if (paths.isEmpty) return;
    _keepPosition();
    _last = null;
    await ready;
    final list = Playlist([for (final x in paths) _media(x)], index: at.clamp(0, paths.length - 1));
    await player.open(list, play: play);
    if (player.state.playlist.medias.isEmpty) _mpv.state = _mpv.state.copyWith(playlist: list);
    if (_shuffle) await player.setShuffle(true);
    _changed();
  }

  /// Opens files, folders and lists that came from outside. One file alone
  /// brings the others of its folder along, as people expect of a player.
  Future<void> openOutside(List<String> from) async {
    var paths = await compute(expand, (from, app.folders));
    var at = 0;
    if (paths.length == 1 && from.length == 1 && !isUrl(from.single) && mediaExt.contains(extOf(from.single))) {
      final one = from.single, audio = isAudioName(one);
      final all = await compute(_beside, one);
      final same = [for (final x in all) if (isAudioName(x) == audio) x];
      final i = same.indexOf(one);
      if (i >= 0) {
        paths = same;
        at = i;
      }
    }
    await open(paths, at: at);
  }

  static List<String> _beside(String path) {
    try {
      return [
        for (final f in Directory(p.dirname(path)).listSync(followLinks: false))
          if (f is File && mediaExt.contains(extOf(f.path))) f.path
      ]..sort(natural);
    } on FileSystemException {
      return const [];
    }
  }

  Future<void> add(List<String> from, {bool next = false}) async {
    final paths = await compute(expand, (from, app.folders));
    if (!hasMedia) return open(paths);
    var to = index + 1;
    for (final x in paths) {
      await player.add(_media(x));
      if (next) await player.move(queue.length - 1, to++);
    }
    _changed();
  }

  Future<void> removeAt(int i) async {
    if (queue.length == 1) return clear();
    await player.remove(i);
    _changed();
  }

  Future<void> clear() async {
    _keepPosition();
    _last = null;
    await player.stop();
    unawaited(Native.nowPlaying(null));
    unawaited(Native.title(''));
    _changed();
  }

  Future<void> toggle() async {
    // After the last of the queue could not be opened, the engine has nothing to go on with.
    if (hasMedia && !playing && await get('idle-active') == 'yes') return player.jump(index).then((_) => player.play());
    await player.playOrPause();
  }

  Future<void> _onError(String e) async {
    if (!RegExp('^(Failed|No protocol handler)').hasMatch(e)) return;
    errors.add(e);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (await get('idle-active') == 'yes' && playing) await player.pause();
  }

  Future<void> next() async {
    if (index + 1 < queue.length) {
      await player.next();
    } else if (_repeat == Repeat.all) {
      await player.jump(0);
    }
  }

  Future<void> previous() async {
    // As on every player: first back to the start, then to the one before.
    if (player.state.position.inSeconds > 4 || index == 0) return player.seek(Duration.zero);
    await player.previous();
  }

  Future<void> seekBy(int seconds) {
    final to = player.state.position + Duration(seconds: seconds);
    return player.seek(to < Duration.zero ? Duration.zero : (to > player.state.duration ? player.state.duration : to));
  }

  Repeat _repeat = Repeat.off;
  Repeat get repeat => _repeat;
  void cycleRepeat() {
    _repeat = Repeat.values[(_repeat.index + 1) % 3];
    unawaited(player.setPlaylistMode([PlaylistMode.none, PlaylistMode.loop, PlaylistMode.single][_repeat.index]));
    notifyListeners();
  }

  bool _shuffle = false;
  bool get shuffle => _shuffle;
  void toggleShuffle() {
    _shuffle = !_shuffle;
    if (hasMedia) unawaited(player.setShuffle(_shuffle));
    notifyListeners();
  }

  // ---- what is playing

  /// Null while it is not known yet.
  bool? isVideo;

  /// The picture inside a music file. Shown as a picture of its own, because
  /// the surface films are drawn on keeps the last film's shape and frame.
  ui.Image? cover;
  List<Chapter> chapters = const [];
  String? _last;

  void _onQueue(Playlist list) {
    _opened = list;
    final now = current;
    if (now != null && now != _last) {
      _last = now;
      isVideo = null;
      cover = null;
      chapters = const [];
      a = b = null;
      app.remember(now);
      // Values moved while the sound played are not in the engine's own list yet.
      if (_loose) _full = true;
      applySound();
    }
    _changed();
  }

  /// The engine often knows the length a moment after everything else.
  void _onLength(Duration d) {
    final x = current, old = app.about[x];
    if (x != null && old != null && d > Duration.zero && old.ms != d.inMilliseconds && _looked == x) {
      app.learn(x, About(title: old.title, artist: old.artist, album: old.album, ms: d.inMilliseconds));
    }
    _changed();
  }

  int _looking = 0;

  /// The file [_look] has already read, so that a length is never put to the wrong one.
  String? _looked;
  Future<void> _look() async {
    final path = current, turn = ++_looking;
    if (path != _looked) _looked = null;
    if (path == null) return;
    await _drawnSubtitles();
    final n = int.tryParse(await get('track-list/count')) ?? 0;
    var film = false, pictured = false;
    for (var i = 0; i < n; i++) {
      if (await get('track-list/$i/type') != 'video') continue;
      await get('track-list/$i/albumart') == 'yes' ? pictured = true : film = true;
    }
    final chaptersFound = <Chapter>[];
    final count = min(int.tryParse(await get('chapter-list/count')) ?? 0, 400);
    for (var i = 0; i < count; i++) {
      final at = double.tryParse(await get('chapter-list/$i/time')) ?? 0;
      chaptersFound.add(Chapter(await get('chapter-list/$i/title'), Duration(milliseconds: (at * 1000).round())));
    }
    var title = await get('metadata/by-key/title');
    if (title.isEmpty && isUrl(path)) title = await get('media-title');
    if (title.isEmpty && path.startsWith('content://')) title = AppState.nameOf(await Native.nameOf(path) ?? '');
    final about = About(
      title: title, artist: await get('metadata/by-key/artist'), album: await get('metadata/by-key/album'), //
      ms: player.state.duration.inMilliseconds,
    );
    if (turn != _looking || current != path || n == 0) return;
    isVideo = film;
    chapters = chaptersFound;
    app.learn(path, about);
    _looked = path;
    _changed();
    for (var i = 0; pictured && !film && i < 8; i++) {
      await Future<void>.delayed(Duration(milliseconds: 60 * (i + 1)));
      if (turn != _looking || current != path) return;
      final got = await takeFrame(await _mpv.handle);
      if (turn != _looking || current != path) return got?.dispose();
      if (got == null) continue;
      cover = got;
      return notifyListeners();
    }
  }

  /// Lines about the file for the information window.
  Future<List<(String, String)>> details() async {
    Future<String> g(String k) => get(k);
    final out = <(String, String)>[('file', current ?? ''), ('format', await g('file-format'))];
    final v = await g('video-codec');
    if (isVideo == true) {
      out.add(('video', [v, '${await g('width')}×${await g('height')}', '${(double.tryParse(await g('container-fps')) ?? 0).toStringAsFixed(2)} fps'].join(' · ')));
      final hw = await g('hwdec-current');
      out.add(('decoder', hw.isEmpty || hw == 'no' ? 'CPU' : hw));
    }
    final a = player.state.audioParams, rate = double.tryParse(await g('audio-bitrate')) ?? 0;
    final codec = await g('audio-codec');
    if (codec.isNotEmpty) {
      out.add(('audio', [codec, '${a.sampleRate ?? 0} Hz', '${a.channelCount ?? 0} ch', if (rate > 0) '${(rate / 1000).round()} kbps'].join(' · ')));
    }
    for (final k in ['title', 'artist', 'album', 'date', 'genre', 'track', 'composer']) {
      final t = await g('metadata/by-key/$k');
      if (t.isNotEmpty) out.add((k, t));
    }
    out.add(('engine', '${await g('mpv-version')}, FFmpeg ${await g('ffmpeg-version')}'));
    return out;
  }

  int _saved = 0;
  void _onPosition(Duration at) {
    if (at.inSeconds == _saved) return;
    _saved = at.inSeconds;
    if (_told.isNotEmpty && _drifted(at)) _changed();
    if (_saved % 5 == 0) _keepPosition();
    if (_saved % 30 == 0) app.touch();
    if (_sleepAt != null && DateTime.now().isAfter(_sleepAt!)) {
      _sleepAt = null;
      unawaited(player.pause());
      notifyListeners();
    }
  }

  void _keepPosition() {
    final x = current;
    if (x != null && x == _last && player.state.duration > Duration.zero) app.setPosition(x, player.state.position, player.state.duration);
  }

  void _onButton((String, double) e) {
    final (name, at) = e;
    unawaited(switch (name) {
      'play' => player.play(),
      'pause' => player.pause(),
      'toggle' => toggle(),
      'next' => next(),
      'previous' => previous(),
      'stop' => player.pause(),
      'seek' => player.seek(Duration(milliseconds: (at * 1000).round())),
      _ => Future<void>.value(),
    });
  }

  String _told = '';
  Duration _toldAt = Duration.zero;
  final _since = Stopwatch();

  /// Whether the lock screen, which counts on by itself, still shows the right place.
  bool _drifted(Duration at) {
    final guess = _toldAt + (player.state.playing ? _since.elapsed * player.state.rate : Duration.zero);
    return (at - guess).abs() > const Duration(seconds: 3);
  }

  void _changed() {
    notifyListeners();
    final x = current;
    if (x == null) return;
    final title = app.titleOf(x), artist = app.about[x]?.artist ?? '';
    final s = player.state;
    final now = '$x|$title|$artist|${s.playing}|${s.rate}|${s.duration.inSeconds}';
    if (now == _told && !_drifted(s.position)) return;
    _told = now;
    _toldAt = s.position;
    _since
      ..reset()
      ..start();
    unawaited(Native.title(title));
    unawaited(Native.nowPlaying({
      'path': x, 'title': title, 'artist': artist, 'album': app.about[x]?.album ?? '', 'playing': s.playing, //
      'position': s.position.inMilliseconds / 1000, 'duration': s.duration.inMilliseconds / 1000, 'speed': s.rate, 'video': isVideo == true,
    }));
  }

  // ---- sound

  final _filters = <String>{};
  bool _probed = false;
  double _rate = 48000;
  int _channels = 2;
  double get sampleRate => _rate;
  bool can(String filter) => _filters.contains(filter);

  List<Step> _now = const [];
  bool _working = false, _again = false;

  /// Some values were changed in the running filters only.
  bool _loose = false;
  bool _full = false;

  /// Brings the engine in line with the settings. Safe to call at any speed.
  void applySound() {
    if (!_probed) return;
    if (_working) {
      _again = true;
      return;
    }
    _working = true;
    unawaited(_applySound());
  }

  Future<void> _applySound() async {
    try {
      do {
        _again = false;
        final want = chain(app.sound, has: can, rate: _rate, channels: _channels);
        final level = app.muted ? 0.0 : app.volume * pow(10, app.sound.gain(_rate) / 60);
        final same = !_full && hasMedia && listEquals([for (final x in want) x.shape], [for (final x in _now) x.shape]);
        // Quieter first, louder last, so that no moment is louder than both.
        final now = double.tryParse(await get('volume')) ?? 0;
        if (level < now) await set('volume', level.toStringAsFixed(3));
        if (same) {
          for (final (i, x) in want.indexed) {
            for (final e in x.values.entries) {
              if (_now[i].values[e.key] == e.value) continue;
              await command(['af-command', x.label, e.key, e.value]);
              _loose = true;
            }
          }
        } else if (_full || filterList(want) != filterList(_now) || _loose) {
          await set('af', filterList(want));
          _loose = _full = false;
        }
        _now = want;
        if (level >= now) await set('volume', level.toStringAsFixed(3));
      } while (_again);
    } finally {
      _working = false;
    }
  }

  void setVolume(double v) {
    app.volume = v.clamp(0, 200);
    app.muted = false;
    app.touch();
    applySound();
  }

  void toggleMute() {
    app.muted = !app.muted;
    app.touch();
    applySound();
  }

  double speed = 1;
  void setSpeed(double v) {
    speed = v.clamp(0.25, 4);
    unawaited(player.setRate(speed));
    notifyListeners();
  }

  void setKeepPitch(bool on) {
    app.keepPitch = on;
    app.touch();
    unawaited(set('audio-pitch-correction', on ? 'yes' : 'no'));
  }

  // ---- extras

  double audioDelay = 0, subtitleDelay = 0;
  void setAudioDelay(double v) {
    audioDelay = v;
    unawaited(set('audio-delay', v.toStringAsFixed(2)));
    notifyListeners();
  }

  /// Words are written by the app. Subtitles that are pictures, as on discs, can only be drawn by the engine.
  Future<void> _drawnSubtitles() async {
    final codec = await get('current-tracks/sub/codec');
    await set('sub-visibility', const {'hdmv_pgs_subtitle', 'dvd_subtitle', 'dvb_subtitle', 'xsub', 'arib_caption'}.contains(codec) ? 'yes' : 'no');
  }

  void setSubtitleDelay(double v) {
    subtitleDelay = v;
    unawaited(set('sub-delay', v.toStringAsFixed(2)));
    notifyListeners();
  }

  /// Repeats a part: first press sets its start, the second its end, the third forgets both.
  Duration? a, b;
  void markLoop() {
    final now = player.state.position;
    if (a == null) {
      a = now;
    } else if (b == null && now > a!) {
      b = now;
    } else {
      a = b = null;
    }
    String t(Duration? d) => d == null ? 'no' : (d.inMilliseconds / 1000).toStringAsFixed(3);
    unawaited(set('ab-loop-a', t(a)));
    unawaited(set('ab-loop-b', t(b)));
    notifyListeners();
  }

  DateTime? _sleepAt;
  DateTime? get sleepAt => _sleepAt;
  void sleep(Duration? after) {
    _sleepAt = after == null ? null : DateTime.now().add(after);
    notifyListeners();
  }

  /// brightness, contrast, saturation, gamma, hue: -100 to 100.
  final look = {'brightness': 0, 'contrast': 0, 'saturation': 0, 'gamma': 0, 'hue': 0};
  void setLook(String k, int v) {
    look[k] = v;
    unawaited(set(k, '$v'));
    notifyListeners();
  }

  int turn = 0;
  void rotate() {
    turn = (turn + 90) % 360;
    unawaited(set('video-rotate', '$turn'));
    notifyListeners();
  }

  void step(bool forward) => unawaited(command([forward ? 'frame-step' : 'frame-back-step']));

  /// Saves the frame on screen and gives its path.
  Future<String?> snapshot() async {
    final picture = await takeFrame(await _mpv.handle);
    final png = (await picture?.toByteData(format: ui.ImageByteFormat.png))?.buffer.asUint8List();
    picture?.dispose();
    if (png == null) return null;
    final home = Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
    final dir = Directory(Platform.isAndroid ? '/storage/emulated/0/Pictures/IngUn Media' : p.join(home ?? app.dir, 'Pictures', 'IngUn Media'));
    final n = DateTime.now().toIso8601String().replaceAll(RegExp(r'[:.]'), '-').substring(0, 23);
    try {
      dir.createSync(recursive: true);
      final f = File(p.join(dir.path, '$n.png'))..writeAsBytesSync(png);
      return f.path;
    } on FileSystemException {
      return null;
    }
  }

  @override
  void dispose() {
    _keepPosition();
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    unawaited(errors.close());
    unawaited(player.dispose());
    super.dispose();
  }
}
