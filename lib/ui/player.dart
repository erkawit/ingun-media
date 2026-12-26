import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../engine.dart';
import '../formats.dart';
import '../i18n.dart';
import '../native.dart';
import '../state.dart';
import 'equalizer.dart' show LabeledSlider;
import 'home.dart';
import 'live.dart';
import 'theme.dart';

/// The picture, or for music its cover.
class Stage extends StatefulWidget {
  const Stage({super.key, this.bare = false});

  /// The picture alone, with the controls over it: full screen and phones held sideways.
  final bool bare;
  @override
  State<Stage> createState() => _StageState();
}

class _StageState extends State<Stage> {
  Timer? _hide;
  bool _shown = true;
  String _flash = '';
  Timer? _flashOff;

  @override
  void dispose() {
    _hide?.cancel();
    _flashOff?.cancel();
    super.dispose();
  }

  void _wake() {
    if (!_shown) setState(() => _shown = true);
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 3), () {
      if (mounted && engine.playing) setState(() => _shown = false);
    });
  }

  void _say(String s) {
    setState(() => _flash = s);
    _flashOff?.cancel();
    _flashOff = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _flash = '');
    });
  }

  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    if (!engine.hasMedia) return const _Nothing();
    final film = engine.isVideo == true;
    final body = film
        ? _picture()
        : engine.cover != null
            ? RawImage(image: engine.cover, fit: BoxFit.cover, filterQuality: FilterQuality.medium)
            : const _NoCover();
    if (!film) return _Music(cover: body, bare: widget.bare);
    final touch = Platform.isAndroid;
    final view = MediaQuery.sizeOf(context);
    final tiny = view.height < 260; // The small window over other apps.
    return MouseRegion(
      cursor: widget.bare && !_shown ? SystemMouseCursors.none : MouseCursor.defer,
      onHover: (_) => _wake(),
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!touch) {
              unawaited(engine.toggle());
              _wake();
            } else if (_shown && widget.bare) {
              setState(() => _shown = false);
            } else {
              _wake();
            }
          },
          onDoubleTapDown: (d) {
            if (!touch) return unawaited(home.setFull(!home.full));
            final third = d.localPosition.dx / box.maxWidth;
            if (third > 0.35 && third < 0.65) return unawaited(engine.toggle());
            unawaited(engine.seekBy(third < 0.5 ? -10 : 10));
            _say(third < 0.5 ? '−10' : '+10');
          },
          onVerticalDragUpdate: !touch
              ? null
              : (d) {
                  engine.setVolume(app.volume - d.delta.dy / box.maxHeight * 130);
                  _say('${app.volume.round()}%');
                },
          child: Listener(
            onPointerSignal: (e) {
              if (e is! PointerScrollEvent) return;
              engine.setVolume(app.volume - e.scrollDelta.dy.sign * 5);
              _say('${app.volume.round()}%');
            },
            child: Stack(fit: StackFit.expand, children: [
              const ColoredBox(color: Colors.black),
              body,
              if (_flash.isNotEmpty)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                    child: Text(_flash, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600)),
                  ),
                ),
              StreamBuilder<bool>(
                stream: engine.player.stream.buffering,
                builder: (_, s) => s.data == true ? const Center(child: CircularProgressIndicator(color: Colors.white)) : const SizedBox(),
              ),
              if (widget.bare && !tiny)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    ignoring: !_shown,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _shown ? 1 : 0,
                      child: Theme(
                        data: buildTheme(Brightness.dark),
                        child: Builder(
                          builder: (context) => Container(
                            padding: const EdgeInsets.fromLTRB(12, 40, 12, 8),
                            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xD9000000)])),
                            child: SafeArea(top: false, child: IconTheme.merge(data: const IconThemeData(color: Colors.white), child: const Transport(over: true))),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _picture() => Video(
        controller: engine.picture,
        controls: NoVideoControls,
        fit: home.fill ? BoxFit.cover : BoxFit.contain,
        aspectRatio: home.ratio,
        fill: Colors.black,
        wakelock: true,
        pauseUponEnteringBackgroundMode: false,
        filterQuality: FilterQuality.medium,
        subtitleViewConfiguration: SubtitleViewConfiguration(
          style: TextStyle(
            height: 1.35, fontSize: app.subtitleSize, fontFamily: 'Anuphan', color: Colors.white, fontWeight: FontWeight.w500, //
            shadows: const [Shadow(blurRadius: 4), Shadow(blurRadius: 2, offset: Offset(1, 1))],
          ),
          padding: EdgeInsets.fromLTRB(24, 0, 24, widget.bare && _shown ? 120 : 24),
        ),
      );
}

