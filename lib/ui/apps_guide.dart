// How to use the engines in other programs, app by app: where the engine
// manager is, what to fill in, and which option or argument the engine
// needs there. Opened for one engine (its program and arguments ready to
// copy) or from Learn for all of them.

import 'package:flutter/material.dart';

import '../catalog.dart';
import '../engine_protocol.dart';
import '../store.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class GuiApp {
  const GuiApp({
    required this.name,
    required this.url,
    required this.platforms,
    required this.games,
    required this.family,
    required this.en,
    required this.tr,
    this.noteEn = '',
    this.noteTr = '',
  });

  final String name;
  final String url;

  /// windows, linux, macos, android, web.
  final List<String> platforms;

  /// Games it plays with engines.
  final List<String> games;

  /// UCI, USI, UCCI, GTP.
  final String family;
  final List<String> en;
  final List<String> tr;
  final String noteEn;
  final String noteTr;

  List<String> steps(bool isTr) => isTr ? tr : en;
  String note(bool isTr) => isTr ? noteTr : noteEn;
}

/// Every app with a step-by-step guide. Menu names follow the apps'
/// English versions; they can move a little between versions.
const List<GuiApp> guiApps = [
  GuiApp(
    name: 'Arena',
    url: 'http://www.playwitharena.de',
    platforms: ['windows', 'linux'],
    games: ['chess'],
    family: 'UCI',
    en: [
      'Open Engines → Install New Engine…',
      'Choose the program shown above and answer "UCI" when Arena asks for the type.',
      'Engines → Manage… → Details: set Hash and threads; put the arguments, if any, in "Command line parameters".',
      'Engines → Load Engine, then Engines → Start (or start a new game) to let it think.',
    ],
    tr: [
      'Engines → Install New Engine… menüsünü açın.',
      'Yukarıdaki programı seçin; Arena türünü sorarsa "UCI" deyin.',
      'Engines → Manage… → Details: Hash ve çekirdek sayısını ayarlayın; argüman varsa "Command line parameters" alanına yazın.',
      'Engines → Load Engine, sonra Engines → Start (ya da yeni oyun) ile düşünmeye başlatın.',
    ],
  ),
  GuiApp(
    name: 'Cute Chess',
    url: 'https://github.com/cutechess/cutechess',
    platforms: ['windows', 'linux', 'macos'],
    games: ['chess', 'xiangqi', 'shatranj', 'shogi'],
    family: 'UCI',
    en: [
      'Tools → Settings → Engines, then the "+" button.',
      'Name: anything. Command: the program above (with its arguments after it). Working directory: its folder. Protocol: UCI.',
      'For a variant (xiangqi, shatranj, makruk) choose the variant in Game → New; Cute Chess sets UCI_Variant itself.',
      'Game → New: pick the engine as one or both players, or use Tools → Tournament for engine matches.',
    ],
    tr: [
      'Tools → Settings → Engines, sonra "+" düğmesi.',
      'Name: istediğiniz ad. Command: yukarıdaki program (argümanları arkasına). Working directory: programın klasörü. Protocol: UCI.',
      'Bir varyant için (xiangqi, Arap satrancı (şatranç), makruk) Game → New içinde varyantı seçin; Cute Chess UCI_Variant\'ı kendisi gönderir.',
      'Game → New: motoru bir ya da iki oyuncu olarak seçin; motor maçları için Tools → Tournament.',
    ],
    noteEn: 'Its command-line twin, cutechess-cli, runs engine tournaments in a terminal.',
    noteTr: 'Komut satırı kardeşi cutechess-cli, motor turnuvalarını terminalde oynatır.',
  ),
  GuiApp(
    name: 'BanksiaGUI',
    url: 'https://banksiagui.com',
    platforms: ['windows', 'linux', 'macos'],
    games: ['chess'],
    family: 'UCI',
    en: [
      'Open the engine list (Engines panel or the Engines menu) and press Add (+).',
      'Choose the program above; BanksiaGUI finds the protocol by itself.',
      'Open the engine\'s settings to set Hash, Threads and any other option.',
      'Drag the engine onto a board or use it in Analysis.',
    ],
    tr: [
      'Motor listesini açın (Engines paneli ya da Engines menüsü) ve Add (+) deyin.',
      'Yukarıdaki programı seçin; BanksiaGUI protokolü kendisi bulur.',
      'Motorun ayarlarından Hash, Threads ve diğer seçenekleri ayarlayın.',
      'Motoru bir tahtaya sürükleyin ya da Analysis içinde kullanın.',
    ],
  ),
  GuiApp(
    name: 'En Croissant',
    url: 'https://encroissant.org',
    platforms: ['windows', 'linux', 'macos'],
    games: ['chess'],
    family: 'UCI',
    en: [
      'Open Engines in the left bar and choose Add new.',
      'Choose Local and pick the program above; give it a name and save.',
      'On an analysis board, switch the engine on in the Analysis panel; its settings hold Hash, Threads and MultiPV.',
    ],
    tr: [
      'Sol çubukta Engines\'i açın ve Add new deyin.',
      'Local\'i seçip yukarıdaki programı gösterin; bir ad verip kaydedin.',
      'Bir analiz tahtasında Analysis panelinden motoru açın; ayarlarında Hash, Threads ve MultiPV vardır.',
    ],
  ),
  GuiApp(
    name: 'Nibbler',
    url: 'https://github.com/rooklift/nibbler',
    platforms: ['windows', 'linux', 'macos'],
    games: ['chess'],
    family: 'UCI',
    en: [
      'Engine → Choose engine… and pick the program above.',
      'Set Hash and Threads in the Engine menu; for Lc0 or Maia choose the network with Engine → Choose weights file.',
      'Press Go (or Ctrl+G) to analyse; arrows on the board show the lines.',
    ],
    tr: [
      'Engine → Choose engine… ile yukarıdaki programı seçin.',
      'Hash ve Threads\'i Engine menüsünden ayarlayın; Lc0 ya da Maia için ağı Engine → Choose weights file ile seçin.',
      'Analiz için Go (ya da Ctrl+G); tahtadaki oklar devamları gösterir.',
    ],
  ),
  GuiApp(
    name: 'Lucas Chess',
    url: 'https://lucaschess.pythonanywhere.com',
    platforms: ['windows', 'linux'],
    games: ['chess'],
    family: 'UCI',
    en: [
      'Tools → Engines → External engines, then New.',
      'Choose the program above and accept; its options can be edited in the same list.',
      'The engine then appears wherever Lucas Chess offers an opponent or an analyser.',
    ],
    tr: [
      'Tools → Engines → External engines, sonra New.',
      'Yukarıdaki programı seçip onaylayın; seçenekleri aynı listede düzenlenir.',
      'Motor bundan sonra Lucas Chess\'in rakip ya da analizci sunduğu her yerde görünür.',
    ],
  ),
  GuiApp(
    name: 'Scid vs. PC',
    url: 'https://scidvspc.sourceforge.net',
    platforms: ['windows', 'linux', 'macos'],
    games: ['chess'],
    family: 'UCI',
    en: [
      'Tools → Analysis Engine… → New.',
      'Command: the program above; Directory: its folder; tick UCI; arguments go in Parameters.',
      'Select it in the list and press Start to analyse the current position.',
    ],
    tr: [
      'Tools → Analysis Engine… → New.',
      'Command: yukarıdaki program; Directory: klasörü; UCI\'yi işaretleyin; argümanlar Parameters alanına.',
      'Listeden seçip Start ile o anki konumu analiz ettirin.',
    ],
  ),
  GuiApp(
    name: 'ChessBase / Fritz',
    url: 'https://chessbase.com',
    platforms: ['windows'],
    games: ['chess'],
    family: 'UCI',
    en: [
      'Home (or Engine) → Create UCI Engine…',
      'Browse to the program above and confirm; Parameters holds Hash, Threads and the rest.',
      'Load it with Add Kibitzer or as the main engine.',
    ],
    tr: [
      'Home (ya da Engine) → Create UCI Engine…',
      'Yukarıdaki programı seçip onaylayın; Parameters içinde Hash, Threads ve diğerleri vardır.',
      'Add Kibitzer ile ya da ana motor olarak yükleyin.',
    ],
  ),
  GuiApp(
    name: 'DroidFish',
    url: 'https://github.com/peterosterlund2/droidfish',
    platforms: ['android'],
    games: ['chess'],
    family: 'UCI',
    en: [
      'Download the Android build of the engine (…-android-arm64) from the BoardCraft Engines release page.',
      'Copy it into the DroidFish/uci folder of the phone\'s storage.',
      'In DroidFish open the menu → Select engine and choose the file; DroidFish copies it into its own folder and runs it.',
    ],
    tr: [
      'Motorun Android sürümünü (…-android-arm64) BoardCraft Engines sürüm sayfasından indirin.',
      'Telefonun depolamasındaki DroidFish/uci klasörüne kopyalayın.',
      'DroidFish\'te menü → Select engine ile dosyayı seçin; DroidFish onu kendi klasörüne kopyalayıp çalıştırır.',
    ],
    noteEn: 'Android lets an app run only programs in its own folder; that is why the file goes through DroidFish.',
    noteTr: 'Android bir uygulamaya yalnız kendi klasöründeki programları çalıştırtır; dosya bu yüzden DroidFish üzerinden geçer.',
  ),
  GuiApp(
    name: 'ShogiGUI',
    url: 'http://shogigui.siganus.com',
    platforms: ['windows'],
    games: ['shogi'],
    family: 'USI',
    en: [
      'Tools → Engine settings (ツール → エンジン設定), then Add (追加).',
      'Choose the program above; ShogiGUI talks USI to it.',
      'For Fairy-Stockfish set the option UCI_Variant to "shogi" in the engine\'s settings.',
      'Start a game or the analysis (検討) with the engine.',
    ],
    tr: [
      'Tools → Engine settings (ツール → エンジン設定), sonra Add (追加).',
      'Yukarıdaki programı seçin; ShogiGUI onunla USI konuşur.',
      'Fairy-Stockfish için motor ayarlarında UCI_Variant seçeneğini "shogi" yapın.',
      'Motorla bir oyun ya da analiz (検討) başlatın.',
    ],
  ),
  GuiApp(
    name: 'Shogidokoro',
    url: 'http://shogidokoro.starfree.jp',
    platforms: ['windows'],
    games: ['shogi'],
    family: 'USI',
    en: [
      'Engine → Engine settings (エンジン設定), then Add (追加).',
      'Choose the program above and close the window.',
      'For Fairy-Stockfish set UCI_Variant to "shogi" in its options (オプション).',
    ],
    tr: [
      'Engine → Engine settings (エンジン設定), sonra Add (追加).',
      'Yukarıdaki programı seçip pencereyi kapatın.',
      'Fairy-Stockfish için seçeneklerinde (オプション) UCI_Variant\'ı "shogi" yapın.',
    ],
  ),
  GuiApp(
    name: 'Electron Shogi',
    url: 'https://github.com/sunfish-shogi/electron-shogi',
    platforms: ['windows', 'linux', 'macos'],
    games: ['shogi'],
    family: 'USI',
    en: [
      'Open Engine settings from the menu and press Add.',
      'Choose the program above; its USI options appear for editing (set UCI_Variant to "shogi" for Fairy-Stockfish).',
      'Use it in games, analysis or engine matches.',
    ],
    tr: [
      'Menüden Engine settings\'i açıp Add deyin.',
      'Yukarıdaki programı seçin; USI seçenekleri düzenlenmek üzere gelir (Fairy-Stockfish için UCI_Variant\'ı "shogi" yapın).',
      'Oyunlarda, analizde ya da motor maçlarında kullanın.',
    ],
  ),
  GuiApp(
    name: 'VinXiangQi',
    url: 'https://github.com/bupticybee/VinXiangQi',
    platforms: ['windows'],
    games: ['xiangqi'],
    family: 'UCI',
    en: [
      'Open the engine settings and add a new engine.',
      'Choose the program above (Pikafish or Fairy-Stockfish); protocol UCI.',
      'Fairy-Stockfish also needs UCI_Variant = xiangqi; Pikafish needs its network next to it (BoardCraft Engines puts it there).',
    ],
    tr: [
      'Motor ayarlarını açıp yeni motor ekleyin.',
      'Yukarıdaki programı seçin (Pikafish ya da Fairy-Stockfish); protokol UCI.',
      'Fairy-Stockfish ayrıca UCI_Variant = xiangqi ister; Pikafish ağını yanında ister (BoardCraft Engines oraya koyar).',
    ],
  ),
  GuiApp(
    name: 'PyChess',
    url: 'https://pychess.github.io',
    platforms: ['windows', 'linux'],
    games: ['chess', 'shatranj'],
    family: 'UCI',
    en: [
      'Edit → Engines, then New.',
      'Choose the program above; PyChess reads its options.',
      'Variants such as shatranj and makruk are chosen when a new game starts.',
    ],
    tr: [
      'Edit → Engines, sonra New.',
      'Yukarıdaki programı seçin; PyChess seçeneklerini okur.',
      'Arap satrancı (şatranç) ve makruk gibi varyantlar yeni oyun başlarken seçilir.',
    ],
  ),
  GuiApp(
    name: 'Sabaki',
    url: 'https://sabaki.yichuanshen.de',
    platforms: ['windows', 'linux', 'macos'],
    games: ['go'],
    family: 'GTP',
    en: [
      'Engines → Manage Engines…, then Add.',
      'Path: the program above. Arguments: the arguments above (for KataGo: gtp -model … -config …).',
      'Engines → Attach to let it play a colour, or toggle analysis to see its suggestions.',
    ],
    tr: [
      'Engines → Manage Engines…, sonra Add.',
      'Path: yukarıdaki program. Arguments: yukarıdaki argümanlar (KataGo için: gtp -model … -config …).',
      'Bir renkte oynatmak için Engines → Attach; önerilerini görmek için analizi açın.',
    ],
  ),
  GuiApp(
    name: 'Lizzie',
    url: 'https://github.com/featurecat/lizzie',
    platforms: ['windows', 'linux', 'macos'],
    games: ['go'],
    family: 'GTP',
    en: [
      'Open Settings → Engine (or edit config.txt).',
      'Engine command: the whole command line above, program and arguments together.',
      'Restart Lizzie; the analysis starts by itself.',
    ],
    tr: [
      'Settings → Engine\'i açın (ya da config.txt\'yi düzenleyin).',
      'Engine command: yukarıdaki komut satırının tamamı, program ve argümanlar birlikte.',
      'Lizzie\'yi yeniden açın; analiz kendiliğinden başlar.',
    ],
  ),
  GuiApp(
    name: 'KaTrain',
    url: 'https://github.com/sanderland/katrain',
    platforms: ['windows', 'linux', 'macos'],
    games: ['go'],
    family: 'GTP',
    en: [
      'Open Settings → General & Engine.',
      'KataGo executable: the program above; Model: the model file next to it; Config: the .cfg file next to it.',
      'Close the settings; KaTrain restarts the engine.',
    ],
    tr: [
      'Settings → General & Engine\'i açın.',
      'KataGo executable: yukarıdaki program; Model: yanındaki model dosyası; Config: yanındaki .cfg dosyası.',
      'Ayarları kapatın; KaTrain motoru yeniden başlatır.',
    ],
  ),
  GuiApp(
    name: 'GoGui',
    url: 'https://github.com/Remi-Coulom/gogui',
    platforms: ['windows', 'linux', 'macos'],
    games: ['go'],
    family: 'GTP',
    en: [
      'Program → New Program…',
      'Command: the whole command line above; Working directory: the program\'s folder.',
      'Program → Attach; then Game → Computer Color to let it play.',
    ],
    tr: [
      'Program → New Program…',
      'Command: yukarıdaki komut satırının tamamı; Working directory: programın klasörü.',
      'Program → Attach; oynatmak için Game → Computer Color.',
    ],
  ),
];

