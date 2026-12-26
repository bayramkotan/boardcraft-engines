// The lessons of Learn: what an engine is, how a program talks to it in
// each protocol, how to read its analysis, which options and networks
// matter, thinking time, Android, testing. English and Turkish; the other
// languages show the English.

/// One piece of a lesson.
sealed class LessonBlock {
  const LessonBlock();
}

class Para extends LessonBlock {
  const Para(this.en, this.tr);
  final String en, tr;
}

class Heading extends LessonBlock {
  const Heading(this.en, this.tr);
  final String en, tr;
}

class Tip extends LessonBlock {
  const Tip(this.en, this.tr);
  final String en, tr;
}

/// Terms and what they mean.
class Terms extends LessonBlock {
  const Terms(this.items);

  /// (term, English, Turkish).
  final List<(String, String, String)> items;
}

class Code extends LessonBlock {
  const Code(this.text);
  final String text;
}

/// A conversation: what the program sends (>) and the engine says (<).
class Talk extends LessonBlock {
  const Talk(this.lines);

  /// (true = sent by the program, the line, English note, Turkish note).
  final List<(bool, String, String, String)> lines;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.titleEn,
    required this.titleTr,
    required this.subEn,
    required this.subTr,
    required this.blocks,
    this.level = 1,
  });

  final String id;
  final String titleEn, titleTr, subEn, subTr;
  final List<LessonBlock> blocks;

  /// 1 basics, 2 everyday use, 3 for builders.
  final int level;

  String title(bool tr) => tr ? titleTr : titleEn;
  String sub(bool tr) => tr ? subTr : subEn;

  /// Minutes to read, roughly.
  int get minutes {
    var words = 0;
    for (final b in blocks) {
      words += switch (b) {
        Para(:final en) ||
        Heading(:final en) ||
        Tip(:final en) => en.split(' ').length,
        Terms(:final items) => items.fold(
          0,
          (a, t) => a + t.$2.split(' ').length + 2,
        ),
        Code(:final text) => text.split(' ').length ~/ 2,
        Talk(:final lines) => lines.length * 6,
      };
    }
    return (words / 180).ceil().clamp(1, 30);
  }
}

