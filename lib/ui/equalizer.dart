import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../dsp.dart';
import '../engine.dart';
import '../i18n.dart';
import '../native.dart';
import '../state.dart';
import 'live.dart';
import 'theme.dart';

String hz(double f) => f >= 1000 ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : (f % 100 == 0 ? 1 : 2))}k' : (f % 1 == 0 || f >= 100 ? f.toStringAsFixed(0) : f.toStringAsFixed(1));
String db(double g) => '${g > 0.04 ? '+' : ''}${(g.abs() < 0.05 ? 0.0 : g).toStringAsFixed(1)}';

/// Changes the sound, and lets it be heard, drawn and saved. Moving anything
/// also switches the equalizer on: a slider that does nothing looks broken.
void _set(void Function(Sound s) f, {bool byHand = true, bool wake = true}) {
  if (wake) app.sound.on = true;
  f(app.sound);
  if (byHand) app.sound.preset = '';
  engine.applySound();
  app.touch();
}

class EqualizerView extends StatefulWidget {
  const EqualizerView({super.key});
  @override
  State<EqualizerView> createState() => _EqualizerViewState();
}

class _EqualizerViewState extends State<EqualizerView> {
  int _picked = 0;

  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final s = app.sound, cs = Theme.of(context).colorScheme;
    if (_picked >= s.free.length) _picked = max(0, s.free.length - 1);
    return Sheet(
      child: LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= 720;
        return ListView(padding: EdgeInsets.all(wide ? 20 : 14), children: [
          _top(context, wide),
          const SizedBox(height: 14),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: s.on ? 1 : 0.55,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: s.mode == EqMode.free ? (wide ? 300 : 240) : (wide ? 170 : 130),
                child: CurveView(picked: s.mode == EqMode.free ? _picked : null, onPick: (i) => setState(() => _picked = i)),
              ),
              const SizedBox(height: 14),
              if (s.mode == EqMode.free) _freeBand(context, wide) else _sliders(context, box.maxWidth - (wide ? 40 : 28)),
              const SizedBox(height: 10),
              _level(context, cs),
              const Divider(height: 28),
              const EffectsView(),
            ]),
          ),
        ]);
      }),
    );
  }

  Widget _top(BuildContext context, bool wide) {
    final s = app.sound;
    return Wrap(spacing: 12, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        Semantics(label: tr('equalizer'), child: Switch(value: s.on, onChanged: (v) => _set((s) => s.on = v, byHand: false, wake: false))),
        const SizedBox(width: 8),
        Text(tr('equalizer'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ]),
      SegmentedButton<EqMode>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: EqMode.ten, label: Text(tr('bands', ['10']))),
          ButtonSegment(value: EqMode.thirtyOne, label: Text(tr('bands', ['31']))),
          ButtonSegment(value: EqMode.free, label: Text(tr('parametric'))),
        ],
        selected: {s.mode},
        onSelectionChanged: (m) {
          final name = s.preset;
          _set((s) => s.mode = m.first, byHand: false, wake: false);
          if (presets.containsKey(name) && m.first != EqMode.free) _use(name);
        },
      ),
      _presetMenu(context),
      Row(mainAxisSize: MainAxisSize.min, children: [
        Tool(Icons.bookmark_add_outlined, tr('savePreset'), () => unawaited(_save(context))),
        Tool(Icons.restart_alt, tr('reset'), () => _use('flat')),
        PopupMenuButton<String>(
          tooltip: tr('more'),
          onSelected: (v) => unawaited(v == 'in' ? _import(context) : _export(context)),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'in', child: Text(tr('importEq'))),
            PopupMenuItem(value: 'out', child: Text(tr('exportEq'))),
          ],
        ),
      ]),
    ]);
  }

  void _use(String name) => _set((s) {
        final ten = presets[name]!;
        s.preset = name;
        switch (s.mode) {
          case EqMode.ten:
            s.ten = presetFor(EqMode.ten, ten);
          case EqMode.thirtyOne:
            s.thirtyOne = presetFor(EqMode.thirtyOne, ten);
          case EqMode.free:
            s.free = [for (final (i, f) in freq10.indexed) Band(f, gain: ten[i], q: q10)];
        }
      }, byHand: false, wake: name != 'flat');

  void _useMine(SavedPreset x) => _set((s) {
        s
          ..mode = x.mode
          ..preamp = x.preamp
          ..preset = '=${x.name}';
        switch (x.mode) {
          case EqMode.ten:
            s.ten = [for (final b in x.bands) b.gain];
          case EqMode.thirtyOne:
            s.thirtyOne = [for (final b in x.bands) b.gain];
          case EqMode.free:
            s.free = x.bands;
        }
      }, byHand: false);

  Widget _presetMenu(BuildContext context) {
    final cs = Theme.of(context).colorScheme, name = app.sound.preset;
    final label = name.isEmpty ? tr('ownSetting') : (name.startsWith('=') ? name.substring(1) : tr('p_$name'));
    return MenuAnchor(
      style: const MenuStyle(maximumSize: WidgetStatePropertyAll(Size(320, 460))),
      menuChildren: [
        for (final x in app.myPresets)
          MenuItemButton(
            leadingIcon: Icon(Icons.bookmark, size: 18, color: cs.primary),
            trailingIcon: IconButton(
              tooltip: tr('delete'),
              iconSize: 18,
              icon: const Icon(Icons.close),
              onPressed: () {
                app.myPresets.remove(x);
                app.touch();
              },
            ),
            onPressed: () => _useMine(x),
            child: Text(x.name),
          ),
        if (app.myPresets.isNotEmpty) const Divider(),
        for (final k in presets.keys)
          MenuItemButton(
            leadingIcon: Icon(k == name ? Icons.check : null, size: 18),
            onPressed: () => _use(k),
            child: Text(tr('p_$k')),
          ),
      ],
      builder: (_, menu, _) => OutlinedButton.icon(
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.tune, size: 18),
        label: Row(mainAxisSize: MainAxisSize.min, children: [
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 160), child: Text(label, overflow: TextOverflow.ellipsis)),
          const Icon(Icons.arrow_drop_down),
        ]),
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    final name = await askText(context, tr('savePreset'), hint: tr('name'), ok: tr('save'));
    if (name == null || name.isEmpty) return;
    final s = app.sound;
    app.myPresets.removeWhere((x) => x.name == name);
    app.myPresets.insert(0, SavedPreset(name, s.mode, s.bands, s.preamp));
    s.preset = '=$name';
    app.touch();
  }

  Future<void> _import(BuildContext context) async {
    final f = await Native.pickFiles({'txt'}, many: false);
    if (f.isEmpty) return;
    final r = readEqFile(await Native.readText(f.first));
    if (r == null) {
      if (context.mounted) say(context, tr('eqFileBad'));
      return;
    }
    _set((s) => s
      ..on = true
      ..mode = EqMode.free
      ..free = r.bands
      ..preamp = r.preamp);
  }

  Future<void> _export(BuildContext context) async {
    final to = await Native.saveAs('IngUn EQ.txt');
    if (to == null) return;
    final ok = await Native.writeText(to, writeEqFile(app.sound.preamp, app.sound.bands));
    if (context.mounted && ok) say(context, tr('saved'));
  }

  Widget _sliders(BuildContext context, double width) {
    final s = app.sound, many = s.mode == EqMode.thirtyOne;
    final freqs = many ? freq31 : freq10, gains = many ? s.thirtyOne : s.ten;
    // On a computer all 31 fit side by side, with every second one named.
    final tight = many && width >= 640 && width / 31 < 30;
    final each = tight ? width / 31 : max(many ? 30.0 : 34.0, width / freqs.length);
    return SizedBox(
      height: 232,
      child: _SideScroll(
        child: Row(children: [
          for (final (i, f) in freqs.indexed)
            SizedBox(
              width: each,
              child: BandSlider(
                label: tight && i.isOdd ? '' : hz(f),
                name: '${hz(f)} Hz',
                value: gains[i],
                compact: each < 34,
                onChanged: (v) => _set((s) {
                  final l = [...(many ? s.thirtyOne : s.ten)]..[i] = v;
                  many ? s.thirtyOne = l : s.ten = l;
                }),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _freeBand(BuildContext context, bool wide) {
    final s = app.sound, cs = Theme.of(context).colorScheme;
    void put(Band b) => _set((s) => s.free = [...s.free]..[_picked] = b);
    final types = [for (final t in BandType.values) if (engine.can(t.filter) || t == BandType.peak) t];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
        for (final (i, b) in s.free.indexed)
          ChoiceChip(
            label: Text('${i + 1}  ${hz(b.freq)}'),
            showCheckmark: false,
            selected: i == _picked,
            onSelected: (_) => setState(() => _picked = i),
          ),
        if (s.free.length < maxFree)
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: Text(tr('addBand')),
            onPressed: () {
              _set((s) => s.free = [...s.free, const Band(1000, q: 1)]);
              setState(() => _picked = s.free.length - 1);
            },
          ),
      ]),
      if (s.free.isNotEmpty) ...[
        const SizedBox(height: 10),
        Builder(builder: (context) {
          final b = s.free[_picked];
          final span = log(maxFreq / minFreq);
          return Column(children: [
            Row(children: [
              if (types.length > 1)
                DropdownButton<BandType>(
                  value: types.contains(b.type) ? b.type : BandType.peak,
                  underline: const SizedBox(),
                  borderRadius: BorderRadius.circular(10),
                  items: [for (final t in types) DropdownMenuItem(value: t, child: Text(tr('t_${t.name}')))],
                  onChanged: (t) => put(b.copyWith(type: t)),
                ),
              const Spacer(),
              Text(tr('bandOn'), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              Switch(value: b.on, onChanged: (v) => put(b.copyWith(on: v))),
              Tool(Icons.delete_outline, tr('delete'), () => _set((s) => s.free = [...s.free]..removeAt(_picked))),
            ]),
            LabeledSlider(
              label: tr('frequency'), value: log(b.freq / minFreq) / span, min: 0, max: 1, text: '${hz(b.freq)} Hz', //
              onChanged: (v) => put(b.copyWith(freq: (minFreq * exp(span * v)).roundToDouble())),
            ),
            if (b.type.hasGain)
              LabeledSlider(label: tr('gain'), value: b.gain, min: -maxGain, max: maxGain, text: '${db(b.gain)} dB', zero: 0, onChanged: (v) => put(b.copyWith(gain: (v * 10).round() / 10))),
            LabeledSlider(
              label: 'Q', value: log(b.q / minQ) / log(maxQ / minQ), min: 0, max: 1, text: b.q.toStringAsFixed(2), //
              onChanged: (v) => put(b.copyWith(q: minQ * exp(log(maxQ / minQ) * v))),
            ),
          ]);
        }),
      ],
      Text(tr('freeHint'), style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
    ]);
  }

  Widget _level(BuildContext context, ColorScheme cs) {
    final s = app.sound;
    return Column(children: [
      LabeledSlider(label: tr('preamp'), value: s.preamp, min: -20, max: 12, text: '${db(s.preamp)} dB', zero: 0, onChanged: (v) => _set((s) => s.preamp = (v * 10).round() / 10)),
      CheckRow(
        title: tr('autoLevel'),
        info: s.on && s.autoLevel ? tr('autoLevelNow', [db(s.gain(engine.sampleRate) - s.preamp)]) : tr('autoLevelInfo'),
        value: s.autoLevel,
        onChanged: (v) => _set((s) => s.autoLevel = v, byHand: false, wake: false),
      ),
    ]);
  }
}

/// Lets a row of sliders wider than the screen move sideways, with a visible bar.
class _SideScroll extends StatefulWidget {
  const _SideScroll({required this.child});
  final Widget child;
  @override
  State<_SideScroll> createState() => _SideScrollState();
}

class _SideScrollState extends State<_SideScroll> {
  final _c = ScrollController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
        controller: _c,
        thumbVisibility: true,
        child: SingleChildScrollView(controller: _c, scrollDirection: Axis.horizontal, padding: const EdgeInsets.only(bottom: 8), child: SizedBox(height: 224, child: widget.child)),
      );
}

class EffectsView extends StatelessWidget {
  const EffectsView({super.key});
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final s = app.sound;
    final tone = engine.can('bass') && engine.can('treble'), room = engine.can('pan');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr('effects'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      LabeledSlider(
        label: tr('speed'), value: log(engine.speed) / ln2, min: -2, max: 2, zero: 0, text: '${engine.speed.toStringAsFixed(2)}×', //
        onChanged: (v) => engine.setSpeed((pow(2, v) * 20).round() / 20),
      ),
      if (tone) ...[
        LabeledSlider(label: tr('bass'), value: s.bass, min: -12, max: 12, zero: 0, text: '${db(s.bass)} dB', onChanged: (v) => _set((s) => s.bass = (v * 2).round() / 2, byHand: false)),
        LabeledSlider(label: tr('treble'), value: s.treble, min: -12, max: 12, zero: 0, text: '${db(s.treble)} dB', onChanged: (v) => _set((s) => s.treble = (v * 2).round() / 2, byHand: false)),
      ],
      if (room) ...[
        LabeledSlider(label: tr('width'), value: s.width, min: 0, max: 2, zero: 1, text: '${(s.width * 100).round()}%', onChanged: (v) => _set((s) => s.width = (v * 20).round() / 20, byHand: false)),
        LabeledSlider(
          label: tr('balance'), value: s.balance, min: -1, max: 1, zero: 0, //
          text: s.balance == 0 ? '0' : '${s.balance < 0 ? 'L' : 'R'} ${(s.balance.abs() * 100).round()}',
          onChanged: (v) => _set((s) => s.balance = (v * 20).round() / 20, byHand: false),
        ),
      ],
      CheckRow(title: tr('keepPitch'), info: tr('keepPitchInfo'), value: app.keepPitch, onChanged: engine.setKeepPitch),
      if (engine.can('acompressor')) CheckRow(title: tr('night'), info: tr('nightInfo'), value: s.night, onChanged: (v) => _set((s) => s.night = v, byHand: false)),
      if (engine.can('dynaudnorm')) CheckRow(title: tr('level'), info: tr('levelInfo'), value: s.level, onChanged: (v) => _set((s) => s.level = v, byHand: false)),
      if (engine.can('crossfeed')) CheckRow(title: tr('crossfeed'), info: tr('crossfeedInfo'), value: s.crossfeed, onChanged: (v) => _set((s) => s.crossfeed = v, byHand: false)),
      if (room) CheckRow(title: tr('mono'), info: tr('monoInfo'), value: s.mono, onChanged: (v) => _set((s) => s.mono = v, byHand: false)),
    ]);
  }
}