class _NoCover extends StatelessWidget {
  const _NoCover();
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark ? const [Color(0xFF35154F), Color(0xFF17104A)] : const [Color(0xFFF3DBFF), Color(0xFFCFC9FF)],
        ),
      ),
      child: Center(child: FractionallySizedBox(widthFactor: 0.56, child: Image.asset('assets/icon.png', filterQuality: FilterQuality.medium))),
    );
  }
}

class _Music extends StatelessWidget {
  const _Music({required this.cover, required this.bare});
  final Widget cover;
  final bool bare;
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final cs = Theme.of(context).colorScheme, path = engine.current ?? '', about = app.about[path];
    return LayoutBuilder(builder: (context, box) {
      final side = (box.maxHeight - 130).clamp(60.0, box.maxWidth * 0.8).clamp(60.0, 460.0);
      final flat = box.maxHeight < 330;
      final art = SizedBox.square(
        dimension: flat ? (box.maxHeight - 32).clamp(40, 260) : side,
        child: ClipRRect(borderRadius: BorderRadius.circular(16), child: cover),
      );
      final words = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: flat ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Text(app.titleOf(path), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: flat ? null : TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, height: 1.3)),
          const SizedBox(height: 2),
          Text([about?.artist ?? '', about?.album ?? ''].where((s) => s.isNotEmpty).join(' · '),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14.5, color: cs.onSurfaceVariant)),
        ],
      );
      return Padding(
        padding: const EdgeInsets.all(16),
        child: flat
            ? Row(children: [art, const SizedBox(width: 18), Expanded(child: words)])
            : Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Flexible(child: art), const SizedBox(height: 16), words])),
      );
    });
  }
}

class _Nothing extends StatelessWidget {
  const _Nothing();
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final cs = Theme.of(context).colorScheme;
    final recent = app.recent.take(5).toList();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(children: [
            Image.asset('assets/icon.png', width: 112, height: 112, filterQuality: FilterQuality.medium),
            const SizedBox(height: 16),
            Text(tr('emptyTitle'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(tr(Platform.isAndroid ? 'emptyInfoPhone' : 'emptyInfo'), textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.5, color: cs.onSurfaceVariant)),
            const SizedBox(height: 18),
            Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
              FilledButton.icon(onPressed: () => unawaited(openFiles()), icon: const Icon(Icons.folder_open), label: Text(tr('openFiles'))),
              if (!Platform.isAndroid) OutlinedButton.icon(onPressed: () => unawaited(openFolder()), icon: const Icon(Icons.library_music_outlined), label: Text(tr('openFolder'))),
              OutlinedButton.icon(onPressed: () => unawaited(openLink(context)), icon: const Icon(Icons.link), label: Text(tr('openUrl'))),
            ]),
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 26),
              Align(alignment: Alignment.centerLeft, child: Text(tr('recent'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant))),
              for (final x in recent)
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  leading: Icon(isAudioName(x) ? Icons.music_note_outlined : Icons.movie_outlined, color: isAudioName(x) ? musicColor : filmColor),
                  title: Text(app.titleOf(x), maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: app.positions[x] == null ? null : Text(clock(Duration(milliseconds: app.positions[x]!)), style: TextStyle(color: cs.onSurfaceVariant)),
                  onTap: () => unawaited(engine.openOutside([x])),
                ),
            ],
          ]),
        ),
      ),
    );
  }
}

Future<void> openFiles() async {
  final f = await Native.pickFiles({...mediaExt, ...listExt});
  if (f.isNotEmpty) {
    home.go(Place.player);
    await engine.openOutside(f);
  }
}

Future<void> openFolder() async {
  final d = await Native.pickFolder();
  if (d != null) {
    home.go(Place.player);
    await engine.openOutside([d]);
  }
}

Future<void> openLink(BuildContext context) async {
  final clip = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
  if (!context.mounted) return;
  final u = await askText(context, tr('openUrl'), text: isUrl(clip) && clip.length < 2000 ? clip : '', hint: 'https://…', ok: tr('play'));
  if (u == null || u.isEmpty) return;
  home.go(Place.player);
  await engine.open([isUrl(u) ? u : 'https://$u']);
}

