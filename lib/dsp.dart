import 'dart:math';

/// The sound settings, and how they become filters of the player engine.
/// Nothing here touches the engine or the screen, so all of it can be tested.

enum BandType {
  peak('PK', 'equalizer'),
  lowShelf('LSC', 'lowshelf'),
  highShelf('HSC', 'highshelf'),
  lowPass('LPQ', 'lowpass'),
  highPass('HPQ', 'highpass');

  const BandType(this.code, this.filter);

  /// The short name that equalizer files use.
  final String code;

  /// The engine's filter.
  final String filter;
  bool get hasGain => this != lowPass && this != highPass;
}

class Band {
  const Band(this.freq, {this.gain = 0, this.q = 1.41, this.type = BandType.peak, this.on = true});
  final double freq, gain, q;
  final BandType type;
  final bool on;

  Band copyWith({double? freq, double? gain, double? q, BandType? type, bool? on}) =>
      Band(freq ?? this.freq, gain: gain ?? this.gain, q: q ?? this.q, type: type ?? this.type, on: on ?? this.on);

  Map<String, Object> toJson() => {'f': freq, 'g': gain, 'q': q, 't': type.name, if (!on) 'off': true};
  static Band fromJson(Map<String, dynamic> j) => Band(
        _num(j['f'], 1000).clamp(minFreq, maxFreq).toDouble(),
        gain: _num(j['g'], 0).clamp(-maxGain, maxGain).toDouble(),
        q: _num(j['q'], 1.41).clamp(minQ, maxQ).toDouble(),
        type: BandType.values.where((t) => t.name == j['t']).firstOrNull ?? BandType.peak,
        on: j['off'] != true,
      );

  /// Loudness change in dB at [f] when sound runs at [rate] samples a second.
  /// The formulas are the engine's own (the well-known "Audio EQ Cookbook").
  double responseAt(double f, [double rate = 48000]) {
    if (!on || freq >= rate * _nyquistPart || (type.hasGain && gain == 0)) return 0;
    final a = pow(10, gain / 40).toDouble();
    final w0 = 2 * pi * freq / rate, cw = cos(w0), alpha = sin(w0) / (2 * q);
    double b0, b1, b2, a0, a1, a2;
    switch (type) {
      case BandType.peak:
        b0 = 1 + alpha * a;
        b1 = a1 = -2 * cw;
        b2 = 1 - alpha * a;
        a0 = 1 + alpha / a;
        a2 = 1 - alpha / a;
      case BandType.lowShelf || BandType.highShelf:
        final s = type == BandType.lowShelf ? 1 : -1, r = 2 * sqrt(a) * alpha;
        b0 = a * ((a + 1) - s * (a - 1) * cw + r);
        b1 = s * 2 * a * ((a - 1) - s * (a + 1) * cw);
        b2 = a * ((a + 1) - s * (a - 1) * cw - r);
        a0 = (a + 1) + s * (a - 1) * cw + r;
        a1 = -s * 2 * ((a - 1) + s * (a + 1) * cw);
        a2 = (a + 1) + s * (a - 1) * cw - r;
      case BandType.lowPass:
        b0 = b2 = (1 - cw) / 2;
        b1 = 1 - cw;
        a0 = 1 + alpha;
        a1 = -2 * cw;
        a2 = 1 - alpha;
      case BandType.highPass:
        b0 = b2 = (1 + cw) / 2;
        b1 = -(1 + cw);
        a0 = 1 + alpha;
        a1 = -2 * cw;
        a2 = 1 - alpha;
    }
    final w = 2 * pi * min(f, rate / 2) / rate;
    double power(double x0, double x1, double x2) =>
        x0 * x0 + x1 * x1 + x2 * x2 + 2 * (x0 * x1 + x1 * x2) * cos(w) + 2 * x0 * x2 * cos(2 * w);
    return 10 * log(max(power(b0, b1, b2), 1e-12) / max(power(a0, a1, a2), 1e-12)) / ln10;
  }
}

double _num(Object? v, double other) => v is num && v.isFinite ? v.toDouble() : other;

const minFreq = 20.0, maxFreq = 20000.0, maxGain = 15.0, minQ = 0.1, maxQ = 12.0, maxFree = 20;

/// Filters close to half the sample rate misbehave, so those bands rest.
const _nyquistPart = 0.46;

const freq10 = <double>[31.25, 62.5, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];
const freq31 = <double>[
  20, 25, 31.5, 40, 50, 63, 80, 100, 125, 160, 200, 250, 315, 400, 500, 630, 800, 1000, 1250, 1600, 2000, //
  2500, 3150, 4000, 5000, 6300, 8000, 10000, 12500, 16000, 20000,
];

enum EqMode { ten, thirtyOne, free }

const q10 = 1.41, q31 = 4.32;

