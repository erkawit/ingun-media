import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../engine.dart';
import '../formats.dart';
import '../i18n.dart';
import '../lists.dart';
import '../native.dart';
import '../state.dart';
import 'home.dart';
import 'live.dart';
import 'theme.dart';

enum Kind { all, music, film }

enum Order { name, folder, newest }

Future<String?> askListName(BuildContext context, [String now = '']) async {
  final n = await askText(context, tr('listName'), text: now, hint: tr('name'), ok: tr('save'));
  return n == null || n.isEmpty ? null : n;
}

/// The menu of a file, wherever it is listed.
List<Widget> fileMenu(BuildContext context, List<String> paths, {VoidCallback? remove, String removeText = ''}) => [
      MenuItemButton(leadingIcon: const Icon(Icons.playlist_play, size: 20), onPressed: () => unawaited(engine.add(paths, next: true)), child: Text(tr('playNext'))),
      MenuItemButton(
          leadingIcon: const Icon(Icons.queue_music, size: 20),
          onPressed: () {
            unawaited(engine.add(paths));
            say(context, tr('added'));
          },
          child: Text(tr('addToQueue'))),
      SubmenuButton(
        leadingIcon: const Icon(Icons.playlist_add, size: 20),
        menuChildren: [
          for (final l in app.lists)
            MenuItemButton(
                onPressed: () {
                  l.paths = {...l.paths, ...paths}.toList();
                  app.touch();
                  say(context, tr('added'));
                },
                child: Text(l.name)),
          MenuItemButton(
            leadingIcon: const Icon(Icons.add, size: 20),
            onPressed: () async {
              final n = await askListName(context);
              if (n == null) return;
              app.lists.add(SavedList(n, [...paths]));
              app.touch();
            },
            child: Text(tr('newList')),
          ),
        ],
        child: Text(tr('addToList')),
      ),
      if (!Platform.isAndroid && paths.length == 1 && !isUrl(paths.single))
        MenuItemButton(leadingIcon: const Icon(Icons.folder_open, size: 20), onPressed: () => unawaited(Native.reveal(paths.single)), child: Text(tr('showInFolder'))),
      if (remove != null) MenuItemButton(leadingIcon: const Icon(Icons.remove_circle_outline, size: 20), onPressed: remove, child: Text(removeText)),
    ];

class FileRow extends StatelessWidget {
  const FileRow({super.key, required this.path, required this.onTap, this.now = false, this.detail, this.menu, this.leading, this.trailing, this.dense = false});
  final String path;
  final VoidCallback onTap;
  final bool now, dense;
  final String? detail;
  final List<Widget>? menu;
  final Widget? leading, trailing;

  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final cs = Theme.of(context).colorScheme, about = app.about[path], audio = isAudioName(path);
    final small = TextStyle(fontSize: 12, color: cs.onSurfaceVariant);
    final lower = detail ?? about?.artist ?? '';
    final anchor = MenuController();
    final row = InkWell(
      onTap: onTap,
      onLongPress: menu == null ? null : () => anchor.open(),
      onSecondaryTapDown: menu == null ? null : (d) => anchor.open(position: d.localPosition),
      child: Container(
        height: dense ? 48 : 54,
        color: now ? cs.primary.withValues(alpha: 0.13) : null,
        padding: const EdgeInsets.only(left: 14, right: 4),
        child: Row(children: [
          leading ??
              Icon(now ? (engine.playing ? Icons.graphic_eq : Icons.pause) : (audio ? Icons.music_note_outlined : Icons.movie_outlined),
                  size: 20, color: now ? cs.primary : (audio ? musicColor : filmColor)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(app.titleOf(path), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, height: 1.3, fontWeight: now ? FontWeight.w600 : null, color: now ? cs.primary : null)),
              if (lower.isNotEmpty) Text(lower, maxLines: 1, overflow: TextOverflow.ellipsis, style: small.copyWith(height: 1.3)),
            ]),
          ),
          if ((about?.ms ?? 0) > 0) Padding(padding: const EdgeInsets.only(left: 8, right: 4), child: Text(clock(Duration(milliseconds: about!.ms)), style: small)),
          ?trailing,
          if (menu != null) IconButton(tooltip: tr('more'), iconSize: 18, color: cs.onSurfaceVariant, onPressed: () => anchor.isOpen ? anchor.close() : anchor.open(), icon: const Icon(Icons.more_vert)),
          if (menu == null && trailing == null) const SizedBox(width: 10),
        ]),
      ),
    );
    return menu == null ? row : MenuAnchor(controller: anchor, menuChildren: menu!, child: row);
  }
}