const lessons = <Lesson>[
  Lesson(
    id: 'engine',
    titleEn: 'What is an engine?',
    titleTr: 'Motor nedir?',
    subEn: 'A program that only thinks',
    subTr: 'Yalnız düşünen bir program',
    blocks: [
      Para(
        'A game engine is a program with no window and no board. It reads a position, searches the moves ahead and answers with the move it thinks best, together with how it judges the position.',
        'Oyun motoru penceresi ve tahtası olmayan bir programdır. Bir konumu okur, ilerideki hamleleri arar ve en iyi bulduğu hamleyi, konumu nasıl değerlendirdiğiyle birlikte yanıt olarak verir.',
      ),
      Para(
        'Everything you see — the board, the clock, the arrows — belongs to another program, the GUI (graphical user interface). BoardCraft is such a GUI. The GUI starts the engine, writes commands to it line by line and reads its answers.',
        'Gördüğünüz her şey — tahta, saat, oklar — başka bir programa, arayüze (GUI) aittir. BoardCraft böyle bir arayüzdür. Arayüz motoru başlatır, ona satır satır komut yazar ve yanıtlarını okur.',
      ),
      Heading('How it searches', 'Nasıl arar'),
      Para(
        'Classical engines look at a tree of moves: my move, the answer, my next move… They cut the branches that cannot matter (alpha-beta) and go one move deeper each round (iterative deepening). At the leaves an evaluation gives a number: material, safety, activity.',
        'Klasik motorlar bir hamle ağacına bakar: benim hamlem, karşılık, sonraki hamlem… Önemi olamayacak dalları keser (alfa-beta) ve her turda bir hamle daha derine iner (yinelemeli derinleşme). Yapraklarda bir değerlendirme bir sayı verir: malzeme, güvenlik, etkinlik.',
      ),
      Para(
        'Modern engines evaluate with a neural network. Stockfish uses NNUE, a small network fast enough for a normal processor; Lc0 and KataGo use large networks that learned by playing themselves, best on a graphics card.',
        'Modern motorlar bir sinir ağıyla değerlendirir. Stockfish NNUE kullanır: sıradan bir işlemcide yeterince hızlı küçük bir ağ. Lc0 ve KataGo kendi kendine oynayarak öğrenmiş büyük ağlar kullanır; ekran kartında en iyisini verir.',
      ),
      Terms([
        (
          'depth',
          'How many moves ahead the full search reached.',
          'Tam aramanın kaç hamle ileriye ulaştığı.',
        ),
        (
          'evaluation',
          'The engine\'s judgement in pawns (+1.00 = a pawn better) or a mate count.',
          'Motorun piyon cinsinden yargısı (+1,00 = bir piyon üstün) ya da mat sayısı.',
        ),
        (
          'principal variation',
          'The line of best moves for both sides the engine expects.',
          'Motorun her iki taraf için beklediği en iyi hamleler dizisi.',
        ),
        (
          'nodes per second',
          'How many positions it looks at each second: its speed.',
          'Saniyede kaç konuma baktığı: hızı.',
        ),
      ]),
      Tip(
        'BoardCraft Engines downloads engines and keeps them up to date; BoardCraft (and any GUI) then plays and analyses with them.',
        'BoardCraft Engines motorları indirir ve güncel tutar; BoardCraft (ve her arayüz) sonra onlarla oynar ve analiz eder.',
      ),
    ],
  ),
  Lesson(
    id: 'gui',
    titleEn: 'Engine and GUI',
    titleTr: 'Motor ve arayüz',
    subEn: 'Who does what, and how they find each other',
    subTr: 'Kim ne yapar, birbirlerini nasıl bulurlar',
    blocks: [
      Para(
        'The GUI owns the game: the rules, the clock, the moves played. The engine owns only the thinking. They talk through the engine\'s standard input and output — plain text, one command per line — in a protocol both know.',
        'Oyun arayüzündür: kurallar, saat, oynanan hamleler. Motorun işi yalnız düşünmektir. Motorun standart girdi ve çıktısı üzerinden konuşurlar — düz metin, her satıra bir komut — ikisinin de bildiği bir protokolle.',
      ),
      Terms([
        (
          'UCI',
          'Chess, and through UCI_Variant many variants (xiangqi, shatranj, makruk).',
          'Satranç ve UCI_Variant ile birçok varyant (xiangqi, Arap satrancı (şatranç), makruk).',
        ),
        (
          'USI',
          'Shogi; almost the same words as UCI.',
          'Shogi; neredeyse UCI ile aynı sözcükler.',
        ),
        (
          'UCCI',
          'An older Chinese protocol for xiangqi.',
          'Xiangqi için eski bir Çin protokolü.',
        ),
        (
          'GTP',
          'Go: commands such as play, genmove and boardsize.',
          'Go: play, genmove ve boardsize gibi komutlar.',
        ),
        ('Hub', 'International draughts (Scan).', 'Uluslararası dama (Scan).'),
      ]),
      Heading(
        'How BoardCraft finds the engines',
        'BoardCraft motorları nasıl bulur',
      ),
      Para(
        'On a computer this app writes registry.json in its folder: every installed engine with its program, arguments, protocol and options. BoardCraft reads it and lists the engines by itself.',
        'Bilgisayarda bu uygulama kendi klasörüne registry.json yazar: kurulu her motor, programı, argümanları, protokolü ve seçenekleriyle. BoardCraft onu okur ve motorları kendisi listeler.',
      ),
      Para(
        'On Android only the app that downloaded a program may run it, so this app runs an engine server: BoardCraft connects to 127.0.0.1:47811, asks for the list and starts an engine through it.',
        'Android\'de bir programı yalnız onu indiren uygulama çalıştırabilir; bu yüzden bu uygulama bir motor sunucusu çalıştırır: BoardCraft 127.0.0.1:47811\'e bağlanır, listeyi ister ve motoru onun üzerinden başlatır.',
      ),
      Tip(
        'Options you set on an engine\'s Options page go into the registry too, so BoardCraft starts the engine with them.',
        'Bir motorun Seçenekler sayfasında ayarladıklarınız da registry\'ye yazılır; BoardCraft motoru onlarla başlatır.',
      ),
    ],
  ),
  Lesson(
    id: 'uci',
    titleEn: 'UCI, step by step',
    titleTr: 'Adım adım UCI',
    subEn: 'A whole conversation with a chess engine',
    subTr: 'Bir satranç motoruyla baştan sona bir konuşma',
    level: 2,
    blocks: [
      Para(
        'Here is everything a GUI says to a UCI engine to get one move. You can type the same lines yourself in the Console.',
        'Bir arayüzün tek bir hamle almak için UCI motoruna söylediği her şey burada. Aynı satırları Konsol\'da kendiniz de yazabilirsiniz.',
      ),
      Talk([
        (true, 'uci', 'Are you a UCI engine?', 'UCI motoru musun?'),
        (false, 'id name Stockfish 19', 'Its name…', 'Adı…'),
        (
          false,
          'option name Hash type spin default 16 min 1 max 33554432',
          '…and every option it has',
          '…ve sahip olduğu her seçenek',
        ),
        (false, 'uciok', 'Ready to be configured', 'Ayarlanmaya hazır'),
        (
          true,
          'setoption name Threads value 4',
          'Set options before the search',
          'Seçenekler aramadan önce gönderilir',
        ),
        (
          true,
          'isready',
          'Wait until it has done everything',
          'Her şeyi bitirene kadar bekle',
        ),
        (false, 'readyok', '', ''),
        (
          true,
          'ucinewgame',
          'A new game: forget the old one',
          'Yeni oyun: eskisini unut',
        ),
        (
          true,
          'position startpos moves e2e4 e7e5',
          'The position: a start and the moves since',
          'Konum: başlangıç ve o andan beri oynananlar',
        ),
        (
          true,
          'go wtime 60000 btime 60000 winc 1000 binc 1000',
          'Think, with these clocks',
          'Bu saatlerle düşün',
        ),
        (
          false,
          'info depth 18 score cp 31 nps 2400000 pv g1f3 b8c6',
          'Its thoughts, many times a second',
          'Düşünceleri, saniyede birçok kez',
        ),
        (
          false,
          'bestmove g1f3 ponder b8c6',
          'The move it plays',
          'Oynadığı hamle',
        ),
        (true, 'quit', 'Done', 'Bitti'),
      ]),
      Heading('Moves and positions', 'Hamleler ve konumlar'),
      Para(
        'Moves are written as from-square and to-square: e2e4, g1f3; a promotion adds the piece: e7e8q. A position is either "startpos" or "fen" followed by a FEN string, then "moves" and the moves played from there.',
        'Hamleler çıkış ve varış karesiyle yazılır: e2e4, g1f3; terfide taş eklenir: e7e8q. Konum ya "startpos" ya da "fen" ve ardından bir FEN dizesidir; sonra "moves" ve oradan oynanan hamleler gelir.',
      ),
      Code(
        'position fen rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2 moves g1f3',
      ),
      Tip(
        'Sending "stop" ends a search early; the engine still answers with bestmove.',
        '"stop" göndermek aramayı erken bitirir; motor yine de bestmove ile yanıt verir.',
      ),
    ],
  ),
  Lesson(
    id: 'info',
    titleEn: 'Reading the analysis',
    titleTr: 'Analizi okumak',
    subEn: 'What every word of an info line means',
    subTr: 'Bir info satırındaki her sözcüğün anlamı',
    level: 2,
    blocks: [
      Code(
        'info depth 24 seldepth 33 multipv 1 score cp -18 nodes 51234567 nps 2611000 hashfull 412 tbhits 0 time 19620 pv d7d5 e4d5 d8d5',
      ),
      Terms([
        (
          'depth',
          'Moves ahead searched in full.',
          'Tam aranan hamle derinliği.',
        ),
        (
          'seldepth',
          'The deepest line looked at (captures and checks go further).',
          'Bakılan en derin dal (alış ve şahlar daha ileri gider).',
        ),
        (
          'multipv',
          'Which of the best lines this is, when several are shown.',
          'Birden çok devam gösterildiğinde bunun kaçıncı olduğu.',
        ),
        (
          'score cp',
          'Centipawns from the side to move: -18 = the side to move is 0.18 pawn worse.',
          'Sırası gelen tarafa göre santipiyon: -18 = sırası gelen 0,18 piyon kötü.',
        ),
        (
          'score mate',
          'Mate in so many moves; negative: being mated.',
          'Şu kadar hamlede mat; eksi: mat oluyor.',
        ),
        (
          'lowerbound / upperbound',
          'The score is at least / at most this; the search has not settled yet.',
          'Değer en az / en çok budur; arama henüz oturmadı.',
        ),
        (
          'nodes, nps',
          'Positions looked at, and how many per second.',
          'Bakılan konum sayısı ve saniyedeki sayısı.',
        ),
        (
          'hashfull',
          'How full the hash table is, per thousand.',
          'Hash tablosunun bindeki doluluğu.',
        ),
        (
          'tbhits',
          'Positions found in endgame tables.',
          'Oyun sonu tablolarında bulunan konumlar.',
        ),
        (
          'pv',
          'The best line both sides are expected to play.',
          'İki tarafın oynaması beklenen en iyi devam.',
        ),
      ]),
      Para(
        'A score is always from the side to move in UCI. BoardCraft turns it to White\'s point of view for the evaluation bar, as most GUIs do.',
        'UCI\'de değer hep sırası gelen tarafa göredir. BoardCraft değerlendirme çubuğu için onu çoğu arayüz gibi Beyaz\'ın gözünden çevirir.',
      ),
      Tip(
        'Depth is not the same across engines: Stockfish at depth 30 and Lc0 at depth 12 can be equally deep in practice. Compare engines by results, not by depth.',
        'Derinlik motorlar arasında aynı şey değildir: derinlik 30\'daki Stockfish ile derinlik 12\'deki Lc0 pratikte aynı derinlikte olabilir. Motorları derinlikle değil sonuçla karşılaştırın.',
      ),
    ],
  ),
  Lesson(
    id: 'options',
    titleEn: 'Options that matter',
    titleTr: 'Önemli seçenekler',
    subEn: 'Hash, threads, lines, strength',
    subTr: 'Hash, çekirdek, devamlar, güç',
    level: 2,
    blocks: [
      Para(
        'Each engine lists its options when it starts (the Options page shows them). Most have sensible defaults; a few are worth setting.',
        'Her motor başlarken seçeneklerini sıralar (Seçenekler sayfası bunları gösterir). Çoğunun varsayılanı yerindedir; birkaçını ayarlamaya değer.',
      ),
      Terms([
        (
          'Threads',
          'Processor threads. Up to the number of cores the engine gets clearly stronger; leave one free on a phone.',
          'İşlemci çekirdekleri. Çekirdek sayısına kadar motor belirgin güçlenir; telefonda birini boş bırakın.',
        ),
        (
          'Hash',
          'Memory (MB) to remember searched positions. 256–1024 MB for long analysis on a computer, 64–128 MB on a phone.',
          'Aranan konumları hatırlama belleği (MB). Bilgisayarda uzun analiz için 256–1024 MB, telefonda 64–128 MB.',
        ),
        (
          'MultiPV',
          'Shows that many best lines. Good for learning, a little weaker for play.',
          'O kadar en iyi devamı gösterir. Öğrenmek için iyi, oyunda biraz zayıflatır.',
        ),
        (
          'Skill Level',
          'Stockfish plays worse on purpose (0–20).',
          'Stockfish bilerek kötü oynar (0–20).',
        ),
        (
          'UCI_LimitStrength + UCI_Elo',
          'Plays like a player of that rating.',
          'O puandaki bir oyuncu gibi oynar.',
        ),
        (
          'Ponder',
          'Thinks on the opponent\'s time. Only for games with a clock.',
          'Rakibin süresinde düşünür. Yalnız saatli oyunlar için.',
        ),
        (
          'Move Overhead',
          'Time kept back for slow connections (ms).',
          'Yavaş bağlantılar için ayrılan süre (ms).',
        ),
        (
          'SyzygyPath',
          'Folder of endgame tables: perfect play with few pieces.',
          'Oyun sonu tablolarının klasörü: az taşla kusursuz oyun.',
        ),
      ]),
      Tip(
        'BoardCraft sets the strength (Skill Level, Elo) and the number of lines itself for each game; what you set here is where it starts.',
        'BoardCraft gücü (Skill Level, Elo) ve devam sayısını her oyunda kendisi ayarlar; burada ayarladığınız başlangıç noktasıdır.',
      ),
    ],
  ),
  Lesson(
    id: 'time',
    titleEn: 'Thinking time',
    titleTr: 'Düşünme süresi',
    subEn: 'Clocks, fixed time, depth and endless search',
    subTr: 'Saatler, sabit süre, derinlik ve sonsuz arama',
    level: 2,
    blocks: [
      Para(
        'The "go" command tells the engine how long it may think. With clocks it plans its own time; the other forms fix the effort.',
        '"go" komutu motora ne kadar düşüneceğini söyler. Saatle kendi süresini planlar; diğer biçimler emeği sabitler.',
      ),
      Terms([
        (
          'go wtime 300000 btime 300000 winc 2000 binc 2000',
          'Five minutes each plus two seconds a move.',
          'Herkese beş dakika, hamle başına iki saniye.',
        ),
        (
          'go movestogo 40 wtime … btime …',
          'So many moves until the next time control.',
          'Bir sonraki süre kontrolüne kalan hamle.',
        ),
        ('go movetime 2000', 'Exactly two seconds.', 'Tam iki saniye.'),
        (
          'go depth 20',
          'Until depth 20, however long it takes.',
          'Ne kadar sürerse sürsün derinlik 20\'ye kadar.',
        ),
        (
          'go nodes 1000000',
          'A million positions: the same effort on any computer.',
          'Bir milyon konum: her bilgisayarda aynı emek.',
        ),
        (
          'go infinite',
          'Until "stop": analysis.',
          '"stop" gelene kadar: analiz.',
        ),
        (
          'go ponder',
          'Think on the expected reply; "ponderhit" when it comes.',
          'Beklenen karşılık üzerinde düşün; gelince "ponderhit".',
        ),
      ]),
      Heading('Shogi and go', 'Shogi ve go'),
      Para(
        'USI adds byoyomi: go btime 0 wtime 0 byoyomi 10000 is ten seconds a move. GTP sets clocks with time_settings 300 30 1 (main time, byoyomi time, stones) and reports them with time_left.',
        'USI byoyomi ekler: go btime 0 wtime 0 byoyomi 10000 hamle başına on saniyedir. GTP saatleri time_settings 300 30 1 (ana süre, byoyomi süresi, taş) ile kurar, time_left ile bildirir.',
      ),
    ],
  ),
  Lesson(
    id: 'nets',
    titleEn: 'Networks',
    titleTr: 'Ağlar',
    subEn: 'NNUE, Lc0, Maia, KataGo and their files',
    subTr: 'NNUE, Lc0, Maia, KataGo ve dosyaları',
    level: 2,
    blocks: [
      Para(
        'A network is a file of numbers learned from millions of games. Some engines carry theirs inside the program (Stockfish); others need it next to them, which is why this app downloads data files with them and fills in options such as EvalFile or arguments such as -model.',
        'Ağ, milyonlarca oyundan öğrenilmiş sayılardan oluşan bir dosyadır. Bazı motorlar onu programın içinde taşır (Stockfish); diğerleri yanında ister. Bu uygulama bu yüzden veri dosyalarını onlarla birlikte indirir ve EvalFile gibi seçenekleri ya da -model gibi argümanları doldurur.',
      ),
      Terms([
        (
          'NNUE',
          'Small, fast networks on the processor: Stockfish, Pikafish, Fairy-Stockfish, Berserk…',
          'İşlemcide çalışan küçük, hızlı ağlar: Stockfish, Pikafish, Fairy-Stockfish, Berserk…',
        ),
        (
          'Lc0',
          'Large networks learned by self-play, AlphaZero style; fast on a graphics card, slow on a processor.',
          'Kendi kendine oynayarak öğrenmiş büyük ağlar, AlphaZero tarzı; ekran kartında hızlı, işlemcide yavaş.',
        ),
        (
          'Maia',
          'Lc0 networks trained on human games of one rating: they play like people, mistakes included.',
          'Belli bir puandaki insan oyunlarıyla eğitilmiş Lc0 ağları: insan gibi oynarlar, hatalar dahil.',
        ),
        (
          'KataGo',
          'The strongest open go engine; its model and config files come with it.',
          'En güçlü açık go motoru; model ve yapılandırma dosyaları onunla gelir.',
        ),
      ]),
      Tip(
        'For Maia, search must stay tiny (one node) to keep it human: BoardCraft does this when you pick Maia.',
        'Maia\'nın insan gibi kalması için arama çok küçük (tek düğüm) olmalıdır: Maia\'yı seçtiğinizde BoardCraft bunu yapar.',
      ),
    ],
  ),
  Lesson(
    id: 'usi',
    titleEn: 'Shogi: USI',
    titleTr: 'Shogi: USI',
    subEn: 'The same idea with shogi words',
    subTr: 'Aynı fikir, shogi sözcükleriyle',
    level: 2,
    blocks: [
      Talk([
        (true, 'usi', '', ''),
        (false, 'id name Fairy-Stockfish 14  ·  usiok', '', ''),
        (
          true,
          'setoption name USI_Hash value 256',
          'USI_Hash and USI_Ponder are the shogi names',
          'USI_Hash ve USI_Ponder shogi adlarıdır',
        ),
        (true, 'isready', '', ''),
        (false, 'readyok', '', ''),
        (true, 'usinewgame', '', ''),
        (
          true,
          'position startpos moves 7g7f 3c3d',
          'Squares are file then rank: 7g, 3c',
          'Kareler önce sütun sonra satır: 7g, 3c',
        ),
        (
          true,
          'go btime 0 wtime 0 byoyomi 5000',
          'Five seconds a move',
          'Hamle başına beş saniye',
        ),
        (false, 'bestmove 2g2f', '', ''),
      ]),
      Para(
        'A drop is written with the piece and an asterisk: P*5e drops a pawn on 5e. A promotion adds a plus: 8h2b+. Positions use SFEN: "position sfen lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1".',
        'Elden koyma taş ve yıldızla yazılır: P*5e piyonu 5e\'ye koyar. Terfiye artı eklenir: 8h2b+. Konumlar SFEN ile verilir: "position sfen lnsgkgsnl/1r5b1/ppppppppp/9/9/9/PPPPPPPPP/1B5R1/LNSGKGSNL b - 1".',
      ),
      Tip(
        'Fairy-Stockfish speaks USI when the first word it hears is "usi"; set UCI_Variant to shogi.',
        'Fairy-Stockfish ilk duyduğu sözcük "usi" olunca USI konuşur; UCI_Variant\'ı shogi yapın.',
      ),
    ],
  ),
  Lesson(
    id: 'variants',
    titleEn: 'Xiangqi, janggi and variants',
    titleTr: 'Xiangqi, janggi ve varyantlar',
    subEn: 'One protocol, many games',
    subTr: 'Tek protokol, birçok oyun',
    level: 2,
    blocks: [
      Para(
        'Variant engines speak UCI and learn the game from one option: setoption name UCI_Variant value xiangqi (or janggi, shatranj, makruk, shogi…). After that "position startpos" is that game\'s start.',
        'Varyant motorları UCI konuşur ve oyunu tek bir seçenekten öğrenir: setoption name UCI_Variant value xiangqi (ya da janggi, shatranj, makruk, shogi…). Bundan sonra "position startpos" o oyunun başlangıcıdır.',
      ),
      Code(
        'setoption name UCI_Variant value shatranj\nposition startpos moves e2e3 d7d6\ngo movetime 1000',
      ),
      Para(
        'Pikafish plays only xiangqi and needs no variant; its network file sits next to it. The xiangqi board is nine files (a–i) and ten ranks (0–9): h2e2 is the cannon to the centre.',
        'Pikafish yalnız xiangqi oynar, varyant istemez; ağ dosyası yanında durur. Xiangqi tahtası dokuz sütun (a–i) ve on satırdır (0–9): h2e2 topu merkeze getirir.',
      ),
      Para(
        'Janggi, Korean chess, is UCI_Variant janggi. Its board is the xiangqi board without a river, ranks 1–10; a pass is written as the general moving to its own point (e2e2).',
        'Janggi (Kore satrancı) UCI_Variant janggi\'dir. Tahtası nehirsiz xiangqi tahtasıdır, satırlar 1–10; pas, generalin kendi noktasına gitmesi olarak yazılır (e2e2).',
      ),
      Para(
        'BoardCraft Shatranj plays shatranj and makruk with their old rules: the firzan, the leaping alfil, baring the king, the counting rules of makruk.',
        'BoardCraft Shatranj Arap satrancını (şatranç) ve makruku eski kurallarıyla oynar: firzan, sıçrayan alfil, şahı yalnız bırakma, makrukun sayma kuralları.',
      ),
    ],
  ),
  Lesson(
    id: 'gtp',
    titleEn: 'Go: GTP',
    titleTr: 'Go: GTP',
    subEn: 'Commands, answers and analysis',
    subTr: 'Komutlar, yanıtlar ve analiz',
    level: 2,
    blocks: [
      Para(
        'Every GTP answer starts with "=" (or "?" for an error) and ends with an empty line.',
        'Her GTP yanıtı "=" ile (hatada "?") başlar ve boş bir satırla biter.',
      ),
      Talk([
        (true, 'boardsize 19', '', ''),
        (false, '=', '', ''),
        (true, 'komi 7.5', '', ''),
        (true, 'clear_board', '', ''),
        (
          true,
          'play B Q16',
          'Columns skip the letter I',
          'Sütunlarda I harfi yoktur',
        ),
        (
          true,
          'genmove W',
          'Play a move for white',
          'Beyaz için bir hamle oyna',
        ),
        (false, '= D4', '', ''),
        (
          true,
          'kata-analyze W 50',
          'KataGo: analysis every half second',
          'KataGo: her yarım saniyede analiz',
        ),
        (
          false,
          'info move D16 visits 812 winrate 0.47 scoreLead -0.8 pv D16 C3',
          '',
          '',
        ),
      ]),
      Para(
        'KataGo starts with arguments, not options: gtp -model <network> -config <file>. This app adds them for you; other programs need the same line.',
        'KataGo seçeneklerle değil argümanlarla başlar: gtp -model <ağ> -config <dosya>. Bu uygulama bunları sizin için ekler; diğer programlara da aynı satır gerekir.',
      ),
    ],
  ),
  Lesson(
    id: 'mancala',
    titleEn: 'The mancala protocol',
    titleTr: 'Mangala protokolü',
    subEn: 'BoardCraft Mancala, and driving it from a script',
    subTr: 'BoardCraft Mancala ve onu bir betikle kullanmak',
    level: 3,
    blocks: [
      Para(
        'BoardCraft Mancala speaks UCI words for mangala, Kalah and Oware. A move is a pit, 1–6 from the mover\'s left; a position lists the 14 counts (six pits and the store of each player).',
        'BoardCraft Mancala mangala, Kalah ve Oware için UCI sözcükleri konuşur. Hamle bir kuyudur, oynayanın solundan 1–6; konum 14 sayıyı sıralar (her oyuncunun altı kuyusu ve hazinesi).',
      ),
      Talk([
        (true, 'uci', '', ''),
        (false, 'id name BoardCraft Mancala 2.1  ·  uciok', '', ''),
        (
          true,
          'setoption name UCI_Variant value mangala',
          'mangala, kalah or oware',
          'mangala, kalah ya da oware',
        ),
        (
          true,
          'position startpos moves 4',
          'The fourth pit: an extra turn',
          'Dördüncü kuyu: tekrar sıra',
        ),
        (true, 'go movetime 1000', '', ''),
        (
          false,
          'info depth 16 score cp 210 pv 6 1 3',
          'Centi-stones from the side to move',
          'Sırası gelene göre santi-taş',
        ),
        (false, 'bestmove 6', '', ''),
      ]),
      Heading('From a script', 'Bir betikten'),
      Code(
        'import subprocess\n'
        'e = subprocess.Popen(["bc-mancala"], stdin=subprocess.PIPE,\n'
        '                     stdout=subprocess.PIPE, text=True)\n'
        'def say(line):\n'
        '    e.stdin.write(line + "\\n"); e.stdin.flush()\n'
        'say("uci"); say("position startpos"); say("go movetime 500")\n'
        'for line in e.stdout:\n'
        '    if line.startswith("bestmove"):\n'
        '        print(line.split()[1]); break\n'
        'say("quit")',
      ),
    ],
  ),
  Lesson(
    id: 'classics',
    titleEn: 'The old games',
    titleTr: 'Eski oyunlar',
    subEn: 'BoardCraft Classics: morris, hnefatafl, gomoku and more',
    subTr: 'BoardCraft Classics: Dokuz Taş, Hnefatafl, Gomoku ve dahası',
    level: 3,
    blocks: [
      Para(
        'BoardCraft Classics plays seven old games: nine men\'s morris, hnefatafl, alquerque, fanorona, fox and geese, konane and gomoku. It speaks UCI words, but its positions and moves are BoardCraft\'s own: a position is a code (side to move; the rows from the top, a capital letter for the first player\'s pieces, a small one for the second\'s, numbers for empty points; then the men in hand), a move is the square numbers it goes over.',
        'BoardCraft Classics yedi eski oyunu oynar: Dokuz Taş, Hnefatafl, Alquerque, Fanorona, Tilki ve Kazlar, Konane ve Gomoku. UCI sözcükleri konuşur ama konumları ve hamleleri BoardCraft\'ın kendisininkidir: konum bir koddur (sırası gelen taraf; yukarıdan satırlar, birinci oyuncunun taşları büyük, ikincininki küçük harf, boş noktalar sayı; sonra eldeki taşlar), hamle de geçtiği karelerin numaralarıdır.',
      ),
      Talk([
        (true, 'uci', '', ''),
        (false, 'id name BoardCraft Classics 2.1  ·  uciok', '', ''),
        (
          true,
          'setoption name UCI_Variant value morris',
          'morris, hnefatafl, tablut, brandubh, alquerque, fanorona, foxgeese, foxgeese17, konane, gomoku, gomokustd',
          'morris, hnefatafl, tablut, brandubh, alquerque, fanorona, foxgeese, foxgeese17, konane, gomoku, gomokustd',
        ),
        (
          true,
          'position code 0;7/7/7/7/7/7/7;9;9',
          'An empty morris board, nine men each in hand',
          'Boş Dokuz Taş tahtası, eldeki dokuzar taş',
        ),
        (true, 'go movetime 1000', '', ''),
        (
          false,
          'info depth 6 score cp 30 pv -1-24',
          '-1: a man from the hand onto point 24',
          '-1: elden 24. noktaya bir taş',
        ),
        (false, 'bestmove -1-24', '', ''),
      ]),
      Para(
        'Squares are numbered from the top left, row by row, from 0. A jump lists every stop ("2-12-22"), and the pieces it takes follow an x ("x7.17"). "moves" prints every legal move of the position, "d" the board.',
        'Kareler sol üstten başlayarak, satır satır, 0\'dan numaralanır. Bir atlama her durağı sıralar ("2-12-22"), aldığı taşlar x\'ten sonra gelir ("x7.17"). "moves" konumun bütün yasal hamlelerini, "d" tahtayı yazar.',
      ),
    ],
  ),
  Lesson(
    id: 'draughts',
    titleEn: 'Draughts',
    titleTr: 'Dama',
    subEn: 'BoardCraft Draughts and Scan: Turkish, checkers, 10x10',
    subTr: 'BoardCraft Draughts ve Scan: Türk daması, Checkers, 10x10',
    level: 3,
    blocks: [
      Para(
        'BoardCraft Draughts plays Turkish draughts, checkers and international draughts. Its words and position codes are those of BoardCraft Classics: A and a are men, B and b kings. A capture names every square it lands on, then the squares it empties.',
        'BoardCraft Draughts Türk daması, Checkers ve uluslararası dama oynar. Sözcükleri ve konum kodları BoardCraft Classics ile aynıdır: A ve a taş, B ve b damadır. Bir alış, konduğu her kareyi, sonra boşalttığı kareleri yazar.',
      ),
      Talk([
        (true, 'uci', '', ''),
        (false, 'id name BoardCraft Draughts 1.0  ·  uciok', '', ''),
        (
          true,
          'setoption name UCI_Variant value tr-draughts',
          'tr-draughts, checkers, intl-draughts',
          'tr-draughts, checkers, intl-draughts',
        ),
        (true, 'position startpos moves 40-32', '', ''),
        (true, 'go movetime 1000', '', ''),
        (
          false,
          'info depth 13 score cp 6 pv 23-31 46-38',
          'Squares count from the top left, row by row, from 0',
          'Kareler sol üstten, satır satır, 0\'dan sayılır',
        ),
        (false, 'bestmove 23-31', '', ''),
      ]),
      Para(
        'Scan plays the 10x10 board only and speaks Hub, the language of draughts programs. Its lines carry name=value pairs, a position is the side to move and the fifty dark squares.',
        'Scan yalnız 10x10 tahtada oynar ve dama programlarının dili olan Hub\'ı konuşur. Satırları ad=değer çiftleri taşır; konum, sırası gelen taraf ve elli koyu karedir.',
      ),
      Talk([
        (true, 'hub', '', ''),
        (false, 'id name=Scan version=3.1  ·  wait', '', ''),
        (true, 'init', '', ''),
        (false, 'ready', '', ''),
        (
          true,
          'pos pos=Wbbbbbbbbbbbbbbbbbbbbeeeeeeeeeewwwwwwwwwwwwwwwwwwww',
          'w and b men, W and B kings, e empty',
          'w ve b taş, W ve B dama, e boş',
        ),
        (true, 'level move-time=1', '', ''),
        (true, 'go think', '', ''),
        (false, 'done move=34-30', '', ''),
      ]),
    ],
  ),
  Lesson(
    id: 'android',
    titleEn: 'Engines on Android',
    titleTr: 'Android\'de motorlar',
    subEn: 'The engine server and its two commands',
    subTr: 'Motor sunucusu ve iki komutu',
    level: 3,
    blocks: [
      Para(
        'Android does not let one app run programs another app downloaded. So the engines stay here, and an engine server of this app runs them for others while its notification shows.',
        'Android bir uygulamanın başka bir uygulamanın indirdiği programları çalıştırmasına izin vermez. Bu yüzden motorlar burada kalır ve bu uygulamanın motor sunucusu, bildirimi görünürken onları başkaları için çalıştırır.',
      ),
      Terms([
        (
          'list',
          'Answers the registry (JSON) and closes.',
          'Registry\'yi (JSON) verir ve bağlantıyı kapatır.',
        ),
        (
          'run <id>',
          'Starts the engine; after "ok" every line goes to it and every line it prints comes back.',
          'Motoru başlatır; "ok"tan sonra her satır ona gider ve yazdığı her satır geri gelir.',
        ),
      ]),
      Code(
        'nc 127.0.0.1 47811\nrun stockfish\nok\nuci\nid name Stockfish 19\n…',
      ),
      Para(
        'The server stops by itself after ten minutes without a running engine, and BoardCraft starts it again when it needs an engine. The Engines page starts and stops it by hand.',
        'Sunucu, çalışan motor olmadan on dakika geçince kendiliğinden durur; BoardCraft motora ihtiyaç duyunca onu yeniden başlatır. Motorlar sayfası onu elle başlatır ve durdurur.',
      ),
    ],
  ),
  Lesson(
    id: 'strength',
    titleEn: 'Speed, strength and testing',
    titleTr: 'Hız, güç ve deneme',
    subEn: 'Bench, Elo and engine matches',
    subTr: 'Bench, Elo ve motor maçları',
    level: 3,
    blocks: [
      Para(
        'The speed test runs the engine\'s own "bench": a fixed set of positions searched to a fixed depth. It prints the nodes per second of this device. Twice the speed is worth roughly 50–70 Elo at fast time controls.',
        'Hız testi motorun kendi "bench"ini çalıştırır: sabit bir konum takımı sabit derinliğe kadar aranır. Bu cihazın saniyedeki düğüm sayısını yazar. İki kat hız, hızlı sürelerde kabaca 50–70 Elo eder.',
      ),
      Para(
        'Nodes per second cannot compare different engines: Lc0 looks at few positions very deeply, Stockfish at many quickly. Strength is measured only by playing games.',
        'Saniyedeki düğüm farklı motorları karşılaştıramaz: Lc0 az konuma çok derinden, Stockfish çok konuma hızlıca bakar. Güç yalnız oyun oynatarak ölçülür.',
      ),
      Heading('An engine match', 'Bir motor maçı'),
      Code(
        'cutechess-cli \\\n'
        '  -engine cmd=stockfish -engine cmd=berserk \\\n'
        '  -each proto=uci tc=10+0.1 option.Hash=64 \\\n'
        '  -games 2 -rounds 100 -repeat -concurrency 4 \\\n'
        '  -pgnout match.pgn',
      ),
      Tip(
        'Use many short games with paired openings (-repeat) — a hundred games are still a rough estimate, a few thousand are a measurement.',
        'Eşli açılışlarla (-repeat) çok sayıda kısa oyun oynatın — yüz oyun hâlâ kaba bir tahmindir, birkaç bin oyun bir ölçümdür.',
      ),
    ],
  ),
];