/// The time line. Moves while dragged, and seeks when let go.
class SeekBar extends StatefulWidget {
  const SeekBar({super.key});
  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  double? _drag;

  /// The engine tells the place dozens of times a second. Drawing it more often
  /// than it visibly moves would keep the computer busy for nothing.
  final _place = engine.player.stream.position.distinct((a, b) {
    final step = (engine.player.state.duration.inMilliseconds / 800).clamp(100, 1000);
    return a.inSeconds == b.inSeconds && (a - b).inMilliseconds.abs() < step;
  });

  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final cs = Theme.of(context).colorScheme;
    return StreamBuilder<Duration>(
      stream: _place,
      builder: (context, _) {
        final s = engine.player.state, all = s.duration.inMilliseconds.toDouble();
        final at = (_drag ?? s.position.inMilliseconds.toDouble()).clamp(0.0, all);
        final style = TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant, fontFeatures: const [FontFeature.tabularFigures()]);
        return Row(children: [
          Text(clock(Duration(milliseconds: at.round())), style: style),
          Expanded(
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Marks(cs, s.duration, engine.a, engine.b, engine.chapters, s.buffer)))),
              Slider(
                value: at,
                max: all > 0 ? all : 1,
                semanticFormatterCallback: (v) => clock(Duration(milliseconds: v.round())),
                onChanged: all <= 0 ? null : (v) => setState(() => _drag = v),
                onChangeEnd: (v) async {
                  await engine.player.seek(Duration(milliseconds: v.round()));
                  if (mounted) setState(() => _drag = null);
                },
              ),
            ]),
          ),
          Text(all > 0 ? clock(s.duration) : '–', style: style),
        ]);
      },
    );
  }
}

/// Chapters and the repeated part, drawn on the time line.
class _Marks extends CustomPainter {
  _Marks(this.cs, this.all, this.a, this.b, this.chapters, this.buffer);
  final ColorScheme cs;
  final Duration all, buffer;
  final Duration? a, b;
  final List<Chapter> chapters;
  @override
  void paint(Canvas c, Size s) {
    if (all <= Duration.zero) return;
    // As far as the slider's own line goes in.
    const inset = 14.0;
    double x(Duration d) => inset + (d.inMilliseconds / all.inMilliseconds).clamp(0, 1) * (s.width - 2 * inset);
    final y = s.height / 2, p = Paint()..color = cs.onSurfaceVariant;
    for (final ch in chapters.skip(1)) {
      c.drawRect(Rect.fromCenter(center: Offset(x(ch.at), y - 7), width: 2, height: 5), p);
    }
    if (a != null) c.drawRRect(RRect.fromLTRBR(x(a!), y - 9, x(b ?? a!) + 2, y + 9, const Radius.circular(3)), Paint()..color = cs.tertiary.withValues(alpha: 0.35));
  }

  @override
  bool shouldRepaint(_Marks o) => true;
}

