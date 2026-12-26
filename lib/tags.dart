import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Title, artist and album from the tags inside music files, so that the
/// library shows songs by name before they are ever played. Reads only the few
/// places tags live in; anything odd simply gives nothing.
class Tags {
  String title = '', artist = '', album = '';
  bool get isEmpty => title.isEmpty && artist.isEmpty && album.isEmpty;
  void put(String key, String value) {
    final v = value.replaceAll(RegExp(r'[\x00-\x1f]+'), ' ').trim();
    if (v.isEmpty || v.length > 500) return;
    switch (key.toUpperCase()) {
      case 'TITLE' when title.isEmpty:
        title = v;
      case 'ARTIST' when artist.isEmpty:
        artist = v;
      case 'ALBUM' when album.isEmpty:
        album = v;
    }
  }
}

/// [title, artist, album] by path. Runs beside the app.
Map<String, List<String>> readTags(List<String> paths) {
  final out = <String, List<String>>{};
  for (final x in paths) {
    RandomAccessFile? f;
    try {
      f = File(x).openSync();
      final t = tagsOf(f);
      out[x] = [t.title, t.artist, t.album];
    } catch (_) {
      // Unreadable or broken: remembered as nothing, and not tried again.
      out[x] = const ['', '', ''];
    } finally {
      f?.closeSync();
    }
  }
  return out;
}

/// More than any real text needs; pictures are skipped over, not read.
const _most = 1 << 20;

Tags tagsOf(RandomAccessFile f) {
  final t = Tags(), size = f.lengthSync();
  Uint8List read(int at, int n) {
    if (at < 0 || at >= size || n <= 0) return Uint8List(0);
    f.setPositionSync(at);
    return f.readSync(n < _most ? n : _most);
  }

  final head = read(0, 12);
  if (head.length < 12) return t;
  var at = 0;
  if (_is(head, 0, 'ID3')) {
    at = _id3(read, t);
    if (!t.isEmpty) return t;
  }
  final h = read(at, 12);
  if (_is(h, 0, 'fLaC')) {
    at += 4;
    for (var i = 0; i < 64; i++) {
      final b = read(at, 4);
      if (b.length < 4) break;
      final n = b[1] << 16 | b[2] << 8 | b[3];
      if (b[0] & 0x7f == 4) {
        _vorbis(read(at + 4, n), t);
        break;
      }
      if (b[0] & 0x80 != 0) break;
      at += 4 + n;
    }
  } else if (_is(h, 0, 'OggS')) {
    // The comments are the second packet, near the start; the page headers inside them cost at most one long value.
    final b = read(0, 1 << 16);
    for (final (mark, skip) in [('\x03vorbis', 7), ('OpusTags', 8)]) {
      final i = _find(b, mark);
      if (i >= 0) _vorbis(Uint8List.sublistView(b, i + skip), t);
    }
  } else if (_is(h, 4, 'ftyp')) {
    _mp4(read, 0, size, t, 0);
  } else if (size > 128) {
    final b = read(size - 128, 128);
    if (_is(b, 0, 'TAG')) {
      for (final (k, i) in [('TITLE', 3), ('ARTIST', 33), ('ALBUM', 63)]) {
        t.put(k, _old(b.sublist(i, i + 30)));
      }
    }
  }
  return t;
}

bool _is(Uint8List b, int at, String s) {
  if (b.length < at + s.length) return false;
  for (var i = 0; i < s.length; i++) {
    if (b[at + i] != s.codeUnitAt(i)) return false;
  }
  return true;
}

int _find(Uint8List b, String s) {
  for (var i = 0; i + s.length <= b.length; i++) {
    if (_is(b, i, s)) return i;
  }
  return -1;
}

