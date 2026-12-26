import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'formats.dart';
import 'state.dart' show MediaFile;

/// Finds media in folders, their folders included. Runs beside the app.
List<MediaFile> scanFolders(List<String> folders) {
  final out = <String, MediaFile>{};
  void look(Directory d, int depth) {
    final List<FileSystemEntity> all;
    try {
      all = d.listSync(followLinks: false);
    } on FileSystemException {
      return; // No permission, or gone.
    }
    for (final e in all) {
      final name = p.basename(e.path);
      if (name.startsWith('.') || name.startsWith(r'$')) continue;
      if (e is Directory) {
        if (depth < 12 && !name.endsWith('.app')) look(e, depth + 1);
      } else if (e is File && mediaExt.contains(extOf(name))) {
        var changed = 0;
        try {
          changed = e.lastModifiedSync().millisecondsSinceEpoch ~/ 1000;
        } on FileSystemException {
          continue;
        }
        out[e.path] = MediaFile(e.path, changed: changed);
      }
    }
  }

  for (final f in folders) {
    look(Directory(f), 0);
  }
  return out.values.toList();
}

/// Turns what was opened or dropped into things to play: folders give their
/// files, and saved lists their entries.
List<String> expand(List<String> paths) {
  final out = <String>[];
  for (final x in paths.where(mayOpen)) {
    if (isUrl(x)) {
      out.add(x);
      continue;
    }
    final path = _plain(x);
    if (path == null) continue;
    if (FileSystemEntity.isDirectorySync(path)) {
      out.addAll([for (final f in scanFolders([path])) f.path]..sort(natural));
    } else if (listExt.contains(extOf(path)) && File(path).existsSync()) {
      final l = readList(_text(File(path)), p.dirname(path));
      // An .m3u8 can also be one stream cut in pieces, which the engine puts together.
      l == null ? out.add(path) : out.addAll(l);
    } else {
      out.add(path);
    }
  }
  return out;
}

/// The path in a file:// address, or null where it has none on this machine.
String? _plain(String x) {
  if (!x.toLowerCase().startsWith('file://')) return x;
  try {
    return Uri.parse(x).toFilePath();
  } on Exception {
    return null;
  } on ArgumentError {
    return null;
  } on UnsupportedError {
    return null;
  }
}

String _text(File f) {
  // A film renamed to .m3u would fill the memory.
  if (f.lengthSync() > 8 << 20) return '';
  final b = f.readAsBytesSync();
  try {
    return utf8.decode(b);
  } on FormatException {
    return latin1.decode(b);
  }
}

/// Entries of an M3U or PLS list, or null for a stream (HLS).
List<String>? readList(String text, String base) {
  if (text.contains('#EXT-X-')) return null;
  String? full(String s) {
    if (!mayOpen(s)) return null;
    if (s.toLowerCase().startsWith('file://')) return _plain(s);
    return isUrl(s) || p.isAbsolute(s) ? s : p.normalize(p.join(base, Platform.isWindows ? s : s.replaceAll(r'\', '/')));
  }

  final lines = text.replaceFirst('\uFEFF', '').split(RegExp(r'\r?\n')).map((l) => l.trim());
  if (lines.any((l) => l.toLowerCase() == '[playlist]')) {
    return [for (final l in lines) if (RegExp(r'^File\d+=(.+)$', caseSensitive: false).firstMatch(l) case final m?) ?full(m[1]!)];
  }
  return [for (final l in lines) if (l.isNotEmpty && !l.startsWith('#')) ?full(l)];
}

String writeList(List<(String, String, int)> items) => [
      '#EXTM3U',
      for (final (path, title, ms) in items) ...['#EXTINF:${ms > 0 ? ms ~/ 1000 : -1},$title', path],
      '',
    ].join('\n');

/// Compares names as people do: "Track 2" before "Track 10".
int natural(String a, String b) {
  final r = RegExp(r'\d+|\D+');
  final x = r.allMatches(a.toLowerCase()).map((m) => m[0]!).toList(), y = r.allMatches(b.toLowerCase()).map((m) => m[0]!).toList();
  for (var i = 0; i < x.length && i < y.length; i++) {
    final m = BigInt.tryParse(x[i]), n = BigInt.tryParse(y[i]);
    final c = m != null && n != null ? m.compareTo(n) : x[i].compareTo(y[i]);
    if (c != 0) return c;
  }
  return x.length - y.length;
}
