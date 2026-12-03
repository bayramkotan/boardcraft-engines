// Turkish and English texts.

import 'dart:io';

import '../host.dart';

class S {
  S._(this.tr);

  final bool tr;

  static final S instance = S._(
    Platform.localeName.toLowerCase().startsWith('tr'),
  );

  String _t(String en, String trText) => tr ? trText : en;

  String get appTitle => 'BoardCraft Engines';
  String get subtitle => _t(
    'Engines for BoardCraft. Install one and BoardCraft finds it by itself.',
    'BoardCraft için motorlar. Kurduğunuz motoru BoardCraft kendisi bulur.',
  );
  String get all => _t('All', 'Tümü');
  String game(String id) => switch (id) {
    'chess' => _t('Chess', 'Satranç'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'go' => 'Go',
    'tr-draughts' => _t('Turkish draughts', 'Türk daması'),
    'intl-draughts' => _t('International draughts', 'Uluslararası dama'),
    'checkers' => 'Checkers',
    'shatranj' => _t('Shatranj', 'İslam Satrancı'),
    'mangala' => 'Mangala',
    _ => id,
  };
  String get install => _t('Install', 'İndir');
  String get remove => _t('Remove', 'Kaldır');
  String get update => _t('Update', 'Güncelle');
  String get updateReady => _t('Update available', 'Güncelleme var');
  String get test => _t('Test', 'Dene');
  String get installed => _t('Installed', 'Kurulu');
  String get notForDevice =>
      _t('No build for this device', 'Bu cihaz için sürümü yok');
  String get downloading => _t('Downloading', 'İndiriliyor');
  String answered(String name) => _t('Answered: $name', 'Yanıt verdi: $name');
  String failed(String why) => _t('Failed: $why', 'Olmadı: $why');
  String get serverOn =>
      _t('Engine server is running', 'Motor sunucusu çalışıyor');
  String get serverOff =>
      _t('Engine server is stopped', 'Motor sunucusu durdu');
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
  String get refresh => _t('Refresh the catalogue', 'Kataloğu yenile');
  String engineCount(int n, int inst) =>
      _t('$n engines · $inst installed', '$n motor · $inst kurulu');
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

  String get more => _t('More', 'Diğer');
  String get save => _t('Save', 'Kaydet');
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

  String get engineSettings => _t('Engine settings', 'Motor ayarları');
  String get engineSettingsHint => _t(
    'Memory for the hash table and the number of CPU threads. BoardCraft and other GUIs that read the registry use them.',
    'Hash tablosunun belleği ve işlemci çekirdeği sayısı. BoardCraft ve registry\'yi okuyan arayüzler bunları kullanır.',
  );
  String get hashLabel => _t('Hash', 'Hash');
  String get threadsLabel => _t('Threads', 'Çekirdek');
  String get engineDefault => _t('engine default', 'motorun varsayılanı');
  String get openFolder => _t('Open the folder', 'Klasörü aç');
  String get themeLabel => _t('Theme', 'Tema');
  String themeName(String t) => switch (t) {
    'dark' => _t('dark', 'koyu'),
    'light' => _t('light', 'açık'),
    _ => _t('system', 'sistem'),
  };
}

String formatBytes(int b) {
  if (b >= 1 << 30) return '${(b / (1 << 30)).toStringAsFixed(1)} GB';
  if (b >= 1 << 20) return '${(b / (1 << 20)).toStringAsFixed(1)} MB';
  if (b >= 1 << 10) return '${(b / (1 << 10)).toStringAsFixed(0)} KB';
  return '$b B';
}
