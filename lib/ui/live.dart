import 'package:material_ui/material_ui.dart';

/// Redraws the widgets that ask for it when the player, the settings or the
/// place in the app changes. Windows and menus lie under it too.
class Live extends InheritedNotifier<Listenable> {
  const Live({super.key, required Listenable super.notifier, required super.child});

  static void watch(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Live>();
}
