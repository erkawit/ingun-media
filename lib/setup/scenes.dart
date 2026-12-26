import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../dsp.dart' show freq10;
import '../i18n.dart' show languageNames;
import '../ui/theme.dart';
import 'text.dart';

/// Small moving pictures of what the app does, drawn with its own colors so
/// they follow the language and the light or dark theme. [t] runs from 0 to 1.
class Scene extends StatelessWidget {
  const Scene(this.index, this.t, {super.key});
  final int index;
  final double t;

  @override
  Widget build(BuildContext context) => switch (index) {
        0 => _Plays(t),
        1 => _Eq(t),
        2 => _Library(t),
        _ => _Look(t),
      };
}

/// How far [t] is between [a] and [b], eased.
double _part(double t, double a, double b) => Curves.easeInOutCubic.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

class _Box extends StatelessWidget {
  const _Box({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: cs.outlineVariant)),
      child: child,
    );
  }
}

/// A film runs while the names of file types light up one after the other.
class _Plays extends StatelessWidget {
  const _Plays(this.t);
  final double t;
  static const _types = ['MP4', 'MKV', 'MOV', 'AVI', 'WEBM', 'MP3', 'FLAC', 'M4A', 'WAV', 'OPUS'];
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, at = min(_types.length - 1, (t * _types.length).floor());
    return Column(children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(fit: StackFit.expand, children: [
            CustomPaint(painter: SeaView(t)),
            Positioned(
              left: 0, right: 0, bottom: 0, //
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 22, 12, 8),
                decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xB3000000)])),
                child: Row(children: [
                  const Icon(Icons.pause, size: 20, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(value: 0.2 + 0.5 * t, minHeight: 4, color: const Color(0xFFC99BFF), backgroundColor: Colors.white30)),
                  ),
                  const SizedBox(width: 10),
                  Text(clock(Duration(seconds: 84 + (t * 210).round())), style: const TextStyle(color: Colors.white, fontSize: 11.5, fontFeatures: [FontFeature.tabularFigures()])),
                ]),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 8),
      for (var row = 0; row < 2; row++)
        Padding(
          padding: EdgeInsets.only(top: row * 6),
          child: Row(children: [
            for (var i = row * 5; i < row * 5 + 5; i++) ...[
              if (i % 5 > 0) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: i == at ? cs.primary : cs.surface, borderRadius: BorderRadius.circular(6), border: Border.all(color: i == at ? cs.primary : cs.outlineVariant)),
                  child: Text(_types[i], style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: i == at ? cs.onPrimary : cs.onSurfaceVariant)),
                ),
              ),
            ],
          ]),
        ),
    ]);
  }
}

