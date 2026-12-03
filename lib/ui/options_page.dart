// Every option an engine offers, read from the engine itself (UCI, USI,
// UCCI): numbers with a slider, switches, choices, text. Changed values are
// marked and kept in the registry, so BoardCraft and other programs that
// read it start the engine with them.

import 'dart:io';

import 'package:flutter/material.dart';

import '../catalog.dart';
import '../engine_protocol.dart';
import '../store.dart';
import 'model.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class OptionsPage extends StatefulWidget {
  const OptionsPage({super.key, required this.model, required this.entry});

  final EnginesModel model;
  final EngineEntry entry;

  @override
  State<OptionsPage> createState() => _OptionsPageState();
}

/// Options most people change, shown first.
const List<String> _common = [
  'Hash',
  'USI_Hash',
  'Threads',
  'MultiPV',
  'Skill Level',
  'UCI_LimitStrength',
  'UCI_Elo',
  'Ponder',
  'USI_Ponder',
  'Move Overhead',
  'SyzygyPath',
  'EvalFile',
  'WeightsFile',
  'Backend',
];

class _OptionsPageState extends State<OptionsPage> {
  S get s => S.instance;
  EngineStore get store => widget.model.store;
  EngineInfo? _info;
  String? _error;
  bool _loading = false;
  String _query = '';

  /// Values chosen here (only the ones that differ from the default).
  late Map<String, String> _values = Map.of(store.engineOptions(widget.entry));
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _info = store.cachedInfo(widget.entry);
    if (_info == null) _read();
  }

  Future<void> _read() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final info = await store.readInfo(widget.entry);
      if (!mounted) return;
      setState(() => _info = info);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _set(EngineOption o, String v) {
    setState(() {
      if (v == o.defaultValue) {
        _values.remove(o.name);
      } else {
        _values[o.name] = v;
      }
      _dirty = true;
    });
  }

  Future<void> _save() async {
    await widget.model.saveOptions(widget.entry, _values);
    if (!mounted) return;
    setState(() => _dirty = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.optionsSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final info = _info;
    final opts = [
      for (final o in info?.options ?? const <EngineOption>[])
        if (!EngineStore.managedOptions.contains(o.name) &&
            (_query.isEmpty ||
                o.name.toLowerCase().contains(_query.toLowerCase())))
          o,
    ];
    int rank(EngineOption o) {
      final i = _common.indexOf(o.name);
      return i < 0 ? 1000 : i;
    }

    final common = [
      for (final o in opts)
        if (rank(o) < 1000) o,
    ]..sort((a, b) => rank(a).compareTo(rank(b)));
    final rest = [
      for (final o in opts)
        if (rank(o) == 1000 && !o.isButton) o,
    ];
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(s.unsavedTitle),
            content: Text(s.unsavedBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(s.discard),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(s.keepEditing),
              ),
            ],
          ),
        );
        if (leave == true && context.mounted) {
          setState(() => _dirty = false);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: p.bg,
          surfaceTintColor: Colors.transparent,
          title: Text('${s.options} · ${widget.entry.name}'),
          actions: [
            IconButton(
              tooltip: s.readAgain,
              onPressed: _loading ? null : _read,
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              tooltip: s.resetAll,
              onPressed: _values.isEmpty
                  ? null
                  : () => setState(() {
                      _values = {};
                      _dirty = true;
                    }),
              icon: const Icon(Icons.restart_alt_rounded),
            ),
          ],
        ),
        bottomNavigationBar: _dirty
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: _save,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(s.saveOptions(_values.length)),
                  ),
                ),
              )
            : null,
        body: _loading && info == null
            ? Center(child: CircularProgressIndicator(color: p.accent))
            : ListView(
                padding: EdgeInsets.fromLTRB(
                  0,
                  4,
                  0,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  PageWidth(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Panel(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  color: p.accent,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    s.optionsHint,
                                    style: TextStyle(
                                      color: p.muted,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              s.failed(_error!),
                              style: TextStyle(color: p.bad),
                            ),
                          ],
                          if (info != null && info.options.length > 8) ...[
                            const SizedBox(height: 12),
                            TextField(
                              onChanged: (v) => setState(() => _query = v),
                              decoration: InputDecoration(
                                isDense: true,
                                prefixIcon: const Icon(Icons.search),
                                hintText: s.searchOptions,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                          if (info != null && opts.isEmpty && _query.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                s.noOptions,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: p.muted),
                              ),
                            ),
                          if (common.isNotEmpty) ...[
                            SectionTitle(
                              s.commonOptions,
                              icon: Icons.star_rounded,
                            ),
                            for (final o in common) _tile(o),
                          ],
                          if (rest.isNotEmpty) ...[
                            SectionTitle(
                              s.allOptions(rest.length),
                              icon: Icons.list_rounded,
                            ),
                            for (final o in rest) _tile(o),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _tile(EngineOption o) {
    final p = Palette.of(context);
    final value = _values[o.name] ?? o.defaultValue;
    final changed = _values.containsKey(o.name);
    final help = optionHelp(o.name, s.tr);
    Widget control;
    switch (o.type) {
      case 'check':
        control = Switch(
          value: value == 'true',
          onChanged: (v) => _set(o, '$v'),
        );
      case 'combo':
        control = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 170),
          child: DropdownButton<String>(
            value: o.choices.contains(value) ? value : null,
            isExpanded: true,
            underline: const SizedBox(),
            borderRadius: BorderRadius.circular(12),
            items: [
              for (final c in o.choices)
                DropdownMenuItem(
                  value: c,
                  child: Text(c, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) {
              if (v != null) _set(o, v);
            },
          ),
        );
      default:
        control = const SizedBox();
    }
    final spin = o.type == 'spin' && o.min != null && o.max != null;
    final text = !spin && o.type != 'check' && o.type != 'combo';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        highlight: changed ? p.accent : null,
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: p.text,
                        ),
                      ),
                      Text(
                        [
                          o.type,
                          if (o.defaultValue.isNotEmpty)
                            '${s.defaultLabel} ${o.defaultValue}',
                          if (spin) '${o.min}–${o.max}',
                        ].join(' · '),
                        style: TextStyle(fontSize: 11.5, color: p.muted),
                      ),
                    ],
                  ),
                ),
                if (spin)
                  _SpinField(
                    key: ValueKey('${o.name}=$value'),
                    value: value,
                    onChanged: (v) => _set(o, v),
                    min: o.min!,
                    max: o.max!,
                  ),
                control,
                if (changed)
                  IconButton(
                    tooltip: s.resetOption,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _set(o, o.defaultValue),
                    icon: Icon(Icons.undo_rounded, size: 18, color: p.accent),
                  ),
              ],
            ),
            if (help != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 8),
                child: Text(
                  help,
                  style: TextStyle(fontSize: 12.5, color: p.muted, height: 1.4),
                ),
              ),
            if (spin && _sliderFits(o))
              Slider(
                value: (int.tryParse(value) ?? o.min!)
                    .clamp(o.min!, _sliderMax(o))
                    .toDouble(),
                min: o.min!.toDouble(),
                max: _sliderMax(o).toDouble(),
                divisions: (_sliderMax(o) - o.min!).clamp(1, 200),
                onChanged: (v) => _set(o, '${v.round()}'),
              ),
            if (text)
              Padding(
                padding: const EdgeInsets.only(top: 6, right: 6),
                child: TextFormField(
                  key: ValueKey('${o.name}/${_values.containsKey(o.name)}'),
                  initialValue: value,
                  style: monoStyle.copyWith(color: p.text),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: s.empty,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (v) => _set(o, v),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Sliders for ranges a thumb can cover; huge ones (Hash up to 32 TB)
  /// stop at what this device can sensibly give.
  bool _sliderFits(EngineOption o) => _sliderMax(o) - o.min! <= 4096;

  int _sliderMax(EngineOption o) {
    if (o.name == 'Threads' || o.name == 'USI_Threads') {
      return o.max!.clamp(o.min!, Platform.numberOfProcessors * 2);
    }
    if (o.name.contains('Hash')) return o.max!.clamp(o.min!, 4096);
    return o.max!;
  }
}

class _SpinField extends StatelessWidget {
  const _SpinField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.min,
    required this.max,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: 96,
      child: TextFormField(
        initialValue: value,
        textAlign: TextAlign.end,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        style: monoStyle.copyWith(color: p.text, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onFieldSubmitted: (v) {
          final n = int.tryParse(v.trim());
          if (n != null) onChanged('${n.clamp(min, max)}');
        },
      ),
    );
  }
}

