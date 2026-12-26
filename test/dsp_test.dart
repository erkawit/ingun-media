import 'package:flutter_test/flutter_test.dart';
import 'package:ingun_media/dsp.dart';
import 'package:ingun_media/formats.dart';

void main() {
  bool all(String _) => true;

  test('a band changes its own frequency by its gain and leaves far ones alone', () {
    const b = Band(1000, gain: 6, q: 1.41);
    expect(b.responseAt(1000), closeTo(6, 0.001));
    expect(b.responseAt(30), closeTo(0, 0.05));
    expect(b.responseAt(16000), closeTo(0, 0.1));
    expect(const Band(100, gain: 6, type: BandType.lowShelf, q: 0.7).responseAt(20), closeTo(6, 0.2));
    expect(const Band(8000, gain: -6, type: BandType.highShelf, q: 0.7).responseAt(20000), closeTo(-6, 0.3));
    expect(const Band(1000, type: BandType.lowPass, q: 0.707).responseAt(1000), closeTo(-3, 0.05));
    expect(const Band(1000, type: BandType.highPass, q: 0.707).responseAt(100), closeTo(-40, 1));
  });

  test('31 bands follow the curve of a preset', () {
    for (final e in presets.entries) {
      final s = Sound()
        ..mode = EqMode.thirtyOne
        ..thirtyOne = presetFor(EqMode.thirtyOne, e.value);
      for (final (i, f) in freq10.indexed) {
        expect(s.responseAt(f, 96000), closeTo(e.value[i], 0.8), reason: '${e.key} at $f');
      }
    }
  });

  test('automatic level keeps the highest point at zero', () {
    final s = Sound()
      ..on = true
      ..ten = [15, 15, 0, 0, 0, 0, 0, 0, 0, -4];
    expect(s.peak() + s.gain(), closeTo(0, 0.001));
    expect(s.peak(), greaterThan(15));
    s.autoLevel = false;
    expect(s.gain(), 0);
    s.on = false;
    expect(chain(s, has: all), isEmpty);
  });

  test('moving a slider changes values only, so the sound plays on', () {
    final s = Sound()..on = true;
    final a = chain(s, has: all);
    s.ten = [...s.ten]..[3] = 4.5;
    final b = chain(s, has: all);
    expect([for (final x in a) x.shape], [for (final x in b) x.shape]);
    expect('${b[3]}', 'equalizer=t=q:f=250:w=1.41:g=4.5');
    expect(b.length, 10);
  });

  test('the format changes before every graph', () {
    final s = Sound()
      ..on = true
      ..bass = 3
      ..mono = true;
    final l = filterList(chain(s, has: all));
    final formats = RegExp('format=format=([a-z]+)').allMatches(l).map((m) => m[1]).toList();
    expect(formats.length, '@'.allMatches(l).length / 2);
    for (var i = 1; i < formats.length; i++) {
      expect(formats[i], isNot(formats[i - 1]));
    }
    expect(filterList(const []), '');
  });

  test('bands above what the file can hold are left out', () {
    final s = Sound()..on = true;
    expect(chain(s, has: all, rate: 8000).length, 7);
  });

  test('effects are left out where the engine lacks them', () {
    final s = Sound()
      ..on = true
      ..mono = true
      ..night = true
      ..bass = 3;
    expect(chain(s, has: (f) => f == 'equalizer').length, 10);
    expect(chain(s, has: all).last.toString(), 'pan=stereo|c0=0.5*c0+0.5*c1|c1=0.5*c0+0.5*c1');
  });

  test('equalizer files come in and go out', () {
    final r = readEqFile('Preamp: -6.1 dB\r\nFilter 1: ON LSC Fc 105 Hz Gain 5.6 dB Q 0.70\r\nFilter 2: OFF PK Fc 1200 Hz Gain -3,5 dB Q 1.41\nrubbish\n')!;
    expect(r.preamp, -6.1);
    expect(r.bands.length, 2);
    expect(r.bands[0].type, BandType.lowShelf);
    expect(r.bands[1].gain, -3.5);
    expect(r.bands[1].on, isFalse);
    final again = readEqFile(writeEqFile(r.preamp, r.bands))!;
    expect(again.bands[0].freq, 105);
    expect(again.bands[0].q, closeTo(0.7, 0.001));
    expect(readEqFile('hello'), isNull);
  });

  test('settings survive saving, and rubbish does not get in', () {
    final s = Sound()
      ..on = true
      ..mode = EqMode.free
      ..free = const [Band(440, gain: 3, q: 2, type: BandType.highShelf)];
    final t = Sound()..read(s.toJson().cast<String, dynamic>());
    expect(t.free.single.toJson(), s.free.single.toJson());
    t.read({'ten': [1, 2], 'preamp': double.nan, 'mode': 'x'});
    expect(t.ten, List.filled(10, 0));
    expect(t.preamp, 0);
  });

  test('file names', () {
    expect(extOf(r'C:\a.b\Song.MP3'), 'mp3');
    expect(extOf('/x/.hidden'), '');
    expect(isUrl('https://a/b.m3u8'), isTrue);
    expect(isUrl(r'C:\a.mp3'), isFalse);
    expect(isAudioName('a.flac'), isTrue);
    expect(videoExt.intersection(audioExt), isEmpty);
  });
}
