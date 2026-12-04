// Settings: language, look and accent colour; the engine server
// (Android); engines added by hand (desktop); storage, the catalogue and
// what this app is.

import 'dart:io';

import 'package:flutter/material.dart';

import '../engine_protocol.dart';
import '../host.dart';
import '../prefs.dart';
import '../store.dart';
import 'model.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.model});

  final EnginesModel model;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final prefs = Prefs.instance;
    final store = model.store;
    final catalog = model.catalog;
    final custom = store.customEngines();
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageTitle(
                    s.navSettings,
                    padding: const EdgeInsets.fromLTRB(0, 22, 0, 14),
                  ),
                  SectionTitle(
                    s.appearance,
                    icon: Icons.palette_outlined,
                    top: 4,
                  ),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.translate_rounded,
                            color: p.accent,
                          ),
                          title: Text(s.languageLabel),
                          trailing: DropdownButton<String>(
                            value: prefs.language,
                            underline: const SizedBox(),
                            borderRadius: BorderRadius.circular(12),
                            items: [
                              DropdownMenuItem(
                                value: 'system',
                                child: Text(s.systemLanguage),
                              ),
                              for (final l in S.languages.entries)
                                DropdownMenuItem(
                                  value: l.key,
                                  child: Text(l.value),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) prefs.setLanguage(v);
                            },
                          ),
                        ),
                        Divider(height: 1, color: p.border),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.themeLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: p.text,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<String>(
                                  showSelectedIcon: false,
                                  segments: [
                                    ButtonSegment(
                                      value: 'system',
                                      icon: const Icon(
                                        Icons.brightness_auto_rounded,
                                      ),
                                      label: Text(s.themeName('system')),
                                    ),
                                    ButtonSegment(
                                      value: 'dark',
                                      icon: const Icon(Icons.dark_mode_rounded),
                                      label: Text(s.themeName('dark')),
                                    ),
                                    ButtonSegment(
                                      value: 'light',
                                      icon: const Icon(
                                        Icons.light_mode_rounded,
                                      ),
                                      label: Text(s.themeName('light')),
                                    ),
                                  ],
                                  selected: {prefs.theme},
                                  onSelectionChanged: (v) =>
                                      prefs.setTheme(v.first),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                s.accentLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: p.text,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  for (final a in Prefs.accents.keys)
                                    _Swatch(
                                      colour: accentColour(
                                        a,
                                        Theme.of(context).brightness,
                                      ),
                                      label: s.accentName(a),
                                      selected: prefs.accent == a,
                                      onTap: () => prefs.setAccent(a),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (EngineHost.supported) ...[
                    SectionTitle(s.engineServer, icon: Icons.dns_outlined),
                    Panel(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: Pulse(
                              colour: model.hostOn ? p.good : p.muted,
                              active: model.hostOn,
                            ),
                            title: Text(
                              model.hostOn ? s.serverOn : s.serverOff,
                            ),
                            subtitle: Text('127.0.0.1:$hostPort'),
                            value: model.hostOn,
                            onChanged: model.setHost,
                          ),
                          Divider(height: 1, color: p.border),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.atOpening,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: p.text,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: SegmentedButton<String>(
                                    showSelectedIcon: false,
                                    segments: [
                                      for (final c in const [
                                        'ask',
                                        'start',
                                        'off',
                                      ])
                                        ButtonSegment(
                                          value: c,
                                          label: Text(s.choiceName(c)),
                                        ),
                                    ],
                                    selected: {store.serverChoice},
                                    onSelectionChanged: (v) =>
                                        model.setServerChoice(v.first),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  s.serverIdleNote,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: p.muted,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SectionTitle(s.ownEngines, icon: Icons.add_box_outlined),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                          child: Text(
                            Platform.isAndroid
                                ? s.ownEnginesAndroid
                                : s.ownEnginesHint,
                            style: TextStyle(color: p.muted, height: 1.45),
                          ),
                        ),
                        for (final e in custom)
                          ListTile(
                            leading: EngineMonogram(e, size: 38),
                            title: Text(e.name),
                            subtitle: Text(
                              e.customPath,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: monoStyle.copyWith(
                                fontSize: 11.5,
                                color: p.muted,
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: s.remove,
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: p.bad,
                              ),
                              onPressed: () => model.remove(e),
                            ),
                          ),
                        if (!Platform.isAndroid)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FilledButton.tonalIcon(
                                onPressed: catalog == null
                                    ? null
                                    : () => showDialog<void>(
                                        context: context,
                                        builder: (_) =>
                                            AddEngineDialog(model: model),
                                      ),
                                icon: const Icon(Icons.add_rounded),
                                label: Text(s.addEngine),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SectionTitle(s.storage, icon: Icons.folder_outlined),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.folder_rounded, color: p.accent),
                          title: Text(s.appFolder),
                          subtitle: Text(
                            store.root.path,
                            style: monoStyle.copyWith(
                              fontSize: 11.5,
                              color: p.muted,
                            ),
                          ),
                          trailing: Platform.isAndroid
                              ? null
                              : IconButton(
                                  tooltip: s.openFolder,
                                  icon: const Icon(Icons.open_in_new_rounded),
                                  onPressed: () =>
                                      EnginesModel.openFolder(store.root.path),
                                ),
                          onTap: () => copyText(context, store.root.path),
                        ),
                        Divider(height: 1, color: p.border),
                        ListTile(
                          leading: Icon(
                            Icons.data_usage_rounded,
                            color: p.accent,
                          ),
                          title: Text(s.usedSpace),
                          trailing: Text(
                            catalog == null
                                ? '–'
                                : formatBytes(store.usedBytes(catalog)),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: p.text,
                            ),
                          ),
                        ),
                        Divider(height: 1, color: p.border),
                        ListTile(
                          leading: Icon(
                            Icons.description_outlined,
                            color: p.accent,
                          ),
                          title: const Text('registry.json'),
                          subtitle: Text(s.registryNote),
                          onTap: () =>
                              copyText(context, store.registryFile.path),
                        ),
                      ],
                    ),
                  ),
                  SectionTitle(s.catalogue, icon: Icons.inventory_2_outlined),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.sync_rounded, color: p.accent),
                          title: Text(s.refresh),
                          subtitle: Text(
                            catalog == null
                                ? ''
                                : s.catalogueVersion(
                                    catalog.version,
                                    catalog.engines.length,
                                  ),
                          ),
                          trailing: model.refreshing
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: p.accent,
                                  ),
                                )
                              : null,
                          onTap: model.refreshing ? null : model.refresh,
                        ),
                        if (catalog != null &&
                            store.updatable(catalog).isNotEmpty) ...[
                          Divider(height: 1, color: p.border),
                          ListTile(
                            leading: Icon(
                              Icons.system_update_alt_rounded,
                              color: p.accent,
                            ),
                            title: Text(s.updateAll),
                            subtitle: Text(
                              s.updatesWaiting(store.updatable(catalog).length),
                            ),
                            onTap: model.updateAll,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SectionTitle(s.about, icon: Icons.info_outline_rounded),
                  Panel(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/icon.png',
                            width: 56,
                            height: 56,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BoardCraft Engines $appVersion',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: p.text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.aboutBody,
                                style: TextStyle(color: p.muted, height: 1.45),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.code_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('GitHub'),
                                    onPressed: () => copyText(
                                      context,
                                      'https://github.com/bayramkotan/boardcraft-engines',
                                    ),
                                  ),
                                  const Chip(label: Text('GPL-3.0')),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.colour,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color colour;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? p.text : Colors.transparent,
              width: 2,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
            child: selected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : null,
          ),
        ),
      ),
    );
  }
}

