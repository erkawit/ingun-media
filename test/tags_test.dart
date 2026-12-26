import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ingun_media/tags.dart';
import 'package:path/path.dart' as p;

List<int> be(int n) => [n >> 24 & 255, n >> 16 & 255, n >> 8 & 255, n & 255];
List<int> le(int n) => be(n).reversed.toList();
List<int> frame(String id, List<int> text) => [...ascii.encode(id), ...be(text.length), 0, 0, ...text];
List<int> id3(List<int> body) => [...ascii.encode('ID3'), 3, 0, 0, body.length >> 21 & 127, body.length >> 14 & 127, body.length >> 7 & 127, body.length & 127, ...body];
List<int> comments(Map<String, String> m) => [
      ...le(1), 65, ...le(m.length), //
      for (final e in m.entries) ...[...le(utf8.encode('${e.key}=${e.value}').length), ...utf8.encode('${e.key}=${e.value}')],
    ];
List<int> atom(List<int> id, List<int> body) => [...be(body.length + 8), ...id, ...body];

void main() {
  final dir = Directory.systemTemp.createTempSync('ingun');
  tearDownAll(() => dir.deleteSync(recursive: true));
  List<String> read(List<int> bytes) {
    final f = File(p.join(dir.path, 'x'))..writeAsBytesSync(bytes);
    return readTags([f.path])[f.path]!;
  }

  test('MP3, with letters of several kinds', () {
    final utf16 = [1, 0xFF, 0xFE, for (final c in 'ฝนกลางเดือนหก'.codeUnits) ...[c & 255, c >> 8]];
    final tis = [0, for (final c in 'นวล'.codeUnits) c - 0x0E00 + 0xA0];
    expect(read([...id3([...frame('APIC', List.filled(500, 7)), ...frame('TIT2', utf16), ...frame('TPE1', tis), ...frame('TALB', [3, ...utf8.encode('ฝน')])]), ...List.filled(200, 0)]),
        ['ฝนกลางเดือนหก', 'นวล', 'ฝน']);
  });

  test('FLAC', () {
    final c = comments({'title': 'Slow Tide', 'ARTIST': 'วงคลื่นใส', 'ALBUM': 'เกาะเล็ก'});
    expect(read([...ascii.encode('fLaC'), 0, 0, 0, 34, ...List.filled(34, 0), 0x84, 0, 0, c.length, ...c]), ['Slow Tide', 'วงคลื่นใส', 'เกาะเล็ก']);
  });

  test('Opus in Ogg', () {
    expect(read([...ascii.encode('OggS'), ...List.filled(60, 0), ...ascii.encode('OpusTags'), ...comments({'TITLE': 'A', 'ARTIST': 'B'})]), ['A', 'B', '']);
  });

  test('M4A', () {
    List<int> text(String s) => atom(ascii.encode('data'), [0, 0, 0, 1, 0, 0, 0, 0, ...utf8.encode(s)]);
    final list = atom(ascii.encode('ilst'), [...atom([0xA9, ...ascii.encode('nam')], text('เพลง')), ...atom([0xA9, ...ascii.encode('ART')], text('Mira'))]);
    final moov = atom(ascii.encode('moov'), atom(ascii.encode('udta'), atom(ascii.encode('meta'), [0, 0, 0, 0, ...list])));
    expect(read([...atom(ascii.encode('ftyp'), List.filled(8, 65)), ...atom(ascii.encode('mdat'), List.filled(300, 1)), ...moov]), ['เพลง', 'Mira', '']);
  });

  test('broken files give nothing, and quickly', () {
    final r = Random(7), clock = Stopwatch()..start();
    final starts = <List<int>>[
      [...ascii.encode('ID3'), 3, 0, 0x40, 127, 127, 127, 127],
      [...ascii.encode('ID3'), 4, 0, 0x40, 127, 127, 127, 127],
      ascii.encode('fLaC'), [...ascii.encode('OggS'), 3, ...ascii.encode('vorbis')], [0, 0, 0, 8, ...ascii.encode('ftyp')],
      [], List.filled(5, 255),
    ];
    for (var i = 0; i < 1500; i++) {
      final bytes = Uint8List.fromList([...starts[i % starts.length], for (var n = r.nextInt(400); n > 0; n--) r.nextInt(4) == 0 ? 255 : r.nextInt(256)]);
      expect(read(bytes), hasLength(3));
    }
    expect(clock.elapsed.inSeconds, lessThan(20));
  });
}