/// Asks for a name, then shows the new, empty playlist.
Future<void> newList(BuildContext context) async {
  final n = await askListName(context);
  if (n == null) return;
  final l = SavedList(n, []);
  app.lists.add(l);
  app.touch();
  home.go(Place.list, l);
}

class _ListsButton extends StatelessWidget {
  const _ListsButton();
  @override
  Widget build(BuildContext context) => MenuAnchor(
        style: const MenuStyle(maximumSize: WidgetStatePropertyAll(Size(300, 420))),
        menuChildren: [
          for (final l in app.lists)
            MenuItemButton(
              leadingIcon: const Icon(Icons.queue_music, size: 20),
              onPressed: () => home.go(Place.list, l),
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 200), child: Text(l.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ),
          if (app.lists.isNotEmpty) const Divider(),
          MenuItemButton(leadingIcon: const Icon(Icons.add, size: 20), onPressed: () => unawaited(newList(context)), child: Text(tr('newList'))),
        ],
        builder: (_, menu, _) => Tool(Icons.queue_music, tr('lists'), () => menu.isOpen ? menu.close() : menu.open()),
      );
}

class LibraryView extends StatefulWidget {
  const LibraryView({super.key});
  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  // Kept while the person is on another page, so that the way back is short.
  static Kind _kind = Kind.all;
  static Order _order = Order.folder;
  static String _find = '';
  bool? _access;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  Future<void> _check() async {
    final a = await Native.hasMediaAccess();
    if (mounted) setState(() => _access = a);
  }

  // Sorting thousands of names takes a while, and every play or pause redraws.
  (List<MediaFile>, int, String, Kind, Order)? _for;
  List<MediaFile> _found = const [];
  List<MediaFile> _shown() {
    final now = (app.library, app.known, _find, _kind, _order);
    if (now == _for) return _found;
    _for = now;
    return _found = _look();
  }

