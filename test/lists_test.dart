import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ingun_media/formats.dart';
import 'package:ingun_media/lists.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('ingun'));
  tearDown(() => dir.deleteSync(recursive: true));
  String make(String name, [String text = '']) => (File(p.join(dir.path, name))
        ..createSync(recursive: true)
        ..writeAsStringSync(text))
      .path;

  test('a list written is read back, with paths beside it', () {
    final a = make('a 1.mp3'), b = make('sub/b.flac');
    final f = p.join(dir.path, 'x.m3u8');
    File(f).writeAsStringSync(writeList([(a, 'A', 1000), (b, 'B', 0), ('https://example.com/s.mp3', 'S', 0)]));
    expect(expand(([f], const [])), [a, b, 'https://example.com/s.mp3']);
  });

  test('a folder gives its media in the order people count', () {
    for (final n in ['10.mp3', '2.mp3', '1.mp3', 'cover.jpg', 'note.txt']) {
      make(n);
    }
    expect([for (final x in expand(([dir.path], const []))) p.basename(x)], ['1.mp3', '2.mp3', '10.mp3']);
  });

  test('a list cannot name anything but files and web addresses', () {
    final f = make('bad.m3u', '#EXTM3U\nav://lavfi:sine\nlavf://x\nedl://y\nmf://z\nfile:///etc/passwd\nhttp://ok.example/a.mp3\n');
    final got = expand(([f], const []));
    expect(got.where((x) => !isUrl(x) && !p.isAbsolute(x)), isEmpty);
    expect(got.any((x) => RegExp(r'^(av|lavf|edl|mf)://').hasMatch(x)), isFalse);
  });

  test('a list cannot make the app call another computer', () {
    const text = r'#EXTM3U' '\n//evil/x.mp3\nfile:////evil/y.mp3\nfile://evil/z.mp3\n//NAS/music/a.mp3\n/home/b.mp3\n';
    expect(readList(text, '/home').toString(), isNot(contains('evil')));
    expect(readList(text, '/home'), ['/home/b.mp3']);
    expect(readList(text, '/home', ['//nas/films']), ['//NAS/music/a.mp3', '/home/b.mp3']);
    expect(readList(text, '//nas/lists'), ['//NAS/music/a.mp3', '/home/b.mp3']);
  });

  test('only streaming addresses count as links', () {
    for (final u in ['http://a/b', 'https://a/b', 'rtsp://a/b', 'rtmp://a/b']) {
      expect(isUrl(u), isTrue, reason: u);
    }
    for (final u in ['file:///etc/passwd', 'javascript:alert(1)', 'av://x', 'lavfi://x', 'C:/x.mp3', '/a/b.mp3']) {
      expect(isUrl(u), isFalse, reason: u);
    }
  });

  test('lists that name each other end', () {
    final a = p.join(dir.path, 'a.m3u'), b = p.join(dir.path, 'b.m3u');
    File(a).writeAsStringSync('b.m3u\n');
    File(b).writeAsStringSync('a.m3u\n');
    expect((expand(([a], const []))).length, lessThan(10));
  });
}