/// Reads the tag at the start of an MP3, and gives the place after it.
int _id3(Uint8List Function(int, int) read, Tags t) {
  final h = read(0, 10), version = h[3];
  int safe(Uint8List b, int i) => (b[i] & 0x7f) << 21 | (b[i + 1] & 0x7f) << 14 | (b[i + 2] & 0x7f) << 7 | (b[i + 3] & 0x7f);
  final end = 10 + safe(h, 6), short = version == 2, head = short ? 6 : 10;
  const names = {'TIT2': 'TITLE', 'TT2': 'TITLE', 'TPE1': 'ARTIST', 'TP1': 'ARTIST', 'TALB': 'ALBUM', 'TAL': 'ALBUM'};
  var at = 10;
  if (!short && h[5] & 0x40 != 0) {
    final x = read(10, 4);
    if (x.length == 4) at += version == 4 ? safe(x, 0) : 4 + ByteData.sublistView(x).getUint32(0);
  }
  for (var i = 0; i < 400 && at + head <= end; i++) {
    final b = read(at, head);
    if (b.length < head || b[0] == 0) break;
    final id = latin1.decode(b.sublist(0, short ? 3 : 4));
    final n = short ? b[3] << 16 | b[4] << 8 | b[5] : (version == 4 ? safe(b, 4) : ByteData.sublistView(b).getUint32(4));
    if (n <= 0 || at + head + n > end) break;
    if (names[id] case final k? when n < 1 << 16) t.put(k, _text(read(at + head, n)));
    at += head + n;
  }
  return end;
}

String _text(Uint8List b) {
  if (b.isEmpty) return '';
  final d = b.sublist(1);
  final s = switch (b[0]) {
    1 || 2 => _utf16(d, big: b[0] == 2),
    3 => utf8.decode(d, allowMalformed: true),
    _ => _old(d),
  };
  return s.split('\x00').where((x) => x.isNotEmpty).firstOrNull ?? '';
}

String _utf16(Uint8List d, {required bool big}) {
  var i = 0;
  if (d.length >= 2 && (d[0] == 0xFE && d[1] == 0xFF || d[0] == 0xFF && d[1] == 0xFE)) {
    big = d[0] == 0xFE;
    i = 2;
  }
  return String.fromCharCodes([for (; i + 1 < d.length; i += 2) big ? d[i] << 8 | d[i + 1] : d[i + 1] << 8 | d[i]]);
}

/// Text from before Unicode. Old Thai programs wrote their own letters here
/// (TIS-620), and newer ones often UTF-8 where the format does not allow it.
String _old(Uint8List d) {
  final n = d.indexOf(0), b = n < 0 ? d : d.sublist(0, n);
  try {
    return utf8.decode(b);
  } on FormatException {
    final high = b.where((c) => c >= 0x80);
    final thai = high.every((c) => c >= 0xA1 && c <= 0xDA || c >= 0xDF && c <= 0xFB) && high.length * 2 > b.length;
    return String.fromCharCodes([for (final c in b) thai && c >= 0xA1 ? c - 0xA0 + 0x0E00 : c]);
  }
}

void _vorbis(Uint8List b, Tags t) {
  final d = ByteData.sublistView(b);
  var at = 0;
  String? next() {
    if (at + 4 > b.length) return null;
    final n = d.getUint32(at, Endian.little);
    at += 4;
    if (n > b.length - at) return null;
    final s = Uint8List.sublistView(b, at, at + n);
    at += n;
    return n > 4096 ? '' : utf8.decode(s, allowMalformed: true);
  }

  if (next() == null || at + 4 > b.length) return;
  final count = d.getUint32(at, Endian.little);
  at += 4;
  for (var i = 0; i < count && i < 1000; i++) {
    final s = next();
    if (s == null) return;
    final e = s.indexOf('=');
    if (e > 0) t.put(s.substring(0, e), s.substring(e + 1));
  }
}

void _mp4(Uint8List Function(int, int) read, int at, int end, Tags t, int depth) {
  const names = {'\u00a9nam': 'TITLE', '\u00a9ART': 'ARTIST', '\u00a9alb': 'ALBUM'};
  for (var i = 0; i < 500 && at + 8 <= end; i++) {
    final b = read(at, 16);
    if (b.length < 8) return;
    final d = ByteData.sublistView(b), id = latin1.decode(b.sublist(4, 8));
    var n = d.getUint32(0), head = 8;
    if (n == 1 && b.length == 16) {
      n = d.getUint64(8);
      head = 16;
    } else if (n == 0) {
      n = end - at;
    }
    if (n < head || at + n > end) return;
    if (const {'moov', 'udta', 'ilst'}.contains(id) && depth < 6) _mp4(read, at + head, at + n, t, depth + 1);
    if (id == 'meta' && depth < 6) _mp4(read, at + head + 4, at + n, t, depth + 1);
    if (names[id] case final k? when n > 24 && n < 1 << 16) t.put(k, utf8.decode(read(at + 24, n - 24), allowMalformed: true));
    at += n;
  }
}
