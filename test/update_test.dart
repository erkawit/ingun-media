import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ingun_media/ui/settings.dart' show appVersion;
import 'package:ingun_media/update.dart';
import 'package:ingun_media/updates.dart';

/// Answers like GitHub's pages for releases.
class FakeGitHub {
  late HttpServer _s;
  late final int _port = _s.port;
  String latest = 'v1.5.0';
  final data = List<int>.generate(300000, (i) => i * 7 % 251);
  late String sums = '${sha256.convert(data)}  App.bin\n';
  bool ready = true;

  /// Bytes after which a connection breaks; then once more it works.
  int? breakAt;
  Completer<void>? hold;
  int downloads = 0;
  final logs = {
    'CHANGELOG.md': '# IngUn Media 1.5.0\n\n- **Fast:** quicker.\n\n# IngUn Media 1.4.0\n\n- Burning.\n\n# IngUn Media 1.3.0\n\n- Old.\n',
    'CHANGELOG.th.md': '# IngUn Media 1.5.0\n\n- **เร็ว:** เร็วขึ้น\n',
  };

  String get url => 'http://127.0.0.1:$_port';

  Future<void> start() async {
    _s = await HttpServer.bind('127.0.0.1', 0);
    _port;
    _s.listen((r) async {
      final a = r.response, path = r.uri.path;
      try {
        if (path == '/releases/latest') {
          a.statusCode = 302;
          a.headers.set('location', '$url/releases/tag/$latest');
        } else if (path.endsWith('/SHA256SUMS.txt')) {
          ready ? a.write(sums) : a.statusCode = 404;
        } else if (path.startsWith('/raw/')) {
          final l = logs[path.split('/').last];
          l == null ? a.statusCode = 404 : a.add(utf8.encode(l));
        } else if (path.endsWith('/App.bin')) {
          // GitHub sends the browser on to its file servers.
          a.statusCode = 302;
          a.headers.set('location', '$url/files');
        } else if (path == '/files') {
          final m = RegExp(r'bytes=(\d+)-(\d*)').firstMatch(r.headers.value('range') ?? '')!;
          final from = int.parse(m[1]!), to = m[2]!.isEmpty ? data.length - 1 : int.parse(m[2]!);
          a.statusCode = 206;
          a.headers.set('content-range', 'bytes $from-$to/${data.length}');
          a.contentLength = to - from + 1;
          if (to > 0) downloads++;
          final b = breakAt;
          if (to > 0 && b != null) {
            breakAt = null;
            a.add(data.sublist(from, from + b));
            // Closing with bytes missing cuts the connection.
            await a.close();
            return;
          }
          if (to > 0 && hold != null) {
            a.add(data.sublist(from, from + 150000));
            await a.flush();
            await hold!.future;
            a.add(data.sublist(from + 150000, to + 1));
          } else {
            a.add(data.sublist(from, to + 1));
          }
        } else {
          a.statusCode = 404;
        }
        await a.close();
      } catch (_) {
        // The app hung up.
      }
    });
  }

  Future<void> stop() => _s.close(force: true);
}

