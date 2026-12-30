// Settings: language, look and accent colour; the engine server
// (Android); engines added by hand (desktop); storage, the catalogue and
// what this app is.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine_protocol.dart';
import '../host.dart';
import '../prefs.dart';
import '../store.dart';
import 'model.dart';
import 'palette.dart';
import 'sites_page.dart';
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
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 22, 0, 14),
                  ),
                  SectionTitle(s.appearance, top: 4, gold: true),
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
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            12,
                            16,
                            12,
                          ),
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
                                child: _ChoiceTiles(
                                  choices: [
                                    for (final (id, icon) in const [
                                      ('system', Icons.brightness_auto_rounded),
                                      ('dark', Icons.dark_mode_rounded),
                                      ('light', Icons.light_mode_rounded),
                                      ('black', Icons.contrast_rounded),
                                    ])
                                      (id, icon, s.themeName(id)),
                                  ],
                                  selected: prefs.theme,
                                  onSelect: prefs.setTheme,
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
                              const SizedBox(height: 16),
                              _Label(s.textSize),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<String>(
                                  showSelectedIcon: false,
                                  segments: [
                                    for (final id in Prefs.textScales.keys)
                                      ButtonSegment(
                                        value: id,
                                        label: Text(
                                          'Aa',
                                          style: TextStyle(
                                            fontSize:
                                                14 * Prefs.textScales[id]!,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        tooltip: s.textSizeName(id),
                                      ),
                                  ],
                                  selected: {prefs.textScale},
                                  onSelectionChanged: (v) =>
                                      prefs.set((x) => x.textScale = v.first),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _Label(s.densityLabel),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: _ChoiceTiles(
                                  choices: [
                                    for (final (id, icon) in const [
                                      (
                                        'comfortable',
                                        Icons.view_agenda_outlined,
                                      ),
                                      ('compact', Icons.view_headline_rounded),
                                    ])
                                      (id, icon, s.densityName(id)),
                                  ],
                                  selected: prefs.density,
                                  onSelect: (v) =>
                                      prefs.set((x) => x.density = v),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SectionTitle(s.behaviour, gold: true),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: Icon(
                            Icons.cloud_sync_outlined,
                            color: p.accent,
                          ),
                          title: Text(s.catalogAtStart),
                          subtitle: Text(s.catalogAtStartSub),
                          value: prefs.catalogAtStart,
                          onChanged: (v) =>
                              prefs.set((x) => x.catalogAtStart = v),
                        ),
                        Divider(height: 1, color: p.border),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.lock_outline_rounded,
                            color: p.accent,
                          ),
                          title: Text(s.showClosed),
                          subtitle: Text(s.showClosedSub),
                          value: prefs.showClosed,
                          onChanged: (v) {
                            prefs.set((x) => x.showClosed = v);
                            model.saveRegistry();
                          },
                        ),
                      ],
                    ),
                  ),
                  SectionTitle(s.engineDefaults, gold: true),
                  Panel(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      12,
                      16,
                      12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.engineDefaultsSub,
                          style: TextStyle(
                            color: p.muted,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _NumberChoice(
                          label: s.threadsLabel,
                          note: s.deviceCores(Platform.numberOfProcessors),
                          value: prefs.defaultThreads,
                          values: [
                            0,
                            for (
                              var n = 1;
                              n <= Platform.numberOfProcessors.clamp(1, 64);
                              n++
                            )
                              n,
                          ],
                          zero: s.engineOwnDefault,
                          onChanged: (v) {
                            prefs.set((x) => x.defaultThreads = v);
                            model.saveRegistry();
                          },
                        ),
                        const SizedBox(height: 10),
                        _NumberChoice(
                          label: s.hashLabel,
                          value: prefs.defaultHash,
                          values: [
                            0,
                            16,
                            32,
                            64,
                            128,
                            256,
                            if (!Platform.isAndroid) ...[512, 1024, 2048, 4096],
                          ],
                          zero: s.engineOwnDefault,
                          onChanged: (v) {
                            prefs.set((x) => x.defaultHash = v);
                            model.saveRegistry();
                          },
                        ),
                      ],
                    ),
                  ),
                  if (EngineStore.launchersSupported) ...[
                    SectionTitle(s.launchersTitle, gold: true),
                    Panel(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: Icon(
                              Icons.rocket_launch_outlined,
                              color: p.accent,
                            ),
                            title: Text(s.launchersTitle),
                            subtitle: Text(s.launchersBody),
                            value: prefs.launchers,
                            onChanged: (v) {
                              prefs.set((x) => x.launchers = v);
                              model.saveRegistry();
                            },
                          ),
                          if (prefs.launchers) ...[
                            Divider(height: 1, color: p.border),
                            ListTile(
                              leading: Icon(
                                Icons.folder_open_rounded,
                                color: p.accent,
                              ),
                              title: Text(s.launcherFolder),
                              subtitle: MixedText(
                                store.launcherDir.path,
                                style: monoStyle.copyWith(
                                  color: p.muted,
                                  fontSize: 12,
                                ),
                              ),
                              trailing: Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: p.muted,
                              ),
                              onTap: () =>
                                  copyText(context, store.launcherDir.path),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  SectionTitle(s.consoleLabel, gold: true),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            12,
                            16,
                            4,
                          ),
                          child: Row(
                            children: [
                              Expanded(child: _Label(s.consoleFontLabel)),
                              Text(
                                '${prefs.consoleFont.round()} pt',
                                style: monoStyle.copyWith(
                                  color: p.accent,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Slider(
                          value: prefs.consoleFont,
                          min: 9,
                          max: 20,
                          divisions: 11,
                          label: '${prefs.consoleFont.round()}',
                          onChanged: (v) => prefs.set((x) => x.consoleFont = v),
                        ),
                        Divider(height: 1, color: p.border),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.schedule_rounded,
                            color: p.accent,
                          ),
                          title: Text(s.consoleTimesLabel),
                          value: prefs.consoleTimes,
                          onChanged: (v) =>
                              prefs.set((x) => x.consoleTimes = v),
                        ),
                      ],
                    ),
                  ),
                  if (EngineHost.supported) ...[
                    SectionTitle(s.engineServer, gold: true),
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
                          ListTile(
                            leading: Icon(
                              Icons.timer_outlined,
                              color: p.accent,
                            ),
                            title: Text(s.serverIdle),
                            subtitle: Text(s.serverIdleSub),
                            trailing: DropdownButton<int>(
                              value: prefs.serverIdle,
                              underline: const SizedBox(),
                              borderRadius: BorderRadius.circular(12),
                              items: [
                                for (final v in {
                                  5,
                                  10,
                                  30,
                                  60,
                                  0,
                                  prefs.serverIdle,
                                })
                                  DropdownMenuItem(
                                    value: v,
                                    child: Text(
                                      v == 0 ? s.never : s.minutes(v),
                                    ),
                                  ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  prefs.set((x) => x.serverIdle = v);
                                }
                              },
                            ),
                          ),
                          Divider(height: 1, color: p.border),
                          SwitchListTile(
                            secondary: Icon(
                              Icons.settings_ethernet_rounded,
                              color: p.accent,
                            ),
                            title: Text(s.customPort),
                            subtitle: Text(s.customPortNote),
                            value: prefs.customPort,
                            onChanged: (v) => model.setPort(custom: v),
                          ),
                          if (prefs.customPort)
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                16,
                                0,
                                16,
                                14,
                              ),
                              child: _PortField(
                                port: prefs.port,
                                onApply: (v) =>
                                    model.setPort(custom: true, port: v),
                              ),
                            ),
                          Divider(height: 1, color: p.border),
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              16,
                              12,
                              16,
                              14,
                            ),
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
                                  child: _ChoiceTiles(
                                    choices: [
                                      for (final (c, icon) in const [
                                        ('ask', Icons.help_outline_rounded),
                                        ('start', Icons.play_arrow_rounded),
                                        (
                                          'off',
                                          Icons.power_settings_new_rounded,
                                        ),
                                      ])
                                        (c, icon, s.choiceName(c)),
                                    ],
                                    selected: store.serverChoice,
                                    onSelect: model.setServerChoice,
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
                  SectionTitle(s.ownEngines, gold: true),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            16,
                            14,
                            16,
                            6,
                          ),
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
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              12,
                              4,
                              12,
                              12,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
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
                  SectionTitle(s.storage, gold: true),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.folder_rounded, color: p.accent),
                          title: Text(s.appFolder),
                          subtitle: MixedText(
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
                  SectionTitle(s.catalogue, gold: true),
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
                  if (catalog != null) ...[
                    const SizedBox(height: 14),
                    Panel(
                      padding: EdgeInsets.zero,
                      child: LinkRow(
                        icon: Icons.public_rounded,
                        title: s.engineSites,
                        sub: s.engineSitesSub,
                        onTap: () => openPage(
                          context,
                          (_) => SitesPage(catalog: catalog),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(Icons.restart_alt_rounded, color: p.bad),
                      title: Text(s.resetSettings),
                      subtitle: Text(s.resetSettingsSub),
                      onTap: () {
                        prefs.reset();
                        model.saveRegistry();
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(s.resetDone)));
                      },
                    ),
                  ),
                  SectionTitle(s.about, gold: true),
                  Panel(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/icon.png',
                          width: 56,
                          height: 56,
                          filterQuality: FilterQuality.medium,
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
                                    onPressed: () => openOrCopy(
                                      context,
                                      'https://github.com/kotan-tech/boardcraft-engines',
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
                  const SizedBox(height: 10),
                  const Panel(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        _SiteLink('boardcraft', 'BoardCraft', 'boardcraft.me'),
                        _SiteLink('kotan-tech', 'Kotan Tech', 'kotan.tech'),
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

/// A site of ours with its logo; a tap opens it.
class _SiteLink extends StatelessWidget {
  const _SiteLink(this.logo, this.name, this.address);

  final String logo, name, address;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Image.asset(
        'assets/$logo.webp',
        width: 40,
        height: 40,
        filterQuality: FilterQuality.medium,
      ),
    ),
    title: Text(name),
    subtitle: Text(address),
    trailing: const Icon(Icons.open_in_new_rounded, size: 20),
    onTap: () => openOrCopy(context, 'https://$address'),
  );
}

/// The server's port: digits only, applied with the button (or Enter)
/// when it is a port a user may take (1024–65535).
class _PortField extends StatefulWidget {
  const _PortField({required this.port, required this.onApply});

  final int port;
  final ValueChanged<int> onApply;

  @override
  State<_PortField> createState() => _PortFieldState();
}

class _PortFieldState extends State<_PortField> {
  late final _text = TextEditingController(text: '${widget.port}');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  int? get _value {
    final v = int.tryParse(_text.text.trim());
    return v != null && Prefs.validPort(v) ? v : null;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.instance;
    final v = _value;
    final changed = v != null && v != widget.port;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _text,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 5,
            decoration: InputDecoration(
              labelText: s.portLabel,
              counterText: '',
              isDense: true,
              errorText: v == null ? s.portInvalid : null,
              prefixText: '127.0.0.1 : ',
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (changed) widget.onApply(v);
            },
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: changed ? () => widget.onApply(v) : null,
          child: Text(s.apply),
        ),
      ],
    );
  }
}