class CheckRow extends StatelessWidget {
  const CheckRow({super.key, required this.title, this.info = '', required this.value, required this.onChanged});
  final String title, info;
  final bool value;
  final void Function(bool) onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(title, style: const TextStyle(fontSize: 14)),
        subtitle: info.isEmpty ? null : Text(info, style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        value: value,
        onChanged: onChanged,
      );
}

class LabeledSlider extends StatelessWidget {
  const LabeledSlider({super.key, required this.label, required this.value, required this.min, required this.max, required this.text, required this.onChanged, this.zero});
  final String label, text;
  final double value, min, max;

  /// Where a double click on the number goes back to.
  final double? zero;
  final void Function(double) onChanged;
  @override
  Widget build(BuildContext context) => Row(children: [
        SizedBox(width: 104, child: Text(label, style: const TextStyle(fontSize: 13.5))),
        Expanded(
          child: Slider(value: value.clamp(min, max), min: min, max: max, semanticFormatterCallback: (_) => '$label $text', onChanged: onChanged),
        ),
        GestureDetector(
          onDoubleTap: zero == null ? null : () => onChanged(zero!),
          child: Tooltip(
            message: zero == null ? '' : tr('doubleReset'),
            child: SizedBox(width: 72, child: Text(text, textAlign: TextAlign.end, style: const TextStyle(fontSize: 13, fontFeatures: [FontFeature.tabularFigures()]))),
          ),
        ),
      ]);
}

