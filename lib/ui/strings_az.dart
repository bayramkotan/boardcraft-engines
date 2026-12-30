// Made by tool/gen_strings.py from tool/i18n/az.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SAz extends S {
  const SAz() : super('az');

  @override
  String get subtitle =>
      'BoardCraft üçün mühərriklər. Birini quraşdırın, BoardCraft onu özü tapır.';

  @override
  String get all => 'Hamısı';

  @override
  String game(String id) => switch (id) {
    'chess' => 'Şahmat',
    'chessvariants' => 'Şahmat növləri',
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'Türk daması',
    'intl-draughts' => 'Beynəlxalq dama',
    'checkers' => 'Checkers',
    'shatranj' => 'Şətrənc',
    'mangala' => 'Mangala',
    'morris' => 'Doqquz daş',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'Tülkü və qazlar',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'Quraşdır';

  @override
  String get remove => 'Sil';

  @override
  String get update => 'Yenilə';

  @override
  String get updateReady => 'Yeniləmə var';

  @override
  String get test => 'Sına';

  @override
  String get installed => 'Quraşdırılıb';

  @override
  String get canInstall => 'Quraşdırmağa hazır';

  @override
  String get openConsole => 'Konsolda aç';

  @override
  String get strength => 'Güc';

  @override
  String get licenceLabel => 'Lisenziya';

  @override
  String get sizeLabel => 'Ölçü';

  @override
  String get useAnEngine => 'Mühərriki başqa yerdə işlət';

  @override
  String get pickEngine => 'Səhifəsini görmək üçün mühərrik seçin.';

  @override
  String sinceFirst(int d) => 'İlk versiyadan bəri +$d Elo';

  @override
  String get notForDevice => 'Bu cihaz üçün yığma yoxdur';

  @override
  String get downloading => 'Endirilir';

  @override
  String answered(String name) => 'Cavab verdi: $name';

  @override
  String failed(String why) => 'Alınmadı: $why';

  @override
  String get serverOn => 'Mühərrik serveri işləyir';

  @override
  String get serverOff => 'Mühərrik serveri dayanıb';

  @override
  String get oldAppTitle => 'Köhnə BoardCraft Engines hələ quraşdırılıb';

  @override
  String get oldAppBody =>
      'Onun serveri buna mane olur. Onu silin, mühərriklərini burada yenidən endirin.';

  @override
  String get serverAsk => 'Mühərrik serveri başladılsın?';

  @override
  String get serverAskBody =>
      'BoardCraft burada quraşdırılmış mühərriklərlə oynamaq üçün buna ehtiyac duyur. Siz dayandırana qədər bildirişlə arxa planda işləyir.';

  @override
  String get rememberChoice => 'Seçimimi yadda saxla';

  @override
  String get no => 'Xeyr';

  @override
  String get start => 'Başlat';

  @override
  String get stop => 'Dayandır';

  @override
  String get atOpening => 'Açılanda';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'başlat',
    'off' => 'başlatma',
    _ => 'soruş',
  };

  @override
  String get serverHint =>
      'BoardCraft quraşdırılmış mühərriklərlə bu server vasitəsilə oynayır.';

  @override
  String get desktopHint =>
      'Bu kompüterdəki BoardCraft quraşdırılmış mühərrikləri buradan oxuyur:';

  @override
  String get source => 'Mənbə';

  @override
  String get homepage => 'Vebsayt';

  @override
  String get engineSites => 'Mühərriklərin vebsaytları';

  @override
  String get engineSitesSub => 'Yaradanları, vebsaytları və mənbə kodları';

  @override
  String get engineSitesNote =>
      'Bu mühərriklərin hər biri insanların illərlə çəkdiyi zəhmətdir. Sayta baxmaq və ya GitHub-da ulduz vermək bir təşəkkürdür.';

  @override
  String get forManyGames => 'Çoxlu oyun üçün';

  @override
  String get refresh => 'Kataloqu yenilə';

  @override
  String engineCount(int n, int inst) => '$n mühərrikdən $inst quraşdırılıb';

  @override
  String get openSource => 'Açıq mənbə';

  @override
  String get freeware => 'Pulsuz, qapalı mənbə';

  @override
  String get confirmRemove => 'Bu mühərrik silinsin?';

  @override
  String get cancel => 'Ləğv et';

  @override
  String get search => 'Mühərrik axtar';

  @override
  String get ai => 'Süni intellekt / neyron';

  @override
  String get connect => 'Qoşul';

  @override
  String get connectTitle => 'Qoşul';

  @override
  String get connectSub => 'necə başlayır və istənilən GUI onunla necə danışır';

  @override
  String get connectHow => 'Necə işləyir';

  @override
  String connectStep1(String f) =>
      'Mühərrik pəncərəsiz proqramdır. GUI onu başladır və girişinə $f əmrlərini yazır, hər sətirdə bir əmr.';

  @override
  String get connectStep2 =>
      'Mühərrik çıxışında cavab verir: adı, seçimləri, sonra təhlili və seçdiyi gediş.';

  @override
  String get connectStep3 =>
      'İlk axtarışdan əvvəl GUI aşağıdakı seçimləri qurur; onlarsız mühərrik başqa oyun oynaya və ya şəbəkəsini tapmaya bilər.';

  @override
  String connectStep4(String f) =>
      '$f bilən hər GUI ondan istifadə edə bilər: proqramı göstərin və $f seçin.';

  @override
  String get connectStart => 'Başlatmaq';

  @override
  String get connectProgram => 'Proqram';

  @override
  String get connectCommand => 'Əmr sətri (terminalda sınayın)';

  @override
  String get connectArgs =>
      'Bu arqumentlər əmrin hissəsidir: onları GUI-nin "arguments" xanasına da yazın.';

  @override
  String get connectInstallFirst =>
      'Əvvəl mühərriki quraşdırın; proqram bu yolda görünəcək.';

  @override
  String get connectOptions => 'Qurulacaq seçimlər';

  @override
  String get connectAndroid =>
      'Android endirilmiş proqramları yalnız bu tətbiqə işlətməyə icazə verir, ona görə onları mühərrik serveri işlədir: bu cihazda 127.0.0.1:$hostPort ünvanına qoşulun və "run <id>" göndərin; "ok"dan sonra bağlantı mühərrikin özüdür.';

  @override
  String get connectAndroidShell => 'Termux-da, server işləyərkən';

  @override
  String get connectAndroidApps =>
      'Android GUI-si də soketlə eyni şeyi edə bilər ("list" bütün quraşdırılmış mühərrikləri JSON kimi verir). BoardCraft məhz bunu edir.';

  @override
  String get connectMacos =>
      'Hələ macOS yığması yoxdur. Mühərrik mənbəyindən adi make və C/C++ kompilyatoru ilə yığılır:';

  @override
  String connectSession(String f) => 'İlk $f söhbəti';

  @override
  String get connectOtherGuis => 'Başqa GUI-lərdə';

  @override
  String connectGuiHow(String f) =>
      'GUI-nin mühərrik menecerində: yeni mühərrik əlavə edin, yuxarıdakı proqramı və $f protokolunu seçin, varsa arqument və seçimləri əlavə edin. Ünvanı kopyalamaq üçün ada toxunun.';

  @override
  String get connectNoGui =>
      'Hələ başqa heç bir GUI mankalanı mühərriklə oynamır. Protokol sadə mətndir (yuxarıya baxın): qısa bir skript onu idarə edə bilər.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft-a bunların heç biri lazım deyil: quraşdırılmış mühərrikləri özü tapır (kompüterdə registry.json, Android-də mühərrik serveri) və mühərrik seçimində göstərir.';

  @override
  String get copy => 'Kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get checksumFailed =>
      'Endirilən fayl zədəlidir (yoxlama cəmi uyğun gəlmir); quraşdırılmadı.';

  @override
  String get benchTitle => 'Sürət sınağı';

  @override
  String get benchRunning => 'Sürət sınağı gedir…';

  @override
  String get benchNone => 'Bu mühərrikin sürət sınağı yoxdur.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'Sürət: saniyədə $v düyün';
  }

  @override
  String get openFolder => 'Qovluğu aç';

  @override
  String get themeLabel => 'Mövzu';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'tünd',
    'light' => 'açıq',
    'black' => 'qara',
    _ => 'sistem',
  };

  @override
  String get navEngines => 'Mühərriklər';

  @override
  String get navConsole => 'Konsol';

  @override
  String get navLearn => 'Öyrən';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get nothingFound => 'Uyğun mühərrik yoxdur.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 mühərrikin yeniləməsi var' : '$n mühərrikin yeniləməsi var';

  @override
  String get updateAll => 'Hamısını yenilə';

  @override
  String get ownEngine => 'Bu kompüterdən əlavə edilib';

  @override
  String get confirmRemoveOwn =>
      'Siyahıdan silinsin? Proqramın özü yerində qalır.';

  @override
  String get notInstalled => 'Quraşdırılmayıb';

  @override
  String get tools => 'Alətlər';

  @override
  String get options => 'Seçimlər';

  @override
  String get optionsSub => 'Mühərrikin bütün ayarları';

  @override
  String optionsChanged(int n) => '$n ayar standartdan fərqlidir';

  @override
  String get noOptionsShort => 'Bu protokolda seçim yoxdur';

  @override
  String get consoleSub => 'Onunla danışın, düşünməsini izləyin';

  @override
  String get otherApps => 'Digər tətbiqlər';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki və başqaları';

  @override
  String get details => 'Təfərrüat';

  @override
  String get arguments => 'Arqumentlər';

  @override
  String get authorLabel => 'Müəllif';

  @override
  String get buildLabel => 'Yığma';

  @override
  String get dataFiles => 'Məlumat faylları';

  @override
  String get stepByStep => 'Addım-addım bələdçilər';

  @override
  String get optionsHint =>
      'Mühərrikin özündən oxunur. Dəyişdirilən dəyərlər reyestrdə saxlanır: BoardCraft və onu oxuyan başqa proqramlar mühərriki onlarla başladır. Hər oyunun növü və şəbəkəsi sizin üçün qurulur.';

  @override
  String get optionsSaved => 'Seçimlər reyestrə yazıldı';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'Yadda saxla: standarta qayıt' : '$n dəyişikliyi yadda saxla';

  @override
  String get unsavedTitle => 'Yadda saxlamadan çıxılsın?';

  @override
  String get unsavedBody => 'Burada etdiyiniz dəyişikliklər itəcək.';

  @override
  String get discard => 'At';

  @override
  String get keepEditing => 'Dəyişməyə davam et';

  @override
  String get readAgain => 'Seçimləri yenidən oxu';

  @override
  String get resetAll => 'Hamısı standarta';

  @override
  String get resetOption => 'Standarta qayıt';

  @override
  String get searchOptions => 'Seçim axtar';

  @override
  String get noOptions => 'Bu mühərrik seçim təklif etmir.';

  @override
  String get commonOptions => 'Ən çox işlənən';

  @override
  String allOptions(int n) => 'Qalan hamısı ($n)';

  @override
  String get defaultLabel => 'standart';

  @override
  String get empty => 'boş';

  @override
  String get consoleIntro =>
      'Bir mühərrik başladın və onunla öz protokolunda danışın.';

  @override
  String consoleStarted(String name) => '$name başladı';

  @override
  String get copyLog => 'Hamısını kopyala';

  @override
  String get clear => 'Təmizlə';

  @override
  String get chooseEngine => 'Mühərrik seçin';

  @override
  String get consoleIdle => 'işləmir';

  @override
  String get hideInfo => 'info gizlət';

  @override
  String get typeCommand => 'Əmr yazın';

  @override
  String get startFirst => 'Əvvəl mühərriki başladın';

  @override
  String get consoleEmpty =>
      'Hazır başlanğıc üçün Təhlil düyməsini basın, ya da Başlat edib əmrləri özünüz yazın. Göndərdiyiniz sətirlər qızılı, mühərrikin cavabları bozdur.';

  @override
  String get consoleNoEngine =>
      'Hələ mühərrik quraşdırılmayıb. Mühərriklər səhifəsindən birini quraşdırın və danışmaq üçün qayıdın.';

  @override
  String get analyse => 'Təhlil';

  @override
  String get askMove => 'Gediş soruş';

  @override
  String get depthLabel => 'Dərinlik';

  @override
  String get speedLabel => 'Sürət';

  @override
  String get nodesLabel => 'Düyünlər';

  @override
  String get timeLabel => 'Vaxt';

  @override
  String bestMove(String m) => 'Ən yaxşı gediş: $m';

  @override
  String get appsIntro =>
      'Buradakı hər mühərrik başqa proqramlarda da işləyir. Dəqiq addımlar üçün bir tətbiq açın; proqram və arqumentləri kopyalamağa hazırdır.';

  @override
  String get thisEngine => 'Bu mühərrik';

  @override
  String get assistant => 'Köməkçi';

  @override
  String get assistantTitle => 'Mühərriki başqa proqramda işlət';

  @override
  String get assistantSub =>
      'Arena, Cute Chess, DroidFish, Sabaki… addım-addım';

  @override
  String get assistantIntro =>
      'Oynadığınız və ya təhlil etdiyiniz proqramı və mühərriklərinizdən birini seçin: həmin proqramın dəqiq addımlarını, mühərrikin yolu və arqumentləri kopyalamağa hazır şəkildə alırsınız.';

  @override
  String get assistantWhichApp => 'Hansı proqram?';

  @override
  String get assistantWhichEngine => 'Hansı mühərrik?';

  @override
  String assistantDoThis(String app) => '$app proqramında bunu edin';

  @override
  String get assistantAllApps => 'Başqa cihazların proqramlarını da göstər';

  @override
  String get assistantThisDevice => 'Yalnız bu cihazın proqramları';

  @override
  String assistantNoEngine(String app) =>
      'Quraşdırılmış mühərriklərinizdən heç biri hələ $app proqramında oynamır. Mühərriklər səhifəsindən onun oyununu oynayan birini quraşdırın.';

  @override
  String get assistantAndroidNote =>
      'Android-də başqa tətbiq bu tətbiqin proqramını özü başlada bilməz: mühərrik serverini açıq saxlayın (Ayarlar, Server) və ona qoşulun, ya da tətbiqin öz mühərrik idxalı varsa ondan istifadə edin.';

  @override
  String get compareEngines => 'Mühərrikləri müqayisə et';

  @override
  String get compareSub => 'Elo, fərqlər və gözlənilən xallar';

  @override
  String get compareTitle => 'Hər mühərrik nə qədər güclüdür?';

  @override
  String get compareIntro =>
      'Başqalarını onunla müqayisə etmək üçün mühərrikə toxunun: Elo fərqi və matçda gözlənilən xal.';

  @override
  String get ratingsChess => 'Şahmat (CCRL)';

  @override
  String get ratingsOwn => 'BoardCraft mühərrikləri';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 dəq + 1 san), hər mühərrikin ən yaxşı versiyası, 5 dekabr 2026. Buradakı mühərriklər başqa versiya ola bilər.';

  @override
  String get ratingsOwnSource =>
      'BoardCraft ölçüb: hər versiya əvvəlkinə qarşı, ilk ölçülən versiya = 1500. Şahmat siyahısı ilə müqayisə olunmur.';

  @override
  String get ratingsNotes =>
      'Reytinqlər çox nüvə ilədir; telefonda hər mühərrik təxminən eyni qədər zəifdir. Leela Chess Zero qrafik kart və böyük şəbəkə ilə yazılıb: burada prosessorda kiçik şəbəkə ilə işləyir və xeyli zəifdir. Maia öz reytinqindəki (1100, 1500, 1900) insan kimi oynayır və bu siyahıda yoxdur.';

  @override
  String compareHow(String name) =>
      '$name ilə müqayisədə: + güclü, − zəif; faiz ona qarşı gözlənilən xaldır.';

  @override
  String get reference => 'əsas';

  @override
  String get ratingGpu => '(qrafik kart)';

  @override
  String get learnIntro =>
      'Mühərriklər necə düşünür və proqramlar onlarla necə danışır — ilk fikirdən birini özünüz idarə edənə qədər.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'İlk addımlar',
    2 => 'Gündəlik istifadə',
    _ => 'Daha irəli',
  };

  @override
  String get learnPractice => 'İşə salın';

  @override
  String get learnAppsSub => '18 proqram üçün addım-addım bələdçi';

  @override
  String get learnConsoleSub => 'Dərslərin əmrlərini özünüz yazın';

  @override
  String get startHere => 'Buradan başlayın';

  @override
  String get continueLearning => 'Növbəti dərs';

  @override
  String lessonsDone(int done, int all) => '$all dərsdən $done oxundu';

  @override
  String minutes(int n) => '$n dəq';

  @override
  String nextLesson(String title) => 'Növbəti: $title';

  @override
  String get allLessonsDone => 'Bu, son dərs idi';

  @override
  String get appearance => 'Görünüş';

  @override
  String get languageLabel => 'Dil';

  @override
  String get systemLanguage => 'Sistem';

  @override
  String get accentLabel => 'Vurğu rəngi';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'Zümrüd',
    'ocean' => 'Okean',
    'violet' => 'Bənövşəyi',
    'coral' => 'Mərcan',
    'slate' => 'Şifer',
    'rose' => 'Çəhrayı',
    'teal' => 'Mavi-yaşıl',
    'amber' => 'Kəhrəba',
    _ => 'Bürünc',
  };

  @override
  String get engineServer => 'Mühərrik serveri';

  @override
  String get serverIdleNote =>
      'Dayanıbsa, BoardCraft mühərrik lazım olan kimi onu yenidən başladır.';

  @override
  String get customPort => 'Öz portum';

  @override
  String get customPortNote =>
      'Bağlı: standart 47811. Dəyişsəniz, BoardCraft-da da eyni portu qurun (Ayarlar, Mühərriklər).';

  @override
  String get portLabel => 'Port';

  @override
  String get portInvalid => '1024 - 65535';

  @override
  String get apply => 'Tətbiq et';

  @override
  String get ownEngines => 'Öz mühərrikləriniz';

  @override
  String get ownEnginesHint =>
      'Bu kompüterdəki istənilən mühərrik proqramı əlavə edilə bilər: reyestrə qoşulur, BoardCraft və konsol da ondan istifadə edə bilir.';

  @override
  String get ownEnginesAndroid =>
      'Android-də yalnız bu tətbiqin endirdiyi mühərriklər işləyir; öz mühərrikinizi əlavə etmək Windows, Linux və macOS-da mümkündür.';

  @override
  String get addEngine => 'Mühərrik əlavə et';

  @override
  String get nameLabel => 'Ad';

  @override
  String get protocolLabel => 'Protokol';

  @override
  String get useElsewhere => 'Başqa proqramlarda istifadə';

  @override
  String get useElsewhereDesktop =>
      'İstənilən GUI-də (Arena, Cute Chess, Sabaki, BanksiaGUI...) mühərrik proqramı kimi aşağıdakı başladıcını seçin. Mühərrik yenilənəndə yolu dəyişmir və mühərriki qovluğu və arqumentləri ilə başladır.';

  @override
  String get useElsewhereAndroid =>
      'Digər tətbiqlər mühərrikə mühərrik serveri ilə çatır: aşağıdakı ünvana qoşulub əmri göndərin; bundan sonra bağlantı mühərriklə danışır.';

  @override
  String get launcher => 'Başladıcı';

  @override
  String get noConnection => 'internet bağlantısı yoxdur (dörd dəfə sınandı)';

  @override
  String get secureFailed =>
      'təhlükəsiz bağlantı qurulmadı (tarix və saatı yoxlayın)';

  @override
  String get fileMissing => 'fayl hələ serverdə yoxdur (sonra Yenilə edin)';

  @override
  String diskProblem(String why) => 'diskə yazmaq olmadı: $why';

  @override
  String get serverAddress => 'Ünvan';

  @override
  String get serverCommand => 'Əmr';

  @override
  String get launchersTitle => 'Başqa proqramlar üçün başladıcılar';

  @override
  String get launchersBody =>
      'Hər quraşdırılmış mühərrik üçün bir qovluqda, yolu heç vaxt dəyişməyən kiçik başladıcı.';

  @override
  String get launcherFolder => 'Başladıcı qovluğu';

  @override
  String get textSize => 'Mətn ölçüsü';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'Kiçik',
    'large' => 'Böyük',
    'larger' => 'Daha böyük',
    _ => 'Normal',
  };

  @override
  String get densityLabel => 'Sıxlıq';

  @override
  String densityName(String id) => id == 'compact' ? 'Sıx' : 'Rahat';

  @override
  String get behaviour => 'Davranış';

  @override
  String get catalogAtStart => 'Başlayanda kataloqu gətir';

  @override
  String get catalogAtStartSub =>
      'Bağlı: Yenilə basana qədər keçən dəfəki nüsxə işlənir.';

  @override
  String get showClosed => 'Qapalı mənbəli mühərrikləri göstər';

  @override
  String get showClosedSub =>
      'Müəlliflərinin saytlarından endirilən pulsuz mühərriklər.';

  @override
  String get engineDefaults => 'Mühərriklərin standartları';

  @override
  String get engineDefaultsSub =>
      'Seçimi olan hər mühərrik bunları alır, seçimlər səhifəsində öz dəyərini verməsəniz.';

  @override
  String get threadsLabel => 'Axınlar';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => 'Mühərrikin öz dəyəri';

  @override
  String deviceCores(int n) => 'Bu cihaz: $n məntiqi nüvə';

  @override
  String get consoleLabel => 'Konsol';

  @override
  String get consoleFontLabel => 'Mətn ölçüsü';

  @override
  String get consoleTimesLabel => 'Hər sətirdən əvvəl vaxt';

  @override
  String get resetSettings => 'Bütün ayarları sıfırla';

  @override
  String get resetSettingsSub =>
      'Görünüş, davranış, mühərrik standartları və konsol ilkin hala qayıdır (dil və dərslər qalır).';

  @override
  String get resetDone => 'Ayarlar sıfırlandı';

  @override
  String get gamesLabel => 'Oyunlar';

  @override
  String get optionalLabel => 'istəyə bağlı';

  @override
  String get noSuchFile => 'Bu yolda fayl yoxdur.';

  @override
  String get storage => 'Yaddaş';

  @override
  String get appFolder => 'Tətbiq qovluğu';

  @override
  String get usedSpace => 'Mühərriklərin tutduğu yer';

  @override
  String get registryNote =>
      'BoardCraft-ın oxuduğu siyahı; yolunu kopyalamaq üçün toxunun';

  @override
  String get catalogue => 'Kataloq';

  @override
  String catalogueVersion(int v, int n) => 'Versiya $v · $n mühərrik';

  @override
  String get about => 'Haqqında';

  @override
  String get aboutBody =>
      'Şahmat, şogi, syançi, qo, şətrənc və mankala mühərriklərini endirir, sınayır və saxlayır, BoardCraft və istənilən başqa proqram üçün işlədir. GPL altında azad proqram.';

  @override
  String get navDatabases => 'Bazalar';

  @override
  String dbTotal(String n) => 'Bazalarınızda $n partiya';

  @override
  String dbGames(String n) => '$n partiya';

  @override
  String get dbImport => 'Partiya idxal et';

  @override
  String get dbNew => 'Yeni';

  @override
  String get dbNewTitle => 'Yeni baza';

  @override
  String get dbNewHint =>
      'Boş başlayır: ona fayl idxal edin və ya açılış ağacında bir variant oynayıb partiya kimi saxlayın.';

  @override
  String get dbCreate => 'Yarat';

  @override
  String get dbGame => 'Oyun';

  @override
  String get dbGameAuto => 'Faylda yazılan kimi';

  @override
  String get dbSkipDoubles => 'Artıq olan partiyaları alma';

  @override
  String get dbMissing =>
      'Baza proqramı (bc-db) tətbiqin bu yığmasında yoxdur.';

  @override
  String get dbRetry => 'Yenidən cəhd et';

  @override
  String get dbEmptyTitle => 'Partiyalarınız, hər lövhədə';

  @override
  String get dbEmptyBody =>
      'PGN, PDN, SGF, KIF və ya CSA fayllarını idxal edin, ya da aşağıdakı hazır bazalardan birini əlavə edin.';

  @override
  String get dbExamples => 'Hazır bazalar';

  @override
  String get dbExamplesSub =>
      'Mühərriklərimizin öz aralarındakı partiyaları; tətbiqlə gəlir. Əlavə etmək üçün lövhəyə toxunun.';

  @override
  String dbExampleTitle(String game) => '$game: mühərrik partiyaları';

  @override
  String get dbAddAll => 'Hamısını əlavə et';

  @override
  String get chooseGame => 'Oyun seçin';

  @override
  String get serverIdle => 'Özü dayanır';

  @override
  String get serverIdleSub => 'Bu müddətdə heç bir mühərrik işlənməyəndə.';

  @override
  String get never => 'Heç vaxt';

  @override
  String get dbDownload => 'Partiya endir';

  @override
  String get dbDownloadSub => 'Lisenziyası aydın yerlərdən, birbaşa bazaya.';

  @override
  String get dbNoFiles =>
      'Səhifədə fayl yoxdur. Saytı açın və faylı özünüz idxal edin.';

  @override
  String get openSite => 'Saytı aç';

  @override
  String get positionHint => 'FEN, SFEN və ya mövqe kodu';

  @override
  String get positionSet => 'Qur';

  @override
  String get positionBad => 'Bu, bu oyunun mövqeyi deyil.';

  @override
  String get positionStart => 'Başlanğıc mövqe';

  @override
  String get positionCopy => 'Mövqeni kopyala';

  @override
  String get positionPlay => 'Bu gedişi oyna';

  @override
  String dbDownloading(String name) => '$name endirilir';

  @override
  String dbBigFile(String size) =>
      'Bu faylın ölçüsü $size. Endirmə və idxal bir az vaxt aparır.';

  @override
  String dbReading(String name) => '$name bazasına oxunur';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n partiya oxundu, saniyədə $rate';

  @override
  String dbAdded(String n) => '$n partiya əlavə edildi.';

  @override
  String dbDoublesLeft(String n) => '$n artıq var idi.';

  @override
  String dbOtherGame(String n) => '$n başqa oyundandır.';

  @override
  String dbRefused(String n) => '$n oxunmadı:';

  @override
  String get dbOk => 'Oldu';

  @override
  String get dbSave => 'Yadda saxla';

  @override
  String get dbDelete => 'Sil';

  @override
  String get dbTabGames => 'Partiyalar';

  @override
  String get dbTabTree => 'Açılış ağacı';

  @override
  String get dbTabStats => 'Statistika';

  @override
  String get dbTabPlayers => 'Oyunçular';

  @override
  String get dbImportMore => 'Yenə partiya idxal et';

  @override
  String get dbExport => 'Partiyaları ixrac et';

  @override
  String get dbExportFiltered => 'Tapılan partiyaları ixrac et';

  @override
  String dbSaved(String n, String path) => '$n partiya $path yoluna yazıldı';

  @override
  String get dbBackup => 'Ehtiyat nüsxə';

  @override
  String dbBackedUp(String path) => 'Ehtiyat nüsxə $path yoluna yazıldı';

  @override
  String get dbRename => 'Adını dəyiş';

  @override
  String get dbFindDoubles => 'Təkrarları tap';

  @override
  String get dbNoDoubles => 'Təkrar yoxdur.';

  @override
  String dbDoublesFound(String n) => '$n təkrar tapıldı';

  @override
  String get dbDoublesBody =>
      'Hər partiyanın ən dolğun qeydi qalır; digərləri zibil qutusuna gedir.';

  @override
  String get dbCheck => 'Bazanı yoxla';

  @override
  String get dbHealthy => 'Hər şey qaydasındadır.';

  @override
  String get dbMended => 'Problemlər tapıldı və düzəldildi.';

  @override
  String get dbTrash => 'Zibil qutusu';

  @override
  String get dbTrashEmpty => 'Zibil qutusu boşdur.';

  @override
  String get dbRestore => 'Geri qaytar';

  @override
  String get dbRestoreAll => 'Hamısını qaytar';

  @override
  String get dbEmptyTrash => 'Zibil qutusunu boşalt';

  @override
  String get dbEmptyTrashBody =>
      'Bundan sonra bu partiyalar həmişəlik silinir.';

  @override
  String get dbDeleteDatabase => 'Bazanı sil';

  @override
  String dbRemoveTitle(String title) => '$title silinsin?';

  @override
  String dbRemoveBody(String n) =>
      'Onun $n partiyası həmişəlik silinir. Lazım ola bilərsə, əvvəl ehtiyat nüsxə çıxarın.';

  @override
  String get dbSearchHint => 'Oyunçu, turnir, açılış, il';

  @override
  String get dbSearchPlayer => 'Oyunçu axtar';

  @override
  String get dbFilters => 'Süzgəclər';

  @override
  String get dbSort => 'Sırala';

  @override
  String get dbSortDate => 'Tarix';

  @override
  String get dbSortElo => 'Reytinq';

  @override
  String get dbSortPlayer => 'Oyunçu';

  @override
  String get dbSortEvent => 'Turnir';

  @override
  String get dbSortOpening => 'Açılış';

  @override
  String get dbSortLength => 'Uzunluq';

  @override
  String get dbSortAdded => 'Əlavə vaxtı';

  @override
  String dbWithPosition(String line) => '$line sonrası mövqe ilə';

  @override
  String get dbNoGames => 'Uyğun partiya yoxdur.';

  @override
  String get dbNoPlayers => 'Bu adda oyunçu yoxdur.';

  @override
  String dbMoves(int n) => '$n gediş';

  @override
  String get dbNoted => 'qeydlərlə';

  @override
  String get dbPlayer => 'Oyunçu';

  @override
  String get dbAgainst => 'Rəqib';

  @override
  String dbSideWins(String side) => '$side qazanır';

  @override
  String get dbDraw => 'Heç-heçə';

  @override
  String get dbFrom => 'İldən';

  @override
  String get dbTo => 'İlə qədər';

  @override
  String get dbMinElo => 'Reytinq ən az';

  @override
  String get dbBothPlayers => 'Hər iki oyunçu';

  @override
  String get dbEvent => 'Turnir';

  @override
  String get dbOpening => 'Açılış';

  @override
  String get dbDate => 'Tarix';

  @override
  String get dbRulesLabel => 'Qaydalar';

  @override
  String get dbOnlyNoted => 'Yalnız qeydli partiyalar';

  @override
  String get dbShowGames => 'Partiyaları göstər';

  @override
  String dbToMove(String side) => 'Gediş: $side';

  @override
  String get dbFirstPosition => 'İlk mövqe';

  @override
  String get dbLastPosition => 'Son mövqe';

  @override
  String get dbBack => 'Bir gediş geri';

  @override
  String get dbForward => 'Bir gediş irəli';

  @override
  String get dbNoneFromHere =>
      'Heç bir partiya buradan davam etməyib. Davam üçün lövhədə gediş edin və ya geri qayıdın.';

  @override
  String dbMoreMoves(int n) => 'və daha $n gediş';

  @override
  String dbGamesHere(String n) => 'Bu $n partiyanı göstər';

  @override
  String get dbKeepLine => 'Partiya kimi saxla';

  @override
  String dbGameAdded(String id) => '$id nömrəli partiya kimi saxlandı';

  @override
  String get dbWhichMove => 'Hansı gediş?';

  @override
  String get dbIndexNote =>
      'Bu qədər böyük bazada ağac hər partiyanın ilk 30 yarımgedişini əhatə edir.';

  @override
  String dbMenToPlace(int n) => 'Qoyulacaq daş: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'Orta uzunluq $avg gediş, ən qısa $min, ən uzun $max.';

  @override
  String get dbOpenings => 'Açılışlar';

  @override
  String get dbYears => 'İllər';

  @override
  String get dbRatings => 'Reytinqlər';

  @override
  String get dbEvents => 'Turnirlər';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n partiya: $won qələbə, $drew heç-heçə, $lost məğlubiyyət';

  @override
  String get dbRenamePlayer => 'Adı düzəlt';

  @override
  String get dbCopyRecord => 'Qeydi kopyala';

  @override
  String get dbEdit => 'Dəyişdir';

  @override
  String get dbInTrash => 'Zibil qutusuna atıldı.';

  @override
  String get dbNotes => 'Qeydlər';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'Ağ',
    'Black' => 'Qara',
    'Red' => 'Qırmızı',
    'Attackers' => 'Hücumçular',
    'Defenders' => 'Müdafiəçilər',
    'Geese' => 'Qazlar',
    'Fox' => 'Tülkü',
    'First' => 'Birinci oyunçu',
    'Second' => 'İkinci oyunçu',
    _ => side,
  };
}
