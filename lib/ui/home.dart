import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../engine.dart';
import '../formats.dart';
import '../i18n.dart';
import '../native.dart';
import '../state.dart';
import '../updates.dart';
import 'equalizer.dart';
import 'library.dart';
import 'player.dart';
import 'settings.dart';
import 'live.dart';
import 'theme.dart';
import 'update.dart';

enum Place { player, library, equalizer, settings, list }

/// Where the person is, and how the film is shown.
class Home extends ChangeNotifier {
  Place place = Place.player;
  SavedList? list;
  bool full = false, onTop = false, fill = false;
  double? ratio;

  // The page a file was started from. Android's back goes there again.
  (Place, SavedList?)? _from;
  bool get canGoBack => place != Place.player || _from != null;

  void go(Place p, [SavedList? l]) {
    _from = null;
    place = p;
    list = l;
    notifyListeners();
  }

  /// Plays files of the library or of a list, and shows them right away.
  void play(List<String> paths, {int at = 0}) {
    final from = (place, list);
    go(Place.player);
    if (from.$1 != Place.player) _from = from;
    unawaited(engine.open(paths, at: at));
  }

  void back() {
    final from = _from;
    if (place != Place.player || from == null) return go(Place.player);
    final (p, l) = from;
    l != null && !app.lists.contains(l) ? go(Place.library) : go(p, l);
  }

  Future<void> setFull(bool on) async {
    if (full == on) return;
    full = on;
    if (on) place = Place.player;
    notifyListeners();
    if (Platform.isAndroid) {
      final s = engine.player.state;
      final lying = engine.isVideo == true && (s.width ?? 16) > (s.height ?? 9);
      await SystemChrome.setPreferredOrientations(on && lying ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight] : []);
    }
    await Native.fullscreen(on);
  }

  void setOnTop(bool on) {
    onTop = on;
    unawaited(Native.onTop(on));
    notifyListeners();
  }

  void setShape(double? r, bool f) {
    ratio = r;
    fill = f;
    notifyListeners();
  }
}