/// Play, next, volume and everything else under the picture.
class Transport extends StatelessWidget {
  const Transport({super.key, this.over = false});
  final bool over;

  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    return LayoutBuilder(builder: (context, box) {
        final cs = Theme.of(context).colorScheme, wide = box.maxWidth >= 760;
        final path = engine.current;
        final main = Row(mainAxisSize: MainAxisSize.min, children: [
          Tool(Icons.shuffle, tr('shuffle'), engine.toggleShuffle, on: engine.shuffle, size: 20),
          Tool(Icons.skip_previous, tr('previous'), path == null ? null : () => unawaited(engine.previous()), size: 28),
          const SizedBox(width: 4),
          SizedBox.square(
            dimension: 48,
            child: IconButton.filled(
              tooltip: tr(engine.playing ? 'pause' : 'play'),
              iconSize: 28,
              style: IconButton.styleFrom(backgroundColor: cs.primary, foregroundColor: cs.onPrimary),
              onPressed: () => unawaited(path == null ? openFiles() : engine.toggle()),
              icon: Icon(engine.playing ? Icons.pause : Icons.play_arrow),
            ),
          ),
          const SizedBox(width: 4),
          Tool(Icons.skip_next, tr('next'), path == null ? null : () => unawaited(engine.next()), size: 28),
          Tool(engine.repeat == Repeat.one ? Icons.repeat_one : Icons.repeat, tr('repeat_${engine.repeat.name}'), engine.cycleRepeat, on: engine.repeat != Repeat.off, size: 20),
        ]);
        final full = Tool(home.full ? Icons.fullscreen_exit : Icons.fullscreen, tr('fullscreen'), () => unawaited(home.setFull(!home.full)));
        if (!wide) {
          return Column(mainAxisSize: MainAxisSize.min, children: [
            const SeekBar(),
            FittedBox(fit: BoxFit.scaleDown, child: main),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              const VolumeControl(small: true),
              const TracksButton(),
              const MoreButton(),
              if (!over) Tool(Icons.queue_music, tr('queue'), () => showQueueSheet(context)),
              if (engine.isVideo == true || !Platform.isAndroid) full,
            ]),
          ]);
        }
        return Column(mainAxisSize: MainAxisSize.min, children: [
          const SeekBar(),
          Row(children: [
            Expanded(
              child: path == null
                  ? const SizedBox()
                  : Row(children: [
                      const SizedBox(width: 6),
                      Icon(engine.isVideo == true ? Icons.movie_outlined : Icons.music_note_outlined, size: 20, color: engine.isVideo == true ? filmColor : musicColor),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                          Text(app.titleOf(path), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: over ? Colors.white : null)),
                          if ((app.about[path]?.artist ?? '').isNotEmpty)
                            Text(app.about[path]!.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                        ]),
                      ),
                    ]),
            ),
            main,
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const VolumeControl(),
                    const TracksButton(),
                    const MoreButton(),
                    if (!over && !queueFits(context))
                      Tool(Icons.queue_music, tr('queue'), () => showQueueSheet(context))
                    else if (!over)
                      Tool(Icons.queue_music, tr('queue'), () {
                        app.showQueue = !app.showQueue;
                        app.touch();
                      }, on: app.showQueue),
                    full,
                  ]),
                ),
              ),
            ),
          ]),
        ]);
      });
  }
}

class VolumeControl extends StatelessWidget {
  const VolumeControl({super.key, this.small = false});
  final bool small;
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final v = app.muted ? 0.0 : app.volume, cs = Theme.of(context).colorScheme;
    final icon = v == 0 ? Icons.volume_off : (v < 50 ? Icons.volume_down : Icons.volume_up);
    Widget slider(double width) => SizedBox(
          width: width,
          child: Slider(
            value: v,
            max: 200,
            // Above 100 the sound can distort, which the colour says.
            activeColor: v > 100 ? cs.tertiary : null,
            semanticFormatterCallback: (v) => '${v.round()}%',
            onChanged: (x) => engine.setVolume((x - 100).abs() < 4 ? 100 : x),
          ),
        );
    if (small) {
      return MenuAnchor(
        menuChildren: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ListenableBuilder(
              listenable: app,
              builder: (_, _) => Row(children: [
                Tool(app.muted ? Icons.volume_off : Icons.volume_up, tr('mute'), engine.toggleMute),
                SizedBox(
                    width: 180,
                    child: Slider(value: app.muted ? 0 : app.volume, max: 200, onChanged: (x) => engine.setVolume((x - 100).abs() < 4 ? 100 : x))),
                SizedBox(width: 44, child: Text('${app.muted ? 0 : app.volume.round()}%')),
              ]),
            ),
          ),
        ],
        builder: (_, m, _) => Tool(icon, tr('volume'), () => m.isOpen ? m.close() : m.open()),
      );
    }
    return Listener(
      onPointerSignal: (e) {
        if (e is PointerScrollEvent) engine.setVolume(app.volume - e.scrollDelta.dy.sign * 5);
      },
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Tool(icon, tr('mute'), engine.toggleMute),
        slider(116),
        SizedBox(width: 38, child: Text('${v.round()}%', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
      ]),
    );
  }
}

/// Sound tracks and subtitles of a film.
class TracksButton extends StatelessWidget {
  const TracksButton({super.key});