/// Built-in presets: gains in dB for the ten octave bands. The 31 bands follow
/// the same curve.
const presets = <String, List<double>>{
  'flat': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  'bassBoost': [6, 5.5, 4.5, 2.5, 0.5, 0, 0, 0, 0, 0],
  'deepBass': [8, 6, 2.5, 0, -1, -0.5, 0, 0, 0, 0],
  'bassCut': [-7, -6, -4, -2, 0, 0, 0, 0, 0, 0],
  'trebleBoost': [0, 0, 0, 0, 0, 0.5, 1.5, 3.5, 5, 6],
  'trebleCut': [0, 0, 0, 0, 0, -0.5, -1.5, -3.5, -5.5, -7],
  'vocal': [-3, -2.5, -1, 0.5, 2, 4, 4, 2.5, 0.5, -1],
  'loudness': [5.5, 4, 1, 0, -1, -0.5, 0, 1.5, 3.5, 4.5],
  'pop': [-1, 0.5, 2, 3, 3, 1.5, 0, -0.5, 0.5, 1],
  'rock': [4.5, 3.5, 2, 0.5, -1, -0.5, 1, 2.5, 3.5, 4],
  'metal': [4, 3.5, 1.5, -1.5, -2, 0, 2, 3.5, 3.5, 3],
  'jazz': [3, 2.5, 1, 1.5, -1, -1, 0, 1, 2.5, 3],
  'classical': [3.5, 3, 2, 1, -0.5, -0.5, 0, 1.5, 2.5, 3],
  'electronic': [5, 4.5, 2, 0, -1.5, 1, 0.5, 1.5, 4, 5],
  'hiphop': [5.5, 5, 2, 2, -1, -0.5, 1, 0, 1.5, 2.5],
  'acoustic': [3, 3, 2, 0.5, 1, 1, 2, 2.5, 2, 1],
  'lukthung': [2.5, 3, 2, 0.5, 1, 2.5, 3.5, 3, 2, 1],
  'live': [-2, 0, 1.5, 2.5, 3, 3, 2, 1.5, 1.5, 1],
  'movie': [4.5, 3.5, 1.5, 0, 1, 2.5, 2.5, 1.5, 2, 1.5],
  'speech': [-9, -6, -2, 1, 2.5, 4, 4, 2.5, -1, -4],
  'headphones': [3, 4, 2.5, 0.5, -1.5, -1, 0.5, 2, 1, -1],
  'laptop': [-6, -1, 4, 4, 2, 0, 0.5, 1.5, 2.5, 2],
};

/// Reads the ten gains of a preset at any frequency.
double _curveAt(List<double> ten, double f) {
  final x = (log(f / freq10.first) / ln2).clamp(0.0, 9.0);
  final i = min(x.floor(), 8);
  return ten[i] + (ten[i + 1] - ten[i]) * (x - i);
}

/// Neighbouring sliders add up. This finds the sliders whose sum is the curve asked for.
List<double> _solve(List<double> freqs, double q, List<double> want) {
  final g = [...want];
  for (var round = 0; round < 25; round++) {
    for (var i = 0; i < g.length; i++) {
      var sum = 0.0;
      for (var k = 0; k < g.length; k++) {
        sum += Band(freqs[k], gain: g[k], q: q).responseAt(freqs[i], 96000);
      }
      g[i] = (g[i] + 0.7 * (want[i] - sum)).clamp(-maxGain, maxGain);
    }
  }
  return [for (final v in g) (v * 10).round() / 10 + 0.0];
}

List<double> presetFor(EqMode mode, List<double> ten) => switch (mode) {
      EqMode.thirtyOne when ten.any((v) => v != 0) => _solve(freq31, q31, [for (final f in freq31) _curveAt(ten, f)]),
      EqMode.thirtyOne => List.filled(31, 0),
      _ => [...ten],
    };

class SavedPreset {
  SavedPreset(this.name, this.mode, this.bands, this.preamp);
  final String name;
  final EqMode mode;
  final List<Band> bands;
  final double preamp;
  Map<String, Object> toJson() => {'name': name, 'mode': mode.name, 'preamp': preamp, 'bands': [for (final b in bands) b.toJson()]};
  static SavedPreset fromJson(Map<String, dynamic> j) => SavedPreset(
        j['name'] as String,
        EqMode.values.byName(j['mode'] as String),
        [for (final b in j['bands'] as List) Band.fromJson(b as Map<String, dynamic>)],
        _num(j['preamp'], 0),
      );
}

/// Everything the person can change about the sound.
class Sound {
  bool on = false;
  EqMode mode = EqMode.ten;
  List<double> ten = List.filled(10, 0), thirtyOne = List.filled(31, 0);
  List<Band> free = const [Band(60), Band(250, q: 1), Band(1000, q: 1), Band(4000, q: 1), Band(12000)];
  double preamp = 0;

