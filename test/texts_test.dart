import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ingun_media/dsp.dart';
import 'package:ingun_media/formats.dart';
import 'package:ingun_media/i18n.dart';
import 'package:ingun_media/setup/text.dart';
import 'package:ingun_media/ui/settings.dart';

void main() {
  final code = [
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.dart')) f.readAsStringSync(),
  ].join('\n');

  test('every text has all languages and the same blanks', () {
    for (final MapEntry(:key, :value) in texts.entries) {
      expect(value.length, anyOf(1, languageNames.length), reason: key);
      expect(value.where((t) => t.isEmpty), isEmpty, reason: key);
      final blank = RegExp(r'\{\d\}');
      for (final t in value) {
        expect(blank.allMatches(t).length, blank.allMatches(value.first).length, reason: '$key: $t');
      }
    }
  });

  test('every text the code asks for exists', () {
    final asked = RegExp(r"\btr\('([a-zA-Z0-9_]+)'").allMatches(code).map((m) => m[1]!).toSet();
    expect(asked.difference(texts.keys.toSet()), isEmpty);
    for (final p in presets.keys) {
      expect(texts.keys, contains('p_$p'));
    }
    for (final t in BandType.values) {
      expect(texts.keys, contains('t_${t.name}'));
    }
  });

  test('no text is left over', () {
    final unused = [
      for (final k in texts.keys)
        if (!code.contains("'$k'") && !RegExp(r'^(p|t|d|k|o|repeat)_').hasMatch(k)) k,
    ];
    expect(unused, isEmpty);
  });

  test('the installer speaks all languages', () {
    expect(setupText.keys.toSet(), languageNames.keys.toSet());
    final asked = RegExp(r"\bst\('([a-zA-Z0-9_]+)'").allMatches(code).map((m) => m[1]!).toSet();
    expect(asked.difference(setupText['en']!.keys.toSet()), isEmpty);
  });

  test('each system is told the same file types', () {
    final cpp = File('windows/runner/default.cpp').readAsStringSync();
    Set<String> of(String name) => RegExp(r'L"\.([a-z0-9]+)"').allMatches(RegExp('$name\\[\\] = \\{([^}]*)\\}').firstMatch(cpp)![1]!).map((m) => m[1]!).toSet();
    expect(of('kVideo'), videoExt);
    expect(of('kAudio'), {...audioExt, ...listExt});
  });

  test('the version shown is the one built', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('version: $appVersion+'));
  });
}