/// One upright slider. Drag, use the wheel or the arrow keys; a double click sets it to zero.
class BandSlider extends StatefulWidget {
  const BandSlider({super.key, required this.label, required this.name, required this.value, required this.onChanged, this.compact = false});
  final String label, name;
  final double value;
  final bool compact;
  final void Function(double) onChanged;
  @override
  State<BandSlider> createState() => _BandSliderState();
}

class _BandSliderState extends State<BandSlider> {
  bool _focused = false, _over = false;

  void _to(double v) => widget.onChanged((v.clamp(-maxGain, maxGain) * 10).round() / 10);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, v = widget.value;
    final small = TextStyle(fontSize: widget.compact ? 10 : 11.5, color: cs.onSurfaceVariant, fontFeatures: const [FontFeature.tabularFigures()]);
    return Semantics(
      slider: true,
      label: widget.name,
      value: '${db(v)} dB',
      increasedValue: '${db(v + 0.5)} dB',
      decreasedValue: '${db(v - 0.5)} dB',
      onIncrease: () => _to(v + 0.5),
      onDecrease: () => _to(v - 0.5),
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.resizeUpDown,
          onShowFocusHighlight: (f) => setState(() => _focused = f),
          onShowHoverHighlight: (h) => setState(() => _over = h),
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(TraversalDirection.up),
            SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(TraversalDirection.down),
          },
          actions: {
            DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(onInvoke: (i) {
              _to(v + (i.direction == TraversalDirection.up ? 0.5 : -0.5));
              return null;
            }),
          },
          child: Column(children: [
            SizedBox(
                height: 18,
                child: FittedBox(
                    fit: BoxFit.scaleDown, child: Text(widget.compact ? db(v).replaceFirst('.0', '') : db(v), style: small.copyWith(color: v == 0 ? null : cs.primary, fontWeight: v == 0 ? null : FontWeight.w600)))),
            Expanded(
              child: LayoutBuilder(builder: (context, box) {
                double at(double y) => maxGain - (y - 10) / (box.maxHeight - 20) * 2 * maxGain;
                return Listener(
                  onPointerSignal: (e) {
                    if (e is PointerScrollEvent) {
                      GestureBinding.instance.pointerSignalResolver.register(e, (_) => _to(v - e.scrollDelta.dy.sign * 0.5));
                    }
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onDoubleTap: () => _to(0),
                    onVerticalDragStart: (d) => _to(at(d.localPosition.dy)),
                    onVerticalDragUpdate: (d) => _to(at(d.localPosition.dy)),
                    onTapUp: (d) => _to(at(d.localPosition.dy)),
                    child: CustomPaint(size: Size.infinite, painter: _SliderPaint(v, cs, _focused, _over)),
                  ),
                );
              }),
            ),
            SizedBox(height: 18, child: OverflowBox(maxWidth: 48, child: Text(widget.label, maxLines: 1, style: small))),
          ]),
        ),
      ),
    );
  }
}

