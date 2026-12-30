// Made by tool/gen_strings.py from tool/i18n/ur.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SUr extends S {
  const SUr() : super('ur');

  @override
  String get subtitle =>
      'BoardCraft کے لیے انجن۔ کوئی ایک انسٹال کریں، BoardCraft اسے خود ڈھونڈ لے گا۔';

  @override
  String get all => 'سب';

  @override
  String game(String id) => switch (id) {
    'chess' => 'شطرنج',
    'chessvariants' => 'شطرنج کی اقسام',
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'ترکی ڈرافٹس',
    'intl-draughts' => 'بین الاقوامی ڈرافٹس',
    'checkers' => 'Checkers',
    'shatranj' => 'قدیم شطرنج',
    'mangala' => 'Mangala',
    'morris' => 'نو گوٹی',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'لومڑی اور ہنس',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'انسٹال کریں';

  @override
  String get remove => 'ہٹائیں';

  @override
  String get update => 'اپ ڈیٹ کریں';

  @override
  String get updateReady => 'اپ ڈیٹ دستیاب ہے';

  @override
  String get test => 'جانچ';

  @override
  String get installed => 'انسٹال شدہ';

  @override
  String get canInstall => 'انسٹال کے لیے تیار';

  @override
  String get openConsole => 'کنسول میں کھولیں';

  @override
  String get strength => 'طاقت';

  @override
  String get licenceLabel => 'لائسنس';

  @override
  String get sizeLabel => 'حجم';

  @override
  String get useAnEngine => 'انجن کو کہیں اور استعمال کریں';

  @override
  String get pickEngine => 'انجن کا صفحہ دیکھنے کے لیے اسے چنیں۔';

  @override
  String sinceFirst(int d) => 'پہلے ورژن سے \u2066+$d Elo\u2069';

  @override
  String get notForDevice => 'اس ڈیوائس کے لیے کوئی بلڈ نہیں';

  @override
  String get downloading => 'ڈاؤن لوڈ ہو رہا ہے';

  @override
  String answered(String name) => 'جواب ملا: $name';

  @override
  String failed(String why) => 'ناکام: $why';

  @override
  String get serverOn => 'انجن سرور چل رہا ہے';

  @override
  String get serverOff => 'انجن سرور بند ہے';

  @override
  String get oldAppTitle => 'پرانا BoardCraft Engines ابھی انسٹال ہے';

  @override
  String get oldAppBody =>
      'اس کا سرور اس سرور کی راہ میں آتا ہے۔ اسے ہٹا دیں اور اس کے انجن یہاں دوبارہ ڈاؤن لوڈ کریں۔';

  @override
  String get serverAsk => 'انجن سرور چلائیں؟';

  @override
  String get serverAskBody =>
      'یہاں انسٹال شدہ انجنوں سے کھیلنے کے لیے BoardCraft کو اس کی ضرورت ہے۔ جب تک آپ بند نہ کریں یہ ایک اطلاع کے ساتھ پس منظر میں چلتا رہتا ہے۔';

  @override
  String get rememberChoice => 'میرا انتخاب یاد رکھیں';

  @override
  String get no => 'نہیں';

  @override
  String get start => 'چلائیں';

  @override
  String get stop => 'روکیں';

  @override
  String get atOpening => 'کھلنے پر';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'چلائے',
    'off' => 'نہ چلائے',
    _ => 'پوچھے',
  };

  @override
  String get serverHint =>
      'BoardCraft اسی سرور کے ذریعے انسٹال شدہ انجنوں سے کھیلتا ہے۔';

  @override
  String get desktopHint =>
      'اس کمپیوٹر پر BoardCraft انسٹال شدہ انجن یہاں سے پڑھتا ہے:';

  @override
  String get source => 'ماخذ';

  @override
  String get homepage => 'ویب سائٹ';

  @override
  String get engineSites => 'انجنوں کی ویب سائٹیں';

  @override
  String get engineSitesSub => 'بنانے والے، ان کی ویب سائٹیں اور سورس کوڈ';

  @override
  String get engineSitesNote =>
      'ان میں سے ہر انجن لوگوں کی برسوں کی محنت ہے۔ ان کی سائٹ دیکھنا یا GitHub پر ستارہ دینا شکریہ کہنا ہے۔';

  @override
  String get forManyGames => 'کئی کھیلوں کے لیے';

  @override
  String get refresh => 'فہرست تازہ کریں';

  @override
  String engineCount(int n, int inst) => '$n میں سے $inst انجن انسٹال ہیں';

  @override
  String get openSource => 'اوپن سورس';

  @override
  String get freeware => 'مفت، بند سورس';

  @override
  String get confirmRemove => 'یہ انجن ہٹائیں؟';

  @override
  String get cancel => 'منسوخ';

  @override
  String get search => 'انجن تلاش کریں';

  @override
  String get ai => 'AI / نیورل';

  @override
  String get connect => 'جوڑیں';

  @override
  String get connectTitle => 'جوڑیں';

  @override
  String get connectSub =>
      'یہ کیسے شروع ہوتا ہے اور کوئی بھی GUI اس سے کیسے بات کرتا ہے';

  @override
  String get connectHow => 'یہ کیسے کام کرتا ہے';

  @override
  String connectStep1(String f) =>
      'انجن بغیر ونڈو کا پروگرام ہے۔ GUI اسے چلاتا ہے اور اس کے اِن پٹ میں $f کمانڈیں لکھتا ہے، ہر سطر میں ایک۔';

  @override
  String get connectStep2 =>
      'انجن اپنے آؤٹ پٹ میں جواب دیتا ہے: اپنا نام، اپنے اختیارات، پھر تجزیہ اور چنی ہوئی چال۔';

  @override
  String get connectStep3 =>
      'پہلی تلاش سے پہلے GUI نیچے کے اختیارات لگاتا ہے؛ ان کے بغیر انجن کوئی اور کھیل کھیل سکتا ہے یا اپنا نیٹ ورک نہیں پائے گا۔';

  @override
  String connectStep4(String f) =>
      'جو GUI $f جانتا ہو وہ اسے استعمال کر سکتا ہے: اسے پروگرام دکھائیں اور $f چنیں۔';

  @override
  String get connectStart => 'چلانا';

  @override
  String get connectProgram => 'پروگرام';

  @override
  String get connectCommand => 'کمانڈ لائن (ٹرمینل میں آزمائیں)';

  @override
  String get connectArgs =>
      'یہ آرگیومنٹ کمانڈ کا حصہ ہیں: انہیں GUI کے \u2066"arguments"\u2069 خانے میں بھی لکھیں۔';

  @override
  String get connectInstallFirst =>
      'پہلے انجن انسٹال کریں؛ پروگرام اسی راستے پر ظاہر ہوگا۔';

  @override
  String get connectOptions => 'لگانے کے اختیارات';

  @override
  String get connectAndroid =>
      'Android صرف اسی ایپ کو اپنے ڈاؤن لوڈ کیے ہوئے پروگرام چلانے دیتا ہے، اس لیے انجن سرور انہیں چلاتا ہے: اسی ڈیوائس پر \u2066127.0.0.1:$hostPort\u2069 سے جڑیں اور \u2066"run <id>"\u2069 بھیجیں؛ \u2066"ok"\u2069 کے بعد کنکشن خود انجن ہے۔';

  @override
  String get connectAndroidShell => 'Termux میں، سرور چلا کر';

  @override
  String get connectAndroidApps =>
      'Android کا کوئی GUI بھی ساکٹ کے ذریعے یہی کر سکتا ہے (\u2066"list"\u2069 تمام انسٹال شدہ انجن JSON میں دیتا ہے)۔ BoardCraft بالکل یہی کرتا ہے۔';

  @override
  String get connectMacos =>
      'ابھی macOS کا بلڈ نہیں۔ انجن اپنے سورس سے عام make اور \u2066C/C++\u2069 کمپائلر کے ساتھ بنتا ہے:';

  @override
  String connectSession(String f) => '$f کی پہلی گفتگو';

  @override
  String get connectOtherGuis => 'دوسرے GUI میں';

  @override
  String connectGuiHow(String f) =>
      'GUI کے انجن مینیجر میں: نیا انجن شامل کریں، اوپر والا پروگرام اور پروٹوکول $f چنیں، آرگیومنٹ اور اختیارات ہوں تو شامل کریں۔ پتہ کاپی کرنے کے لیے نام دبائیں۔';

  @override
  String get connectNoGui =>
      'ابھی کوئی دوسرا GUI انجنوں کے ساتھ منقلہ نہیں کھیلتا۔ پروٹوکول سادہ متن ہے (اوپر دیکھیں): ایک چھوٹا اسکرپٹ اسے چلا سکتا ہے۔';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft کو اس میں سے کچھ نہیں چاہیے: یہ انسٹال شدہ انجن خود ڈھونڈتا ہے (کمپیوٹر پر registry.json، Android پر انجن سرور) اور انجن کے انتخاب میں دکھاتا ہے۔';

  @override
  String get copy => 'کاپی کریں';

  @override
  String get copied => 'کاپی ہو گیا';

  @override
  String get checksumFailed =>
      'ڈاؤن لوڈ خراب ہے (چیک سم نہیں ملتا)؛ انسٹال نہیں کیا گیا۔';

  @override
  String get benchTitle => 'رفتار کی جانچ';

  @override
  String get benchRunning => 'رفتار کی جانچ جاری…';

  @override
  String get benchNone => 'اس انجن میں رفتار کی جانچ نہیں۔';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'رفتار: $v نوڈ فی سیکنڈ';
  }

  @override
  String get openFolder => 'فولڈر کھولیں';

  @override
  String get themeLabel => 'تھیم';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'گہرا',
    'light' => 'ہلکا',
    'black' => 'سیاہ',
    _ => 'سسٹم',
  };

  @override
  String get navEngines => 'انجن';

  @override
  String get navConsole => 'کنسول';

  @override
  String get navLearn => 'سیکھیں';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get nothingFound => 'کوئی انجن نہیں ملا۔';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 انجن کی اپ ڈیٹ ہے' : '$n انجنوں کی اپ ڈیٹ ہے';

  @override
  String get updateAll => 'سب اپ ڈیٹ کریں';

  @override
  String get ownEngine => 'اس کمپیوٹر سے شامل کیا گیا';

  @override
  String get confirmRemoveOwn => 'فہرست سے ہٹائیں؟ پروگرام اپنی جگہ رہے گا۔';

  @override
  String get notInstalled => 'انسٹال نہیں';

  @override
  String get tools => 'اوزار';

  @override
  String get options => 'اختیارات';

  @override
  String get optionsSub => 'انجن کی ہر ترتیب';

  @override
  String optionsChanged(int n) => '$n ڈیفالٹ سے مختلف';

  @override
  String get noOptionsShort => 'اس پروٹوکول میں اختیارات نہیں';

  @override
  String get consoleSub => 'اس سے بات کریں، اسے سوچتے دیکھیں';

  @override
  String get otherApps => 'دوسری ایپس';

  @override
  String get otherAppsSub => 'Arena، Cute Chess، Sabaki اور مزید';

  @override
  String get details => 'تفصیل';

  @override
  String get arguments => 'آرگیومنٹ';

  @override
  String get authorLabel => 'مصنف';

  @override
  String get buildLabel => 'بلڈ';

  @override
  String get dataFiles => 'ڈیٹا فائلیں';

  @override
  String get stepByStep => 'قدم بہ قدم رہنما';

  @override
  String get optionsHint =>
      'خود انجن سے پڑھے گئے۔ بدلی ہوئی قدریں رجسٹری میں رہتی ہیں: BoardCraft اور اسے پڑھنے والے دوسرے پروگرام انجن کو انہی کے ساتھ چلاتے ہیں۔ ہر کھیل کی قسم اور نیٹ ورک آپ کے لیے لگا دیے جاتے ہیں۔';

  @override
  String get optionsSaved => 'اختیارات رجسٹری میں محفوظ ہو گئے';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'محفوظ کریں: واپس ڈیفالٹ پر' : '$n تبدیلیاں محفوظ کریں';

  @override
  String get unsavedTitle => 'محفوظ کیے بغیر جائیں؟';

  @override
  String get unsavedBody => 'یہاں کی گئی تبدیلیاں ضائع ہو جائیں گی۔';

  @override
  String get discard => 'رد کریں';

  @override
  String get keepEditing => 'ترمیم جاری رکھیں';

  @override
  String get readAgain => 'اختیارات دوبارہ پڑھیں';

  @override
  String get resetAll => 'سب ڈیفالٹ پر';

  @override
  String get resetOption => 'واپس ڈیفالٹ پر';

  @override
  String get searchOptions => 'اختیارات تلاش کریں';

  @override
  String get noOptions => 'یہ انجن کوئی اختیار نہیں دیتا۔';

  @override
  String get commonOptions => 'زیادہ استعمال ہونے والے';

  @override
  String allOptions(int n) => 'باقی سب ($n)';

  @override
  String get defaultLabel => 'ڈیفالٹ';

  @override
  String get empty => 'خالی';

  @override
  String get consoleIntro =>
      'کوئی انجن چلائیں اور اس کے اپنے پروٹوکول میں بات کریں۔';

  @override
  String consoleStarted(String name) => '$name شروع ہوا';

  @override
  String get copyLog => 'سب کاپی کریں';

  @override
  String get clear => 'صاف کریں';

  @override
  String get chooseEngine => 'انجن چنیں';

  @override
  String get consoleIdle => 'نہیں چل رہا';

  @override
  String get hideInfo => 'info چھپائیں';

  @override
  String get typeCommand => 'کمانڈ لکھیں';

  @override
  String get startFirst => 'پہلے انجن چلائیں';

  @override
  String get consoleEmpty =>
      'تیار آغاز کے لیے «تجزیہ» دبائیں، یا «چلائیں» دبا کر خود کمانڈیں لکھیں۔ آپ کی بھیجی سطریں سنہری اور انجن کے جواب سرمئی ہیں۔';

  @override
  String get consoleNoEngine =>
      'ابھی کوئی انجن انسٹال نہیں۔ انجن کے صفحے سے ایک انسٹال کریں اور بات کرنے کے لیے واپس آئیں۔';

  @override
  String get analyse => 'تجزیہ';

  @override
  String get askMove => 'چال پوچھیں';

  @override
  String get depthLabel => 'گہرائی';

  @override
  String get speedLabel => 'رفتار';

  @override
  String get nodesLabel => 'نوڈ';

  @override
  String get timeLabel => 'وقت';

  @override
  String bestMove(String m) => 'بہترین چال: $m';

  @override
  String get appsIntro =>
      'یہاں کا ہر انجن دوسرے پروگراموں میں بھی چلتا ہے۔ درست قدموں کے لیے کوئی ایپ کھولیں؛ پروگرام اور آرگیومنٹ کاپی کے لیے تیار ہیں۔';

  @override
  String get thisEngine => 'یہ انجن';

  @override
  String get assistant => 'معاون';

  @override
  String get assistantTitle => 'انجن کو دوسرے پروگرام میں استعمال کریں';

  @override
  String get assistantSub => 'Arena، Cute Chess، DroidFish، Sabaki… قدم بہ قدم';

  @override
  String get assistantIntro =>
      'وہ پروگرام چنیں جس میں آپ کھیلتے یا تجزیہ کرتے ہیں، اور اپنا ایک انجن: آپ کو اسی پروگرام کے درست قدم ملیں گے، انجن کا راستہ اور آرگیومنٹ کاپی کے لیے تیار۔';

  @override
  String get assistantWhichApp => 'کون سا پروگرام؟';

  @override
  String get assistantWhichEngine => 'کون سا انجن؟';

  @override
  String assistantDoThis(String app) => '$app میں یہ کریں';

  @override
  String get assistantAllApps => 'دوسری ڈیوائسوں کے پروگرام بھی دکھائیں';

  @override
  String get assistantThisDevice => 'صرف اس ڈیوائس کے پروگرام';

  @override
  String assistantNoEngine(String app) =>
      'آپ کا کوئی انسٹال شدہ انجن ابھی $app میں نہیں کھیلتا۔ انجن کے صفحے سے وہ انسٹال کریں جو اس کا کھیل کھیلتا ہو۔';

  @override
  String get assistantAndroidNote =>
      'Android پر دوسری ایپ اس ایپ کا پروگرام خود نہیں چلا سکتی: انجن سرور چلتا رکھیں (ترتیبات، سرور) اور اس سے جڑیں، یا اگر اس ایپ میں انجن درآمد ہو تو وہ استعمال کریں۔';

  @override
  String get compareEngines => 'انجنوں کا موازنہ';

  @override
  String get compareSub => 'Elo، فرق اور متوقع اسکور';

  @override
  String get compareTitle => 'ہر انجن کتنا طاقتور ہے؟';

  @override
  String get compareIntro =>
      'کسی انجن کو دبائیں تاکہ باقیوں کا اس سے موازنہ ہو: Elo کا فرق اور میچ میں متوقع اسکور۔';

  @override
  String get ratingsChess => 'شطرنج (CCRL)';

  @override
  String get ratingsOwn => 'BoardCraft کے انجن';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 منٹ + 1 سیکنڈ)، ہر انجن کا بہترین ورژن، 5 دسمبر 2026۔ یہاں کے انجن دوسرے ورژن ہو سکتے ہیں۔';

  @override
  String get ratingsOwnSource =>
      'BoardCraft کی پیمائش: ہر ورژن پچھلے کے خلاف، پہلا ناپا گیا ورژن = 1500۔ شطرنج کی فہرست سے موازنہ نہ کریں۔';

  @override
  String get ratingsNotes =>
      'ریٹنگ کئی کور پر ہے؛ فون پر ہر انجن تقریباً ایک جتنا کمزور ہوتا ہے۔ Leela Chess Zero گرافکس کارڈ اور بڑے نیٹ ورک کے ساتھ درج ہے: یہاں یہ پروسیسر پر چھوٹے نیٹ ورک کے ساتھ چلتا ہے اور کہیں کمزور ہے۔ Maia اپنی ریٹنگ (1100، 1500، 1900) کے انسان کی طرح کھیلتا ہے اور اس فہرست میں نہیں۔';

  @override
  String compareHow(String name) =>
      '$name کے مقابلے میں: + زیادہ طاقتور، − کمزور؛ فیصد اس کے خلاف متوقع اسکور ہے۔';

  @override
  String get reference => 'حوالہ';

  @override
  String get ratingGpu => '(گرافکس کارڈ)';

  @override
  String get learnIntro =>
      'انجن کیسے سوچتے ہیں اور پروگرام ان سے کیسے بات کرتے ہیں — پہلے خیال سے لے کر خود انجن چلانے تک۔';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'پہلے قدم',
    2 => 'روزمرہ استعمال',
    _ => 'اور آگے',
  };

  @override
  String get learnPractice => 'کام میں لائیں';

  @override
  String get learnAppsSub => '18 پروگراموں کے لیے قدم بہ قدم رہنما';

  @override
  String get learnConsoleSub => 'اسباق کی کمانڈیں خود لکھیں';

  @override
  String get startHere => 'یہاں سے شروع کریں';

  @override
  String get continueLearning => 'اگلا سبق';

  @override
  String lessonsDone(int done, int all) => '$all میں سے $done سبق پڑھے';

  @override
  String minutes(int n) => '$n منٹ';

  @override
  String nextLesson(String title) => 'اگلا: $title';

  @override
  String get allLessonsDone => 'یہ آخری سبق تھا';

  @override
  String get appearance => 'ظاہری شکل';

  @override
  String get languageLabel => 'زبان';

  @override
  String get systemLanguage => 'سسٹم';

  @override
  String get accentLabel => 'نمایاں رنگ';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'زمردی',
    'ocean' => 'سمندری',
    'violet' => 'بنفشی',
    'coral' => 'مرجانی',
    'slate' => 'سلیٹی',
    'rose' => 'گلابی',
    'teal' => 'نیلگوں سبز',
    'amber' => 'عنبری',
    _ => 'پیتلی',
  };

  @override
  String get engineServer => 'انجن سرور';

  @override
  String get serverIdleNote =>
      'اگر یہ رک گیا ہو تو BoardCraft انجن کی ضرورت پڑتے ہی اسے دوبارہ چلا دیتا ہے۔';

  @override
  String get customPort => 'اپنی پورٹ';

  @override
  String get customPortNote =>
      'بند: ڈیفالٹ 47811۔ بدلیں تو BoardCraft میں بھی یہی پورٹ رکھیں (ترتیبات، انجن)۔';

  @override
  String get portLabel => 'پورٹ';

  @override
  String get portInvalid => '1024 سے 65535';

  @override
  String get apply => 'لاگو کریں';

  @override
  String get ownEngines => 'آپ کے اپنے انجن';

  @override
  String get ownEnginesHint =>
      'اس کمپیوٹر کا کوئی بھی انجن پروگرام شامل کیا جا سکتا ہے: یہ رجسٹری میں آ جاتا ہے، پھر BoardCraft اور کنسول بھی اسے استعمال کر سکتے ہیں۔';

  @override
  String get ownEnginesAndroid =>
      'Android پر صرف اس ایپ کے ڈاؤن لوڈ کیے انجن چل سکتے ہیں؛ اپنا انجن شامل کرنا Windows، Linux اور macOS پر چلتا ہے۔';

  @override
  String get addEngine => 'انجن شامل کریں';

  @override
  String get nameLabel => 'نام';

  @override
  String get protocolLabel => 'پروٹوکول';

  @override
  String get useElsewhere => 'دوسرے پروگراموں میں استعمال';

  @override
  String get useElsewhereDesktop =>
      'کسی بھی GUI (Arena، Cute Chess، Sabaki، BanksiaGUI...) میں نیچے والا لانچر انجن کے پروگرام کے طور پر چنیں۔ انجن اپ ڈیٹ ہونے پر اس کا راستہ وہی رہتا ہے، اور یہ انجن کو اس کے فولڈر اور آرگیومنٹ کے ساتھ چلاتا ہے۔';

  @override
  String get useElsewhereAndroid =>
      'دوسری ایپس انجن سرور کے ذریعے انجن تک پہنچتی ہیں: نیچے کے پتے سے جڑیں اور کمانڈ بھیجیں؛ اس کے بعد کنکشن انجن سے بات کرتا ہے۔';

  @override
  String get launcher => 'لانچر';

  @override
  String get noConnection => 'انٹرنیٹ نہیں (چار بار کوشش کی)';

  @override
  String get secureFailed => 'محفوظ کنکشن نہ بن سکا (تاریخ اور وقت دیکھیں)';

  @override
  String get fileMissing => 'فائل ابھی سرور پر نہیں (بعد میں تازہ کریں)';

  @override
  String diskProblem(String why) => 'ڈسک پر نہ لکھا جا سکا: $why';

  @override
  String get serverAddress => 'پتہ';

  @override
  String get serverCommand => 'کمانڈ';

  @override
  String get launchersTitle => 'دوسرے پروگراموں کے لیے لانچر';

  @override
  String get launchersBody =>
      'ایک فولڈر میں ہر انسٹال شدہ انجن کا چھوٹا لانچر، ایسے راستے کے ساتھ جو کبھی نہیں بدلتا۔';

  @override
  String get launcherFolder => 'لانچر فولڈر';

  @override
  String get textSize => 'متن کا سائز';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'چھوٹا',
    'large' => 'بڑا',
    'larger' => 'اور بڑا',
    _ => 'عام',
  };

  @override
  String get densityLabel => 'گنجانی';

  @override
  String densityName(String id) => id == 'compact' ? 'گنجان' : 'کشادہ';

  @override
  String get behaviour => 'رویہ';

  @override
  String get catalogAtStart => 'آغاز پر فہرست لائیں';

  @override
  String get catalogAtStartSub =>
      'بند: جب تک آپ تازہ نہ کریں پچھلی بار کی نقل استعمال ہوتی ہے۔';

  @override
  String get showClosed => 'بند سورس انجن دکھائیں';

  @override
  String get showClosedSub =>
      'مفت انجن جو اپنے بنانے والوں کی سائٹ سے آتے ہیں۔';

  @override
  String get engineDefaults => 'انجنوں کے ڈیفالٹ';

  @override
  String get engineDefaultsSub =>
      'جس انجن میں یہ اختیار ہو وہ یہی لیتا ہے، سوائے اس کے کہ آپ اس کے صفحے پر الگ قدر رکھیں۔';

  @override
  String get threadsLabel => 'تھریڈ';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => 'انجن کی اپنی قدر';

  @override
  String deviceCores(int n) => 'یہ ڈیوائس: $n منطقی کور';

  @override
  String get consoleLabel => 'کنسول';

  @override
  String get consoleFontLabel => 'متن کا سائز';

  @override
  String get consoleTimesLabel => 'ہر سطر سے پہلے وقت';

  @override
  String get resetSettings => 'تمام ترتیبات بحال کریں';

  @override
  String get resetSettingsSub =>
      'شکل، رویہ، انجنوں کے ڈیفالٹ اور کنسول ابتدائی حالت پر آ جاتے ہیں (زبان اور اسباق رہتے ہیں)۔';

  @override
  String get resetDone => 'ترتیبات بحال ہو گئیں';

  @override
  String get gamesLabel => 'کھیل';

  @override
  String get optionalLabel => 'اختیاری';

  @override
  String get noSuchFile => 'اس راستے پر کوئی فائل نہیں۔';

  @override
  String get storage => 'اسٹوریج';

  @override
  String get appFolder => 'ایپ فولڈر';

  @override
  String get usedSpace => 'انجنوں کی جگہ';

  @override
  String get registryNote =>
      'وہ فہرست جو BoardCraft پڑھتا ہے؛ راستہ کاپی کرنے کے لیے دبائیں';

  @override
  String get catalogue => 'فہرست';

  @override
  String catalogueVersion(int v, int n) => 'ورژن $v · $n انجن';

  @override
  String get about => 'تعارف';

  @override
  String get aboutBody =>
      'شطرنج، شوگی، شیانگ چی، گو، قدیم شطرنج اور منقلہ کے انجن ڈاؤن لوڈ کرتا، جانچتا اور رکھتا ہے، اور BoardCraft اور کسی بھی دوسرے پروگرام کے لیے چلاتا ہے۔ GPL کے تحت آزاد سافٹ ویئر۔';

  @override
  String get navDatabases => 'ڈیٹا بیس';

  @override
  String dbTotal(String n) => 'آپ کے ڈیٹا بیس میں $n بازیاں';

  @override
  String dbGames(String n) => '$n بازیاں';

  @override
  String get dbImport => 'بازیاں درآمد کریں';

  @override
  String get dbNew => 'نیا';

  @override
  String get dbNewTitle => 'نیا ڈیٹا بیس';

  @override
  String get dbNewHint =>
      'یہ خالی شروع ہوتا ہے: اس میں فائلیں درآمد کریں، یا آغاز کے درخت پر ایک سلسلہ کھیل کر اسے بازی کے طور پر رکھیں۔';

  @override
  String get dbCreate => 'بنائیں';

  @override
  String get dbGame => 'کھیل';

  @override
  String get dbGameAuto => 'جیسا فائل کہے';

  @override
  String get dbSkipDoubles => 'پہلے سے موجود بازیاں چھوڑ دیں';

  @override
  String get dbMissing => 'ڈیٹا بیس پروگرام (bc-db) ایپ کے اس بلڈ میں نہیں۔';

  @override
  String get dbRetry => 'دوبارہ کوشش کریں';

  @override
  String get dbEmptyTitle => 'آپ کی بازیاں، ہر بساط پر';

  @override
  String get dbEmptyBody =>
      'PGN، PDN، SGF، KIF یا CSA فائلیں درآمد کریں، یا نیچے کا کوئی تیار ڈیٹا بیس شامل کریں۔';

  @override
  String get dbExamples => 'تیار ڈیٹا بیس';

  @override
  String get dbExamplesSub =>
      'ہمارے انجنوں کی آپس کی بازیاں؛ ایپ کے ساتھ آتی ہیں۔ شامل کرنے کے لیے بساط دبائیں۔';

  @override
  String dbExampleTitle(String game) => '$game: انجنوں کی بازیاں';

  @override
  String get dbAddAll => 'سب شامل کریں';

  @override
  String get chooseGame => 'کھیل چنیں';

  @override
  String get serverIdle => 'خود بخود رکنا';

  @override
  String get serverIdleSub => 'جب اتنی دیر کوئی انجن استعمال نہ ہوا ہو۔';

  @override
  String get never => 'کبھی نہیں';

  @override
  String get dbDownload => 'بازیاں ڈاؤن لوڈ کریں';

  @override
  String get dbDownloadSub => 'واضح لائسنس والی جگہوں سے، سیدھا ڈیٹا بیس میں۔';

  @override
  String get dbNoFiles =>
      'صفحے پر کوئی فائل نہیں۔ سائٹ کھولیں اور خود فائل درآمد کریں۔';

  @override
  String get openSite => 'سائٹ کھولیں';

  @override
  String get positionHint => 'FEN، SFEN یا پوزیشن کوڈ';

  @override
  String get positionSet => 'لگائیں';

  @override
  String get positionBad => 'یہ اس کھیل کی پوزیشن نہیں۔';

  @override
  String get positionStart => 'ابتدائی پوزیشن';

  @override
  String get positionCopy => 'پوزیشن کاپی کریں';

  @override
  String get positionPlay => 'یہ چال چلیں';

  @override
  String dbDownloading(String name) => '$name ڈاؤن لوڈ ہو رہا ہے';

  @override
  String dbBigFile(String size) =>
      'اس فائل کا حجم $size ہے۔ ڈاؤن لوڈ اور درآمد میں کچھ وقت لگے گا۔';

  @override
  String dbReading(String name) => '$name میں پڑھا جا رہا ہے';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n بازیاں پڑھیں، $rate فی سیکنڈ';

  @override
  String dbAdded(String n) => '$n بازیاں شامل ہوئیں۔';

  @override
  String dbDoublesLeft(String n) => '$n پہلے سے موجود تھیں۔';

  @override
  String dbOtherGame(String n) => '$n کسی اور کھیل کی ہیں۔';

  @override
  String dbRefused(String n) => '$n نہ پڑھی جا سکیں:';

  @override
  String get dbOk => 'ٹھیک ہے';

  @override
  String get dbSave => 'محفوظ کریں';

  @override
  String get dbDelete => 'حذف کریں';

  @override
  String get dbTabGames => 'بازیوں کی فہرست';

  @override
  String get dbTabTree => 'آغاز کا درخت';

  @override
  String get dbTabStats => 'اعداد و شمار';

  @override
  String get dbTabPlayers => 'کھلاڑی';

  @override
  String get dbImportMore => 'مزید بازیاں درآمد کریں';

  @override
  String get dbExport => 'بازیاں برآمد کریں';

  @override
  String get dbExportFiltered => 'ملی ہوئی بازیاں برآمد کریں';

  @override
  String dbSaved(String n, String path) => '$n بازیاں $path میں محفوظ ہوئیں';

  @override
  String get dbBackup => 'بیک اپ';

  @override
  String dbBackedUp(String path) => 'بیک اپ $path میں محفوظ ہوا';

  @override
  String get dbRename => 'نام بدلیں';

  @override
  String get dbFindDoubles => 'دہری بازیاں ڈھونڈیں';

  @override
  String get dbNoDoubles => 'کوئی دہری بازی نہیں۔';

  @override
  String dbDoublesFound(String n) => '$n دہری بازیاں ملیں';

  @override
  String get dbDoublesBody =>
      'ہر بازی کا سب سے مکمل ریکارڈ رہتا ہے؛ باقی ردی میں جاتے ہیں۔';

  @override
  String get dbCheck => 'ڈیٹا بیس جانچیں';

  @override
  String get dbHealthy => 'سب کچھ ٹھیک ہے۔';

  @override
  String get dbMended => 'مسئلے ملے اور ٹھیک کر دیے گئے۔';

  @override
  String get dbTrash => 'ردی';

  @override
  String get dbTrashEmpty => 'ردی خالی ہے۔';

  @override
  String get dbRestore => 'واپس لائیں';

  @override
  String get dbRestoreAll => 'سب واپس لائیں';

  @override
  String get dbEmptyTrash => 'ردی خالی کریں';

  @override
  String get dbEmptyTrashBody =>
      'اس کے بعد یہ بازیاں ہمیشہ کے لیے مٹ جائیں گی۔';

  @override
  String get dbDeleteDatabase => 'ڈیٹا بیس حذف کریں';

  @override
  String dbRemoveTitle(String title) => '$title حذف کریں؟';

  @override
  String dbRemoveBody(String n) =>
      'اس کی $n بازیاں ہمیشہ کے لیے مٹ جائیں گی۔ ضرورت پڑ سکتی ہو تو پہلے بیک اپ لیں۔';

  @override
  String get dbSearchHint => 'کھلاڑی، مقابلہ، آغاز، سال';

  @override
  String get dbSearchPlayer => 'کھلاڑی تلاش کریں';

  @override
  String get dbFilters => 'فلٹر';

  @override
  String get dbSort => 'ترتیب';

  @override
  String get dbSortDate => 'تاریخ';

  @override
  String get dbSortElo => 'ریٹنگ';

  @override
  String get dbSortPlayer => 'کھلاڑی';

  @override
  String get dbSortEvent => 'مقابلہ';

  @override
  String get dbSortOpening => 'آغاز';

  @override
  String get dbSortLength => 'طوالت';

  @override
  String get dbSortAdded => 'شامل ہونے کا وقت';

  @override
  String dbWithPosition(String line) => '$line کے بعد کی پوزیشن والی';

  @override
  String get dbNoGames => 'کوئی بازی نہیں ملی۔';

  @override
  String get dbNoPlayers => 'اس نام کا کوئی کھلاڑی نہیں۔';

  @override
  String dbMoves(int n) => '$n چالیں';

  @override
  String get dbNoted => 'نوٹ کے ساتھ';

  @override
  String get dbPlayer => 'کھلاڑی';

  @override
  String get dbAgainst => 'بمقابلہ';

  @override
  String dbSideWins(String side) => '$side کی جیت';

  @override
  String get dbDraw => 'برابر';

  @override
  String get dbFrom => 'سال سے';

  @override
  String get dbTo => 'سال تک';

  @override
  String get dbMinElo => 'ریٹنگ کم از کم';

  @override
  String get dbBothPlayers => 'دونوں کھلاڑی';

  @override
  String get dbEvent => 'مقابلہ';

  @override
  String get dbOpening => 'آغاز';

  @override
  String get dbDate => 'تاریخ';

  @override
  String get dbRulesLabel => 'قواعد';

  @override
  String get dbOnlyNoted => 'صرف نوٹ والی بازیاں';

  @override
  String get dbShowGames => 'بازیاں دکھائیں';

  @override
  String dbToMove(String side) => '$side کی باری';

  @override
  String get dbFirstPosition => 'پہلی پوزیشن';

  @override
  String get dbLastPosition => 'آخری پوزیشن';

  @override
  String get dbBack => 'ایک چال پیچھے';

  @override
  String get dbForward => 'ایک چال آگے';

  @override
  String get dbNoneFromHere =>
      'یہاں سے کوئی بازی آگے نہیں گئی۔ آگے جانے کے لیے بساط پر چال چلیں، یا واپس جائیں۔';

  @override
  String dbMoreMoves(int n) => 'اور $n مزید چالیں';

  @override
  String dbGamesHere(String n) => 'یہ $n بازیاں دکھائیں';

  @override
  String get dbKeepLine => 'بازی کے طور پر رکھیں';

  @override
  String dbGameAdded(String id) => 'بازی $id کے طور پر رکھی گئی';

  @override
  String get dbWhichMove => 'کون سی چال؟';

  @override
  String get dbIndexNote =>
      'اتنے بڑے ڈیٹا بیس میں درخت ہر بازی کی پہلی 30 نیم چالیں دکھاتا ہے۔';

  @override
  String dbMenToPlace(int n) => 'رکھنے کی گوٹیاں: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'اوسط طوالت $avg چالیں، سب سے مختصر $min، سب سے طویل $max۔';

  @override
  String get dbOpenings => 'آغاز';

  @override
  String get dbYears => 'سال';

  @override
  String get dbRatings => 'ریٹنگ';

  @override
  String get dbEvents => 'مقابلے';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n بازیاں: $won جیتیں، $drew برابر، $lost ہاریں';

  @override
  String get dbRenamePlayer => 'نام درست کریں';

  @override
  String get dbCopyRecord => 'ریکارڈ کاپی کریں';

  @override
  String get dbEdit => 'ترمیم';

  @override
  String get dbInTrash => 'ردی میں بھیج دی گئی۔';

  @override
  String get dbNotes => 'نوٹ';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'سفید',
    'Black' => 'سیاہ',
    'Red' => 'سرخ',
    'Attackers' => 'حملہ آور',
    'Defenders' => 'محافظ',
    'Geese' => 'ہنس',
    'Fox' => 'لومڑی',
    'First' => 'پہلا کھلاڑی',
    'Second' => 'دوسرا کھلاڑی',
    _ => side,
  };
}