final home = Home();

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final _focus = FocusNode();
  final _subs = <StreamSubscription<void>>[];
  bool _wasPlaying = false;
  final _asked = <String>[];
  Timer? _askedDone;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subs.addAll([
      Native.openRequests.stream.listen((p) {
        // Several files picked at once arrive one by one.
        _asked.addAll(p);
        _askedDone?.cancel();
        _askedDone = Timer(const Duration(milliseconds: 300), () {
          final all = [..._asked];
          _asked.clear();
          home.go(Place.player);
          unawaited(engine.openOutside(all));
        });
      }),
      Native.drops.listen((p) {
        final subs = p.length == 1 && engine.isVideo == true && _isSub(p.single);
        if (subs) return unawaited(engine.player.setSubtitleTrack(subtitleFrom(p.single)));
        if (home.place != Place.library) home.go(Place.player);
        unawaited(engine.openOutside(p));
      }),
      Native.fullscreenNow.stream.listen((on) => unawaited(home.setFull(on))),
      engine.errors.stream.listen((_) {
        // In a longer queue the next one plays on.
        if (engine.queue.length == 1) {
          app.recent.remove(engine.current);
          unawaited(engine.clear());
        }
        if (mounted) say(context, tr('cannotOpen'));
      }),
    ]);
    unawaited(app.scan());
  }

  static bool _isSub(String p) => subExt.contains(extOf(p));

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused || s == AppLifecycleState.detached) app.save();
    if (!Platform.isAndroid || engine.isVideo != true || app.videoInBackground) return;
    // Music goes on in the background; a film nobody sees waits.
    if (s == AppLifecycleState.paused) {
      _wasPlaying = engine.playing;
      unawaited(engine.player.pause());
    } else if (s == AppLifecycleState.resumed && _wasPlaying) {
      _wasPlaying = false;
      unawaited(engine.player.play());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _askedDone?.cancel();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    // Someone is typing.
    if (FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance, k = e.logicalKey;
    final cmd = Platform.isMacOS ? keys.isMetaPressed : keys.isControlPressed;
    if (cmd) {
      if (k == LogicalKeyboardKey.keyO) {
        unawaited(keys.isShiftPressed ? openFolder() : openFiles());
      } else if (k == LogicalKeyboardKey.keyU) {
        unawaited(openLink(context));
      } else if (k == LogicalKeyboardKey.keyE) {
        home.go(Place.equalizer);
      } else if (k == LogicalKeyboardKey.keyL) {
        home.go(Place.library);
      } else if (k == LogicalKeyboardKey.comma) {
        home.go(Place.settings);
      } else {
        return KeyEventResult.ignored;
      }
      return KeyEventResult.handled;
    }
    if (keys.isAltPressed) return KeyEventResult.ignored;
    // On a button or a list, the arrows and the space bar belong to it.
    final inControl = FocusManager.instance.primaryFocus != _focus;
    final again = e is KeyRepeatEvent;
    VoidCallback? f = switch (k) {
      LogicalKeyboardKey.space when !inControl && !again => () => unawaited(engine.toggle()),
      LogicalKeyboardKey.keyK when !again => () => unawaited(engine.toggle()),
      LogicalKeyboardKey.arrowLeft when !inControl => () => unawaited(engine.seekBy(keys.isShiftPressed ? -60 : -5)),
      LogicalKeyboardKey.arrowRight when !inControl => () => unawaited(engine.seekBy(keys.isShiftPressed ? 60 : 5)),
      LogicalKeyboardKey.arrowUp when !inControl => () => engine.setVolume(app.volume + 5),
      LogicalKeyboardKey.arrowDown when !inControl => () => engine.setVolume(app.volume - 5),
      LogicalKeyboardKey.keyN when !again => () => unawaited(engine.next()),
      LogicalKeyboardKey.keyP when !again => () => unawaited(engine.previous()),
      LogicalKeyboardKey.keyM when !again => engine.toggleMute,
      LogicalKeyboardKey.keyF when !again => () => unawaited(home.setFull(!home.full)),
      LogicalKeyboardKey.f11 when !again => () => unawaited(home.setFull(!home.full)),
      LogicalKeyboardKey.escape when home.full => () => unawaited(home.setFull(false)),
      LogicalKeyboardKey.escape when home.place != Place.player => () => home.go(Place.player),
      LogicalKeyboardKey.keyL when !again => engine.markLoop,
      LogicalKeyboardKey.keyT when !again => () => home.setOnTop(!home.onTop),
      LogicalKeyboardKey.keyI when !again => () => unawaited(showDetails(context)),
      LogicalKeyboardKey.keyS when !again && engine.isVideo == true => () async {
          final to = await engine.snapshot();
          if (mounted) say(context, to == null ? tr('snapshotFailed') : tr('snapshotSaved', [to]));
        },
      LogicalKeyboardKey.bracketLeft => () => engine.setSpeed(engine.speed - 0.05),
      LogicalKeyboardKey.bracketRight => () => engine.setSpeed(engine.speed + 0.05),
      LogicalKeyboardKey.backspace => () => engine.setSpeed(1),
      LogicalKeyboardKey.comma when engine.isVideo == true => () => engine.step(false),
      LogicalKeyboardKey.period when engine.isVideo == true => () => engine.step(true),
      _ => null,
    };
    if (f == null) return KeyEventResult.ignored;
    f();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([app, engine, home, updates, Native.hovering, Native.small]),
        builder: (context, _) {
          final size = MediaQuery.sizeOf(context);
          final film = engine.isVideo == true && engine.hasMedia;
          final bare = home.full || Native.small.value || size.height < 260 || (film && Platform.isAndroid && size.height < 480 && size.width > size.height && home.place == Place.player);
          final wide = size.width >= sidebarFrom;
          final body = bare
              ? ColoredBox(color: film ? Colors.black : Theme.of(context).colorScheme.surface, child: film ? const Stage(bare: true) : _fullMusic())
              : (wide ? _wide(context, size) : _narrow(context));
          return PopScope(
            canPop: !home.full && !home.canGoBack,
            onPopInvokedWithResult: (did, _) {
              if (did) return;
              if (home.full) {
                unawaited(home.setFull(false));
              } else {
                home.back();
              }
            },
            child: Focus(
              focusNode: _focus,
              autofocus: true,
              onKeyEvent: _key,
              child: AnnotatedRegion<SystemUiOverlayStyle>(value: _bars(context, bare), child: Scaffold(
                bottomNavigationBar: bare || wide ? null : _bottom(),
                body: Stack(children: [
                  bare ? body : SafeArea(bottom: wide, child: body),
                  if (Native.hovering.value) const _DropHint(),
                ]),
              )),
            ),
          );
        },
      );

  /// The phone's own bars take the colours of the app.
  SystemUiOverlayStyle _bars(BuildContext context, bool bare) {
    final dark = Theme.of(context).brightness == Brightness.dark || (bare && engine.isVideo == true);
    final icons = dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }

  Widget _fullMusic() => const Column(children: [
        Expanded(child: Stage(bare: true)),
        Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 12), child: Transport(over: true)),
      ]);

  Widget _place(BuildContext context) => switch (home.place) {
        Place.player => Sheet(color: engine.isVideo == true && engine.hasMedia ? Colors.black : null, child: const Stage()),
        Place.library => const LibraryView(),
        Place.equalizer => const EqualizerView(),
        Place.settings => const SettingsView(),
        Place.list => ListPage(home.list!, key: ObjectKey(home.list)),
      };

  Widget _wide(BuildContext context, Size size) => Column(children: [
        Expanded(
          child: Row(children: [
            if (app.sidebar || home.place != Place.player) const SizedBox(width: 216, child: Sidebar()) else const _Rail(),
            Expanded(child: Padding(padding: const EdgeInsets.only(top: 8, right: 8), child: _place(context))),
            if (app.showQueue && queueFits(context))
              const SizedBox(width: 300, child: Padding(padding: EdgeInsets.only(top: 8, right: 8), child: Sheet(child: QueueView()))),
          ]),
        ),
        const Padding(padding: EdgeInsets.fromLTRB(12, 2, 12, 8), child: Transport()),
      ]);

  Widget _narrow(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
        child: Column(children: [
          Expanded(child: _place(context)),
          if (home.place == Place.player)
            const Padding(padding: EdgeInsets.fromLTRB(6, 4, 6, 4), child: Transport())
          else if (engine.hasMedia)
            const _Mini(),
        ]),
      );

  Widget _bottom() => NavigationBar(
        selectedIndex: home.place == Place.list ? 1 : home.place.index,
        onDestinationSelected: (i) => home.go(Place.values[i]),
        destinations: [for (final (p, icon, on, key) in _places) NavigationDestination(key: ValueKey(p), icon: Badge(isLabelVisible: p == Place.settings && updateLabel() != null, smallSize: 8, child: Icon(icon)), selectedIcon: Icon(on), label: tr(key))],
      );
}