class _SliderPaint extends CustomPainter {
  _SliderPaint(this.v, this.cs, this.focused, this.over);
  final double v;
  final ColorScheme cs;
  final bool focused, over;

  @override
  void paint(Canvas c, Size s) {
    final x = s.width / 2, top = 10.0, h = s.height - 20;
    double y(double g) => top + (maxGain - g) / (2 * maxGain) * h;
    final p = Paint()..strokeCap = StrokeCap.round;
    c.drawLine(Offset(x, top), Offset(x, top + h), p..strokeWidth = 4..color = cs.surfaceContainerHighest);
    c.drawLine(Offset(x - 7, y(0)), Offset(x + 7, y(0)), p..strokeWidth = 1..color = cs.outline);
    if (v != 0) c.drawLine(Offset(x, y(0)), Offset(x, y(v)), p..strokeWidth = 4..color = cs.primary);
    if (focused || over) c.drawCircle(Offset(x, y(v)), 13, Paint()..color = cs.primary.withValues(alpha: focused ? 0.3 : 0.14));
    c.drawCircle(Offset(x, y(v)), 7.5, Paint()..color = cs.primary);
    c.drawCircle(Offset(x, y(v)), 3, Paint()..color = cs.onPrimary);
  }

  @override
  bool shouldRepaint(_SliderPaint o) => o.v != v || o.cs != cs || o.focused != focused || o.over != over;
}