/// A short explanation of well-known options.
String? optionHelp(String name, bool tr) {
  String t(String en, String trText) => tr ? trText : en;
  return switch (name) {
    'Hash' || 'USI_Hash' => t(
      'Memory for remembering positions already searched (MB). More helps long analysis; a quarter of free memory is plenty.',
      'Aranan konumları hatırlamak için bellek (MB). Uzun analizde fazlası yardım eder; boş belleğin dörtte biri fazlasıyla yeter.',
    ),
    'Threads' || 'USI_Threads' => t(
      'CPU threads the search uses. Up to the number of cores, the engine gets clearly stronger.',
      'Aramanın kullandığı işlemci çekirdeği. Çekirdek sayısına kadar motor belirgin biçimde güçlenir.',
    ),
    'MultiPV' => t(
      'How many best lines are shown at once. 1 is strongest; more lines show alternatives.',
      'Aynı anda kaç en iyi devam gösterilir. 1 en güçlüsüdür; fazlası seçenekleri gösterir.',
    ),
    'Skill Level' => t(
      'Plays weaker on purpose (0 weakest, 20 full strength). BoardCraft sets it from the level you choose.',
      'Bilerek zayıf oynar (0 en zayıf, 20 tam güç). BoardCraft bunu seçtiğiniz seviyeden ayarlar.',
    ),
    'UCI_LimitStrength' || 'UCI_Elo' => t(
      'Limits the engine to the given Elo. BoardCraft sets these when you choose an Elo.',
      'Motoru verilen Elo\'ya sınırlar. Elo seçtiğinizde BoardCraft bunları ayarlar.',
    ),
    'Ponder' || 'USI_Ponder' => t(
      'Thinks during the opponent\'s time too. Only useful in games against the clock.',
      'Rakibin süresinde de düşünür. Yalnız saatli oyunlarda işe yarar.',
    ),
    'Move Overhead' => t(
      'Milliseconds kept back each move for delays of the GUI or the connection.',
      'Arayüzün ya da bağlantının gecikmeleri için her hamlede ayrılan milisaniye.',
    ),
    'SyzygyPath' => t(
      'Folder of Syzygy endgame tables; with them endgames of few pieces are played perfectly.',
      'Syzygy oyun sonu tablolarının klasörü; onlarla az taşlı oyun sonları kusursuz oynanır.',
    ),
    'EvalFile' || 'WeightsFile' => t(
      'The neural network file the engine evaluates with.',
      'Motorun değerlendirmede kullandığı sinir ağı dosyası.',
    ),
    'UCI_ShowWDL' => t(
      'Also shows win / draw / loss chances per thousand.',
      'Kazanma / beraberlik / kayıp olasılığını binde olarak da gösterir.',
    ),
    'UCI_Chess960' => t(
      'Plays Chess960 (Fischer random) positions.',
      'Chess960 (Fischer rastgele) konumlarını oynar.',
    ),
    _ => null,
  };
}