/// Windows at least this wide have the sidebar.
const sidebarFrom = 820.0;

/// Whether the queue has room at the right. Where it has none, it opens over the page.
bool queueFits(BuildContext context) => MediaQuery.sizeOf(context).width >= 1040 && home.place != Place.settings;

const _places = [
  (Place.player, Icons.play_circle_outline, Icons.play_circle, 'nowPlaying'),
  (Place.library, Icons.library_music_outlined, Icons.library_music, 'library'),
  (Place.equalizer, Icons.equalizer, Icons.equalizer, 'equalizer'),
  (Place.settings, Icons.settings_outlined, Icons.settings, 'settings'),
];

/// What plays, on a phone, while something else is on screen.
class _Mini extends StatelessWidget {
  const _Mini();
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final x = engine.current;
    if (x == null) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Sheet(
        child: InkWell(
          onTap: () => home.go(Place.player),
          child: Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Row(children: [
              Expanded(child: Text(app.titleOf(x), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
              Tool(engine.playing ? Icons.pause : Icons.play_arrow, tr(engine.playing ? 'pause' : 'play'), () => unawaited(engine.toggle()), size: 26),
              Tool(Icons.skip_next, tr('next'), () => unawaited(engine.next())),
            ]),
          ),
        ),
      ),
    );
  }
}