  /// Turns the whole sound down just enough that raised bands cannot distort.
  bool autoLevel = true;
  String preset = 'flat';

  // Effects, where the engine has them.
  double bass = 0, treble = 0, balance = 0, width = 1;
  bool mono = false, night = false, level = false, crossfeed = false;

  List<Band> get bands => switch (mode) {
        EqMode.ten => [for (final (i, f) in freq10.indexed) Band(f, gain: ten[i], q: q10)],
        EqMode.thirtyOne => [for (final (i, f) in freq31.indexed) Band(f, gain: thirtyOne[i], q: q31)],
        EqMode.free => free,
      };

  double responseAt(double f, [double rate = 48000]) => bands.fold(0.0, (s, b) => s + b.responseAt(f, rate));

  /// The highest point of the curve.
  double peak([double rate = 48000]) {
    var top = 0.0;
    for (var i = 0; i <= 200; i++) {
      top = max(top, responseAt(minFreq * pow(maxFreq / minFreq, i / 200), rate));
    }
    return top;
  }

  /// dB to add to everything, the automatic part included.
  double gain([double rate = 48000]) {
    if (!on) return 0;
    var g = preamp;
    if (autoLevel) g -= peak(rate) + max(0, max(bass, treble));
    return g;
  }

  Map<String, Object> toJson() => {
        'on': on, 'mode': mode.name, 'ten': ten, 'thirtyOne': thirtyOne, 'free': [for (final b in free) b.toJson()], //
        'preamp': preamp, 'autoLevel': autoLevel, 'preset': preset, 'bass': bass, 'treble': treble, 'balance': balance, 'width': width,
        'mono': mono, 'night': night, 'level': level, 'crossfeed': crossfeed,
      };

  void read(Map<String, dynamic> j) {
    List<double> gains(Object? v, int n) =>
        v is List && v.length == n ? [for (final x in v) _num(x, 0).clamp(-maxGain, maxGain).toDouble()] : List.filled(n, 0);
    on = j['on'] == true;
    mode = EqMode.values.where((m) => m.name == j['mode']).firstOrNull ?? EqMode.ten;
    ten = gains(j['ten'], 10);
    thirtyOne = gains(j['thirtyOne'], 31);
    if (j['free'] case final List l) free = [for (final b in l.take(maxFree)) Band.fromJson(b as Map<String, dynamic>)];
    preamp = _num(j['preamp'], 0).clamp(-20, 12);
    autoLevel = j['autoLevel'] != false;
    preset = j['preset'] as String? ?? '';
    bass = _num(j['bass'], 0).clamp(-12, 12);
    treble = _num(j['treble'], 0).clamp(-12, 12);
    balance = _num(j['balance'], 0).clamp(-1, 1);
    width = _num(j['width'], 1).clamp(0, 2);
    mono = j['mono'] == true;
    night = j['night'] == true;
    level = j['level'] == true;
    crossfeed = j['crossfeed'] == true;
  }
}

/// One filter in the engine. Two chains with the same [shape]s differ only in
/// [values], which can change while the sound plays on.
class Step {
  const Step(this.label, this.filter, [this.values = const {}, this.fixed = '']);
  final String label, filter, fixed;
  final Map<String, String> values;
  String get shape => '$label:$filter:$fixed:${values.keys.join(',')}';

  @override
  String toString() => '$filter=${[if (fixed.isNotEmpty) fixed, for (final e in values.entries) '${e.key}=${e.value}'].join(':')}';
}

/// The engine's filter list for [steps]. The ones that change while the sound
/// plays need a graph each, because a command goes to a whole graph.
///
/// This engine forgets the number of channels in what one graph hands to the
/// next, and stops the sound. A change of format in between writes it anew, so
/// the graphs take turns with single and double precision. Both also keep loud
/// sound whole between two filters, which whole numbers would not.
String filterList(List<Step> steps) {
  final out = <String>[];
  void graph(String label, String filters) {
    final f = out.length % 4 == 0 ? 'floatp' : 'doublep';
    out.addAll(['@f$label:format=format=$f', '@$label:lavfi=[$filters]']);
  }

  for (final s in steps.where((s) => s.values.isNotEmpty)) {
    graph(s.label, '$s');
  }
  final rest = steps.where((s) => s.values.isEmpty);
  if (rest.isNotEmpty) graph('rest', rest.join(','));
  return out.join(',');
}

String _n(double v) => (v.abs() < 0.00005 ? 0.0 : v).toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');

