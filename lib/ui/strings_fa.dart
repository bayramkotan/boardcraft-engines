// Made by tool/gen_strings.py from tool/i18n/fa.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SFa extends S {
  const SFa() : super('fa');

  @override
  String get subtitle =>
      'موتورهایی برای BoardCraft. یکی را نصب کنید تا BoardCraft خودش آن را پیدا کند.';

  @override
  String get all => 'همه';

  @override
  String game(String id) => switch (id) {
    'chess' => 'شطرنج',
    'chessvariants' => 'گونه‌های شطرنج',
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'دامای ترکی',
    'intl-draughts' => 'دامای بین‌المللی',
    'checkers' => 'Checkers',
    'shatranj' => 'شطرنج کهن',
    'mangala' => 'Mangala',
    'morris' => 'دوز نه‌مهره‌ای',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'روباه و غازها',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'نصب';

  @override
  String get remove => 'حذف';

  @override
  String get update => 'به‌روزرسانی';

  @override
  String get updateReady => 'به‌روزرسانی موجود است';

  @override
  String get test => 'آزمایش';

  @override
  String get installed => 'نصب‌شده';

  @override
  String get canInstall => 'آمادهٔ نصب';

  @override
  String get openConsole => 'باز کردن در کنسول';

  @override
  String get strength => 'قدرت';

  @override
  String get licenceLabel => 'مجوز';

  @override
  String get sizeLabel => 'اندازه';

  @override
  String get useAnEngine => 'استفاده از موتور در جای دیگر';

  @override
  String get pickEngine => 'موتوری را انتخاب کنید تا صفحه‌اش را ببینید.';

  @override
  String sinceFirst(int d) => '\u2066+$d Elo\u2069 از نخستین نسخه';

  @override
  String get notForDevice => 'برای این دستگاه نسخه‌ای نیست';

  @override
  String get downloading => 'در حال دریافت';

  @override
  String answered(String name) => 'پاسخ داد: $name';

  @override
  String failed(String why) => 'ناموفق: $why';

  @override
  String get serverOn => 'سرور موتورها روشن است';

  @override
  String get serverOff => 'سرور موتورها خاموش است';

  @override
  String get oldAppTitle => 'BoardCraft Engines قدیمی هنوز نصب است';

  @override
  String get oldAppBody =>
      'سرور آن مزاحم این یکی است. آن را حذف کنید و موتورهایش را اینجا دوباره دریافت کنید.';

  @override
  String get serverAsk => 'سرور موتورها روشن شود؟';

  @override
  String get serverAskBody =>
      'BoardCraft برای بازی با موتورهای نصب‌شده در اینجا به آن نیاز دارد. تا وقتی خاموشش نکنید با یک اعلان در پس‌زمینه کار می‌کند.';

  @override
  String get rememberChoice => 'انتخابم را به خاطر بسپار';

  @override
  String get no => 'نه';

  @override
  String get start => 'روشن کردن';

  @override
  String get stop => 'توقف';

  @override
  String get atOpening => 'هنگام باز شدن';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'روشن شود',
    'off' => 'روشن نشود',
    _ => 'بپرسد',
  };

  @override
  String get serverHint =>
      'BoardCraft از راه این سرور با موتورهای نصب‌شده بازی می‌کند.';

  @override
  String get desktopHint =>
      'BoardCraft روی این رایانه موتورهای نصب‌شده را از اینجا می‌خواند:';

  @override
  String get source => 'منبع';

  @override
  String get homepage => 'وب‌سایت';

  @override
  String get engineSites => 'وب‌سایت موتورها';

  @override
  String get engineSitesSub => 'سازندگانشان، وب‌سایت‌ها و کد منبع آن‌ها';

  @override
  String get engineSitesNote =>
      'هر یک از این موتورها حاصل سال‌ها کار سازندگانش است. یک بازدید یا یک ستاره در GitHub یعنی سپاس.';

  @override
  String get forManyGames => 'برای بازی‌های بسیار';

  @override
  String get refresh => 'تازه‌سازی فهرست';

  @override
  String engineCount(int n, int inst) => '$inst از $n موتور نصب شده';

  @override
  String get openSource => 'متن‌باز';

  @override
  String get freeware => 'رایگان، متن‌بسته';

  @override
  String get confirmRemove => 'این موتور حذف شود؟';

  @override
  String get cancel => 'لغو';

  @override
  String get search => 'جستجوی موتورها';

  @override
  String get ai => 'هوش مصنوعی / شبکهٔ عصبی';

  @override
  String get connect => 'اتصال';

  @override
  String get connectTitle => 'اتصال';

  @override
  String get connectSub => 'چگونه آغاز می‌شود و هر رابط چگونه با آن حرف می‌زند';

  @override
  String get connectHow => 'چگونه کار می‌کند';

  @override
  String connectStep1(String f) =>
      'موتور برنامه‌ای بدون پنجره است. رابط آن را اجرا می‌کند و فرمان‌های $f را در ورودی‌اش می‌نویسد، هر سطر یک فرمان.';

  @override
  String get connectStep2 =>
      'موتور در خروجی‌اش پاسخ می‌دهد: نامش، گزینه‌هایش، سپس تحلیل و حرکتی که برگزیده است.';

  @override
  String get connectStep3 =>
      'پیش از نخستین جستجو رابط گزینه‌های زیر را تنظیم می‌کند؛ بدون آن‌ها ممکن است موتور بازی دیگری بکند یا شبکه‌اش را پیدا نکند.';

  @override
  String connectStep4(String f) =>
      'هر رابطی که $f بداند می‌تواند از آن استفاده کند: برنامه را به آن نشان دهید و $f را انتخاب کنید.';

  @override
  String get connectStart => 'اجرای آن';

  @override
  String get connectProgram => 'برنامه';

  @override
  String get connectCommand => 'خط فرمان (در ترمینال امتحان کنید)';

  @override
  String get connectArgs =>
      'این آرگومان‌ها بخشی از فرمان‌اند: آن‌ها را در خانهٔ \u2066"arguments"\u2069 رابط هم بنویسید.';

  @override
  String get connectInstallFirst =>
      'نخست موتور را نصب کنید؛ برنامه در این مسیر پدیدار می‌شود.';

  @override
  String get connectOptions => 'گزینه‌هایی که باید تنظیم شوند';

  @override
  String get connectAndroid =>
      'Android فقط به همین برنامه اجازه می‌دهد برنامه‌هایی را که دریافت کرده اجرا کند؛ پس سرور موتورها آن‌ها را اجرا می‌کند: روی همین دستگاه به \u2066127.0.0.1:$hostPort\u2069 وصل شوید و \u2066"run <id>"\u2069 بفرستید؛ پس از \u2066"ok"\u2069 اتصال همان موتور است.';

  @override
  String get connectAndroidShell => 'در Termux، با سرور روشن';

  @override
  String get connectAndroidApps =>
      'یک رابط Android هم می‌تواند از راه سوکت همین کار را بکند (\u2066"list"\u2069 همهٔ موتورهای نصب‌شده را به صورت JSON می‌دهد). BoardCraft دقیقاً همین کار را می‌کند.';

  @override
  String get connectMacos =>
      'هنوز نسخهٔ macOS نیست. موتور با make معمولی و یک کامپایلر \u2066C/C++\u2069 از منبع ساخته می‌شود:';

  @override
  String connectSession(String f) => 'نخستین گفتگوی $f';

  @override
  String get connectOtherGuis => 'در رابط‌های دیگر';

  @override
  String connectGuiHow(String f) =>
      'در مدیر موتور رابط: موتور تازه‌ای بیفزایید، برنامهٔ بالا و پروتکل $f را انتخاب کنید و اگر آرگومان یا گزینه‌ای هست اضافه کنید. برای رونوشت نشانی روی نام بزنید.';

  @override
  String get connectNoGui =>
      'هنوز رابط دیگری نیست که منقله را با موتور بازی کند. پروتکل متن ساده است (بالا را ببینید): یک اسکریپت کوتاه می‌تواند آن را براند.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft به هیچ‌کدام از این‌ها نیاز ندارد: موتورهای نصب‌شده را خودش پیدا می‌کند (registry.json در رایانه، سرور موتورها در Android) و در انتخاب موتور نشان می‌دهد.';

  @override
  String get copy => 'رونوشت';

  @override
  String get copied => 'رونوشت شد';

  @override
  String get checksumFailed =>
      'فایل دریافتی خراب است (چک‌سام نمی‌خواند)؛ نصب نشد.';

  @override
  String get benchTitle => 'آزمون سرعت';

  @override
  String get benchRunning => 'آزمون سرعت در حال اجرا…';

  @override
  String get benchNone => 'این موتور آزمون سرعت ندارد.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'سرعت: $v گره در ثانیه';
  }

  @override
  String get openFolder => 'باز کردن پوشه';

  @override
  String get themeLabel => 'پوسته';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'تیره',
    'light' => 'روشن',
    'black' => 'سیاه',
    _ => 'سیستم',
  };

  @override
  String get navEngines => 'موتورها';

  @override
  String get navConsole => 'کنسول';

  @override
  String get navLearn => 'آموزش';

  @override
  String get navSettings => 'تنظیمات';

  @override
  String get nothingFound => 'موتوری یافت نشد.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 موتور به‌روزرسانی دارد' : '$n موتور به‌روزرسانی دارند';

  @override
  String get updateAll => 'به‌روزرسانی همه';

  @override
  String get ownEngine => 'از این رایانه افزوده شد';

  @override
  String get confirmRemoveOwn =>
      'از فهرست حذف شود؟ خود برنامه سر جایش می‌ماند.';

  @override
  String get notInstalled => 'نصب نشده';

  @override
  String get tools => 'ابزارها';

  @override
  String get options => 'گزینه‌ها';

  @override
  String get optionsSub => 'همهٔ تنظیمات موتور';

  @override
  String optionsChanged(int n) => '$n مورد با پیش‌فرض فرق دارد';

  @override
  String get noOptionsShort => 'این پروتکل گزینه‌ای ندارد';

  @override
  String get consoleSub => 'با آن حرف بزنید و فکر کردنش را ببینید';

  @override
  String get otherApps => 'برنامه‌های دیگر';

  @override
  String get otherAppsSub => 'Arena، Cute Chess، Sabaki و بیشتر';

  @override
  String get details => 'جزئیات';

  @override
  String get arguments => 'آرگومان‌ها';

  @override
  String get authorLabel => 'سازنده';

  @override
  String get buildLabel => 'ساخت';

  @override
  String get dataFiles => 'فایل‌های داده';

  @override
  String get stepByStep => 'راهنماهای گام‌به‌گام';

  @override
  String get optionsHint =>
      'از خود موتور خوانده می‌شود. مقدارهای تغییرکرده در رجیستری می‌مانند: BoardCraft و برنامه‌های دیگری که آن را می‌خوانند موتور را با همان‌ها اجرا می‌کنند. گونه و شبکهٔ هر بازی برایتان تنظیم می‌شود.';

  @override
  String get optionsSaved => 'گزینه‌ها در رجیستری ذخیره شد';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'ذخیره: بازگشت به پیش‌فرض' : 'ذخیرهٔ $n تغییر';

  @override
  String get unsavedTitle => 'بدون ذخیره خارج می‌شوید؟';

  @override
  String get unsavedBody => 'تغییرهایی که اینجا داده‌اید از دست می‌رود.';

  @override
  String get discard => 'دور ریختن';

  @override
  String get keepEditing => 'ادامهٔ ویرایش';

  @override
  String get readAgain => 'خواندن دوبارهٔ گزینه‌ها';

  @override
  String get resetAll => 'همه به پیش‌فرض';

  @override
  String get resetOption => 'بازگشت به پیش‌فرض';

  @override
  String get searchOptions => 'جستجوی گزینه‌ها';

  @override
  String get noOptions => 'این موتور گزینه‌ای ندارد.';

  @override
  String get commonOptions => 'پرکاربردترین';

  @override
  String allOptions(int n) => 'بقیه ($n)';

  @override
  String get defaultLabel => 'پیش‌فرض';

  @override
  String get empty => 'خالی';

  @override
  String get consoleIntro =>
      'موتوری را اجرا کنید و با پروتکل خودش با آن حرف بزنید.';

  @override
  String consoleStarted(String name) => '$name آغاز شد';

  @override
  String get copyLog => 'رونوشت همه';

  @override
  String get clear => 'پاک کردن';

  @override
  String get chooseEngine => 'موتوری انتخاب کنید';

  @override
  String get consoleIdle => 'در حال اجرا نیست';

  @override
  String get hideInfo => 'پنهان کردن info';

  @override
  String get typeCommand => 'فرمانی بنویسید';

  @override
  String get startFirst => 'نخست موتور را اجرا کنید';

  @override
  String get consoleEmpty =>
      'برای شروع آماده «تحلیل» را بزنید، یا «روشن کردن» را بزنید و خودتان فرمان بنویسید. سطرهایی که می‌فرستید طلایی و پاسخ‌های موتور خاکستری است.';

  @override
  String get consoleNoEngine =>
      'هنوز موتوری نصب نیست. از صفحهٔ موتورها یکی نصب کنید و برگردید تا با آن حرف بزنید.';

  @override
  String get analyse => 'تحلیل';

  @override
  String get askMove => 'درخواست حرکت';

  @override
  String get depthLabel => 'عمق';

  @override
  String get speedLabel => 'سرعت';

  @override
  String get nodesLabel => 'گره‌ها';

  @override
  String get timeLabel => 'زمان';

  @override
  String bestMove(String m) => 'بهترین حرکت: $m';

  @override
  String get appsIntro =>
      'همهٔ موتورهای اینجا در برنامه‌های دیگر هم کار می‌کنند. برنامه‌ای را باز کنید تا گام‌های دقیق را ببینید؛ برنامه و آرگومان‌هایش آمادهٔ رونوشت است.';

  @override
  String get thisEngine => 'این موتور';

  @override
  String get assistant => 'دستیار';

  @override
  String get assistantTitle => 'استفاده از موتور در برنامهٔ دیگر';

  @override
  String get assistantSub => 'Arena، Cute Chess، DroidFish، Sabaki… گام‌به‌گام';

  @override
  String get assistantIntro =>
      'برنامه‌ای را که در آن بازی یا تحلیل می‌کنید و یکی از موتورهایتان را انتخاب کنید: گام‌های دقیق همان برنامه را می‌گیرید، با مسیر و آرگومان‌های موتور آمادهٔ رونوشت.';

  @override
  String get assistantWhichApp => 'کدام برنامه؟';

  @override
  String get assistantWhichEngine => 'کدام موتور؟';

  @override
  String assistantDoThis(String app) => 'در $app این کار را بکنید';

  @override
  String get assistantAllApps => 'نمایش برنامه‌های دستگاه‌های دیگر';

  @override
  String get assistantThisDevice => 'فقط برنامه‌های این دستگاه';

  @override
  String assistantNoEngine(String app) =>
      'هیچ‌یک از موتورهای نصب‌شدهٔ شما هنوز در $app بازی نمی‌کند. از صفحهٔ موتورها یکی را که بازی آن را می‌داند نصب کنید.';

  @override
  String get assistantAndroidNote =>
      'در Android برنامهٔ دیگری نمی‌تواند خودش برنامه‌ای از این برنامه را اجرا کند: سرور موتورها را روشن نگه دارید (تنظیمات، سرور) و به آن وصل شوید، یا اگر آن برنامه ورود موتور دارد از آن استفاده کنید.';

  @override
  String get compareEngines => 'مقایسهٔ موتورها';

  @override
  String get compareSub => 'Elo، اختلاف‌ها و امتیازهای مورد انتظار';

  @override
  String get compareTitle => 'هر موتور چقدر قوی است؟';

  @override
  String get compareIntro =>
      'روی موتوری بزنید تا دیگران را با آن بسنجید: اختلاف Elo و امتیازی که در مسابقه پیش‌بینی می‌کند.';

  @override
  String get ratingsChess => 'شطرنج (CCRL)';

  @override
  String get ratingsOwn => 'موتورهای BoardCraft';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 دقیقه + 1 ثانیه)، بهترین نسخهٔ هر موتور، 5 دسامبر 2026. موتورهای اینجا شاید نسخه‌های دیگری باشند.';

  @override
  String get ratingsOwnSource =>
      'سنجیدهٔ BoardCraft: هر نسخه در برابر نسخهٔ پیشین، نخستین نسخهٔ سنجیده‌شده = 1500. با فهرست شطرنج قابل مقایسه نیست.';

  @override
  String get ratingsNotes =>
      'درجه‌ها با هسته‌های بسیار است؛ روی گوشی همهٔ موتورها تقریباً به یک اندازه ضعیف‌ترند. Leela Chess Zero با کارت گرافیک و شبکهٔ بزرگ فهرست شده: اینجا روی پردازنده با شبکهٔ کوچک کار می‌کند و بسیار ضعیف‌تر است. Maia مانند انسانی با درجهٔ خودش (1100، 1500، 1900) بازی می‌کند و در این فهرست نیست.';

  @override
  String compareHow(String name) =>
      'در مقایسه با $name: + قوی‌تر، − ضعیف‌تر؛ درصد، امتیاز مورد انتظار در برابر آن است.';

  @override
  String get reference => 'مرجع';

  @override
  String get ratingGpu => '(کارت گرافیک)';

  @override
  String get learnIntro =>
      'موتورها چگونه فکر می‌کنند و برنامه‌ها چگونه با آن‌ها حرف می‌زنند — از نخستین ایده تا اینکه خودتان یکی را برانید.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'گام‌های نخست',
    2 => 'کاربرد روزانه',
    _ => 'پیشرفته‌تر',
  };

  @override
  String get learnPractice => 'به کار بگیرید';

  @override
  String get learnAppsSub => 'راهنمای گام‌به‌گام برای 18 برنامه';

  @override
  String get learnConsoleSub => 'فرمان‌های درس‌ها را خودتان بنویسید';

  @override
  String get startHere => 'از اینجا شروع کنید';

  @override
  String get continueLearning => 'درس بعدی';

  @override
  String lessonsDone(int done, int all) => '$done از $all درس خوانده شد';

  @override
  String minutes(int n) => '$n دقیقه';

  @override
  String nextLesson(String title) => 'بعدی: $title';

  @override
  String get allLessonsDone => 'این آخرین درس بود';

  @override
  String get appearance => 'ظاهر';

  @override
  String get languageLabel => 'زبان';

  @override
  String get systemLanguage => 'سیستم';

  @override
  String get accentLabel => 'رنگ تأکید';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'زمردی',
    'ocean' => 'اقیانوسی',
    'violet' => 'بنفش',
    'coral' => 'مرجانی',
    'slate' => 'خاکستری سنگی',
    'rose' => 'گلی',
    'teal' => 'سبزآبی',
    'amber' => 'کهربایی',
    _ => 'برنجی',
  };

  @override
  String get engineServer => 'سرور موتورها';

  @override
  String get serverIdleNote =>
      'اگر متوقف شده باشد، BoardCraft همین که به موتور نیاز داشته باشد دوباره روشنش می‌کند.';

  @override
  String get customPort => 'درگاه دلخواه';

  @override
  String get customPortNote =>
      'خاموش: درگاه پیش‌فرض 47811. اگر تغییرش دادید همان درگاه را در BoardCraft هم تنظیم کنید (تنظیمات، موتورها).';

  @override
  String get portLabel => 'درگاه';

  @override
  String get portInvalid => '1024 تا 65535';

  @override
  String get apply => 'اعمال';

  @override
  String get ownEngines => 'موتورهای خودتان';

  @override
  String get ownEnginesHint =>
      'هر برنامهٔ موتوری روی این رایانه را می‌توان افزود: به رجیستری می‌پیوندد و BoardCraft و کنسول هم می‌توانند از آن استفاده کنند.';

  @override
  String get ownEnginesAndroid =>
      'در Android فقط موتورهایی که این برنامه دریافت کرده اجرا می‌شوند؛ افزودن موتور خودتان در Windows، Linux و macOS کار می‌کند.';

  @override
  String get addEngine => 'افزودن موتور';

  @override
  String get nameLabel => 'نام';

  @override
  String get protocolLabel => 'پروتکل';

  @override
  String get useElsewhere => 'استفاده در برنامه‌های دیگر';

  @override
  String get useElsewhereDesktop =>
      'در هر رابطی (Arena، Cute Chess، Sabaki، BanksiaGUI...) اجراکنندهٔ زیر را به عنوان برنامهٔ موتور انتخاب کنید. با به‌روزرسانی موتور مسیرش عوض نمی‌شود و موتور را با پوشه و آرگومان‌هایش اجرا می‌کند.';

  @override
  String get useElsewhereAndroid =>
      'برنامه‌های دیگر از راه سرور موتورها به موتور می‌رسند: به نشانی زیر وصل شوید و فرمان را بفرستید؛ از آن پس اتصال با موتور حرف می‌زند.';

  @override
  String get launcher => 'اجراکننده';

  @override
  String get noConnection => 'اینترنت وصل نیست (چهار بار تلاش شد)';

  @override
  String get secureFailed =>
      'اتصال امن برقرار نشد (تاریخ و ساعت را بررسی کنید)';

  @override
  String get fileMissing =>
      'فایل هنوز روی سرور نیست (بعداً تازه‌سازی را امتحان کنید)';

  @override
  String diskProblem(String why) => 'نوشتن روی دیسک ممکن نشد: $why';

  @override
  String get serverAddress => 'نشانی';

  @override
  String get serverCommand => 'فرمان';

  @override
  String get launchersTitle => 'اجراکننده‌ها برای برنامه‌های دیگر';

  @override
  String get launchersBody =>
      'یک اجراکنندهٔ کوچک برای هر موتور نصب‌شده در یک پوشه، با مسیری که هرگز عوض نمی‌شود.';

  @override
  String get launcherFolder => 'پوشهٔ اجراکننده‌ها';

  @override
  String get textSize => 'اندازهٔ متن';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'کوچک',
    'large' => 'بزرگ',
    'larger' => 'بزرگ‌تر',
    _ => 'معمولی',
  };

  @override
  String get densityLabel => 'تراکم';

  @override
  String densityName(String id) => id == 'compact' ? 'فشرده' : 'راحت';

  @override
  String get behaviour => 'رفتار';

  @override
  String get catalogAtStart => 'دریافت فهرست هنگام آغاز';

  @override
  String get catalogAtStartSub =>
      'خاموش: تا وقتی تازه‌سازی را نزنید نسخهٔ دفعهٔ پیش به کار می‌رود.';

  @override
  String get showClosed => 'نمایش موتورهای متن‌بسته';

  @override
  String get showClosedSub =>
      'موتورهای رایگانی که از سایت سازندگانشان دریافت می‌شوند.';

  @override
  String get engineDefaults => 'پیش‌فرض موتورها';

  @override
  String get engineDefaultsSub =>
      'هر موتوری که این گزینه را دارد این مقدارها را می‌گیرد، مگر در صفحهٔ گزینه‌هایش مقدار خودش را بدهید.';

  @override
  String get threadsLabel => 'نخ‌ها';

  @override
  String get hashLabel => 'Hash (مگابایت)';

  @override
  String get engineOwnDefault => 'مقدار خود موتور';

  @override
  String deviceCores(int n) => 'این دستگاه: $n هستهٔ منطقی';

  @override
  String get consoleLabel => 'کنسول';

  @override
  String get consoleFontLabel => 'اندازهٔ متن';

  @override
  String get consoleTimesLabel => 'ساعت پیش از هر سطر';

  @override
  String get resetSettings => 'بازنشانی همهٔ تنظیمات';

  @override
  String get resetSettingsSub =>
      'ظاهر، رفتار، پیش‌فرض موتورها و کنسول به حالت نخست برمی‌گردند (زبان و درس‌ها می‌مانند).';

  @override
  String get resetDone => 'تنظیمات بازنشانی شد';

  @override
  String get gamesLabel => 'بازی‌ها';

  @override
  String get optionalLabel => 'اختیاری';

  @override
  String get noSuchFile => 'در این مسیر فایلی نیست.';

  @override
  String get storage => 'فضای ذخیره';

  @override
  String get appFolder => 'پوشهٔ برنامه';

  @override
  String get usedSpace => 'فضای موتورها';

  @override
  String get registryNote =>
      'فهرستی که BoardCraft می‌خواند؛ برای رونوشت مسیر بزنید';

  @override
  String get catalogue => 'فهرست';

  @override
  String catalogueVersion(int v, int n) => 'نسخهٔ $v · $n موتور';

  @override
  String get about => 'درباره';

  @override
  String get aboutBody =>
      'موتورهای شطرنج، شوگی، شیانگ‌چی، گو، شطرنج کهن و منقله را دریافت، آزمایش و نگهداری می‌کند و برای BoardCraft و هر برنامهٔ دیگری اجرا می‌کند. نرم‌افزار آزاد با مجوز GPL.';

  @override
  String get navDatabases => 'پایگاه‌های داده';

  @override
  String dbTotal(String n) => '$n بازی در پایگاه‌های شما';

  @override
  String dbGames(String n) => '$n بازی';

  @override
  String get dbImport => 'ورود بازی‌ها';

  @override
  String get dbNew => 'تازه';

  @override
  String get dbNewTitle => 'پایگاه دادهٔ تازه';

  @override
  String get dbNewHint =>
      'خالی آغاز می‌شود: فایل‌ها را وارد کنید، یا روی درخت گشایش خطی بازی کنید و آن را به صورت بازی نگه دارید.';

  @override
  String get dbCreate => 'ساختن';

  @override
  String get dbGame => 'بازی';

  @override
  String get dbGameAuto => 'همان که فایل می‌گوید';

  @override
  String get dbSkipDoubles => 'بازی‌هایی که از پیش هستند وارد نشوند';

  @override
  String get dbMissing =>
      'برنامهٔ پایگاه داده (bc-db) در این نسخهٔ برنامه نیست.';

  @override
  String get dbRetry => 'دوباره تلاش کنید';

  @override
  String get dbEmptyTitle => 'بازی‌های شما، روی هر صفحه‌ای';

  @override
  String get dbEmptyBody =>
      'فایل‌های PGN، PDN، SGF، KIF یا CSA را وارد کنید، یا یکی از پایگاه‌های آمادهٔ زیر را بیفزایید.';

  @override
  String get dbExamples => 'پایگاه‌های آماده';

  @override
  String get dbExamplesSub =>
      'بازی‌های موتورهای ما با خودشان؛ همراه برنامه می‌آیند. برای افزودن روی صفحه‌ای بزنید.';

  @override
  String dbExampleTitle(String game) => '$game: بازی‌های موتورها';

  @override
  String get dbAddAll => 'افزودن همه';

  @override
  String get chooseGame => 'یک بازی انتخاب کنید';

  @override
  String get serverIdle => 'توقف خودکار';

  @override
  String get serverIdleSub => 'وقتی این مدت هیچ موتوری به کار نرفته باشد.';

  @override
  String get never => 'هرگز';

  @override
  String get dbDownload => 'دریافت بازی‌ها';

  @override
  String get dbDownloadSub => 'از جاهایی با مجوز روشن، یکراست به پایگاه داده.';

  @override
  String get dbNoFiles =>
      'این صفحه فایلی فهرست نکرده است. سایت را باز کنید و خودتان فایلی وارد کنید.';

  @override
  String get openSite => 'باز کردن سایت';

  @override
  String get positionHint => 'FEN، SFEN یا کد وضعیت';

  @override
  String get positionSet => 'قرار دادن';

  @override
  String get positionBad => 'این وضعیت مال این بازی نیست.';

  @override
  String get positionStart => 'وضعیت آغازین';

  @override
  String get positionCopy => 'رونوشت وضعیت';

  @override
  String get positionPlay => 'این حرکت را بازی کن';

  @override
  String dbDownloading(String name) => 'در حال دریافت $name';

  @override
  String dbBigFile(String size) =>
      'اندازهٔ این فایل $size است. دریافت و ورود کمی طول می‌کشد.';

  @override
  String dbReading(String name) => 'در حال خواندن به $name';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n بازی خوانده شد، $rate در ثانیه';

  @override
  String dbAdded(String n) => '$n بازی افزوده شد.';

  @override
  String dbDoublesLeft(String n) => '$n بازی از پیش بود.';

  @override
  String dbOtherGame(String n) => '$n مورد از بازی دیگری است.';

  @override
  String dbRefused(String n) => '$n مورد خوانده نشد:';

  @override
  String get dbOk => 'باشه';

  @override
  String get dbSave => 'ذخیره';

  @override
  String get dbDelete => 'حذف';

  @override
  String get dbTabGames => 'بازی‌ها';

  @override
  String get dbTabTree => 'درخت گشایش';

  @override
  String get dbTabStats => 'آمار';

  @override
  String get dbTabPlayers => 'بازیکنان';

  @override
  String get dbImportMore => 'ورود بازی‌های بیشتر';

  @override
  String get dbExport => 'صدور بازی‌ها';

  @override
  String get dbExportFiltered => 'صدور بازی‌های یافت‌شده';

  @override
  String dbSaved(String n, String path) => '$n بازی در $path ذخیره شد';

  @override
  String get dbBackup => 'پشتیبان‌گیری';

  @override
  String dbBackedUp(String path) => 'پشتیبان در $path ذخیره شد';

  @override
  String get dbRename => 'تغییر نام';

  @override
  String get dbFindDoubles => 'یافتن تکراری‌ها';

  @override
  String get dbNoDoubles => 'تکراری نیست.';

  @override
  String dbDoublesFound(String n) => '$n تکراری یافت شد';

  @override
  String get dbDoublesBody =>
      'کامل‌ترین ثبت هر بازی می‌ماند؛ بقیه به سطل زباله می‌روند.';

  @override
  String get dbCheck => 'بررسی پایگاه داده';

  @override
  String get dbHealthy => 'همه چیز درست است.';

  @override
  String get dbMended => 'مشکل‌هایی یافت و برطرف شد.';

  @override
  String get dbTrash => 'سطل زباله';

  @override
  String get dbTrashEmpty => 'سطل زباله خالی است.';

  @override
  String get dbRestore => 'بازگرداندن';

  @override
  String get dbRestoreAll => 'بازگرداندن همه';

  @override
  String get dbEmptyTrash => 'خالی کردن سطل زباله';

  @override
  String get dbEmptyTrashBody => 'پس از آن این بازی‌ها برای همیشه پاک می‌شوند.';

  @override
  String get dbDeleteDatabase => 'حذف پایگاه داده';

  @override
  String dbRemoveTitle(String title) => '$title حذف شود؟';

  @override
  String dbRemoveBody(String n) =>
      '$n بازی آن برای همیشه حذف می‌شود. اگر شاید لازمشان داشته باشید نخست پشتیبان بگیرید.';

  @override
  String get dbSearchHint => 'بازیکن، رویداد، گشایش، سال';

  @override
  String get dbSearchPlayer => 'جستجوی بازیکنان';

  @override
  String get dbFilters => 'صافی‌ها';

  @override
  String get dbSort => 'مرتب‌سازی';

  @override
  String get dbSortDate => 'تاریخ';

  @override
  String get dbSortElo => 'درجه';

  @override
  String get dbSortPlayer => 'بازیکن';

  @override
  String get dbSortEvent => 'رویداد';

  @override
  String get dbSortOpening => 'گشایش';

  @override
  String get dbSortLength => 'طول';

  @override
  String get dbSortAdded => 'زمان افزودن';

  @override
  String dbWithPosition(String line) => 'با وضعیت پس از $line';

  @override
  String get dbNoGames => 'بازی‌ای یافت نشد.';

  @override
  String get dbNoPlayers => 'بازیکنی با این نام نیست.';

  @override
  String dbMoves(int n) => '$n حرکت';

  @override
  String get dbNoted => 'با یادداشت';

  @override
  String get dbPlayer => 'بازیکن';

  @override
  String get dbAgainst => 'در برابر';

  @override
  String dbSideWins(String side) => 'برد $side';

  @override
  String get dbDraw => 'تساوی';

  @override
  String get dbFrom => 'از سال';

  @override
  String get dbTo => 'تا سال';

  @override
  String get dbMinElo => 'درجه از';

  @override
  String get dbBothPlayers => 'هر دو بازیکن';

  @override
  String get dbEvent => 'رویداد';

  @override
  String get dbOpening => 'گشایش';

  @override
  String get dbDate => 'تاریخ';

  @override
  String get dbRulesLabel => 'قوانین';

  @override
  String get dbOnlyNoted => 'فقط بازی‌های دارای یادداشت';

  @override
  String get dbShowGames => 'نمایش بازی‌ها';

  @override
  String dbToMove(String side) => 'نوبت $side';

  @override
  String get dbFirstPosition => 'نخستین وضعیت';

  @override
  String get dbLastPosition => 'واپسین وضعیت';

  @override
  String get dbBack => 'یک حرکت به عقب';

  @override
  String get dbForward => 'یک حرکت به جلو';

  @override
  String get dbNoneFromHere =>
      'هیچ بازی‌ای از اینجا ادامه نیافته است. برای ادامه روی صفحه حرکتی بکنید، یا برگردید.';

  @override
  String dbMoreMoves(int n) => 'و $n حرکت دیگر';

  @override
  String dbGamesHere(String n) => 'نمایش این $n بازی';

  @override
  String get dbKeepLine => 'نگه‌داری به صورت بازی';

  @override
  String dbGameAdded(String id) => 'به صورت بازی $id نگه داشته شد';

  @override
  String get dbWhichMove => 'کدام حرکت؟';

  @override
  String get dbIndexNote =>
      'در پایگاهی به این بزرگی درخت 30 نیم‌حرکت نخست هر بازی را پوشش می‌دهد.';

  @override
  String dbMenToPlace(int n) => 'مهره‌های مانده برای گذاشتن: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'میانگین طول $avg حرکت، کوتاه‌ترین $min، بلندترین $max.';

  @override
  String get dbOpenings => 'گشایش‌ها';

  @override
  String get dbYears => 'سال‌ها';

  @override
  String get dbRatings => 'درجه‌ها';

  @override
  String get dbEvents => 'رویدادها';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n بازی: $won برد، $drew تساوی، $lost باخت';

  @override
  String get dbRenamePlayer => 'اصلاح نام';

  @override
  String get dbCopyRecord => 'رونوشت ثبت بازی';

  @override
  String get dbEdit => 'ویرایش';

  @override
  String get dbInTrash => 'به سطل زباله رفت.';

  @override
  String get dbNotes => 'یادداشت‌ها';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'سفید',
    'Black' => 'سیاه',
    'Red' => 'سرخ',
    'Attackers' => 'مهاجمان',
    'Defenders' => 'مدافعان',
    'Geese' => 'غازها',
    'Fox' => 'روباه',
    'First' => 'بازیکن نخست',
    'Second' => 'بازیکن دوم',
    _ => side,
  };
}