/// A row of equal tiles, an icon over a short name, for a choice among a
/// few: unlike a segmented button the names never run out of room (they
/// shrink to fit a narrow screen instead of being cut).
class _ChoiceTiles extends StatelessWidget {
  const _ChoiceTiles({
    required this.choices,
    required this.selected,
    required this.onSelect,
  });

  final List<(String, IconData, String)> choices;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        for (var i = 0; i < choices.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _tile(p, choices[i])),
        ],
      ],
    );
  }

  Widget _tile(Palette p, (String, IconData, String) c) {
    final (id, icon, name) = c;
    final on = id == selected;
    return Semantics(
      button: true,
      selected: on,
      label: name,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelect(id),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: on ? p.accent.withAlpha(34) : p.raised,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: on ? p.accent : p.border,
                width: on ? 1.6 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: on ? p.accent : p.muted),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                        color: on ? p.text : p.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
      'tr-draughts',
      'checkers',
      'intl-draughts',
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

/// A small bold label over a setting.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontWeight: FontWeight.w600,
      color: Palette.of(context).text,
    ),
  );
}

/// A number picked from a short list (0 shown as [zero]).
class _NumberChoice extends StatelessWidget {
  const _NumberChoice({
    required this.label,
    required this.value,
    required this.values,
    required this.zero,
    required this.onChanged,
    this.note,
  });

  final String label;
  final String? note;
  final int value;
  final List<int> values;
  final String zero;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final list = values.contains(value) ? values : [...values, value];
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Label(label),
              if (note != null)
                Text(note!, style: TextStyle(color: p.muted, fontSize: 12)),
            ],
          ),
        ),
        DropdownButton<int>(
          value: value,
          underline: const SizedBox(),
          borderRadius: BorderRadius.circular(12),
          items: [
            for (final v in list)
              DropdownMenuItem(value: v, child: Text(v == 0 ? zero : '$v')),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