/// The filters for [s]. [has] tells which of FFmpeg's this engine contains.
List<Step> chain(Sound s, {required bool Function(String) has, double rate = 48000, int channels = 2}) {
  if (!s.on) return const [];
  final out = <Step>[];
  if (has('equalizer')) {
    for (final (i, b) in s.bands.indexed) {
      if (!b.on || b.freq >= rate * _nyquistPart || !has(b.type.filter)) continue;
      out.add(Step('b$i', b.type.filter, {'f': _n(b.freq), 'w': _n(b.q), if (b.type.hasGain) 'g': _n(b.gain)}, 't=q'));
    }
  }
  if (s.bass != 0 && has('bass')) out.add(Step('bass', 'bass', {'g': _n(s.bass)}, 'f=100:t=q:w=0.7'));
  if (s.treble != 0 && has('treble')) out.add(Step('treble', 'treble', {'g': _n(s.treble)}, 'f=${_n(min(8000, rate * 0.4))}:t=q:w=0.7'));
  if (s.level && has('dynaudnorm')) out.add(const Step('level', 'dynaudnorm', {}, 'f=250:g=15:m=6'));
  if (s.night && has('acompressor')) {
    out.add(const Step('night', 'acompressor', {}, 'threshold=0.05:ratio=6:attack=10:release=250:makeup=4'));
  }
  if (channels == 2) {
    if (s.crossfeed && has('crossfeed')) out.add(const Step('cross', 'crossfeed', {}, 'strength=0.4'));
    if (has('pan') && (s.mono || s.width != 1 || s.balance != 0)) {
      final w = s.mono ? 0.0 : s.width;
      // Keeps the loudest case at full scale, however wide.
      final k = 1 / max(1, w);
      final same = (1 + w) / 2 * k, cross = (1 - w) / 2 * k;
      final l = s.balance > 0 ? 1 - s.balance : 1.0, r = s.balance < 0 ? 1 + s.balance : 1.0;
      String t(double v) => v < 0 ? '-${_n(-v)}' : '+${_n(v)}';
      out.add(Step('pan', 'pan', {}, 'stereo|c0=${_n(same * l)}*c0${t(cross * l)}*c1|c1=${_n(cross * r)}*c0${t(same * r)}*c1'));
    }
  }
  return out;
}

/// Reads the text files that Equalizer APO, AutoEq and Peace write:
/// `Filter 1: ON PK Fc 105 Hz Gain -2.6 dB Q 0.70`.
({double preamp, List<Band> bands})? readEqFile(String text) {
  var preamp = 0.0;
  final bands = <Band>[];
  double at(RegExp r, String l, double other) => double.tryParse(r.firstMatch(l)?[1]?.replaceAll(',', '.') ?? '') ?? other;
  for (final l in text.split(RegExp(r'\r?\n'))) {
    if (RegExp(r'^\s*Preamp\s*:', caseSensitive: false).hasMatch(l)) {
      preamp = at(RegExp(r'(-?[\d.,]+)\s*dB', caseSensitive: false), l, 0);
      continue;
    }
    final m = RegExp(r'^\s*Filter\s*\d*\s*:\s*(ON|OFF)\s+(\w+)', caseSensitive: false).firstMatch(l);
    if (m == null) continue;
    final type = switch (m[2]!.toUpperCase()) {
      'PK' || 'PEQ' || 'MODAL' => BandType.peak,
      'LS' || 'LSC' || 'LSQ' => BandType.lowShelf,
      'HS' || 'HSC' || 'HSQ' => BandType.highShelf,
      'LP' || 'LPQ' => BandType.lowPass,
      'HP' || 'HPQ' => BandType.highPass,
      _ => null,
    };
    final f = at(RegExp(r'Fc\s+([\d.,]+)', caseSensitive: false), l, 0);
    if (type == null || f <= 0 || bands.length == maxFree) continue;
    bands.add(Band(f.clamp(minFreq, maxFreq).toDouble(),
        type: type,
        on: m[1]!.toUpperCase() == 'ON',
        gain: at(RegExp(r'Gain\s+(-?[\d.,]+)', caseSensitive: false), l, 0).clamp(-maxGain, maxGain).toDouble(),
        q: at(RegExp(r'\bQ\s+([\d.,]+)', caseSensitive: false), l, 0.707).clamp(minQ, maxQ).toDouble()));
  }
  return bands.isEmpty ? null : (preamp: preamp.clamp(-20, 12).toDouble(), bands: bands);
}

String writeEqFile(double preamp, List<Band> bands) => [
      'Preamp: ${preamp.toStringAsFixed(1)} dB',
      for (final (i, b) in bands.indexed)
        'Filter ${i + 1}: ${b.on ? 'ON' : 'OFF'} ${b.type.code} Fc ${_n(b.freq)} Hz${b.type.hasGain ? ' Gain ${b.gain.toStringAsFixed(1)} dB' : ''} Q ${b.q.toStringAsFixed(3)}',
      '',
    ].join('\n');
