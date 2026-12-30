// The engine side of the protocols, without Flutter: reading the options
// an engine offers (UCI, USI and UCCI "option" lines), reading its analysis
// ("info" lines), and a running engine process whose input and output can
// be watched line by line (the console and the options editor use it).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// The family of a BoardCraft protocol id: what the engine speaks.
String protocolFamily(String p) => switch (p) {
  'usi' => 'USI',
  'gtp' => 'GTP',
  'ucci' => 'UCCI',
  'hub' => 'Hub',
  _ => 'UCI',
};

/// The first command of [protocol] and the line that ends its answer.
(String, String) handshakeOf(String protocol) => switch (protocol) {
  'usi' => ('usi', 'usiok'),
  'ucci' => ('ucci', 'ucciok'),
  'gtp' => ('name', '='),
  'hub' => ('hub', 'wait'),
  _ => ('uci', 'uciok'),
};

/// One option an engine offers.
class EngineOption {
  final String name;

  /// spin, check, combo, string, button, filename (USI) or a type the
  /// engine made up (shown as a text field).
  final String type;
  final String defaultValue;
  final int? min;
  final int? max;

  /// The choices of a combo.
  final List<String> choices;

  const EngineOption({
    required this.name,
    required this.type,
    this.defaultValue = '',
    this.min,
    this.max,
    this.choices = const [],
  });

  bool get isButton => type == 'button';

  Map<String, Object> toJson() => {
    'name': name,
    'type': type,
    'default': defaultValue,
    if (min != null) 'min': min!,
    if (max != null) 'max': max!,
    if (choices.isNotEmpty) 'var': choices,
  };

  factory EngineOption.fromJson(Map<String, dynamic> j) => EngineOption(
    name: '${j['name']}',
    type: '${j['type']}',
    defaultValue: '${j['default'] ?? ''}',
    min: (j['min'] as num?)?.toInt(),
    max: (j['max'] as num?)?.toInt(),
    choices: [for (final v in (j['var'] as List?) ?? const []) '$v'],
  );

  /// Reads an "option" line:
  ///   UCI/USI: option name Hash type spin default 16 min 1 max 33554432
  ///   UCCI:    option hashsize type spin min 0 max 1024 default 0
  /// Names may hold spaces; `<empty>` stands for an empty string. Returns
  /// null for any other line.
  static EngineOption? parse(String line) {
    final l = line.trim();
    if (!l.startsWith('option ')) return null;
    final words = l.split(RegExp(r'\s+'));
    const keys = {'name', 'type', 'default', 'min', 'max', 'var'};
    final fields = <String, List<String>>{};
    final vars = <String>[];
    String? key;
    var parts = <String>[];
    void flush() {
      if (key == null) return;
      final v = parts.join(' ');
      if (key == 'var') {
        vars.add(v);
      } else {
        fields[key] = [v];
      }
    }

    var i = 1;
    // UCCI: "option <name> type ..." without the word "name".
    if (words.length > 1 && !keys.contains(words[1])) {
      final t = words.indexOf('type');
      if (t < 0) return null;
      fields['name'] = [words.sublist(1, t).join(' ')];
      i = t;
    }
    for (; i < words.length; i++) {
      final w = words[i];
      // "default" and the others start a field; inside a name a key word
      // can only end it when a value follows ("name" itself never does).
      if (keys.contains(w) && !(key == 'name' && w == 'name')) {
        flush();
        key = w;
        parts = [];
      } else {
        parts.add(w);
      }
    }
    flush();
    final name = fields['name']?.first ?? '';
    final type = fields['type']?.first ?? '';
    if (name.isEmpty || type.isEmpty) return null;
    var def = fields['default']?.first ?? '';
    if (def == '<empty>') def = '';
    return EngineOption(
      name: name,
      type: type,
      defaultValue: def,
      min: int.tryParse(fields['min']?.first ?? ''),
      max: int.tryParse(fields['max']?.first ?? ''),
      choices: vars,
    );
  }

  /// The line that sets this option to [value] in [protocol].
  String command(String protocol, [String value = '']) {
    if (protocol == 'ucci') {
      return isButton ? name : 'setoption $name $value';
    }
    if (isButton) return 'setoption name $name';
    final v = value.isEmpty && (type == 'string' || type == 'filename')
        ? '<empty>'
        : value;
    return 'setoption name $name value $v';
  }
}

/// What one "info" line of a UCI / USI / UCCI engine says.
class InfoLine {
  int? depth;
  int? selDepth;
  int? multiPv;

