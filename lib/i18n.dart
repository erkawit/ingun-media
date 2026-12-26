import 'dart:ui';

import 'state.dart';
import 'texts.dart';

/// Languages offered in the menu, by code. The columns of texts.dart follow this order.
const languageNames = {
  'en': 'English', 'th': 'ไทย', 'zh': '简体中文', 'ja': '日本語', 'ko': '한국어', 'vi': 'Tiếng Việt', //
  'id': 'Bahasa Indonesia', 'de': 'Deutsch', 'fr': 'Français', 'es': 'Español', 'pt': 'Português', 'ru': 'Русский',
};

String? matchLanguage(Locale l) {
  // Android reports Indonesian under its old code on some versions.
  final c = l.languageCode == 'in' ? 'id' : l.languageCode;
  return languageNames.containsKey(c) ? c : null;
}

/// Every text by key, then in the order of [languageNames].
final Map<String, List<String>> texts = {
  for (final l in table.split('\n'))
    if (l.isNotEmpty && !l.startsWith('#'))
      if (l.split(' | ') case [final key, ...final rest]) key.trim(): [for (final t in rest) t.trim()],
};

/// Text in the current language; `{0}` and `{1}` are filled from [args].
String tr(String key, [List<String> args = const []]) {
  final all = texts[key], i = languageNames.keys.toList().indexOf(app.lang);
  // One text alone is the same in every language.
  var s = all == null ? key : (i < all.length ? all[i] : all.first);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', args[i]);
  }
  return s;
}