  static String _name(String id, String? title, String? language, int i) => [title ?? '', language ?? ''].where((s) => s.isNotEmpty).join(' · ').ifEmpty(tr('track', ['$i']));

  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    if (!engine.hasMedia || (engine.isVideo != true && engine.player.state.tracks.audio.length <= 3)) return const SizedBox();
    final s = engine.player.state;
    final audio = s.tracks.audio.where((t) => t.id != 'auto' && t.id != 'no').toList();
    final subs = s.tracks.subtitle.where((t) => t.id != 'auto' && t.id != 'no').toList();
    Widget item(String text, bool on, VoidCallback f) => MenuItemButton(leadingIcon: Icon(on ? Icons.check : null, size: 18), onPressed: f, child: Text(text));
    Widget head(String t) => Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), child: Text(t, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant)));
    return MenuAnchor(
      style: const MenuStyle(maximumSize: WidgetStatePropertyAll(Size(360, 460))),
      menuChildren: [
        head(tr('subtitles')),
        item(tr('off'), s.track.subtitle.id == 'no' || subs.isEmpty, () => unawaited(engine.player.setSubtitleTrack(SubtitleTrack.no()))),
        for (final (i, t) in subs.indexed)
          item(_name(t.id, t.title, t.language, i + 1), s.track.subtitle.id == t.id || (s.track.subtitle.id == 'auto' && i == 0), () => unawaited(engine.player.setSubtitleTrack(t))),
        MenuItemButton(
          leadingIcon: const Icon(Icons.file_open_outlined, size: 18),
          onPressed: () async {
            final f = await Native.pickFiles(subExt, many: false);
            if (f.isNotEmpty) await engine.player.setSubtitleTrack(subtitleFrom(f.first));
          },
          child: Text(tr('openSubtitles')),
        ),
        const Divider(),
        head(tr('soundTrack')),
        for (final (i, t) in audio.indexed)
          item(_name(t.id, t.title, t.language, i + 1), s.track.audio.id == t.id || (s.track.audio.id == 'auto' && i == 0), () => unawaited(engine.player.setAudioTrack(t))),
      ],
      builder: (_, m, _) => Tool(Icons.subtitles_outlined, tr('subtitlesAndSound'), () => m.isOpen ? m.close() : m.open()),
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

class MoreButton extends StatelessWidget {
  const MoreButton({super.key});
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final film = engine.isVideo == true, has = engine.hasMedia;
    MenuItemButton item(IconData i, String key, VoidCallback? f, {bool on = false, String? keys}) => MenuItemButton(
          leadingIcon: Icon(i, size: 20, color: on ? Theme.of(context).colorScheme.primary : null),
          trailingIcon: keys == null || Platform.isAndroid ? null : Text(keys, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          onPressed: f,
          child: Text(tr(key)),
        );
    final loop = engine.a == null ? 'loopA' : (engine.b == null ? 'loopB' : 'loopOff');
    return MenuAnchor(
      style: const MenuStyle(maximumSize: WidgetStatePropertyAll(Size(360, 560))),
      menuChildren: [
        // Without the sidebar this is the way to them.
        if (has && MediaQuery.sizeOf(context).width < sidebarFrom) ...[
          item(Icons.folder_open, 'openFiles', () => unawaited(openFiles())),
          item(Icons.link, 'openUrl', () => unawaited(openLink(context))),
          const Divider(),
        ],
        SubmenuButton(
          leadingIcon: const Icon(Icons.speed, size: 20),
          menuChildren: [
            for (final v in const [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 3.0])
              MenuItemButton(leadingIcon: Icon(engine.speed == v ? Icons.check : null, size: 18), onPressed: () => engine.setSpeed(v), child: Text('$v×')),
          ],
          child: Text('${tr('speed')}  ${engine.speed}×'),
        ),
        if (engine.chapters.length > 1)
          SubmenuButton(
            leadingIcon: const Icon(Icons.list, size: 20),
            menuStyle: const MenuStyle(maximumSize: WidgetStatePropertyAll(Size(360, 460))),
            menuChildren: [
              for (final (i, c) in engine.chapters.indexed)
                MenuItemButton(onPressed: () => unawaited(engine.player.seek(c.at)), child: Text('${clock(c.at)}  ${c.title.isEmpty ? '${i + 1}' : c.title}')),
            ],
            child: Text(tr('chapters')),
          ),
        SubmenuButton(
          leadingIcon: Icon(Icons.bedtime_outlined, size: 20, color: engine.sleepAt == null ? null : Theme.of(context).colorScheme.primary),
          menuChildren: [
            MenuItemButton(leadingIcon: Icon(engine.sleepAt == null ? Icons.check : null, size: 18), onPressed: () => engine.sleep(null), child: Text(tr('off'))),
            for (final m in const [15, 30, 45, 60, 90]) MenuItemButton(leadingIcon: const Icon(null, size: 18), onPressed: () => engine.sleep(Duration(minutes: m)), child: Text(tr('minutes', ['$m']))),
          ],
          child: Text(tr('sleep')),
        ),
        item(Icons.repeat_on_outlined, loop, has ? engine.markLoop : null, on: engine.a != null, keys: 'L'),
        if (film) ...[
          item(Icons.photo_camera_outlined, 'snapshot', () async {
            final to = await engine.snapshot();
            if (context.mounted) say(context, to == null ? tr('snapshotFailed') : tr('snapshotSaved', [to]));
          }, keys: 'S'),
          item(Icons.tune, 'picture', () => unawaited(showPictureDialog(context))),
          if (Platform.isAndroid)
            item(Icons.picture_in_picture_alt, 'pip', () => unawaited(Native.pictureInPicture(engine.player.state.width ?? 16, engine.player.state.height ?? 9))),
        ],
        if (!Platform.isAndroid)
          item(Icons.push_pin_outlined, 'onTop', () => home.setOnTop(!home.onTop), on: home.onTop, keys: 'T'),
        item(Icons.info_outline, 'details', has ? () => unawaited(showDetails(context)) : null, keys: 'I'),
      ],
      builder: (_, m, _) => Tool(Icons.more_horiz, tr('more'), () => m.isOpen ? m.close() : m.open()),
    );
  }
}

Future<void> showDetails(BuildContext context) async {
  final d = await engine.details();
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr('details')),
      content: SizedBox(
        width: 460,
        child: SelectionArea(
          child: ListView(shrinkWrap: true, children: [
            for (final (k, v) in d)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 110, child: Text(tr('d_$k'), style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant))),
                  Expanded(child: Text(v, style: const TextStyle(fontSize: 13.5))),
                ]),
              ),
          ]),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('close')))],
    ),
  );
}