  List<MediaFile> _look() {
    final words = _find.toLowerCase().split(' ').where((w) => w.isNotEmpty);
    final l = [
      for (final f in app.library)
        if (_kind == Kind.all || (_kind == Kind.music) == f.audio)
          if (words.every((w) => f.path.toLowerCase().contains(w) || app.titleOf(f.path).toLowerCase().contains(w) || (app.about[f.path]?.artist ?? '').toLowerCase().contains(w))) f
    ];
    switch (_order) {
      case Order.name:
        final names = {for (final f in l) f: app.titleOf(f.path)};
        l.sort((a, b) => natural(names[a]!, names[b]!));
      case Order.newest:
        l.sort((a, b) => b.changed.compareTo(a.changed));
      case Order.folder:
        l.sort((a, b) {
          final c = natural(p.dirname(a.path), p.dirname(b.path));
          return c != 0 ? c : natural(p.basename(a.path), p.basename(b.path));
        });
    }
    return l;
  }

  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    final cs = Theme.of(context).colorScheme, l = _shown(), paths = [for (final f in l) f.path];
    final now = engine.current;
    final rows = <Widget Function()>[];
    String? dir;
    for (final (i, f) in l.indexed) {
      final d = p.dirname(f.path);
      if (_order == Order.folder && d != dir) {
        dir = d;
        rows.add(() => _folder(cs, d, paths));
      }
      rows.add(() => FileRow(
            path: f.path,
            now: f.path == now,
            detail: _order == Order.folder ? null : ((app.about[f.path]?.artist ?? '').isNotEmpty ? null : p.basename(d)),
            onTap: () => home.play(paths, at: i),
            menu: fileMenu(context, [f.path]),
          ));
    }
    return Sheet(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
          child: SizedBox(width: double.infinity, child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(
              width: 260,
              child: TextFormField(
                initialValue: _find,
                decoration: InputDecoration(hintText: tr('search'), prefixIcon: const Icon(Icons.search, size: 20), fillColor: cs.surfaceContainerLow),
                onChanged: (v) => setState(() => _find = v),
              ),
            ),
            SegmentedButton<Kind>(
              showSelectedIcon: false,
              segments: [for (final k in Kind.values) ButtonSegment(value: k, label: Text(tr('k_${k.name}')))],
              selected: {_kind},
              onSelectionChanged: (k) => setState(() => _kind = k.first),
            ),
            Row(mainAxisSize: MainAxisSize.min, children: [
              PopupMenuButton<Order>(
                tooltip: tr('sort'),
                icon: const Icon(Icons.sort),
                initialValue: _order,
                onSelected: (o) => setState(() => _order = o),
                itemBuilder: (_) => [for (final o in Order.values) PopupMenuItem(value: o, child: Text(tr('o_${o.name}')))],
              ),
              Tool(Icons.create_new_folder_outlined, tr('addFolder'), () => unawaited(_addFolder())),
              if (app.scanning)
                const Padding(padding: EdgeInsets.all(14), child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)))
              else
                Tool(Icons.refresh, tr('rescan'), () => unawaited(app.scan())),
              // Without the sidebar this is the way to them.
              if (MediaQuery.sizeOf(context).width < sidebarFrom) const _ListsButton(),
              if (paths.isNotEmpty) Tool(Icons.play_circle_outline, tr('playAll'), () => home.play(paths)),
            ]),
          ])),
        ),
        const Divider(),
        Expanded(
          child: _access == false && app.library.isEmpty
              ? _Hint(Icons.lock_open, tr('accessInfo'), tr('allow'), () async {
                  await Native.requestMediaAccess();
                  await _check();
                  await app.scan();
                })
              : l.isEmpty && !app.scanning
                  ? _Hint(Icons.library_music_outlined, tr(app.library.isEmpty ? 'libraryEmpty' : 'nothingFound'), app.library.isEmpty ? tr('addFolder') : null, () => unawaited(_addFolder()))
                  : ListView.builder(key: const PageStorageKey('library'), itemCount: rows.length, itemBuilder: (_, i) => rows[i]()),
        ),
        if (l.isNotEmpty)
          Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text(tr('files', ['${l.length}']), style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
          ),
      ]),
    );
  }

  Widget _folder(ColorScheme cs, String d, List<String> paths) {
    final here = [for (final x in paths) if (p.dirname(x) == d) x];
    return Container(
      height: 40,
      color: cs.surfaceContainerLow,
      padding: const EdgeInsets.only(left: 14, right: 4),
      child: Row(children: [
        const Icon(Icons.folder_rounded, size: 18, color: Color(0xFFE5A93C)),
        const SizedBox(width: 10),
        Expanded(
          child: Tooltip(message: d, child: Text(p.basename(d), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        ),
        Text('${here.length}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        Tool(Icons.play_arrow, tr('playFolder'), () => home.play(here), size: 20),
      ]),
    );
  }

  Future<void> _addFolder() async {
    final d = await Native.pickFolder();
    if (d != null) app.addFolder(d);
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.icon, this.text, this.button, this.press);
  final IconData icon;
  final String text;
  final String? button;
  final VoidCallback press;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(children: [
            Icon(icon, size: 44, color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: TextStyle(height: 1.5, color: cs.onSurfaceVariant)),
            if (button != null) Padding(padding: const EdgeInsets.only(top: 16), child: FilledButton(onPressed: press, child: Text(button!))),
          ]),
        ),
      ),
    );
  }
}