  /// Centipawns from the side to move.
  int? cp;

  /// Moves to mate (negative: being mated).
  int? mate;
  bool lowerBound = false;
  bool upperBound = false;
  int? nodes;
  int? nps;

  /// Milliseconds.
  int? time;
  int? hashFull;
  int? tbHits;
  String? currMove;
  List<String> pv = const [];
  String? text;

  bool get hasScore => cp != null || mate != null;

  /// The score as text: +0.34, -1.20, #5, #-3.
  String get scoreText {
    if (mate != null) return '#$mate';
    if (cp == null) return '';
    final v = cp! / 100;
    return '${v >= 0 ? '+' : ''}${v.toStringAsFixed(2)}';
  }

  static InfoLine? parse(String line) {
    final w = line.trim().split(RegExp(r'\s+'));
    if (w.isEmpty || w.first != 'info') return null;
    final info = InfoLine();
    if (w.length > 1 && w[1].contains('=')) {
      // Hub (Scan): info depth=12 score=0.15 nodes=... time=0.4 nps=... pv="..."
      final f = {
        for (final m in RegExp('([a-z-]+)=("[^"]*"|\\S+)').allMatches(line))
          m[1]!: m[2]!.replaceAll('"', ''),
      };
      double? d(String k) => double.tryParse(f[k] ?? '');
      final score = d('score'), time = d('time'), nps = d('nps');
      info
        ..depth = d('depth')?.round()
        ..cp = score == null ? null : (score * 100).round()
        ..nodes = d('nodes')?.round()
        // Million positions a second.
        ..nps = nps == null ? null : (nps * 1e6).round()
        ..time = time == null ? null : (time * 1000).round()
        ..pv = [
          for (final x in (f['pv'] ?? '').split(' '))
            if (x.isNotEmpty) x,
        ];
      return info;
    }
    int? n(int i) => i < w.length ? int.tryParse(w[i]) : null;
    for (var i = 1; i < w.length; i++) {
      switch (w[i]) {
        case 'depth':
          info.depth = n(++i);
        case 'seldepth':
          info.selDepth = n(++i);
        case 'multipv':
          info.multiPv = n(++i);
        case 'nodes':
          info.nodes = n(++i);
        case 'nps':
          info.nps = n(++i);
        case 'time':
          info.time = n(++i);
        case 'hashfull':
          info.hashFull = n(++i);
        case 'tbhits':
          info.tbHits = n(++i);
        case 'currmove':
          info.currMove = i + 1 < w.length ? w[++i] : null;
        case 'score':
          // UCI: score cp 34 / score mate -3 [lowerbound|upperbound];
          // UCCI: score 34.
          final kind = i + 1 < w.length ? w[i + 1] : '';
          if (kind == 'cp' || kind == 'mate') {
            i += 1;
            final v = n(++i);
            if (kind == 'cp') {
              info.cp = v;
            } else {
              info.mate = v;
            }
          } else {
            info.cp = n(++i);
          }
          if (i + 1 < w.length &&
              (w[i + 1] == 'lowerbound' || w[i + 1] == 'upperbound')) {
            if (w[i + 1] == 'lowerbound') {
              info.lowerBound = true;
            } else {
              info.upperBound = true;
            }
            i++;
          }
        case 'pv':
          info.pv = w.sublist(i + 1);
          i = w.length;
        case 'string':
          info.text = w.sublist(i + 1).join(' ');
          i = w.length;
      }
    }
    return info;
  }
}

/// Numbers as people read them: 2.63 M, 845 k, 1.2 G.
String compactNumber(int v) {
  if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(2)} G';
  if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(2)} M';
  if (v >= 10000) return '${(v / 1000).toStringAsFixed(0)} k';
  return '$v';
}

/// Who wrote a line of an engine session.
enum LineKind { sent, received, error, note }

class SessionLine {
  final LineKind kind;
  final String text;
  final DateTime at;

  SessionLine(this.kind, this.text) : at = DateTime.now();
}

/// A running engine: write lines to it, watch every line both ways.
class EngineSession {
  EngineSession._(this.process);

  final Process process;
  final _lines = StreamController<SessionLine>.broadcast();
  bool _closed = false;
  int? exitCode;

  Stream<SessionLine> get lines => _lines.stream;
  bool get closed => _closed;