/// Colours, shape and timing of a film. Clear at the back, so that the film shows the result.
Future<void> showPictureDialog(BuildContext context) => showDialog<void>(
      context: context,
      barrierColor: Colors.black12,
      builder: (context) => Dialog(
        alignment: Alignment.bottomRight,
        child: SizedBox(
          width: 420,
          child: ListenableBuilder(
            listenable: Listenable.merge([engine, home, app]),
            builder: (context, _) => ListView(shrinkWrap: true, padding: const EdgeInsets.all(18), children: [
              Row(children: [
                Expanded(child: Text(tr('picture'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                Tool(Icons.restart_alt, tr('reset'), () {
                  for (final k in engine.look.keys) {
                    engine.setLook(k, 0);
                  }
                  home.setShape(null, false);
                }),
                Tool(Icons.close, tr('close'), () => Navigator.pop(context)),
              ]),
              for (final k in engine.look.keys)
                LabeledSlider(label: tr(k), value: engine.look[k]!.toDouble(), min: -100, max: 100, zero: 0, text: '${engine.look[k]}', onChanged: (v) => engine.setLook(k, v.round())),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final (name, r) in [(tr('shapeOwn'), null), ('16:9', 16 / 9), ('4:3', 4 / 3), ('21:9', 21 / 9), ('1:1', 1.0)])
                  ChoiceChip(label: Text(name), selected: !home.fill && home.ratio == r, onSelected: (_) => home.setShape(r, false)),
                ChoiceChip(label: Text(tr('shapeFill')), selected: home.fill, onSelected: (_) => home.setShape(null, true)),
                ActionChip(avatar: const Icon(Icons.rotate_right, size: 18), label: Text(tr('rotate')), onPressed: engine.rotate),
              ]),
              const Divider(height: 26),
              LabeledSlider(label: tr('subSize'), value: app.subtitleSize, min: 16, max: 80, zero: 34, text: '${app.subtitleSize.round()}', onChanged: (v) {
                app.subtitleSize = v.roundToDouble();
                app.touch();
              }),
              LabeledSlider(label: tr('subDelay'), value: engine.subtitleDelay, min: -10, max: 10, zero: 0, text: '${engine.subtitleDelay.toStringAsFixed(1)} s', onChanged: (v) => engine.setSubtitleDelay((v * 10).round() / 10)),
              LabeledSlider(label: tr('soundDelay'), value: engine.audioDelay, min: -5, max: 5, zero: 0, text: '${engine.audioDelay.toStringAsFixed(2)} s', onChanged: (v) => engine.setAudioDelay((v * 20).round() / 20)),
            ]),
          ),
        ),
      ),
    );

SubtitleTrack subtitleFrom(String path) => SubtitleTrack.uri(path, title: AppState.nameOf(path));