/// Ten sliders move from one setting to the next, with the curve above them.
class _Eq extends StatelessWidget {
  const _Eq(this.t);
  final double t;
  static const _sets = [
    [0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [7.0, 6, 4, 2, 0, -1, -1, 0, 1, 2],
    [-3.0, -2, 0, 2, 4, 5, 4, 2, 1, 0],
    [5.0, 4, 1, -2, -3, -1, 2, 4, 6, 6],
  ];
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final x = t * (_sets.length - 1), i = min(_sets.length - 2, x.floor()), go = _part(x - i, 0.1, 0.6);
    final now = [for (var b = 0; b < 10; b++) _sets[i][b] + (_sets[i + 1][b] - _sets[i][b]) * go];
    return _Box(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Expanded(flex: 2, child: SizedBox.expand(child: CustomPaint(painter: _Curve(now, cs)))),
          const SizedBox(height: 10),
          Expanded(
            flex: 3,
            child: Row(children: [
              for (var b = 0; b < 10; b++)
                Expanded(
                  child: Column(children: [
                    Expanded(child: SizedBox.expand(child: CustomPaint(painter: _Fader(now[b] / 9, cs)))),
                    const SizedBox(height: 4),
                    Text(freq10[b] < 1000 ? '${freq10[b].round()}' : '${(freq10[b] / 1000).round()}k', style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Curve extends CustomPainter {
  const _Curve(this.v, this.cs);
  final List<double> v;
  final ColorScheme cs;
  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => Offset((i + 0.5) * s.width / v.length, s.height / 2 - v[i] / 9 * s.height / 2);
    c.drawLine(Offset(0, s.height / 2), Offset(s.width, s.height / 2), Paint()..color = cs.outlineVariant);
    final path = Path()..moveTo(0, at(0).dy)..lineTo(at(0).dx, at(0).dy);
    for (var i = 1; i < v.length; i++) {
      final a = at(i - 1), b = at(i), m = (a.dx + b.dx) / 2;
      path.cubicTo(m, a.dy, m, b.dy, b.dx, b.dy);
    }
    path.lineTo(s.width, at(v.length - 1).dy);
    c.drawPath(
        Path.from(path)
          ..lineTo(s.width, s.height / 2)
          ..lineTo(0, s.height / 2)
          ..close(),
        Paint()..color = cs.primary.withValues(alpha: 0.14));
    c.drawPath(
        path,
        Paint()
          ..color = cs.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_Curve old) => true;
}

class _Fader extends CustomPainter {
  const _Fader(this.v, this.cs);
  final double v;
  final ColorScheme cs;
  @override
  void paint(Canvas c, Size s) {
    final x = s.width / 2, mid = s.height / 2, y = mid - v * (mid - 6);
    final p = Paint()..strokeWidth = 4..strokeCap = StrokeCap.round;
    c.drawLine(Offset(x, 2), Offset(x, s.height - 2), p..color = cs.surfaceContainerHighest);
    c.drawLine(Offset(x, mid), Offset(x, y), p..color = cs.primary);
    c.drawCircle(Offset(x, y), 7, Paint()..color = cs.primary);
  }

  @override
  bool shouldRepaint(_Fader old) => old.v != v || old.cs != cs;
}

/// Songs join the list; the one that plays moves its little bars.
class _Library extends StatelessWidget {
  const _Library(this.t);
  final double t;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final playing = t < 0.62 ? 0 : 1;
    final all = [('demo1', false, 224), ('demo2', true, 6420), ('demo3', false, 197), ('demo4', false, 251)];
    return _Box(
      child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        for (final (i, (key, film, length)) in all.indexed)
          Opacity(
            opacity: _part(t, 0.04 + i * 0.09, 0.16 + i * 0.09),
            child: Transform.translate(
              offset: Offset(0, 14 * (1 - _part(t, 0.04 + i * 0.09, 0.16 + i * 0.09))),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 52,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: cs.primary.withValues(alpha: i == playing ? 0.14 : 0), borderRadius: BorderRadius.circular(8)),
                child: Row(children: [
                  Icon(film ? Icons.movie_outlined : Icons.music_note_outlined, color: film ? filmColor : musicColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(st(key), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: i == playing ? FontWeight.w600 : null))),
                  if (i == playing) SizedBox(width: 18, height: 16, child: CustomPaint(painter: _Bars(t, cs.primary))) else Text(clock(Duration(seconds: length)), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

class _Bars extends CustomPainter {
  const _Bars(this.t, this.color);
  final double t;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    for (var i = 0; i < 4; i++) {
      final h = s.height * (0.35 + 0.65 * (0.5 + 0.5 * sin(t * 60 + i * 1.9)));
      c.drawRRect(RRect.fromLTRBR(i * s.width / 4, s.height - h, i * s.width / 4 + 3, s.height, const Radius.circular(1.5)), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_Bars old) => old.t != t;
}

/// The same window in light and dark, with the languages passing by below.
class _Look extends StatelessWidget {
  const _Look(this.t);
  final double t;
  @override
  Widget build(BuildContext context) {
    final names = languageNames.values.toList(), at = min(names.length - 1, (t * names.length).floor());
    final edge = 0.12 + 0.76 * (0.5 - 0.5 * cos(t * 2 * pi));
    return Column(children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LayoutBuilder(
            builder: (_, box) => Stack(fit: StackFit.expand, children: [
              Theme(data: buildTheme(Brightness.light), child: const _TinyApp()),
              ClipRect(clipper: _From(edge), child: Theme(data: buildTheme(Brightness.dark), child: const _TinyApp())),
              Positioned(left: box.maxWidth * edge - 1, top: 0, bottom: 0, width: 2, child: const ColoredBox(color: Color(0xFFC99BFF))),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 30,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 160),
          child: Text(names[at], key: ValueKey(at), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        ),
      ),
    ]);
  }
}

class _From extends CustomClipper<Rect> {
  const _From(this.x);
  final double x;
  @override
  Rect getClip(Size s) => Rect.fromLTRB(s.width * x, 0, s.width, s.height);
  @override
  bool shouldReclip(_From old) => old.x != x;
}

class _TinyApp extends StatelessWidget {
  const _TinyApp();
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget line(double w, [Color? c]) => Container(width: w, height: 7, decoration: BoxDecoration(color: c ?? cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(4)));
    return Container(
      color: cs.surfaceContainerLow,
      padding: const EdgeInsets.all(8),
      child: Row(children: [
        SizedBox(
          width: 84,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (i, w) in const [50.0, 62.0, 44.0, 56.0].indexed)
              Container(
                height: 24,
                width: 78,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(color: i == 0 ? cs.primary.withValues(alpha: 0.16) : null, borderRadius: BorderRadius.circular(6)),
                child: line(w, i == 0 ? cs.primary : null),
              ),
          ]),
        ),
        Expanded(
          child: Column(children: [
            Expanded(child: _Box(child: Center(child: Image.asset('assets/icon.png', width: 84, filterQuality: FilterQuality.medium)))),
            const SizedBox(height: 10),
            Row(children: [Expanded(flex: 3, child: line(10, cs.primary)), Expanded(flex: 5, child: line(10))]),
            const SizedBox(height: 8),
            Icon(Icons.play_circle, size: 26, color: cs.primary),
          ]),
        ),
      ]),
    );
  }
}

/// The sea at sunset, with a boat crossing it.
class SeaView extends CustomPainter {
  const SeaView(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height, f = Paint();
    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5B2A86), Color(0xFFE0578A), Color(0xFFFFB35C)], stops: [0, 0.4, 0.62])
              .createShader(Offset.zero & s));
    c.drawCircle(Offset(w * 0.62, h * (0.40 + 0.08 * t)), h * 0.12, f..color = const Color(0xFFFFE7B0));
    c.drawPath(
        Path()
          ..moveTo(0, h * 0.60)
          ..quadraticBezierTo(w * 0.14, h * 0.34, w * 0.32, h * 0.52)
          ..quadraticBezierTo(w * 0.42, h * 0.46, w * 0.56, h * 0.60)
          ..close(),
        f..color = const Color(0xFF55266F));
    c.drawRect(Rect.fromLTRB(0, h * 0.59, w, h), f..color = const Color(0xFF7A3B7F));
    for (var i = 0; i < 7; i++) {
      final y = h * (0.64 + i * 0.05), half = w * (0.05 + i * 0.014);
      final x = w * 0.62 + sin(t * 14 + i * 1.4) * w * 0.012;
      c.drawRRect(RRect.fromLTRBR(x - half, y, x + half, y + 3, const Radius.circular(2)), f..color = const Color(0xFFFFC98A).withValues(alpha: 0.75 - i * 0.09));
    }
    final x = w * (0.12 + 0.30 * t), y = h * (0.70 + 0.008 * sin(t * 20)), k = h * 0.10;
    f.color = const Color(0xFFFFF3DF);
    c.drawPath(Path()..moveTo(x, y - k * 1.7)..lineTo(x + k, y - k * 0.2)..lineTo(x, y - k * 0.2)..close(), f);
    c.drawPath(Path()..moveTo(x - k * 0.8, y)..lineTo(x + k * 1.2, y)..lineTo(x + k * 0.8, y + k * 0.45)..lineTo(x - k * 0.4, y + k * 0.45)..close(), f);
  }

  @override
  bool shouldRepaint(SeaView old) => old.t != t;
}