/// What plays next. Drag to reorder.
class QueueView extends StatelessWidget {
  const QueueView({super.key});
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    return ListenableBuilder(
        listenable: Listenable.merge([engine, app]),
        builder: (context, _) {
          final q = [for (final m in engine.queue) Engine.pathOf(m)];
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
              child: Row(children: [
                Expanded(child: Text('${tr('queue')}${q.isEmpty ? '' : '  ${engine.index + 1}/${q.length}'}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600))),
                Tool(Icons.add, tr('addFiles'), () async {
                  final f = await Native.pickFiles({...mediaExt, ...listExt});
                  if (f.isNotEmpty) await engine.add(f);
                }, size: 20),
                Tool(
                    Icons.playlist_add_check,
                    tr('saveQueue'),
                    q.isEmpty
                        ? null
                        : () async {
                            final n = await askListName(context);
                            if (n == null) return;
                            app.lists.add(SavedList(n, q));
                            app.touch();
                          },
                    size: 20),
                Tool(Icons.clear_all, tr('clearQueue'), q.isEmpty ? null : () => unawaited(engine.clear()), size: 20),
              ]),
            ),
            const Divider(),
            Expanded(
              child: q.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('queueEmpty'), textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))))
                  : ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      itemCount: q.length,
                      onReorderItem: (from, to) => unawaited(engine.player.move(from, to > from ? to + 1 : to)),
                      itemBuilder: (_, i) => FileRow(
                        key: ValueKey('$i ${q[i]}'),
                        dense: true,
                        path: q[i],
                        now: i == engine.index,
                        onTap: () => unawaited(i == engine.index ? engine.toggle() : engine.player.jump(i)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(tooltip: tr('remove'), iconSize: 16, visualDensity: VisualDensity.compact, onPressed: () => unawaited(engine.removeAt(i)), icon: const Icon(Icons.close)),
                          ReorderableDragStartListener(
                            index: i,
                            child: MouseRegion(
                                cursor: SystemMouseCursors.grab,
                                child: Padding(padding: const EdgeInsets.all(8), child: Icon(Icons.drag_indicator, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant))),
                          ),
                        ]),
                      ),
                    ),
            ),
          ]);
        },
      );
  }
}

/// A saved list.
class ListPage extends StatelessWidget {
  const ListPage(this.list, {super.key});
  final SavedList list;
  @override
  Widget build(BuildContext context) {
    Live.watch(context);
    return Sheet(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 6, 8),
            child: Row(children: [
              Expanded(child: Text(list.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
              Tool(Icons.play_circle_outline, tr('playAll'), list.paths.isEmpty ? null : () => home.play([...list.paths])),
              Tool(Icons.edit_outlined, tr('rename'), () async {
                final n = await askListName(context, list.name);
                if (n == null) return;
                list.name = n;
                app.touch();
              }),
              Tool(Icons.ios_share, tr('exportList'), () async {
                final to = await Native.saveAs('${list.name}.m3u8');
                if (to == null) return;
                await Native.writeText(to, writeList([for (final x in list.paths) (x, app.titleOf(x), app.about[x]?.ms ?? 0)]));
                if (context.mounted) say(context, tr('saved'));
              }),
              Tool(Icons.delete_outline, tr('deleteList'), () {
                final i = app.lists.indexOf(list);
                app.lists.remove(list);
                app.touch();
                home.go(Place.library);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(tr('listDeleted', [list.name])),
                  action: SnackBarAction(
                      label: tr('undo'),
                      onPressed: () {
                        app.lists.insert(i.clamp(0, app.lists.length), list);
                        app.touch();
                      }),
                ));
              }),
            ]),
          ),
          const Divider(),
          Expanded(
            child: list.paths.isEmpty
                ? _Hint(Icons.playlist_add, tr('listEmpty'), null, () {})
                : ReorderableListView.builder(
                    key: PageStorageKey(list),
                    buildDefaultDragHandles: false,
                    itemCount: list.paths.length,
                    onReorderItem: (from, to) {
                      list.paths.insert(to, list.paths.removeAt(from));
                      app.touch();
                    },
                    itemBuilder: (context, i) => FileRow(
                      key: ValueKey('$i ${list.paths[i]}'),
                      path: list.paths[i],
                      now: list.paths[i] == engine.current,
                      onTap: () => home.play([...list.paths], at: i),
                      menu: fileMenu(context, [list.paths[i]], removeText: tr('remove'), remove: () {
                        list.paths.removeAt(i);
                        app.touch();
                      }),
                      trailing: ReorderableDragStartListener(index: i, child: Icon(Icons.drag_indicator, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ),
                  ),
          ),
        ]),
      );
  }
}