/// The guides that fit [e]: same protocol family and a shared game.
List<GuiApp> appsFor(EngineEntry e) => [
  for (final a in guiApps)
    if (e.games.entries.any(
      (g) =>
          a.games.contains(g.key) &&
          protocolFamily(g.value.protocol) == a.family,
    ))
      a,
];

class AppsGuidePage extends StatefulWidget {
  const AppsGuidePage({super.key, this.store, this.entry});

  final EngineStore? store;
  final EngineEntry? entry;

  @override
  State<AppsGuidePage> createState() => _AppsGuidePageState();
}

class _AppsGuidePageState extends State<AppsGuidePage> {
  String _game = 'all';

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final e = widget.entry, store = widget.store;
    final apps = e == null ? guiApps : appsFor(e);
    final games = <String>{for (final a in apps) ...a.games}.toList();
    final shown = [
      for (final a in apps)
        if (_game == 'all' || a.games.contains(_game)) a,
    ];
    final inst = e == null || store == null ? null : store.installed(e);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(e == null ? s.otherApps : '${s.otherApps} · ${e.name}'),
      ),
      body: ListView(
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
                  Text(
                    s.appsIntro,
                    style: TextStyle(color: p.muted, height: 1.5),
                  ),
                  if (e != null && store != null) ...[
                    SectionTitle(s.thisEngine, icon: Icons.memory_rounded),
                    CodeBlock(inst?.path ?? store.exeOf(e).path),
                    if (e.args.isNotEmpty) ...[
                      Text(
                        s.arguments,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      CodeBlock(store.argsFor(e).join(' ')),
                    ],
                    if (inst == null)
                      Text(
                        s.connectInstallFirst,
                        style: TextStyle(color: p.muted),
                      ),
                  ],
                  if (games.length > 1) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final g in ['all', ...games])
                          ChoiceChip(
                            label: Text(g == 'all' ? s.all : s.game(g)),
                            selected: _game == g,
                            onSelected: (_) => setState(() => _game = g),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        s.connectNoGui,
                        style: TextStyle(color: p.muted, height: 1.5),
                      ),
                    ),
                  for (final a in shown) _AppCard(app: a),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  const _AppCard({required this.app});

  final GuiApp app;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final note = app.note(s.tr);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Panel(
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.fromLTRB(14, 4, 10, 4),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            leading: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.accent.withAlpha(36),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                app.name.substring(0, 1),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: p.accent,
                ),
              ),
            ),
            title: Text(
              app.name,
              style: TextStyle(fontWeight: FontWeight.w800, color: p.text),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  Tag(app.family, colour: p.accent),
                  for (final g in app.games) Tag(s.game(g), colour: p.muted),
                  for (final pl in app.platforms)
                    Tag(_platformName(pl), colour: p.muted),
                ],
              ),
            ),
            children: [
              StepList(app.steps(s.tr)),
              if (note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    note,
                    style: TextStyle(color: p.muted, height: 1.45),
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => copyText(context, app.url),
                  icon: const Icon(Icons.link_rounded, size: 18),
                  label: Text(app.url),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _platformName(String p) => switch (p) {
  'windows' => 'Windows',
  'linux' => 'Linux',
  'macos' => 'macOS',
  'android' => 'Android',
  _ => p,
};