void main() {
  test('versions are in order', () {
    final l = ['1.4.0', '1.3.1', '1.10.0', 'v2.0.0'].map((s) => Version.parse(s)!).toList()..sort();
    expect(l.map((v) => v.tag), ['v1.3.1', 'v1.4.0', 'v1.10.0', 'v2.0.0']);
    for (final s in ['', 'latest', '1.4', 'v1.4.0-beta', 'v1.4.0/../x']) {
      expect(Version.parse(s), isNull, reason: s);
    }
  });

  test('notes hold what came after the version in use', () {
    const log = '# Next version\n\n- Later.\n\n# IngUn Media 1.5.0\n\n- E.\n\n# IngUn Media 1.4.0\n\n- D.\n\n# IngUn Media 1.3.0\n\n- C.\n';
    Version v(String s) => Version.parse(s)!;
    expect(notesBetween(log, v('1.4.0'), v('1.5.0')), '- E.');
    expect(notesBetween(log, v('1.3.0'), v('1.5.0')), '# 1.5.0\n\n- E.\n\n# 1.4.0\n\n- D.');
    expect(notesBetween('', v('1.4.0'), v('1.5.0')), '');
  });

  test('this version is described in English and Thai', () {
    for (final f in ['CHANGELOG.md', 'CHANGELOG.th.md']) {
      expect(notesBetween(File(f).readAsStringSync(), const Version(0, 0, 1), Version.parse(appVersion)!), contains('- '), reason: f);
      expect(File(f).readAsLinesSync(), contains('# IngUn Media $appVersion'), reason: f);
    }
  });

  group('with a server', () {
    late FakeGitHub hub;
    late Directory tmp;
    late Updates u;

    Future<Updates> open([String now = '1.4.0', String lang = 'th']) async {
      final u = Updates();
      await u.start(tmp.path, Version.parse(now)!, () => lang, file: 'App.bin', from: hub.url);
      return u;
    }

    setUp(() async {
      // The test framework answers every request with 400 otherwise.
      HttpOverrides.global = null;
      hub = FakeGitHub();
      await hub.start();
      tmp = Directory.systemTemp.createTempSync('ingun');
      u = await open();
    });
    tearDown(() async {
      await hub.stop();
      tmp.deleteSync(recursive: true);
    });

    test('finds a newer version, its size and its story', () async {
      await u.check();
      expect(u.failed, false);
      expect('${u.found!.version}', '1.5.0');
      expect(u.found!.size, hub.data.length);
      expect(u.found!.notes, '- **เร็ว:** เร็วขึ้น');
      expect(u.unseen, true);
      u.seen();
      expect(u.unseen, false);
      expect((await open('1.4.0', 'de')..found = null).found, isNull);
      final d = await open('1.4.0', 'de');
      await d.check();
      expect(d.found!.notes, '- **Fast:** quicker.');
    });

    test('says nothing until the files are there, or when nothing is newer', () async {
      hub.ready = false;
      await u.check();
      expect([u.found, u.failed], [null, false]);
      hub
        ..ready = true
        ..latest = 'v1.4.0';
      await u.check();
      expect(u.found, isNull);
      hub.latest = 'v1.3.1';
      await u.check();
      expect(u.found, isNull);
    });

    test('looks by itself only now and then, and not when switched off', () async {
      await u.check(every: const Duration(hours: 1));
      expect(u.found, isNotNull);
      hub.latest = 'v1.6.0';
      await u.check(every: const Duration(hours: 1));
      expect('${u.found!.version}', '1.5.0');
      u.setAuto(false);
      await u.check(every: Duration.zero);
      expect('${u.found!.version}', '1.5.0');
      await u.check();
      expect('${u.found!.version}', '1.6.0');
    });

    test('downloads, keeps it for the next start, and tidies up once it is in use', () async {
      hub.breakAt = 100000;
      await u.check();
      final seen = <double>[];
      u.addListener(() {
        if (u.downloading) seen.add(u.part);
      });
      expect(await u.download(), true);
      expect(hub.downloads, 2);
      expect(seen.first, 0);
      expect(seen.last, 1);
      expect(File(u.readyPath).readAsBytesSync(), hub.data);
      // "Later": the next start knows it without a connection.
      await hub.stop();
      final next = await open();
      expect(next.isReady, true);
      expect(next.ready!.notes, contains('เร็ว'));
      await next.check();
      expect([next.failed, next.isReady], [true, true]);
      final file = next.readyPath;
      final updated = await open('1.5.0');
      expect(updated.news, isNull);
      expect('${updated.arrived}', '1.5.0');
      expect(File(file).existsSync(), false);
      expect((await open('1.5.0')).arrived, isNull);
    });

    test('a newer version takes the place of the one that waits', () async {
      await u.check();
      await u.download();
      hub.latest = 'v1.6.0';
      await u.check();
      expect(u.isReady, false);
      expect('${u.news!.version}', '1.6.0');
      final old = u.readyPath;
      await u.download();
      expect('${u.ready!.version}', '1.6.0');
      expect(File(old).existsSync(), false);
    });

    test('can be cancelled', () async {
      hub.hold = Completer();
      await u.check();
      final d = u.download();
      while ((u.bytes ?? 0) < 150000) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      u.cancel();
      hub.hold!.complete();
      expect(await d, false);
      expect([u.failed, u.downloading, u.ready], [false, false, null]);
      expect(tmp.listSync(recursive: true).where((f) => f.path.endsWith('.part')), isEmpty);
    });

    test('never installs a file that is not the published one', () async {
      hub.sums = '${sha256.convert([1])}  App.bin\n';
      await u.check();
      expect(await u.download(), false);
      expect([u.damaged, u.ready], [true, null]);
      hub.sums = '${sha256.convert(hub.data)}  App.bin\n';
      await u.check();
      expect(await u.download(), true);
      File(u.readyPath).writeAsBytesSync([...hub.data]..[5] = 99);
      expect(await u.install(), false);
      expect([u.damaged, u.isReady], [true, false]);
    });
  });
}