  static Future<EngineSession> start(
    String program,
    List<String> args, {
    String? workingDirectory,
  }) async {
    final p = await Process.start(
      program,
      args,
      workingDirectory: workingDirectory,
    );
    final s = EngineSession._(p);
    final out = p.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((l) => s._add(LineKind.received, l))
        .asFuture<void>()
        .catchError((Object _) {});
    final err = p.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((l) => s._add(LineKind.error, l))
        .asFuture<void>()
        .catchError((Object _) {});
    p.stdin.done.catchError((Object _) {});
    unawaited(
      p.exitCode.then((code) async {
        s._closed = true;
        // The last lines (often why an engine stopped) come after the
        // exit code: wait for both pipes before closing.
        await Future.wait([out, err])
            .timeout(const Duration(seconds: 2), onTimeout: () => const []);
        s.exitCode = code;
        s._add(LineKind.note, 'exit $code');
        await s._lines.close();
      }),
    );
    return s;
  }

  void _add(LineKind k, String text) {
    if (!_lines.isClosed) _lines.add(SessionLine(k, text));
  }

  void send(String line) {
    if (_closed) return;
    _add(LineKind.sent, line);
    try {
      process.stdin.writeln(line);
    } catch (_) {}
  }

  /// Sends [command] and collects the lines up to one for which [done] is
  /// true (or until [timeout]).
  Future<List<String>> ask(
    String command,
    bool Function(String line) done, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final got = <String>[];
    final finished = Completer<void>();
    final sub = lines.listen((l) {
      if (l.kind != LineKind.received) return;
      got.add(l.text);
      if (done(l.text.trim()) && !finished.isCompleted) finished.complete();
    });
    send(command);
    try {
      await finished.future.timeout(timeout);
    } finally {
      await sub.cancel();
    }
    return got;
  }

  /// Asks the engine to quit, then ends it.
  Future<void> stop({String quit = 'quit'}) async {
    if (_closed) return;
    send(quit);
    try {
      await process.exitCode.timeout(const Duration(seconds: 2));
    } catch (_) {
      process.kill();
    }
  }
}

/// The engine's name, author and options, read from its handshake.
class EngineInfo {
  final String name;
  final String author;
  final List<EngineOption> options;

  const EngineInfo(this.name, this.author, this.options);

  Map<String, Object> toJson() => {
    'name': name,
    'author': author,
    'options': [for (final o in options) o.toJson()],
  };

  factory EngineInfo.fromJson(Map<String, dynamic> j) =>
      EngineInfo('${j['name'] ?? ''}', '${j['author'] ?? ''}', [
        for (final o in (j['options'] as List?) ?? const [])
          EngineOption.fromJson((o as Map).cast<String, dynamic>()),
      ]);

  /// Starts the engine, reads its handshake and ends it again.
  static Future<EngineInfo> read(
    String program,
    List<String> args,
    String protocol, {
    String? workingDirectory,
  }) async {
    final s = await EngineSession.start(
      program,
      args,
      workingDirectory: workingDirectory,
    );
    try {
      final (hello, ok) = handshakeOf(protocol);
      if (protocol == 'gtp') {
        final name = await s.ask('name', (l) => l.startsWith('='));
        final version = await s.ask('version', (l) => l.startsWith('='));
        String val(List<String> ls) => ls
            .firstWhere((l) => l.startsWith('='), orElse: () => '=')
            .substring(1)
            .trim();
        return EngineInfo('${val(name)} ${val(version)}'.trim(), '', const []);
      }
      final lines = await s.ask(hello, (l) => l == ok || l.startsWith(ok));
      var name = '', author = '';
      final options = <EngineOption>[];
      for (final l in lines) {
        final t = l.trim();
        if (t.startsWith('id name ')) name = t.substring(8);
        if (t.startsWith('id author ')) author = t.substring(10);
        final o = EngineOption.parse(t);
        if (o != null) options.add(o);
      }
      return EngineInfo(name, author, options);
    } finally {
      await s.stop(quit: protocol == 'gtp' ? 'quit' : 'quit');
    }
  }
}

/// The name other programs know a protocol by.
String protocolTitle(String protocol) => switch (protocol) {
  'uci' || 'uciXiangqi' || 'uciFairy' => 'UCI',
  'uciMancala' => 'UCI (mancala)',
  'uciBoard' => 'UCI (BoardCraft board games)',
  'usi' => 'USI',
  'ucci' => 'UCCI',
  'gtp' => 'GTP',
  'hub' => 'Hub',
  _ => protocol,
};