/// What the equalizer does to the sound, computed from the filters themselves.
/// With [picked] the points can be dragged.
class CurveView extends StatefulWidget {
  const CurveView({super.key, this.picked, this.onPick});
  final int? picked;
  final void Function(int)? onPick;
  @override
  State<CurveView> createState() => _CurveViewState();
}

class _CurveViewState extends State<CurveView> {
  static const _room = EdgeInsets.fromLTRB(34, 10, 10, 22);
  static const _top = 18.0;
  int? _held;

  static double xOf(double f, double w) => log(f / minFreq) / log(maxFreq / minFreq) * w;
  static double fOf(double x, double w) => (minFreq * pow(maxFreq / minFreq, (x / w).clamp(0.0, 1.0))).clamp(minFreq, maxFreq).roundToDouble();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme, s = app.sound, free = widget.picked != null;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth - _room.horizontal, h = box.maxHeight - _room.vertical;
      Offset at(Band b) => Offset(_room.left + xOf(b.freq, w), _room.top + (_top - (b.type.hasGain ? b.gain : 0)) / (2 * _top) * h);
      int? near(Offset o) {
        int? best;
        var far = 26.0;
        for (final (i, b) in s.free.indexed) {
          final d = (at(b) - o).distance;
          if (d < far) (best, far) = (i, d);
        }
        return best;
      }

