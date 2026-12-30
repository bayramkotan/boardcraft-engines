// Every text the app shows, in English and Turkish here and through the
// part files below in fifteen more languages (made by tool/gen_strings.py
// from tool/i18n/<code>.json; a text not translated yet stays English).
// Long teaching texts (Learn, the guides for other apps) are English and
// Turkish; the other languages show the English.

import '../host.dart';
import '../prefs.dart';

part 'strings_de.dart';
part 'strings_es.dart';
part 'strings_fr.dart';
part 'strings_it.dart';
part 'strings_pt.dart';
part 'strings_ru.dart';
part 'strings_ja.dart';
part 'strings_zh.dart';
part 'strings_ar.dart';
part 'strings_fa.dart';
part 'strings_ur.dart';
part 'strings_hi.dart';
part 'strings_id.dart';
part 'strings_az.dart';
part 'strings_ko.dart';

class S {
  const S(this.lang);

  /// Language code, a key of [languages].
  final String lang;

  /// True for Turkish.
  bool get tr => lang == 'tr';

  /// Written from right to left.
  bool get rtl => rightToLeft.contains(lang);

  static const Set<String> rightToLeft = {'ar', 'fa', 'ur'};

  static S? _cached;

  /// The texts of the language chosen in the settings.
  static S get instance {
    final code = Prefs.instance.languageCode;
    final c = _cached;
    if (c != null && c.lang == code) return c;
    return _cached = of(code);
  }

  static S of(String code) => switch (code) {
    'tr' => const S('tr'),
    'de' => const SDe(),
    'es' => const SEs(),
    'fr' => const SFr(),
    'it' => const SIt(),
    'pt' => const SPt(),
    'ru' => const SRu(),
    'ja' => const SJa(),
    'zh' => const SZh(),
    'ar' => const SAr(),
    'fa' => const SFa(),
    'ur' => const SUr(),
    'hi' => const SHi(),
    'id' => const SId(),
    'az' => const SAz(),
    'ko' => const SKo(),
    _ => const S('en'),
  };

  /// Every language with its own name.
  static const Map<String, String> languages = {
    'en': 'English',
    'tr': 'Türkçe',
    'de': 'Deutsch',
    'es': 'Español',
    'fr': 'Français',
    'it': 'Italiano',
    'pt': 'Português',
    'ru': 'Русский',
    'ja': '日本語',
    'zh': '中文（简体）',
    'ar': 'العربية',
    'fa': 'فارسی',
    'ur': 'اردو',
    'hi': 'हिन्दी',
    'id': 'Bahasa Indonesia',
    'az': 'Azərbaycanca',
    'ko': '한국어',
  };

  String _t(String en, String trText) => tr ? trText : en;

  String get appTitle => 'BoardCraft Engines';
  String get subtitle => _t(
    'Engines for BoardCraft. Install one and BoardCraft finds it by itself.',
    'BoardCraft için motorlar. Kurduğunuz motoru BoardCraft kendisi bulur.',
  );
  String get all => _t('All', 'Tümü');
  String game(String id) => switch (id) {
    'chess' => _t('Chess', 'Satranç'),
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => _t('Turkish draughts', 'Türk daması'),
    'intl-draughts' => _t('International draughts', 'Uluslararası dama'),
    'checkers' => 'Checkers',
    'shatranj' => _t('Shatranj', 'Arap Satrancı (Şatranç)'),
    'mangala' => 'Mangala',
    'morris' => _t('Nine men\'s morris', 'Dokuz Taş'),
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => _t('Fox and geese', 'Tilki ve Kazlar'),
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };
  String get install => _t('Install', 'İndir');
  String get remove => _t('Remove', 'Kaldır');
  String get update => _t('Update', 'Güncelle');
  String get updateReady => _t('Update available', 'Güncelleme var');
  String get test => _t('Test', 'Dene');
  String get installed => _t('Installed', 'Kurulu');
  String get canInstall => _t('Ready to install', 'Kurulmayı bekleyenler');
  String get openConsole => _t('Open in the console', 'Konsolda aç');
  String get strength => _t('Strength', 'Güç');
  String get licenceLabel => _t('Licence', 'Lisans');
  String get sizeLabel => _t('Size', 'Boyut');
  String get useAnEngine =>
      _t('Use an engine elsewhere', 'Motoru başka yerde kullan');
  String get pickEngine => _t(
    'Choose an engine to see its page.',
    'Sayfasını görmek için bir motor seçin.',
  );
  String sinceFirst(int d) =>
      _t('+$d Elo since the first version', 'ilk sürümden beri +$d Elo');
  String get notForDevice =>
      _t('No build for this device', 'Bu cihaz için sürümü yok');
  String get downloading => _t('Downloading', 'İndiriliyor');
  String answered(String name) => _t('Answered: $name', 'Yanıt verdi: $name');
  String failed(String why) => _t('Failed: $why', 'Olmadı: $why');
  String get serverOn =>
      _t('Engine server is running', 'Motor sunucusu çalışıyor');
  String get serverOff =>
      _t('Engine server is stopped', 'Motor sunucusu durdu');
  String get oldAppTitle => _t(
    'The old BoardCraft Engines is still installed',
    'Eski BoardCraft Engines hâlâ kurulu',
  );
  String get oldAppBody => _t(
    'Its server gets in the way of this one. Remove it; download its engines again here.',
    'Onun sunucusu bununkinin yerini kaplıyor. Eskisini kaldırın, motorlarını buradan yeniden indirin.',
  );
  String get serverAsk =>
      _t('Start the engine server?', 'Motor sunucusu başlatılsın mı?');
  String get serverAskBody => _t(
    'BoardCraft needs it to play with the engines installed here. It runs in the background with a notification until you stop it.',
    'BoardCraft buradaki motorlarla oynamak için buna ihtiyaç duyar. Siz durdurana kadar bildirimle arka planda çalışır.',
  );
  String get rememberChoice => _t('Remember my choice', 'Seçimimi hatırla');
  String get no => _t('No', 'Hayır');
  String get start => _t('Start', 'Başlat');
  String get stop => _t('Stop', 'Durdur');
  String get atOpening => _t('At opening', 'Açılışta');
  String choiceName(String c) => switch (c) {
    'start' => _t('start', 'başlat'),
    'off' => _t('do not start', 'başlatma'),
    _ => _t('ask', 'sor'),
  };
  String get serverHint => _t(
    'BoardCraft plays with the installed engines through this server.',
    'BoardCraft kurulu motorlarla bu sunucu üzerinden oynar.',
  );
  String get desktopHint => _t(
    'BoardCraft on this computer reads the installed engines from:',
    'Bu bilgisayardaki BoardCraft kurulu motorları buradan okur:',
  );
  String get source => _t('Source', 'Kaynak');
  String get homepage => _t('Website', 'Web sitesi');
  String get engineSites =>
      _t('Websites of the engines', 'Motorların siteleri');
  String get engineSitesSub => _t(
    'Who made them, their websites and source code',
    'Kim yaptı, siteleri ve kaynak kodları',
  );
  String get engineSitesNote => _t(
    'Every one of these engines is the work of people who gave it years. A visit or a star on GitHub is a thank-you.',
    'Bu motorların her birinde yılların emeği var. Bir ziyaret ya da GitHub\'da bir yıldız, güzel bir teşekkürdür.',
  );
  String get forManyGames => _t('For many games', 'Birçok oyun için');
  String get refresh => _t('Refresh the catalogue', 'Kataloğu yenile');
  String engineCount(int n, int inst) =>
      _t('$inst of $n engines installed', '$n motordan $inst tanesi kurulu');
  String get openSource => _t('Open source', 'Açık kaynak');
  String get freeware => _t('Free, closed source', 'Ücretsiz, kapalı kaynak');
  String get confirmRemove =>
      _t('Remove this engine?', 'Bu motor kaldırılsın mı?');
  String get cancel => _t('Cancel', 'Vazgeç');
  String get search => _t('Search engines', 'Motor ara');
  String get ai => _t('AI / neural', 'Yapay zeka');

