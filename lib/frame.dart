import 'dart:async';
import 'dart:ffi';
import 'dart:ui' as ui;

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:media_kit/generated/libmpv/bindings.dart' as c;
// ignore: implementation_imports
import 'package:media_kit/src/player/native/core/native_library.dart';

/// The picture the engine shows now, in its own size and without subtitles, or
/// null when there is none. media_kit has a function for this, but it forgets
/// to end the list of words it hands to the engine, which can end the app.
Future<ui.Image?> takeFrame(int engine) async {
  final got = await compute(_take, (engine, NativeLibrary.path));
  if (got == null) return null;
  final (w, h, pixels) = got;
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(pixels, w, h, ui.PixelFormat.bgra8888, done.complete);
  return done.future;
}

(int, int, Uint8List)? _take((int, String) from) {
  final mpv = c.MPV(DynamicLibrary.open(from.$2));
  return using((a) {
    final words = ['screenshot-raw', 'video'], list = a<Pointer<Utf8>>(words.length + 1);
    for (final (i, w) in words.indexed) {
      list[i] = w.toNativeUtf8(allocator: a);
    }
    list[words.length] = nullptr;
    final result = a<c.mpv_node>();
    if (mpv.mpv_command_ret(Pointer.fromAddress(from.$1), list.cast(), result) < 0) return null;
    try {
      if (result.ref.format != c.mpv_format.MPV_FORMAT_NODE_MAP) return null;
      final map = result.ref.u.list.ref;
      var w = 0, h = 0, stride = 0;
      Uint8List? data;
      for (var i = 0; i < map.num; i++) {
        final v = map.values[i];
        switch (map.keys[i].cast<Utf8>().toDartString()) {
          case 'w':
            w = v.u.int64;
          case 'h':
            h = v.u.int64;
          case 'stride':
            stride = v.u.int64;
          case 'data':
            data = v.u.ba.ref.data.cast<Uint8>().asTypedList(v.u.ba.ref.size);
        }
      }
      if (data == null || w <= 0 || h <= 0 || stride < w * 4 || data.length < stride * (h - 1) + w * 4) return null;
      final out = Uint8List(w * h * 4);
      for (var y = 0; y < h; y++) {
        out.setRange(y * w * 4, (y + 1) * w * 4, data, y * stride);
      }
      // The engine leaves the fourth byte empty.
      for (var i = 3; i < out.length; i += 4) {
        out[i] = 255;
      }
      return (w, h, out);
    } finally {
      mpv.mpv_free_node_contents(result);
    }
  });
}
