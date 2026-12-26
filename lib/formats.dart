/// File names the library and the file window show. The engine looks at the
/// contents, so a file with any other name can be opened as well.
const videoExt = {
  '3g2', '3gp', 'amv', 'asf', 'avi', 'bik', 'divx', 'drc', 'dv', 'evo', 'f4v', 'flv', 'gxf', 'h264', 'hevc', 'ivf', 'm1v', 'm2t', 'm2ts', 'm2v', 'm4v', //
  'mkv', 'mov', 'mp2v', 'mp4', 'mpe', 'mpeg', 'mpg', 'mpv', 'mts', 'mxf', 'nsv', 'nut', 'ogm', 'ogv', 'ps', 'qt', 'rm', 'rmvb', 'smk', 'tod', 'tp', 'trp', 'ts', 'vob',
  'vro', 'webm', 'wmv', 'wtv', 'y4m',
};
const audioExt = {
  '8svx', 'aa3', 'aac', 'ac3', 'adts', 'aif', 'aifc', 'aiff', 'alac', 'amr', 'ape', 'at3', 'au', 'awb', 'caf', 'dff', 'dsf', 'dts', 'dtshd', 'eac3', 'ec3', 'flac', 'gsm', //
  'iff', 'm4a', 'm4b', 'm4r', 'mka', 'mlp', 'mp1', 'mp2', 'mp3', 'mpa', 'mpc', 'mpga', 'oga', 'ogg', 'oma', 'omg', 'opus', 'ra', 'ram', 'shn', 'snd', 'spx', 'tak', 'thd', 'tta', 'voc', 'vqf',
  'w64', 'wav', 'weba', 'wma', 'wv', 'xa',
};
const listExt = {'m3u', 'm3u8', 'pls'};
const subExt = {'srt', 'ass', 'ssa', 'vtt', 'sub', 'smi', 'sup', 'idx'};

final mediaExt = {...videoExt, ...audioExt};

String extOf(String path) {
  final name = path.substring(path.lastIndexOf(RegExp(r'[/\\]')) + 1), dot = name.lastIndexOf('.');
  return dot < 1 ? '' : name.substring(dot + 1).toLowerCase();
}

/// Addresses the engine may open. It knows others that build pictures or read
/// devices, which no list or link has any business with. Android hands over
/// files as content://.
bool isUrl(String s) => RegExp(r'^(https?|rtsps?|rtmps?|rtmpe|rtp|udp|srt|mms|mmsh|ftp|content)://', caseSensitive: false).hasMatch(s);
bool _otherScheme(String s) => RegExp(r'^[a-z][a-z0-9+.\-]+:(//|\?)', caseSensitive: false).hasMatch(s) && !isUrl(s) && !s.toLowerCase().startsWith('file://');

/// Whether something that came from outside may go to the engine.
bool mayOpen(String s) => s.isNotEmpty && !_otherScheme(s) && !s.contains('\u0000');
bool isAudioName(String path) => audioExt.contains(extOf(path));