      double gain(Offset o) => ((_top - (o.dy - _room.top) / h * 2 * _top).clamp(-maxGain, maxGain) * 10).round() / 10;
      final paint = CustomPaint(
        size: Size.infinite,
        painter: _CurvePaint(s.bands, widget.picked, cs, engine.sampleRate, _room, _top, DefaultTextStyle.of(context).style.fontFamily, s.on),
      );
      return Semantics(
        label: tr('curve'),
        image: true,
        child: !free
            ? paint
            : Listener(
                onPointerSignal: (e) {
                  final i = near(e.localPosition) ?? widget.picked!;
                  if (e is PointerScrollEvent && i < s.free.length) {
                    GestureBinding.instance.pointerSignalResolver.register(e, (_) {
                      widget.onPick?.call(i);
                      final b = s.free[i];
                      _set((s) => s.free = [...s.free]..[i] = b.copyWith(q: (b.q * (e.scrollDelta.dy > 0 ? 0.9 : 1.1)).clamp(minQ, maxQ)));
                    });
                  }
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) {
                    final i = near(d.localPosition);
                    if (i != null) widget.onPick?.call(i);
                  },
                  onDoubleTapDown: (d) {
                    final i = near(d.localPosition);
                    if (i != null) {
                      _set((s) => s.free = [...s.free]..[i] = s.free[i].copyWith(gain: 0));
                    } else if (s.free.length < maxFree) {
                      _set((s) => s.free = [...s.free, Band(fOf(d.localPosition.dx - _room.left, w), gain: gain(d.localPosition), q: 1)]);
                      widget.onPick?.call(s.free.length - 1);
                    }
                  },
                  onPanStart: (d) {
                    _held = near(d.localPosition);
                    if (_held != null) widget.onPick?.call(_held!);
                  },
                  onPanUpdate: (d) {
                    final i = _held;
                    if (i == null || i >= s.free.length) return;
                    _set((s) => s.free = [...s.free]..[i] = s.free[i].copyWith(freq: fOf(d.localPosition.dx - _room.left, w), gain: gain(d.localPosition)));
                  },
                  onPanEnd: (_) => _held = null,
                  child: paint,
                ),
              ),
      );
    });
  }
}