void showQueueSheet(BuildContext context) => unawaited(showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const FractionallySizedBox(heightFactor: 0.75, child: Material(type: MaterialType.transparency, child: SafeArea(child: QueueView()))),
    ));

class _Rail extends StatelessWidget {
  const _Rail();
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    return SizedBox(
        width: 56,
        child: Column(children: [
          const SizedBox(height: 8),
          Tool(Icons.menu, tr('showSidebar'), () {
            app.sidebar = true;
            app.touch();
          }),
          for (final (p, icon, _, key) in _places) Tool(icon, tr(key), () => home.go(p), on: home.place == p),
          if (updateLabel() case final text?) Tool(Icons.system_update_alt, text, () => unawaited(showUpdate(context)), on: true),
        ]),
      );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final cs = Theme.of(context).colorScheme;
    Widget row(IconData i, String text, bool on, VoidCallback f, {Widget? end}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
          child: Material(
            color: on ? cs.primary.withValues(alpha: 0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: f,
              child: SizedBox(
                height: 38,
                child: Row(children: [
                  const SizedBox(width: 10),
                  Icon(i, size: 20, color: on ? cs.primary : cs.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: on ? FontWeight.w600 : null))),
                  ?end,
                ]),
              ),
            ),
          ),
        );
    Widget head(String t, [Widget? end]) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 6, 2),
          child: SizedBox(
              height: 32, child: Row(children: [Expanded(child: Text(t, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant))), ?end])),
        );
    return Column(children: [
      Container(
        height: 56,
        padding: const EdgeInsets.fromLTRB(16, 4, 6, 0),
        child: Row(children: [
          Image.asset('assets/icon.png', width: 30, height: 30, filterQuality: FilterQuality.medium),
          const SizedBox(width: 10),
          const Expanded(child: Text('IngUn Media', maxLines: 1, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          if (home.place == Place.player)
            Tool(Icons.menu_open, tr('hideSidebar'), () {
              app.sidebar = false;
              app.touch();
            }, size: 20),
        ]),
      ),
      Expanded(
        child: ListView(padding: EdgeInsets.zero, children: [
          for (final (p, icon, on, key) in _places.take(3))
            row(home.place == p ? on : icon, tr(key), home.place == p, () => home.go(p),
                end: p == Place.equalizer && app.sound.on ? Padding(padding: const EdgeInsets.only(right: 12), child: Icon(Icons.circle, size: 8, color: cs.primary)) : null),
          head(tr('open')),
          row(Icons.folder_open, tr('openFiles'), false, () => unawaited(openFiles())),
          row(Icons.drive_folder_upload_outlined, tr('openFolder'), false, () => unawaited(openFolder())),
          row(Icons.link, tr('openUrl'), false, () => unawaited(openLink(context))),
          head(
              tr('lists'),
              Tool(Icons.add, tr('newList'), () => unawaited(newList(context)), size: 18)),
          for (final l in app.lists) row(Icons.queue_music, l.name, home.place == Place.list && home.list == l, () => home.go(Place.list, l)),
        ]),
      ),
      const Divider(),
      const SizedBox(height: 4),
      if (updateLabel() case final text?) row(Icons.system_update_alt, text, true, () => unawaited(showUpdate(context))),
      row(Icons.settings_outlined, tr('settings'), home.place == Place.settings, () => home.go(Place.settings)),
      const SizedBox(height: 4),
    ]);
  }
}

class _DropHint extends StatelessWidget {
  const _DropHint();
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: cs.surface.withValues(alpha: 0.88), border: Border.all(color: cs.primary, width: 2.5), borderRadius: BorderRadius.circular(14)),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.file_download_outlined, size: 52, color: cs.primary),
              const SizedBox(height: 8),
              Text(tr('dropHere'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ),
    );
  }
}
