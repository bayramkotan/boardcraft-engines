// Turkish and English texts.

import 'dart:io';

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
}

String formatBytes(int b) {
  if (b >= 1 << 30) return '${(b / (1 << 30)).toStringAsFixed(1)} GB';
  if (b >= 1 << 20) return '${(b / (1 << 20)).toStringAsFixed(1)} MB';
  if (b >= 1 << 10) return '${(b / (1 << 10)).toStringAsFixed(0)} KB';
  return '$b B';
}