  // Connect guide
  String get connect => _t('Connect', 'Bağlan');
  String get connectTitle => _t('Connect', 'Bağlantı');
  String get connectSub => _t(
    'how it starts and how any GUI talks to it',
    'nasıl çalışır, bir arayüz onunla nasıl konuşur',
  );
  String get connectHow => _t('How it works', 'Nasıl çalışır');
  String connectStep1(String f) => _t(
    'The engine is a program without a window. A GUI starts it and writes $f commands to its input, one per line.',
    'Motor penceresi olmayan bir programdır. Arayüz onu başlatır ve girdisine satır satır $f komutları yazar.',
  );
  String get connectStep2 => _t(
    'The engine answers on its output: its name, its options, then its analysis and the move it chose.',
    'Motor çıktısına yanıt yazar: adını, ayarlarını, sonra analizini ve seçtiği hamleyi.',
  );
  String get connectStep3 => _t(
    'Before the first search the GUI sets the options below; without them the engine may play another game or miss its network.',
    'İlk aramadan önce arayüz aşağıdaki ayarları gönderir; onlar olmadan motor başka bir oyun oynayabilir ya da ağını bulamaz.',
  );
  String connectStep4(String f) => _t(
    'Any GUI that speaks $f can use it: point it at the program and choose $f.',
    '$f konuşan her arayüz onu kullanabilir: programı gösterin ve $f seçin.',
  );
  String get connectStart => _t('Starting it', 'Başlatmak');
  String get connectProgram => _t('Program', 'Program');
  String get connectCommand => _t(
    'Command line (try it in a terminal)',
    'Komut satırı (terminalde deneyin)',
  );
  String get connectArgs => _t(
    'These arguments are part of the command: give them in the GUI\'s "arguments" field too.',
    'Bu argümanlar komutun parçasıdır: arayüzün "argümanlar" alanına da yazın.',
  );
  String get connectInstallFirst => _t(
    'Install the engine first; the program appears at this path.',
    'Önce motoru indirin; program bu yolda belirir.',
  );
  String get connectOptions => _t('Options to set', 'Gönderilecek ayarlar');
  String get connectAndroid => _t(
    'Android lets only this app run the programs it downloaded, so its engine server runs them: connect to 127.0.0.1:$hostPort on this device and send "run <id>"; after "ok" the connection is the engine.',
    'Android indirilen programları yalnız bu uygulamaya çalıştırtır; bu yüzden onları motor sunucusu çalıştırır: bu cihazda 127.0.0.1:$hostPort adresine bağlanın ve "run <id>" gönderin; "ok" geldikten sonra bağlantı motorun kendisidir.',
  );
  String get connectAndroidShell =>
      _t('in Termux, with the server started', 'Termux\'ta, sunucu açıkken');
  String get connectAndroidApps => _t(
    'An Android GUI can do the same through a socket ("list" gives every installed engine as JSON). BoardCraft does exactly this.',
    'Bir Android arayüzü aynısını soketle yapabilir ("list" kurulu motorları JSON olarak verir). BoardCraft tam olarak bunu yapar.',
  );
  String get connectMacos => _t(
    'No macOS build yet. The engine builds from its source with the usual make and a C/C++ compiler:',
    'Henüz macOS sürümü yok. Motor kaynağından make ve bir C/C++ derleyicisiyle derlenir:',
  );
  String connectSession(String f) =>
      _t('A first $f session', 'İlk $f konuşması');
  String get connectOtherGuis => _t('In other GUIs', 'Başka arayüzlerde');
  String connectGuiHow(String f) => _t(
    'In the GUI\'s engine manager: add a new engine, choose the program above, protocol $f, add the arguments and options if any. Tap a name to copy its address.',
    'Arayüzün motor yöneticisinde: yeni motor ekleyin, yukarıdaki programı seçin, protokol $f; varsa argümanları ve ayarları ekleyin. Adresini kopyalamak için bir ada dokunun.',
  );
  String get connectNoGui => _t(
    'No other GUI plays mancala with engines yet. The protocol is plain text (see above): a short script can drive it.',
    'Mangala için motor kullanan başka bir arayüz henüz yok. Protokol düz metindir (yukarıda): kısa bir betik onu kullanabilir.',
  );
  String get connectBoardCraft => _t('BoardCraft', 'BoardCraft');
  String get connectBoardCraftBody => _t(
    'BoardCraft needs none of this: it finds the installed engines by itself (registry.json on desktop, the engine server on Android) and lists them in its engine choices.',
    'BoardCraft\'ın bunlara ihtiyacı yok: kurulu motorları kendisi bulur (masaüstünde registry.json, Android\'de motor sunucusu) ve motor seçeneklerinde listeler.',
  );
  String get copy => _t('Copy', 'Kopyala');
  String get copied => _t('Copied', 'Kopyalandı');