class _CurvePaint extends CustomPainter {
  _CurvePaint(this.bands, this.picked, this.cs, this.rate, this.room, this.top, this.font, this.on);
  final List<Band> bands;
  final int? picked;
  final ColorScheme cs;
  final double rate, top;
  final EdgeInsets room;
  final String? font;
  final bool on;

  @override
  void paint(Canvas c, Size size) {
    final area = room.deflateRect(Offset.zero & size), w = area.width, h = area.height;
    double y(double g) => area.top + (top - g.clamp(-top, top)) / (2 * top) * h;
    double x(double f) => area.left + _CurveViewState.xOf(f, w);
    void text(String s, Offset o, {bool right = false, bool center = false}) {
      final t = TextPainter(text: TextSpan(text: s, style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant, fontFamily: font)), textDirection: TextDirection.ltr)..layout();
      t.paint(c, o - Offset(right ? t.width : (center ? t.width / 2 : 0), t.height / 2));
    }

    c.drawRRect(RRect.fromRectAndRadius(area, const Radius.circular(8)), Paint()..color = cs.surfaceContainerLow);
    final line = Paint()..color = cs.outlineVariant;
    for (final g in const [-12.0, -6.0, 0.0, 6.0, 12.0]) {
      c.drawLine(Offset(area.left, y(g)), Offset(area.right, y(g)), line..strokeWidth = g == 0 ? 1.5 : 0.7);
      text(g > 0 ? '+${g.round()}' : '${g.round()}', Offset(area.left - 6, y(g)), right: true);
    }
    for (final f in const [50.0, 100.0, 200.0, 500.0, 1000.0, 2000.0, 5000.0, 10000.0]) {
      c.drawLine(Offset(x(f), area.top), Offset(x(f), area.bottom), line..strokeWidth = 0.7);
      text(hz(f), Offset(x(f), area.bottom + 12), center: true);
    }
    double at(double px) => bands.fold(0.0, (s, b) => s + b.responseAt(minFreq * pow(maxFreq / minFreq, px / w), rate));
    Path curve(double Function(double) f) {
      final p = Path()..moveTo(area.left, y(f(0)));
      for (var i = 2.0; i <= w; i += 2) {
        p.lineTo(area.left + i, y(f(i)));
      }
      return p;
    }

    c.save();
    c.clipRRect(RRect.fromRectAndRadius(area, const Radius.circular(8)));
    final ink = on ? cs.primary : cs.onSurfaceVariant;
    if (picked case final i? when i < bands.length) {
      final one = bands[i];
      c.drawPath(
          curve((px) => one.responseAt(minFreq * pow(maxFreq / minFreq, px / w), rate)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = cs.tertiary);
    }
    final all = curve(at);
    c.drawPath(
        Path.from(all)
          ..lineTo(area.right, y(0))
          ..lineTo(area.left, y(0))
          ..close(),
        Paint()..color = ink.withValues(alpha: 0.16));
    c.drawPath(
        all,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round
          ..color = ink);
    c.restore();
    if (picked != null) {
      for (final (i, b) in bands.indexed) {
        final o = Offset(x(b.freq), y(b.type.hasGain ? b.gain : 0)), now = i == picked;
        c.drawCircle(o, now ? 11 : 9, Paint()..color = b.on ? (now ? cs.primary : cs.surface) : cs.surfaceContainerHighest);
        c.drawCircle(
            o,
            now ? 11 : 9,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..color = b.on ? cs.primary : cs.outline);
        final t = TextPainter(
            text: TextSpan(text: '${i + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: now && b.on ? cs.onPrimary : cs.onSurface, fontFamily: font)),
            textDirection: TextDirection.ltr)
          ..layout();
        t.paint(c, o - Offset(t.width / 2, t.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_CurvePaint o) => true;
}
