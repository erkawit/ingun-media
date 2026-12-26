import 'package:material_ui/material_ui.dart';

import '../state.dart';

/// The colours of the IngUn programs, with the purple of this one's logo.
ThemeData buildTheme(Brightness b) {
  // Anuphan has no Cyrillic, and Russian in two styles would look broken.
  final russian = app.lang == 'ru';
  final dark = b == Brightness.dark;
  final cs = ColorScheme.fromSeed(seedColor: const Color(0xFF7A1FD1), brightness: b).copyWith(
    primary: dark ? const Color(0xFFC99BFF) : const Color(0xFF7A1FD1),
    onPrimary: dark ? const Color(0xFF2A0A4F) : Colors.white,
    surface: dark ? const Color(0xFF18161C) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xFF110F14) : const Color(0xFFF5F3F7),
    surfaceContainer: dark ? const Color(0xFF1E1B23) : const Color(0xFFF5F3F7),
    surfaceContainerHigh: dark ? const Color(0xFF25222B) : Colors.white,
    surfaceContainerHighest: dark ? const Color(0xFF302C37) : const Color(0xFFEAE6EE),
    onSurface: dark ? const Color(0xFFEBE8EE) : const Color(0xFF1C1823),
    onSurfaceVariant: dark ? const Color(0xFFACA6B4) : const Color(0xFF5F5868),
    outlineVariant: dark ? const Color(0xFF2E2A35) : const Color(0xFFE1DCE6),
  );
  final round = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return ThemeData(
    colorScheme: cs,
    fontFamily: russian ? null : 'Anuphan',
    fontFamilyFallback: russian ? const ['Anuphan'] : null,
    brightness: b,
    scaffoldBackgroundColor: cs.surfaceContainerLow,
    splashFactory: NoSplash.splashFactory,
    dividerTheme: DividerThemeData(color: cs.outlineVariant, space: 1, thickness: 1),
    tooltipTheme: const TooltipThemeData(waitDuration: Duration(milliseconds: 500)),
    popupMenuTheme: PopupMenuThemeData(
      color: cs.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: round.copyWith(side: BorderSide(color: cs.outlineVariant)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: cs.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: cs.surfaceContainerHigh, surfaceTintColor: Colors.transparent),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cs.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: cs.primary.withValues(alpha: 0.16),
      height: 64,
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? cs.onPrimary : (dark ? cs.onSurfaceVariant : Colors.white)),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? cs.primary : (dark ? cs.surfaceContainerHighest : const Color(0xFFCBC4D2))),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      activeTrackColor: cs.primary,
      inactiveTrackColor: cs.surfaceContainerHighest,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    segmentedButtonTheme: SegmentedButtonThemeData(style: SegmentedButton.styleFrom(shape: round, side: BorderSide(color: cs.outlineVariant), selectedBackgroundColor: cs.primary.withValues(alpha: 0.16), selectedForegroundColor: cs.primary, visualDensity: VisualDensity.compact)),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: round, minimumSize: const Size(0, 44))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: round, minimumSize: const Size(0, 44), side: BorderSide(color: cs.outlineVariant))),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: cs.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: cs.outlineVariant)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: cs.outlineVariant)),
    ),
  );
}

const musicColor = Color(0xFFD9577E), filmColor = Color(0xFFB45BC4);

String clock(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

/// A white (or near-black) sheet with a hairline around it, as in all IngUn programs.
class Sheet extends StatelessWidget {
  const Sheet({super.key, required this.child, this.color});
  final Widget child;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: cs.outlineVariant)),
      decoration: BoxDecoration(color: color ?? cs.surface, borderRadius: BorderRadius.circular(10)),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class Tool extends StatelessWidget {
  const Tool(this.icon, this.tip, this.press, {super.key, this.on = false, this.size = 22, this.color});
  final IconData icon;
  final String tip;
  final VoidCallback? press;
  final bool on;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tip,
        iconSize: size,
        isSelected: on,
        color: on ? Theme.of(context).colorScheme.primary : color,
        onPressed: press,
        icon: Icon(icon),
      );
}

void say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..clearSnackBars()
  ..showSnackBar(SnackBar(content: Text(text), width: MediaQuery.sizeOf(context).width > 560 ? 420 : null, duration: const Duration(seconds: 3)));

Future<String?> askText(BuildContext context, String title, {String text = '', String hint = '', required String ok}) {
  final field = TextEditingController(text: text)..selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  return showDialog<String>(
    context: context,
    builder: (context) {
      void done() => Navigator.pop(context, field.text.trim());
      return AlertDialog(
        title: Text(title),
        content: SizedBox(width: 420, child: TextField(controller: field, autofocus: true, decoration: InputDecoration(hintText: hint), onSubmitted: (_) => done())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
          FilledButton(onPressed: done, child: Text(ok)),
        ],
      );
    },
  );
}