/// Adds a program from this computer as an engine.
class AddEngineDialog extends StatefulWidget {
  const AddEngineDialog({super.key, required this.model});

  final EnginesModel model;

  @override
  State<AddEngineDialog> createState() => _AddEngineDialogState();
}

class _AddEngineDialogState extends State<AddEngineDialog> {
  final _name = TextEditingController();
  final _path = TextEditingController();
  final _args = TextEditingController();
  String _protocol = 'uci';
  final Set<String> _games = {'chess'};
  String? _status;
  bool _ok = false;
  bool _checking = false;

  static const _protocolGames = {
    'uci': [
      'chess',
      'xiangqi',
      'shatranj',
      'mangala',
      'morris',
      'hnefatafl',
      'alquerque',
      'fanorona',
      'foxgeese',
      'konane',
      'gomoku',
    ],
    'usi': ['shogi'],
    'ucci': ['xiangqi'],
    'gtp': ['go'],
    'hub': ['intl-draughts'],
  };

  @override
  void dispose() {
    _name.dispose();
    _path.dispose();
    _args.dispose();
    super.dispose();
  }

  List<String> get _argList => _args.text
      .trim()
      .split(RegExp(r'\s+'))
      .where((a) => a.isNotEmpty)
      .toList();

  Future<void> _check() async {
    final s = S.instance;
    final path = _path.text.trim();
    if (!File(path).existsSync()) {
      setState(() {
        _status = s.noSuchFile;
        _ok = false;
      });
      return;
    }
    setState(() => _checking = true);
    try {
      final family = _protocol;
      final proto = EngineStore.protocolFor(family, _games.first);
      final info = await EngineInfo.read(
        path,
        _argList,
        proto,
        workingDirectory: File(path).parent.path,
      ).timeout(const Duration(seconds: 20));
      if (!mounted) return;
      setState(() {
        _ok = true;
        _status = s.answered(info.name.isEmpty ? path : info.name);
        if (_name.text.trim().isEmpty && info.name.isNotEmpty) {
          _name.text = info.name;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _ok = false;
        _status = s.failed('$e');
      });
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _add() async {
    await widget.model.addCustom(
      name: _name.text.trim().isEmpty ? 'Engine' : _name.text.trim(),
      path: _path.text.trim(),
      protocol: _protocol,
      games: _games.toList(),
      args: _argList,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final games = _protocolGames[_protocol]!;
    InputDecoration deco(String label, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
    return AlertDialog(
      title: Text(s.addEngine),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _path,
                style: monoStyle.copyWith(color: p.text),
                decoration: deco(
                  s.connectProgram,
                  hint: Platform.isWindows
                      ? r'C:\engines\stockfish.exe'
                      : '/usr/local/bin/stockfish',
                ),
                onChanged: (_) => setState(() => _ok = false),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _args,
                style: monoStyle.copyWith(color: p.text),
                decoration: deco(s.arguments, hint: s.optionalLabel),
              ),
              const SizedBox(height: 12),
              TextField(controller: _name, decoration: deco(s.nameLabel)),
              const SizedBox(height: 14),
              Text(
                s.protocolLabel,
                style: TextStyle(fontWeight: FontWeight.w700, color: p.text),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final pr in _protocolGames.keys)
                    ChoiceChip(
                      label: Text(protocolFamily(pr)),
                      selected: _protocol == pr,
                      onSelected: (_) => setState(() {
                        _protocol = pr;
                        _games
                          ..clear()
                          ..add(_protocolGames[pr]!.first);
                        _ok = false;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                s.gamesLabel,
                style: TextStyle(fontWeight: FontWeight.w700, color: p.text),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final g in games)
                    FilterChip(
                      label: Text(s.game(g)),
                      selected: _games.contains(g),
                      onSelected: (v) => setState(() {
                        if (v) {
                          _games.add(g);
                        } else if (_games.length > 1) {
                          _games.remove(g);
                        }
                      }),
                    ),
                ],
              ),
              if (_status != null) ...[
                const SizedBox(height: 12),
                Text(_status!, style: TextStyle(color: _ok ? p.good : p.bad)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        OutlinedButton(
          onPressed: _checking ? null : _check,
          child: Text(_checking ? '…' : s.test),
        ),
        FilledButton(onPressed: _ok ? _add : null, child: Text(s.addEngine)),
      ],
    );
  }
}