  String get checksumFailed => _t(
    'The download is damaged (checksum does not match); it was not installed.',
    'İndirilen dosya bozuk (sağlama toplamı tutmuyor); kurulmadı.',
  );
  String get benchTitle => _t('Speed test', 'Hız testi');
  String get benchRunning => _t('Speed test running…', 'Hız testi çalışıyor…');
  String get benchNone =>
      _t('This engine has no speed test.', 'Bu motorun hız testi yok.');
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return _t('Speed: $v nodes per second', 'Hız: saniyede $v düğüm');
  }

  String get openFolder => _t('Open the folder', 'Klasörü aç');
  String get themeLabel => _t('Theme', 'Tema');
  String themeName(String t) => switch (t) {
    'dark' => _t('dark', 'koyu'),
    'light' => _t('light', 'açık'),
    'black' => _t('black', 'siyah'),
    _ => _t('system', 'sistem'),
  };

  // Navigation
  String get navEngines => _t('Engines', 'Motorlar');
  String get navConsole => _t('Console', 'Konsol');
  String get navLearn => _t('Learn', 'Öğren');
  String get navSettings => _t('Settings', 'Ayarlar');

  // Engines page and engine page
  String get nothingFound => _t('No engine matches.', 'Eşleşen motor yok.');
  String updatesWaiting(int n) => n == 1
      ? _t('1 engine has an update', '1 motorun güncellemesi var')
      : _t('$n engines have updates', '$n motorun güncellemesi var');
  String get updateAll => _t('Update all', 'Hepsini güncelle');
  String get ownEngine =>
      _t('Added from this computer', 'Bu bilgisayardan eklendi');
  String get confirmRemoveOwn => _t(
    'Remove it from the list? The program itself stays where it is.',
    'Listeden kaldırılsın mı? Programın kendisi yerinde kalır.',
  );
  String get notInstalled => _t('Not installed', 'Kurulu değil');
  String get tools => _t('Tools', 'Araçlar');
  String get options => _t('Options', 'Seçenekler');
  String get optionsSub =>
      _t('Every setting the engine has', 'Motorun her ayarı');
  String optionsChanged(int n) =>
      _t('$n changed from the default', 'Varsayılandan $n değişiklik');
  String get noOptionsShort =>
      _t('This protocol has no options', 'Bu protokolde seçenek yok');
  String get consoleSub =>
      _t('Talk to it, watch it think', 'Onunla konuşun, düşünmesini izleyin');
  String get otherApps => _t('Other apps', 'Başka uygulamalar');
  String get otherAppsSub => _t(
    'Arena, Cute Chess, Sabaki and more',
    'Arena, Cute Chess, Sabaki ve diğerleri',
  );
  String get details => _t('Details', 'Ayrıntılar');
  String get arguments => _t('Arguments', 'Argümanlar');
  String get authorLabel => _t('Author', 'Yazar');
  String get buildLabel => _t('Build', 'Derleme');
  String get dataFiles => _t('Data files', 'Veri dosyaları');
  String get stepByStep => _t('Step-by-step guides', 'Adım adım rehberler');

  // Options
  String get optionsHint => _t(
    'Read from the engine itself. Changed values are kept in the registry: BoardCraft and other programs that read it start the engine with them. The variant and the network of each game are set for you.',
    'Doğrudan motordan okundu. Değiştirdikleriniz registry\'de saklanır: BoardCraft ve onu okuyan programlar motoru bunlarla başlatır. Her oyunun varyantı ve ağı sizin için ayarlanır.',
  );
  String get optionsSaved =>
      _t('Options saved to the registry', 'Seçenekler registry\'ye kaydedildi');
  String saveOptions(int n) => n == 0
      ? _t('Save: back to the defaults', 'Kaydet: varsayılanlara dön')
      : _t('Save $n changes', '$n değişikliği kaydet');
  String get unsavedTitle =>
      _t('Leave without saving?', 'Kaydetmeden çıkılsın mı?');
  String get unsavedBody => _t(
    'The changes you made here will be lost.',
    'Burada yaptığınız değişiklikler kaybolur.',
  );
  String get discard => _t('Discard', 'Vazgeç');
  String get keepEditing => _t('Keep editing', 'Düzenlemeye devam');
  String get readAgain =>
      _t('Read the options again', 'Seçenekleri yeniden oku');
  String get resetAll => _t('All to default', 'Hepsi varsayılana');
  String get resetOption => _t('Back to default', 'Varsayılana dön');
  String get searchOptions => _t('Search options', 'Seçenek ara');
  String get noOptions =>
      _t('This engine offers no options.', 'Bu motor hiç seçenek sunmuyor.');
  String get commonOptions => _t('Most used', 'En çok kullanılanlar');
  String allOptions(int n) => _t('All the others ($n)', 'Diğerleri ($n)');
  String get defaultLabel => _t('default', 'varsayılan');
  String get empty => _t('empty', 'boş');

  // Console
  String get consoleIntro => _t(
    'Start an engine and talk to it in its own protocol.',
    'Bir motoru başlatın ve onunla kendi protokolünde konuşun.',
  );
  String consoleStarted(String name) => _t('$name started', '$name başladı');
  String get copyLog => _t('Copy everything', 'Hepsini kopyala');
  String get clear => _t('Clear', 'Temizle');
  String get chooseEngine => _t('Choose an engine', 'Bir motor seçin');
  String get consoleIdle => _t('not running', 'çalışmıyor');
  String get hideInfo => _t('Hide info', 'info gizle');
  String get typeCommand => _t('Type a command', 'Bir komut yazın');
  String get startFirst => _t('Start the engine first', 'Önce motoru başlatın');
  String get consoleEmpty => _t(
    'Press Analyse for a ready-made start, or Start and type commands yourself. Lines you send are gold, the engine\'s answers grey.',
    'Hazır bir başlangıç için Analiz\'e basın ya da Başlat deyip komutları kendiniz yazın. Gönderdikleriniz altın, motorun yanıtları gri renkte.',
  );
  String get consoleNoEngine => _t(
    'No engine is installed yet. Install one on the Engines page and come back to talk to it.',
    'Henüz kurulu motor yok. Motorlar sayfasından birini kurun ve onunla konuşmak için geri gelin.',
  );
  String get analyse => _t('Analyse', 'Analiz');
  String get askMove => _t('Ask a move', 'Hamle iste');
  String get depthLabel => _t('Depth', 'Derinlik');
  String get speedLabel => _t('Speed', 'Hız');
  String get nodesLabel => _t('Nodes', 'Düğüm');
  String get timeLabel => _t('Time', 'Süre');
  String bestMove(String m) => _t('Best move: $m', 'En iyi hamle: $m');

  // Guides for other apps
  String get appsIntro => _t(
    'Every engine here works in other programs too. Open an app for the exact steps; the program and its arguments are ready to copy.',
    'Buradaki her motor başka programlarda da çalışır. Tam adımlar için bir uygulamayı açın; program ve argümanları kopyalanmaya hazır.',
  );
  String get thisEngine => _t('This engine', 'Bu motor');
  String get assistant => _t('Assistant', 'Yardımcı');
  String get assistantTitle => _t(
    'Use an engine in another program',
    'Bir motoru başka bir programda kullanın',
  );
  String get assistantSub => _t(
    'Arena, Cute Chess, DroidFish, Sabaki… step by step',
    'Arena, Cute Chess, DroidFish, Sabaki… adım adım',
  );
  String get assistantIntro => _t(
    'Pick the program you play or analyse in and one of your engines: you get the exact steps for that program, with the engine\'s path and arguments ready to copy.',
    'Oynadığınız ya da analiz ettiğiniz programı ve motorlarınızdan birini seçin: o programa özel adımları, motorun yolu ve argümanları kopyalanmaya hazır olarak görürsünüz.',
  );
  String get assistantWhichApp => _t('Which program?', 'Hangi program?');
  String get assistantWhichEngine => _t('Which engine?', 'Hangi motor?');
  String assistantDoThis(String app) =>
      _t('In $app, do this', '$app içinde şunları yapın');
  String get assistantAllApps => _t(
    'Show programs for other devices too',
    'Başka cihazların programlarını da göster',
  );
  String get assistantThisDevice =>
      _t('Only programs for this device', 'Yalnız bu cihazın programları');
  String assistantNoEngine(String app) => _t(
    'None of your installed engines plays in $app yet. Install one that plays its game from the Engines page.',
    'Kurulu motorlarınızdan hiçbiri henüz $app ile oynamıyor. Motorlar sayfasından o oyunu oynayan bir motor kurun.',
  );
  String get assistantAndroidNote => _t(
    'On Android another app cannot start a program of this app by itself: keep the engine server on (Settings, Server) and connect to it, or use the app\'s own engine import if it has one.',
    'Android\'de başka bir uygulama bu uygulamanın programını kendisi başlatamaz: motor sunucusunu açık tutun (Ayarlar, Sunucu) ve ona bağlanın ya da o uygulamanın kendi motor ekleme özelliğini kullanın.',
  );
  String get compareEngines => _t('Compare engines', 'Motorları karşılaştır');
  String get compareSub => _t(
    'Elo, differences and expected scores',
    'Elo, farklar ve beklenen skorlar',
  );
  String get compareTitle =>
      _t('How strong is each engine?', 'Hangi motor ne kadar güçlü?');
  String get compareIntro => _t(
    'Tap an engine to compare the others with it: the Elo difference and the score it predicts in a match.',
    'Bir motora dokunun, diğerleri onunla karşılaştırılsın: Elo farkı ve bir maçta beklenen skor.',
  );
  String get ratingsChess => _t('Chess (CCRL)', 'Satranç (CCRL)');
  String get ratingsOwn => _t('BoardCraft engines', 'BoardCraft motorları');
  String get ratingsChessSource => _t(
    'CCRL Blitz (2 min + 1 s), best version of each engine, 5 December 2026. The engines here may be other versions.',
    'CCRL Blitz (2 dk + 1 sn), her motorun en iyi sürümü, 5 Aralık 2026. Buradaki motorlar başka sürümler olabilir.',
  );
  String get ratingsOwnSource => _t(
    'Measured by BoardCraft: each version against the previous one, the first measured version = 1500. Not comparable with the chess list.',
    'BoardCraft\'ın ölçümü: her sürüm bir öncekine karşı, ilk ölçülen sürüm = 1500. Satranç listesiyle karşılaştırılamaz.',
  );
  String get ratingsNotes => _t(
    'Ratings are on many cores; on a phone every engine is weaker, by about the same amount. Leela Chess Zero is listed on a graphics card with a big network: here it runs on the processor with a small network and is far weaker. Maia plays like a human of its rating (1100, 1500, 1900) and is not on this list.',
    'Puanlar çok çekirdekte; telefonda her motor aşağı yukarı aynı ölçüde zayıflar. Leela Chess Zero listede ekran kartı ve büyük ağla: burada işlemcide küçük ağla çalışır ve çok daha zayıftır. Maia kendi puanındaki bir insan gibi oynar (1100, 1500, 1900), bu listede yoktur.',
  );
  String compareHow(String name) => _t(
    'Compared with $name: + stronger, − weaker; the percentage is the score expected against it.',
    '$name ile karşılaştırma: + daha güçlü, − daha zayıf; yüzde, ona karşı beklenen skordur.',
  );
  String get reference => _t('reference', 'referans');
  String get ratingGpu => _t('(graphics card)', '(ekran kartı)');

  // Learn
  String get learnIntro => _t(
    'How engines think and how programs talk to them — from the first idea to driving one yourself.',
    'Motorlar nasıl düşünür ve programlar onlarla nasıl konuşur — ilk fikirden birini kendiniz yönetmeye kadar.',
  );
  String learnLevel(int level) => switch (level) {
    1 => _t('First steps', 'İlk adımlar'),
    2 => _t('Everyday use', 'Günlük kullanım'),
    _ => _t('Going further', 'Daha ileri'),
  };
  String get learnPractice => _t('Put it to work', 'Uygulamaya dökün');
  String get learnAppsSub => _t(
    'Step-by-step guides for 18 programs',
    '18 program için adım adım rehberler',
  );
  String get learnConsoleSub => _t(
    'Type the commands of the lessons yourself',
    'Derslerdeki komutları kendiniz yazın',
  );
  String get startHere => _t('Start here', 'Buradan başlayın');
  String get continueLearning => _t('Next lesson', 'Sıradaki ders');
  String lessonsDone(int done, int all) =>
      _t('$done of $all lessons read', '$all dersten $done tanesi okundu');
  String minutes(int n) => _t('$n min', '$n dk');
  String nextLesson(String title) => _t('Next: $title', 'Sıradaki: $title');
  String get allLessonsDone => _t('That was the last lesson', 'Son ders buydu');

  // Settings
  String get appearance => _t('Appearance', 'Görünüm');
  String get languageLabel => _t('Language', 'Dil');
  String get systemLanguage => _t('System', 'Sistem');
  String get accentLabel => _t('Accent colour', 'Vurgu rengi');
  String accentName(String a) => switch (a) {
    'emerald' => _t('Emerald', 'Zümrüt'),
    'ocean' => _t('Ocean', 'Okyanus'),
    'violet' => _t('Violet', 'Menekşe'),
    'coral' => _t('Coral', 'Mercan'),
    'slate' => _t('Slate', 'Arduvaz'),
    'rose' => _t('Rose', 'Gül'),
    'teal' => _t('Teal', 'Deniz mavisi'),
    'amber' => _t('Amber', 'Kehribar'),
    _ => _t('Brass', 'Pirinç'),
  };
  String get engineServer => _t('Engine server', 'Motor sunucusu');
  String get serverIdleNote => _t(
    'When it has stopped, BoardCraft starts it again as soon as it needs an engine.',
    'Durduğunda BoardCraft bir motora ihtiyaç duyunca onu yeniden başlatır.',
  );
  String get customPort => _t('Custom port', 'Özel port');
  String get customPortNote => _t(
    'Off: the default 47811. If you change it, set the same port in BoardCraft (Settings, Engines).',
    'Kapalı: varsayılan 47811. Değiştirirseniz BoardCraft\'ta da aynı portu seçin (Ayarlar, Motorlar).',
  );
  String get portLabel => _t('Port', 'Port');
  String get portInvalid => _t('1024 to 65535', '1024 ile 65535 arası');
  String get apply => _t('Apply', 'Uygula');
  String get ownEngines => _t('Your own engines', 'Kendi motorlarınız');
  String get ownEnginesHint => _t(
    'Any engine program on this computer can be added: it joins the registry, so BoardCraft and the console can use it too.',
    'Bu bilgisayardaki her motor programı eklenebilir: registry\'ye girer, böylece BoardCraft ve konsol da onu kullanabilir.',
  );
  String get ownEnginesAndroid => _t(
    'On Android only engines downloaded by this app can run; adding your own works on Windows, Linux and macOS.',
    'Android\'de yalnız bu uygulamanın indirdiği motorlar çalışabilir; kendi motorunuzu eklemek Windows, Linux ve macOS\'ta olur.',
  );
  String get addEngine => _t('Add an engine', 'Motor ekle');
  String get nameLabel => _t('Name', 'Ad');
  String get protocolLabel => _t('Protocol', 'Protokol');
  String get useElsewhere =>
      _t('Use in other programs', 'Başka programlarda kullan');
  String get useElsewhereDesktop => _t(
    'Choose the launcher below as the engine program in any GUI (Arena, Cute Chess, Sabaki, BanksiaGUI...). Its path stays the same when the engine is updated, and it starts the engine with its folder and arguments.',
    'Herhangi bir arayüzde (Arena, Cute Chess, Sabaki, BanksiaGUI...) motor programı olarak aşağıdaki başlatıcıyı seçin. Motor güncellense de yolu değişmez; motoru kendi klasörü ve argümanlarıyla başlatır.',
  );
  String get useElsewhereAndroid => _t(
    'Other apps reach the engine through the engine server: connect to the address below and send the command; from then on the connection talks to the engine.',
    'Başka uygulamalar motora motor sunucusu üzerinden ulaşır: aşağıdaki adrese bağlanıp komutu gönderin; ondan sonra bağlantı doğrudan motorla konuşur.',
  );
  String get launcher => _t('Launcher', 'Başlatıcı');
  String get noConnection => _t(
    'no internet connection (tried four times)',
    'internet bağlantısı yok (dört kez denendi)',
  );
  String get secureFailed => _t(
    'the secure connection could not be made (check the date and time)',
    'güvenli bağlantı kurulamadı (tarih ve saati kontrol edin)',
  );
  String get fileMissing => _t(
    'the file is not on the server yet (try Refresh later)',
    'dosya henüz sunucuda yok (bir süre sonra Yenile\'yi deneyin)',
  );
  String diskProblem(String why) =>
      _t('could not write to the disk: $why', 'diske yazılamadı: $why');
  String get serverAddress => _t('Address', 'Adres');
  String get serverCommand => _t('Command', 'Komut');
  String get launchersTitle =>
      _t('Launchers for other programs', 'Başka programlar için başlatıcılar');
  String get launchersBody => _t(
    'One small launcher per installed engine in one folder, with a path that never changes.',
    'Her kurulu motor için bir klasörde, yolu hiç değişmeyen küçük bir başlatıcı.',
  );
  String get launcherFolder => _t('Launcher folder', 'Başlatıcı klasörü');
  String get textSize => _t('Text size', 'Yazı boyutu');
  String textSizeName(String id) => switch (id) {
    'small' => _t('Small', 'Küçük'),
    'large' => _t('Large', 'Büyük'),
    'larger' => _t('Larger', 'Daha büyük'),
    _ => _t('Normal', 'Normal'),
  };
  String get densityLabel => _t('Density', 'Sıklık');
  String densityName(String id) =>
      id == 'compact' ? _t('Compact', 'Sık') : _t('Comfortable', 'Rahat');
  String get behaviour => _t('Behaviour', 'Davranış');
  String get catalogAtStart =>
      _t('Fetch the catalogue at start', 'Açılışta kataloğu indir');
  String get catalogAtStartSub => _t(
    'Off: the copy from last time is used until you press Refresh.',
    'Kapalı: Yenile\'ye basana kadar geçen seferki kopya kullanılır.',
  );
  String get showClosed =>
      _t('Show closed-source engines', 'Kapalı kaynak motorları göster');
  String get showClosedSub => _t(
    'Free engines downloaded from their authors\' sites.',
    'Yazarlarının sitesinden indirilen ücretsiz motorlar.',
  );
  String get engineDefaults => _t('Engine defaults', 'Motor varsayılanları');
  String get engineDefaultsSub => _t(
    'Every engine that has the option gets these, unless you set its own value on its options page.',
    'Bu seçeneği olan her motor bunları alır; seçenekler sayfasında kendi değerini verdiyseniz o geçerli.',
  );
  String get threadsLabel => _t('Threads', 'İş parçacığı');
  String get hashLabel => _t('Hash (MB)', 'Hash (MB)');
  String get engineOwnDefault => _t('Engine default', 'Motorun kendi değeri');
  String deviceCores(int n) =>
      _t('This device: $n logical cores', 'Bu cihaz: $n mantıksal çekirdek');
  String get consoleLabel => _t('Console', 'Konsol');
  String get consoleFontLabel => _t('Text size', 'Yazı boyutu');
  String get consoleTimesLabel =>
      _t('Time before every line', 'Her satırın önünde saat');
  String get resetSettings =>
      _t('Reset all settings', 'Bütün ayarları sıfırla');
  String get resetSettingsSub => _t(
    'Look, behaviour, engine defaults and console go back to their defaults (language and lessons stay).',
    'Görünüm, davranış, motor varsayılanları ve konsol varsayılana döner (dil ve dersler kalır).',
  );
  String get resetDone => _t('Settings reset', 'Ayarlar sıfırlandı');
  String get gamesLabel => _t('Games', 'Oyunlar');
  String get optionalLabel => _t('optional', 'isteğe bağlı');
  String get noSuchFile =>
      _t('There is no file at this path.', 'Bu yolda dosya yok.');
  String get storage => _t('Storage', 'Depolama');
  String get appFolder => _t('App folder', 'Uygulama klasörü');
  String get usedSpace =>
      _t('Space used by engines', 'Motorların kapladığı alan');
  String get registryNote => _t(
    'The list BoardCraft reads; tap to copy its path',
    'BoardCraft\'ın okuduğu liste; yolunu kopyalamak için dokunun',
  );
  String get catalogue => _t('Catalogue', 'Katalog');
  String catalogueVersion(int v, int n) =>
      _t('Version $v · $n engines', 'Sürüm $v · $n motor');
  String get about => _t('About', 'Hakkında');
  String get aboutBody => _t(
    'Downloads, tests and keeps the engines of chess, shogi, xiangqi, go, shatranj and mangala, and runs them for BoardCraft and any other program. Free software under the GPL.',
    'Satranç, shogi, xiangqi, go, Arap satrancı (şatranç) ve mangala motorlarını indirir, dener ve güncel tutar; onları BoardCraft ve başka her program için çalıştırır. GPL lisanslı özgür yazılım.',
  );

  // Databases (bc-db)
  String get navDatabases => _t('Databases', 'Veritabanları');
  String dbTotal(String n) =>
      _t('$n games in your databases', 'Veritabanlarınızda $n oyun');
  String dbGames(String n) => _t('$n games', '$n oyun');
  String get dbImport => _t('Import games', 'Oyun içe aktar');
  String get dbNew => _t('New', 'Yeni');
  String get dbNewTitle => _t('New database', 'Yeni veritabanı');
  String get dbNewHint => _t(
    'It starts empty: import files into it, or play a line on the opening tree and keep it as a game.',
    'Boş başlar: içine dosya aktarın ya da açılış ağacında bir devam yolu oynayıp oyun olarak saklayın.',
  );
  String get dbCreate => _t('Create', 'Oluştur');
  String get dbGame => _t('Game', 'Oyun');
  String get dbGameAuto => _t('As the file says', 'Dosyadan anla');
  String get dbSkipDoubles =>
      _t('Leave out games that are there already', 'Zaten olan oyunları alma');
  String get dbMissing => _t(
    'The database program (bc-db) is not in this build of the app.',
    'Uygulamanın bu derlemesinde veritabanı programı (bc-db) yok.',
  );
  String get dbRetry => _t('Try again', 'Yeniden dene');
  String get dbEmptyTitle =>
      _t('Your games, on every board', 'Oyunlarınız, her tahtada');
  String get dbEmptyBody => _t(
    'Import PGN, PDN, SGF, KIF or CSA files, or add one of the ready databases below.',
    'PGN, PDN, SGF, KIF ya da CSA dosyalarını içe aktarın veya aşağıdaki hazır veritabanlarından birini ekleyin.',
  );
  String get dbExamples => _t('Ready databases', 'Hazır veritabanları');
  String get dbExamplesSub => _t(
    'Games of our engines against themselves; they come with the app. Tap a board to add one.',
    'Motorlarımızın kendi aralarındaki oyunları; uygulamayla birlikte gelir. Eklemek için bir tahtaya dokunun.',
  );
  String dbExampleTitle(String game) =>
      _t('$game: engine games', '$game: motor oyunları');
  String get dbAddAll => _t('Add all', 'Hepsini ekle');
  String get chooseGame => _t('Choose a game', 'Oyun seç');
  String get serverIdle => _t('Stops by itself', 'Kendiliğinden durma');
  String get serverIdleSub => _t(
    'When no engine has been used for this long.',
    'Bu süre boyunca hiçbir motor kullanılmazsa.',
  );
  String get never => _t('Never', 'Hiçbir zaman');
  String get dbDownload => _t('Download games', 'Oyun indir');
  String get dbDownloadSub => _t(
    'From places with a clear licence, straight into a database.',
    'Lisansı açık yerlerden, doğrudan bir veritabanına.',
  );
  String get dbNoFiles => _t(
    'The page lists no files. Open the site and import a file yourself.',
    'Sayfada dosya bulunamadı. Siteyi açıp dosyayı kendin içe aktarabilirsin.',
  );
  String get openSite => _t('Open the site', 'Siteyi aç');
  String get positionHint =>
      _t('FEN, SFEN or position code', 'FEN, SFEN ya da konum kodu');
  String get positionSet => _t('Set', 'Kur');
  String get positionBad => _t(
    'This is not a position of this game.',
    'Bu, bu oyunun bir konumu değil.',
  );
  String get positionStart => _t('Start position', 'Başlangıç konumu');
  String get positionCopy => _t('Copy the position', 'Konumu kopyala');
  String get positionPlay => _t('Play this move', 'Bu hamleyi oyna');
  String dbDownloading(String name) =>
      _t('Downloading $name', '$name indiriliyor');
  String dbBigFile(String size) => _t(
    'This file is $size. The download and the import take a while.',
    'Bu dosya $size. İndirme ve içe aktarma biraz sürer.',
  );
  String dbReading(String name) =>
      _t('Reading into $name', '$name içine okunuyor');
  String dbReadSoFar(String n, String rate) =>
      _t('$n games read, $rate a second', '$n oyun okundu, saniyede $rate');
  String dbAdded(String n) => _t('$n games added.', '$n oyun eklendi.');
  String dbDoublesLeft(String n) =>
      _t('$n were there already.', '$n tanesi zaten vardı.');
  String dbOtherGame(String n) =>
      _t('$n are of another game.', '$n tanesi başka bir oyuna ait.');
  String dbRefused(String n) =>
      _t('$n could not be read:', '$n tanesi okunamadı:');
  String get dbOk => _t('OK', 'Tamam');
  String get dbSave => _t('Save', 'Kaydet');
  String get dbDelete => _t('Delete', 'Sil');
  String get dbTabGames => _t('Game list', 'Oyunlar');
  String get dbTabTree => _t('Opening tree', 'Açılış ağacı');
  String get dbTabStats => _t('Statistics', 'İstatistik');
  String get dbTabPlayers => _t('Players', 'Oyuncular');
  String get dbImportMore => _t('Import more games', 'Oyun ekle');
  String get dbExport => _t('Export the games', 'Oyunları dışa aktar');
  String get dbExportFiltered =>
      _t('Export the games found', 'Bulunan oyunları dışa aktar');
  String dbSaved(String n, String path) =>
      _t('$n games saved to $path', '$n oyun kaydedildi: $path');
  String get dbBackup => _t('Back up', 'Yedekle');
  String dbBackedUp(String path) =>
      _t('Backup saved to $path', 'Yedek kaydedildi: $path');
  String get dbRename => _t('Rename', 'Adını değiştir');
  String get dbFindDoubles => _t('Find duplicates', 'Tekrarları bul');
  String get dbNoDoubles => _t('No duplicates.', 'Tekrar eden oyun yok.');
  String dbDoublesFound(String n) =>
      _t('$n duplicates found', '$n tekrar bulundu');
  String get dbDoublesBody => _t(
    'The fullest record of each game stays; the others go to the trash.',
    'Her oyunun en dolu kaydı kalır; ötekiler çöp kutusuna gider.',
  );
  String get dbCheck => _t('Check the database', 'Veritabanını denetle');
  String get dbHealthy => _t('Everything is in order.', 'Her şey yolunda.');
  String get dbMended =>
      _t('Problems were found and mended.', 'Sorunlar bulundu ve onarıldı.');
  String get dbTrash => _t('Trash', 'Çöp kutusu');
  String get dbTrashEmpty => _t('The trash is empty.', 'Çöp kutusu boş.');
  String get dbRestore => _t('Bring back', 'Geri al');
  String get dbRestoreAll => _t('Bring all back', 'Hepsini geri al');
  String get dbEmptyTrash => _t('Empty the trash', 'Çöpü boşalt');
  String get dbEmptyTrashBody => _t(
    'These games are gone for good after that.',
    'Bundan sonra bu oyunlar geri getirilemez.',
  );
  String get dbDeleteDatabase => _t('Delete the database', 'Veritabanını sil');
  String dbRemoveTitle(String title) =>
      _t('Delete $title?', '$title silinsin mi?');
  String dbRemoveBody(String n) => _t(
    'Its $n games are deleted for good. Make a backup first if you may need them.',
    'İçindeki $n oyun kalıcı olarak silinir. Gerekebilirse önce yedekleyin.',
  );
  String get dbSearchHint =>
      _t('Player, event, opening, year', 'Oyuncu, etkinlik, açılış, yıl');
  String get dbSearchPlayer => _t('Search players', 'Oyuncu ara');
  String get dbFilters => _t('Filters', 'Süzgeçler');
  String get dbSort => _t('Sort', 'Sırala');
  String get dbSortDate => _t('Date', 'Tarih');
  String get dbSortElo => _t('Rating', 'Elo');
  String get dbSortPlayer => _t('Player', 'Oyuncu');
  String get dbSortEvent => _t('Event', 'Etkinlik');
  String get dbSortOpening => _t('Opening', 'Açılış');
  String get dbSortLength => _t('Length', 'Uzunluk');
  String get dbSortAdded => _t('Added', 'Eklenme');
  String dbWithPosition(String line) =>
      _t('With the position after $line', 'Şu konumun geçtiği oyunlar: $line');
  String get dbNoGames => _t('No game fits.', 'Uyan oyun yok.');
  String get dbNoPlayers =>
      _t('No player of that name.', 'Bu adda oyuncu yok.');
  String dbMoves(int n) => _t('$n moves', '$n hamle');
  String get dbNoted => _t('with notes', 'notlu');
  String get dbPlayer => _t('Player', 'Oyuncu');
  String get dbAgainst => _t('Against', 'Rakip');
  String dbSideWins(String side) => _t('$side wins', '$side kazandı');
  String get dbDraw => _t('Draw', 'Berabere');
  String get dbFrom => _t('From year', 'Yıldan');
  String get dbTo => _t('To year', 'Yıla kadar');
  String get dbMinElo => _t('Rating from', 'En az Elo');
  String get dbBothPlayers => _t('Both players', 'İki oyuncu da');
  String get dbEvent => _t('Event', 'Etkinlik');
  String get dbOpening => _t('Opening', 'Açılış');
  String get dbDate => _t('Date', 'Tarih');
  String get dbRulesLabel => _t('Rules', 'Kurallar');
  String get dbOnlyNoted => _t('Only games with notes', 'Yalnız notlu oyunlar');
  String get dbShowGames => _t('Show the games', 'Oyunları göster');
  String dbToMove(String side) => _t('$side to move', 'Sıra: $side');
  String get dbFirstPosition => _t('First position', 'İlk konum');
  String get dbLastPosition => _t('Last position', 'Son konum');
  String get dbBack => _t('One move back', 'Bir hamle geri');
  String get dbForward => _t('One move on', 'Bir hamle ileri');
  String get dbNoneFromHere => _t(
    'No game went on from here. Play a move on the board to go further, or go back.',
    'Buradan devam eden oyun yok. İlerlemek için tahtada bir hamle yapın ya da geri dönün.',
  );
  String dbMoreMoves(int n) => _t('and $n more moves', 've $n hamle daha');
  String dbGamesHere(String n) =>
      _t('Show these $n games', 'Bu $n oyunu göster');
  String get dbKeepLine => _t('Keep as a game', 'Oyun olarak sakla');
  String dbGameAdded(String id) =>
      _t('Kept as game $id', '$id numaralı oyun olarak saklandı');
  String get dbWhichMove => _t('Which move?', 'Hangi hamle?');
  String get dbIndexNote => _t(
    'In a database this large the tree covers the first 30 half-moves of each game.',
    'Bu büyüklükte bir veritabanında ağaç, her oyunun ilk 30 yarım hamlesini kapsar.',
  );
  String dbMenToPlace(int n) => _t('Men to place: $n', 'Konacak taş: $n');
  String dbLengths(int avg, int min, int max) => _t(
    'Average length $avg moves, the shortest $min, the longest $max.',
    'Ortalama uzunluk $avg hamle; en kısası $min, en uzunu $max.',
  );
  String get dbOpenings => _t('Openings', 'Açılışlar');
  String get dbYears => _t('Years', 'Yıllar');
  String get dbRatings => _t('Ratings', 'Elo aralıkları');
  String get dbEvents => _t('Events', 'Etkinlikler');
  String dbPlayerLine(String n, String won, String drew, String lost) => _t(
    '$n games: won $won, drew $drew, lost $lost',
    '$n oyun: $won galibiyet, $drew beraberlik, $lost yenilgi',
  );
  String get dbRenamePlayer => _t('Correct the name', 'Adı düzelt');
  String get dbCopyRecord => _t('Copy the record', 'Oyun kaydını kopyala');
  String get dbEdit => _t('Edit', 'Düzenle');
  String get dbInTrash => _t('Moved to the trash.', 'Çöp kutusuna taşındı.');
  String get dbNotes => _t('Notes', 'Notlar');
  String dbSide(String side) => switch (side) {
    'White' => _t('White', 'Beyaz'),
    'Black' => _t('Black', 'Siyah'),
    'Red' => _t('Red', 'Kırmızı'),
    'Attackers' => _t('Attackers', 'Saldıranlar'),
    'Defenders' => _t('Defenders', 'Savunanlar'),
    'Geese' => _t('Geese', 'Kazlar'),
    'Fox' => _t('Fox', 'Tilki'),
    'First' => _t('First player', 'Birinci oyuncu'),
    'Second' => _t('Second player', 'İkinci oyuncu'),
    _ => side,
  };
  String dbRules(String id) => switch (id) {
    'chess960' => 'Chess960',
    'capablanca' => 'Capablanca',
    'crazyhouse' => 'Crazyhouse',
    '3check' => 'Three-check',
    'kingofthehill' => 'King of the Hill',
    'atomic' => 'Atomic',
    'antichess' => 'Antichess',
    'horde' => 'Horde',
    'racingkings' => 'Racing Kings',
    'go9' => '9 × 9',
    'go13' => '13 × 13',
    'go19' => '19 × 19',
    'makruk' => 'Makruk',
    'chaturanga' => 'Chaturanga',
    'kalah' => 'Kalah',
    'oware' => 'Oware',
    'tablut' => 'Tablut',
    'brandubh' => 'Brandubh',
    'gomokustd' => 'Gomoku (5 = 5)',
    'foxgeese' => '13',
    'foxgeese17' => '17',
    _ => game(id),
  };
}

String formatBytes(int b) {
  final t = _bytes(b);
  // Kept in one piece between words written from right to left.
  return S.instance.rtl ? '\u2066$t\u2069' : t;
}

String _bytes(int b) {
  if (b >= 1 << 30) return '${(b / (1 << 30)).toStringAsFixed(1)} GB';
  if (b >= 1 << 20) return '${(b / (1 << 20)).toStringAsFixed(1)} MB';
  if (b >= 1 << 10) return '${(b / (1 << 10)).toStringAsFixed(0)} KB';
  return '$b B';
}
