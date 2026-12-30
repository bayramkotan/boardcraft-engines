// Made by tool/gen_strings.py from tool/i18n/ar.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SAr extends S {
  const SAr() : super('ar');

  @override
  String get subtitle =>
      'محركات لتطبيق BoardCraft. ثبّت واحدًا وسيجده BoardCraft بنفسه.';

  @override
  String get all => 'الكل';

  @override
  String game(String id) => switch (id) {
    'chess' => 'الشطرنج',
    'chessvariants' => 'أشكال الشطرنج',
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'الداما التركية',
    'intl-draughts' => 'الداما الدولية',
    'checkers' => 'Checkers',
    'shatranj' => 'الشطرنج القديم',
    'mangala' => 'Mangala',
    'morris' => 'الدريس (تسعة أحجار)',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'الثعلب والإوز',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'تثبيت';

  @override
  String get remove => 'إزالة';

  @override
  String get update => 'تحديث';

  @override
  String get updateReady => 'يوجد تحديث';

  @override
  String get test => 'اختبار';

  @override
  String get installed => 'مثبّتة';

  @override
  String get canInstall => 'جاهزة للتثبيت';

  @override
  String get openConsole => 'فتح في وحدة التحكم';

  @override
  String get strength => 'القوة';

  @override
  String get licenceLabel => 'الترخيص';

  @override
  String get sizeLabel => 'الحجم';

  @override
  String get useAnEngine => 'استعمال المحرك في مكان آخر';

  @override
  String get pickEngine => 'اختر محركًا لترى صفحته.';

  @override
  String sinceFirst(int d) => '\u2066+$d Elo\u2069 منذ الإصدار الأول';

  @override
  String get notForDevice => 'لا توجد نسخة لهذا الجهاز';

  @override
  String get downloading => 'جارٍ التنزيل';

  @override
  String answered(String name) => 'أجاب: $name';

  @override
  String failed(String why) => 'فشل: $why';

  @override
  String get serverOn => 'خادم المحركات يعمل';

  @override
  String get serverOff => 'خادم المحركات متوقف';

  @override
  String get oldAppTitle => 'ما زال تطبيق BoardCraft Engines القديم مثبّتًا';

  @override
  String get oldAppBody =>
      'خادمه يعيق هذا الخادم. أزله، ثم نزّل محركاته هنا من جديد.';

  @override
  String get serverAsk => 'تشغيل خادم المحركات؟';

  @override
  String get serverAskBody =>
      'يحتاج إليه BoardCraft ليلعب بالمحركات المثبّتة هنا. يعمل في الخلفية مع إشعار حتى توقفه.';

  @override
  String get rememberChoice => 'تذكّر اختياري';

  @override
  String get no => 'لا';

  @override
  String get start => 'تشغيل';

  @override
  String get stop => 'إيقاف';

  @override
  String get atOpening => 'عند الفتح';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'تشغيل',
    'off' => 'عدم التشغيل',
    _ => 'السؤال',
  };

  @override
  String get serverHint => 'يلعب BoardCraft بالمحركات المثبّتة عبر هذا الخادم.';

  @override
  String get desktopHint =>
      'يقرأ BoardCraft على هذا الحاسوب المحركات المثبّتة من:';

  @override
  String get source => 'المصدر';

  @override
  String get homepage => 'الموقع';

  @override
  String get engineSites => 'مواقع المحركات';

  @override
  String get engineSitesSub => 'من صنعها ومواقعهم وشيفرتها المصدرية';

  @override
  String get engineSitesNote =>
      'كل محرك من هذه المحركات ثمرة سنوات من عمل أصحابه. زيارة أو نجمة على GitHub هي كلمة شكر.';

  @override
  String get forManyGames => 'لألعاب كثيرة';

  @override
  String get refresh => 'تحديث الفهرس';

  @override
  String engineCount(int n, int inst) => '$inst من $n محركات مثبّتة';

  @override
  String get openSource => 'مفتوح المصدر';

  @override
  String get freeware => 'مجاني، مغلق المصدر';

  @override
  String get confirmRemove => 'إزالة هذا المحرك؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get search => 'البحث في المحركات';

  @override
  String get ai => 'ذكاء اصطناعي / شبكة عصبية';

  @override
  String get connect => 'التوصيل';

  @override
  String get connectTitle => 'التوصيل';

  @override
  String get connectSub => 'كيف يبدأ وكيف تخاطبه أي واجهة';

  @override
  String get connectHow => 'كيف يعمل';

  @override
  String connectStep1(String f) =>
      'المحرك برنامج بلا نافذة. تشغّله الواجهة وتكتب أوامر $f في مدخله، أمرًا في كل سطر.';

  @override
  String get connectStep2 =>
      'يجيب المحرك في مخرجه: اسمه وخياراته، ثم تحليله والنقلة التي اختارها.';

  @override
  String get connectStep3 =>
      'قبل البحث الأول تضبط الواجهة الخيارات أدناه؛ وبدونها قد يلعب المحرك لعبة أخرى أو لا يجد شبكته.';

  @override
  String connectStep4(String f) =>
      'أي واجهة تفهم $f تستطيع استعماله: وجّهها إلى البرنامج واختر $f.';

  @override
  String get connectStart => 'التشغيل';

  @override
  String get connectProgram => 'البرنامج';

  @override
  String get connectCommand => 'سطر الأوامر (جرّبه في الطرفية)';

  @override
  String get connectArgs =>
      'هذه الوسائط جزء من الأمر: ضعها في خانة \u2066"arguments"\u2069 في الواجهة أيضًا.';

  @override
  String get connectInstallFirst =>
      'ثبّت المحرك أولًا؛ يظهر البرنامج في هذا المسار.';

  @override
  String get connectOptions => 'الخيارات المطلوب ضبطها';

  @override
  String get connectAndroid =>
      'لا يسمح Android إلا لهذا التطبيق بتشغيل البرامج التي نزّلها، لذلك يشغّلها خادم المحركات: اتصل بـ \u2066127.0.0.1:$hostPort\u2069 على هذا الجهاز وأرسل \u2066"run <id>"\u2069؛ وبعد \u2066"ok"\u2069 يصبح الاتصال هو المحرك.';

  @override
  String get connectAndroidShell => 'في Termux، والخادم يعمل';

  @override
  String get connectAndroidApps =>
      'تستطيع أي واجهة على Android فعل الشيء نفسه عبر مقبس اتصال (\u2066"list"\u2069 يعطي كل المحركات المثبّتة بصيغة JSON). وهذا بالضبط ما يفعله BoardCraft.';

  @override
  String get connectMacos =>
      'لا توجد نسخة macOS بعد. يُبنى المحرك من مصدره بأداة make المعتادة ومصرّف \u2066C/C++\u2069:';

  @override
  String connectSession(String f) => 'جلسة $f أولى';

  @override
  String get connectOtherGuis => 'في واجهات أخرى';

  @override
  String connectGuiHow(String f) =>
      'في مدير المحركات في الواجهة: أضف محركًا جديدًا، واختر البرنامج أعلاه والبروتوكول $f، وأضف الوسائط والخيارات إن وُجدت. المس اسمًا لنسخ عنوانه.';

  @override
  String get connectNoGui =>
      'لا توجد بعد واجهة أخرى تلعب المنقلة بالمحركات. البروتوكول نص عادي (انظر أعلاه): يكفي برنامج قصير لقيادته.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'لا يحتاج BoardCraft إلى شيء من هذا: يجد المحركات المثبّتة بنفسه (registry.json على الحاسوب، وخادم المحركات على Android) ويعرضها ضمن اختيارات المحرك.';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'نُسخ';

  @override
  String get checksumFailed =>
      'التنزيل تالف (المجموع الاختباري لا يطابق)؛ لم يُثبّت.';

  @override
  String get benchTitle => 'اختبار السرعة';

  @override
  String get benchRunning => 'اختبار السرعة جارٍ…';

  @override
  String get benchNone => 'ليس لهذا المحرك اختبار سرعة.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'السرعة: $v عقدة في الثانية';
  }

  @override
  String get openFolder => 'فتح المجلد';

  @override
  String get themeLabel => 'المظهر';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'داكن',
    'light' => 'فاتح',
    'black' => 'أسود',
    _ => 'النظام',
  };

  @override
  String get navEngines => 'المحركات';

  @override
  String get navConsole => 'وحدة التحكم';

  @override
  String get navLearn => 'تعلّم';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get nothingFound => 'لا يوجد محرك مطابق.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? 'لمحرك واحد تحديث' : 'لـ $n محركات تحديثات';

  @override
  String get updateAll => 'تحديث الكل';

  @override
  String get ownEngine => 'أُضيف من هذا الحاسوب';

  @override
  String get confirmRemoveOwn =>
      'إزالته من القائمة؟ يبقى البرنامج نفسه في مكانه.';

  @override
  String get notInstalled => 'غير مثبّت';

  @override
  String get tools => 'الأدوات';

  @override
  String get options => 'الخيارات';

  @override
  String get optionsSub => 'كل إعدادات المحرك';

  @override
  String optionsChanged(int n) => '$n مختلفة عن الافتراضي';

  @override
  String get noOptionsShort => 'ليس لهذا البروتوكول خيارات';

  @override
  String get consoleSub => 'خاطبه وشاهده يفكر';

  @override
  String get otherApps => 'تطبيقات أخرى';

  @override
  String get otherAppsSub => 'Arena وCute Chess وSabaki وغيرها';

  @override
  String get details => 'التفاصيل';

  @override
  String get arguments => 'الوسائط';

  @override
  String get authorLabel => 'المؤلف';

  @override
  String get buildLabel => 'البناء';

  @override
  String get dataFiles => 'ملفات البيانات';

  @override
  String get stepByStep => 'أدلة خطوة بخطوة';

  @override
  String get optionsHint =>
      'تُقرأ من المحرك نفسه. تُحفظ القيم المتغيرة في السجل: ويشغّل BoardCraft والبرامج الأخرى التي تقرؤه المحرك بها. يُضبط لك شكل اللعبة وشبكتها.';

  @override
  String get optionsSaved => 'حُفظت الخيارات في السجل';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'حفظ: العودة إلى الافتراضي' : 'حفظ $n تغييرات';

  @override
  String get unsavedTitle => 'الخروج دون حفظ؟';

  @override
  String get unsavedBody => 'ستضيع التغييرات التي أجريتها هنا.';

  @override
  String get discard => 'تجاهل';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get readAgain => 'قراءة الخيارات من جديد';

  @override
  String get resetAll => 'الكل إلى الافتراضي';

  @override
  String get resetOption => 'العودة إلى الافتراضي';

  @override
  String get searchOptions => 'البحث في الخيارات';

  @override
  String get noOptions => 'لا يقدم هذا المحرك خيارات.';

  @override
  String get commonOptions => 'الأكثر استعمالًا';

  @override
  String allOptions(int n) => 'كل الباقي ($n)';

  @override
  String get defaultLabel => 'افتراضي';

  @override
  String get empty => 'فارغ';

  @override
  String get consoleIntro => 'شغّل محركًا وخاطبه ببروتوكوله.';

  @override
  String consoleStarted(String name) => 'بدأ $name';

  @override
  String get copyLog => 'نسخ كل شيء';

  @override
  String get clear => 'مسح';

  @override
  String get chooseEngine => 'اختر محركًا';

  @override
  String get consoleIdle => 'لا يعمل';

  @override
  String get hideInfo => 'إخفاء info';

  @override
  String get typeCommand => 'اكتب أمرًا';

  @override
  String get startFirst => 'شغّل المحرك أولًا';

  @override
  String get consoleEmpty =>
      'اضغط «تحليل» لبداية جاهزة، أو «تشغيل» واكتب الأوامر بنفسك. الأسطر التي ترسلها ذهبية وإجابات المحرك رمادية.';

  @override
  String get consoleNoEngine =>
      'لا يوجد محرك مثبّت بعد. ثبّت واحدًا من صفحة المحركات ثم عد لتخاطبه.';

  @override
  String get analyse => 'تحليل';

  @override
  String get askMove => 'اطلب نقلة';

  @override
  String get depthLabel => 'العمق';

  @override
  String get speedLabel => 'السرعة';

  @override
  String get nodesLabel => 'العقد';

  @override
  String get timeLabel => 'الوقت';

  @override
  String bestMove(String m) => 'أفضل نقلة: $m';

  @override
  String get appsIntro =>
      'يعمل كل محرك هنا في برامج أخرى أيضًا. افتح تطبيقًا لترى خطواته بدقة؛ البرنامج ووسائطه جاهزة للنسخ.';

  @override
  String get thisEngine => 'هذا المحرك';

  @override
  String get assistant => 'المساعد';

  @override
  String get assistantTitle => 'استعمال محرك في برنامج آخر';

  @override
  String get assistantSub => 'Arena وCute Chess وDroidFish وSabaki… خطوة بخطوة';

  @override
  String get assistantIntro =>
      'اختر البرنامج الذي تلعب أو تحلل فيه وأحد محركاتك: تحصل على خطوات ذلك البرنامج بدقة، مع مسار المحرك ووسائطه جاهزة للنسخ.';

  @override
  String get assistantWhichApp => 'أي برنامج؟';

  @override
  String get assistantWhichEngine => 'أي محرك؟';

  @override
  String assistantDoThis(String app) => 'في $app، افعل هذا';

  @override
  String get assistantAllApps => 'إظهار برامج الأجهزة الأخرى أيضًا';

  @override
  String get assistantThisDevice => 'برامج هذا الجهاز فقط';

  @override
  String assistantNoEngine(String app) =>
      'لا يلعب أي من محركاتك المثبّتة في $app بعد. ثبّت من صفحة المحركات محركًا يلعب لعبته.';

  @override
  String get assistantAndroidNote =>
      'على Android لا يستطيع تطبيق آخر تشغيل برنامج من هذا التطبيق بنفسه: أبقِ خادم المحركات عاملًا (الإعدادات، الخادم) واتصل به، أو استعمل استيراد المحركات في التطبيق نفسه إن وُجد.';

  @override
  String get compareEngines => 'مقارنة المحركات';

  @override
  String get compareSub => 'Elo والفروق والنتائج المتوقعة';

  @override
  String get compareTitle => 'ما قوة كل محرك؟';

  @override
  String get compareIntro =>
      'المس محركًا لتقارن الآخرين به: فرق Elo والنتيجة التي يتوقعها في مباراة.';

  @override
  String get ratingsChess => 'الشطرنج (CCRL)';

  @override
  String get ratingsOwn => 'محركات BoardCraft';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (دقيقتان + ثانية)، أفضل إصدار من كل محرك، 5 ديسمبر 2026. قد تكون المحركات هنا إصدارات أخرى.';

  @override
  String get ratingsOwnSource =>
      'قاسها BoardCraft: كل إصدار ضد سابقه، وأول إصدار مقيس = 1500. لا تُقارن بقائمة الشطرنج.';

  @override
  String get ratingsNotes =>
      'التصنيفات على معالجات كثيرة الأنوية؛ على الهاتف يكون كل محرك أضعف بالمقدار نفسه تقريبًا. أُدرج Leela Chess Zero مع بطاقة رسوميات وشبكة كبيرة: أما هنا فيعمل على المعالج بشبكة صغيرة وهو أضعف بكثير. يلعب Maia كإنسان من تصنيفه (1100 و1500 و1900) وليس في هذه القائمة.';

  @override
  String compareHow(String name) =>
      'مقارنةً بـ $name: + أقوى، − أضعف؛ والنسبة هي النتيجة المتوقعة ضده.';

  @override
  String get reference => 'المرجع';

  @override
  String get ratingGpu => '(بطاقة رسوميات)';

  @override
  String get learnIntro =>
      'كيف تفكر المحركات وكيف تخاطبها البرامج — من الفكرة الأولى إلى أن تقود واحدًا بنفسك.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'الخطوات الأولى',
    2 => 'الاستعمال اليومي',
    _ => 'أبعد من ذلك',
  };

  @override
  String get learnPractice => 'ضعه موضع العمل';

  @override
  String get learnAppsSub => 'أدلة خطوة بخطوة لـ 18 برنامجًا';

  @override
  String get learnConsoleSub => 'اكتب أوامر الدروس بنفسك';

  @override
  String get startHere => 'ابدأ هنا';

  @override
  String get continueLearning => 'الدرس التالي';

  @override
  String lessonsDone(int done, int all) => 'قُرئ $done من $all دروس';

  @override
  String minutes(int n) => '$n د';

  @override
  String nextLesson(String title) => 'التالي: $title';

  @override
  String get allLessonsDone => 'كان هذا آخر درس';

  @override
  String get appearance => 'الشكل';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get systemLanguage => 'النظام';

  @override
  String get accentLabel => 'لون التمييز';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'زمردي',
    'ocean' => 'محيطي',
    'violet' => 'بنفسجي',
    'coral' => 'مرجاني',
    'slate' => 'أردوازي',
    'rose' => 'وردي',
    'teal' => 'فيروزي داكن',
    'amber' => 'كهرماني',
    _ => 'نحاسي',
  };

  @override
  String get engineServer => 'خادم المحركات';

  @override
  String get serverIdleNote =>
      'إذا توقف، يشغّله BoardCraft من جديد حالما يحتاج إلى محرك.';

  @override
  String get customPort => 'منفذ مخصص';

  @override
  String get customPortNote =>
      'معطّل: المنفذ الافتراضي 47811. إن غيّرته فاضبط المنفذ نفسه في BoardCraft (الإعدادات، المحركات).';

  @override
  String get portLabel => 'المنفذ';

  @override
  String get portInvalid => 'من 1024 إلى 65535';

  @override
  String get apply => 'تطبيق';

  @override
  String get ownEngines => 'محركاتك';

  @override
  String get ownEnginesHint =>
      'يمكن إضافة أي محرك على هذا الحاسوب: ينضم إلى السجل، فيستعمله BoardCraft ووحدة التحكم أيضًا.';

  @override
  String get ownEnginesAndroid =>
      'على Android لا تعمل إلا المحركات التي ينزّلها هذا التطبيق؛ أما إضافة محركاتك فتعمل على Windows وLinux وmacOS.';

  @override
  String get addEngine => 'إضافة محرك';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get protocolLabel => 'البروتوكول';

  @override
  String get useElsewhere => 'الاستعمال في برامج أخرى';

  @override
  String get useElsewhereDesktop =>
      'اختر المشغّل أدناه كبرنامج المحرك في أي واجهة (Arena، Cute Chess، Sabaki، BanksiaGUI...). يبقى مساره ثابتًا عند تحديث المحرك، ويشغّل المحرك بمجلده ووسائطه.';

  @override
  String get useElsewhereAndroid =>
      'تصل التطبيقات الأخرى إلى المحرك عبر خادم المحركات: اتصل بالعنوان أدناه وأرسل الأمر؛ وبعدها يخاطب الاتصال المحرك.';

  @override
  String get launcher => 'المشغّل';

  @override
  String get noConnection => 'لا يوجد اتصال بالإنترنت (أربع محاولات)';

  @override
  String get secureFailed => 'تعذّر الاتصال الآمن (تحقق من التاريخ والوقت)';

  @override
  String get fileMissing => 'الملف ليس على الخادم بعد (جرّب التحديث لاحقًا)';

  @override
  String diskProblem(String why) => 'تعذّرت الكتابة على القرص: $why';

  @override
  String get serverAddress => 'العنوان';

  @override
  String get serverCommand => 'الأمر';

  @override
  String get launchersTitle => 'مشغّلات للبرامج الأخرى';

  @override
  String get launchersBody =>
      'مشغّل صغير لكل محرك مثبّت في مجلد واحد، بمسار لا يتغير أبدًا.';

  @override
  String get launcherFolder => 'مجلد المشغّلات';

  @override
  String get textSize => 'حجم النص';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'صغير',
    'large' => 'كبير',
    'larger' => 'أكبر',
    _ => 'عادي',
  };

  @override
  String get densityLabel => 'الكثافة';

  @override
  String densityName(String id) => id == 'compact' ? 'متراص' : 'مريح';

  @override
  String get behaviour => 'السلوك';

  @override
  String get catalogAtStart => 'تنزيل الفهرس عند البدء';

  @override
  String get catalogAtStartSub =>
      'معطّل: تُستعمل النسخة السابقة حتى تضغط «تحديث».';

  @override
  String get showClosed => 'إظهار المحركات مغلقة المصدر';

  @override
  String get showClosedSub => 'محركات مجانية تُنزّل من مواقع أصحابها.';

  @override
  String get engineDefaults => 'القيم الافتراضية للمحركات';

  @override
  String get engineDefaultsSub =>
      'يأخذ هذه القيم كل محرك لديه الخيار، ما لم تضع له قيمة خاصة في صفحة خياراته.';

  @override
  String get threadsLabel => 'الخيوط';

  @override
  String get hashLabel => 'Hash (ميغابايت)';

  @override
  String get engineOwnDefault => 'قيمة المحرك';

  @override
  String deviceCores(int n) => 'هذا الجهاز: $n أنوية منطقية';

  @override
  String get consoleLabel => 'وحدة التحكم';

  @override
  String get consoleFontLabel => 'حجم النص';

  @override
  String get consoleTimesLabel => 'الوقت قبل كل سطر';

  @override
  String get resetSettings => 'إعادة ضبط كل الإعدادات';

  @override
  String get resetSettingsSub =>
      'يعود الشكل والسلوك وقيم المحركات ووحدة التحكم إلى الافتراضي (تبقى اللغة والدروس).';

  @override
  String get resetDone => 'أُعيد ضبط الإعدادات';

  @override
  String get gamesLabel => 'الألعاب';

  @override
  String get optionalLabel => 'اختياري';

  @override
  String get noSuchFile => 'لا يوجد ملف في هذا المسار.';

  @override
  String get storage => 'التخزين';

  @override
  String get appFolder => 'مجلد التطبيق';

  @override
  String get usedSpace => 'المساحة التي تشغلها المحركات';

  @override
  String get registryNote => 'القائمة التي يقرؤها BoardCraft؛ المس لنسخ مسارها';

  @override
  String get catalogue => 'الفهرس';

  @override
  String catalogueVersion(int v, int n) => 'الإصدار $v · $n محركات';

  @override
  String get about => 'حول';

  @override
  String get aboutBody =>
      'ينزّل محركات الشطرنج والشوغي والشيانغتشي والغو والشطرنج القديم والمنقلة ويختبرها ويحفظها، ويشغّلها لـ BoardCraft ولأي برنامج آخر. برنامج حر برخصة GPL.';

  @override
  String get navDatabases => 'قواعد البيانات';

  @override
  String dbTotal(String n) => '$n مباراة في قواعد بياناتك';

  @override
  String dbGames(String n) => '$n مباراة';

  @override
  String get dbImport => 'استيراد مباريات';

  @override
  String get dbNew => 'جديد';

  @override
  String get dbNewTitle => 'قاعدة بيانات جديدة';

  @override
  String get dbNewHint =>
      'تبدأ فارغة: استورد إليها ملفات، أو العب خطًا على شجرة الافتتاحيات واحفظه كمباراة.';

  @override
  String get dbCreate => 'إنشاء';

  @override
  String get dbGame => 'اللعبة';

  @override
  String get dbGameAuto => 'كما يقول الملف';

  @override
  String get dbSkipDoubles => 'تجاوز المباريات الموجودة من قبل';

  @override
  String get dbMissing =>
      'برنامج قواعد البيانات (bc-db) غير موجود في هذه النسخة من التطبيق.';

  @override
  String get dbRetry => 'حاول من جديد';

  @override
  String get dbEmptyTitle => 'مبارياتك، على كل رقعة';

  @override
  String get dbEmptyBody =>
      'استورد ملفات PGN أو PDN أو SGF أو KIF أو CSA، أو أضف إحدى القواعد الجاهزة أدناه.';

  @override
  String get dbExamples => 'قواعد جاهزة';

  @override
  String get dbExamplesSub =>
      'مباريات محركاتنا ضد نفسها؛ تأتي مع التطبيق. المس رقعة لإضافة قاعدتها.';

  @override
  String dbExampleTitle(String game) => '$game: مباريات محركات';

  @override
  String get dbAddAll => 'إضافة الكل';

  @override
  String get chooseGame => 'اختر لعبة';

  @override
  String get serverIdle => 'التوقف التلقائي';

  @override
  String get serverIdleSub => 'إذا لم يُستعمل أي محرك طوال هذه المدة.';

  @override
  String get never => 'أبدًا';

  @override
  String get dbDownload => 'تنزيل مباريات';

  @override
  String get dbDownloadSub =>
      'من أماكن واضحة الترخيص، مباشرةً إلى قاعدة بيانات.';

  @override
  String get dbNoFiles =>
      'لا تعرض الصفحة أي ملفات. افتح الموقع واستورد ملفًا بنفسك.';

  @override
  String get openSite => 'فتح الموقع';

  @override
  String get positionHint => 'FEN أو SFEN أو رمز الوضعية';

  @override
  String get positionSet => 'وضع';

  @override
  String get positionBad => 'ليست هذه وضعية من هذه اللعبة.';

  @override
  String get positionStart => 'وضعية البداية';

  @override
  String get positionCopy => 'نسخ الوضعية';

  @override
  String get positionPlay => 'العب هذه النقلة';

  @override
  String dbDownloading(String name) => 'جارٍ تنزيل $name';

  @override
  String dbBigFile(String size) =>
      'حجم هذا الملف $size. يستغرق التنزيل والاستيراد بعض الوقت.';

  @override
  String dbReading(String name) => 'جارٍ الإدخال في $name';

  @override
  String dbReadSoFar(String n, String rate) =>
      'قُرئت $n مباراة، $rate في الثانية';

  @override
  String dbAdded(String n) => 'أُضيفت $n مباراة.';

  @override
  String dbDoublesLeft(String n) => '$n كانت موجودة من قبل.';

  @override
  String dbOtherGame(String n) => '$n من لعبة أخرى.';

  @override
  String dbRefused(String n) => 'تعذّرت قراءة $n:';

  @override
  String get dbOk => 'حسنًا';

  @override
  String get dbSave => 'حفظ';

  @override
  String get dbDelete => 'حذف';

  @override
  String get dbTabGames => 'المباريات';

  @override
  String get dbTabTree => 'شجرة الافتتاحيات';

  @override
  String get dbTabStats => 'الإحصاءات';

  @override
  String get dbTabPlayers => 'اللاعبون';

  @override
  String get dbImportMore => 'استيراد مباريات أخرى';

  @override
  String get dbExport => 'تصدير المباريات';

  @override
  String get dbExportFiltered => 'تصدير المباريات التي وُجدت';

  @override
  String dbSaved(String n, String path) => 'حُفظت $n مباراة في $path';

  @override
  String get dbBackup => 'نسخ احتياطي';

  @override
  String dbBackedUp(String path) => 'حُفظت النسخة الاحتياطية في $path';

  @override
  String get dbRename => 'إعادة التسمية';

  @override
  String get dbFindDoubles => 'البحث عن المكرر';

  @override
  String get dbNoDoubles => 'لا توجد مباريات مكررة.';

  @override
  String dbDoublesFound(String n) => 'وُجدت $n مباراة مكررة';

  @override
  String get dbDoublesBody =>
      'يبقى أكمل سجل لكل مباراة، ويذهب الباقي إلى المهملات.';

  @override
  String get dbCheck => 'فحص قاعدة البيانات';

  @override
  String get dbHealthy => 'كل شيء سليم.';

  @override
  String get dbMended => 'وُجدت مشكلات وأُصلحت.';

  @override
  String get dbTrash => 'المهملات';

  @override
  String get dbTrashEmpty => 'المهملات فارغة.';

  @override
  String get dbRestore => 'استعادة';

  @override
  String get dbRestoreAll => 'استعادة الكل';

  @override
  String get dbEmptyTrash => 'إفراغ المهملات';

  @override
  String get dbEmptyTrashBody => 'ستُحذف هذه المباريات نهائيًا بعد ذلك.';

  @override
  String get dbDeleteDatabase => 'حذف قاعدة البيانات';

  @override
  String dbRemoveTitle(String title) => 'حذف $title؟';

  @override
  String dbRemoveBody(String n) =>
      'ستُحذف مبارياتها وعددها $n نهائيًا. خذ نسخة احتياطية أولًا إن كنت قد تحتاج إليها.';

  @override
  String get dbSearchHint => 'لاعب، بطولة، افتتاحية، سنة';

  @override
  String get dbSearchPlayer => 'البحث عن لاعبين';

  @override
  String get dbFilters => 'المرشّحات';

  @override
  String get dbSort => 'الترتيب';

  @override
  String get dbSortDate => 'التاريخ';

  @override
  String get dbSortElo => 'التصنيف';

  @override
  String get dbSortPlayer => 'اللاعب';

  @override
  String get dbSortEvent => 'البطولة';

  @override
  String get dbSortOpening => 'الافتتاحية';

  @override
  String get dbSortLength => 'الطول';

  @override
  String get dbSortAdded => 'تاريخ الإضافة';

  @override
  String dbWithPosition(String line) => 'بالوضعية بعد $line';

  @override
  String get dbNoGames => 'لا توجد مباراة مطابقة.';

  @override
  String get dbNoPlayers => 'لا يوجد لاعب بهذا الاسم.';

  @override
  String dbMoves(int n) => '$n نقلة';

  @override
  String get dbNoted => 'مع ملاحظات';

  @override
  String get dbPlayer => 'اللاعب';

  @override
  String get dbAgainst => 'ضد';

  @override
  String dbSideWins(String side) => 'يفوز $side';

  @override
  String get dbDraw => 'تعادل';

  @override
  String get dbFrom => 'من سنة';

  @override
  String get dbTo => 'إلى سنة';

  @override
  String get dbMinElo => 'التصنيف من';

  @override
  String get dbBothPlayers => 'كلا اللاعبين';

  @override
  String get dbEvent => 'البطولة';

  @override
  String get dbOpening => 'الافتتاحية';

  @override
  String get dbDate => 'التاريخ';

  @override
  String get dbRulesLabel => 'القواعد';

  @override
  String get dbOnlyNoted => 'المباريات ذات الملاحظات فقط';

  @override
  String get dbShowGames => 'عرض المباريات';

  @override
  String dbToMove(String side) => 'الدور على $side';

  @override
  String get dbFirstPosition => 'الوضعية الأولى';

  @override
  String get dbLastPosition => 'الوضعية الأخيرة';

  @override
  String get dbBack => 'نقلة إلى الوراء';

  @override
  String get dbForward => 'نقلة إلى الأمام';

  @override
  String get dbNoneFromHere =>
      'لم تستمر أي مباراة من هنا. العب نقلة على الرقعة للمتابعة، أو عد إلى الوراء.';

  @override
  String dbMoreMoves(int n) => 'و$n نقلات أخرى';

  @override
  String dbGamesHere(String n) => 'عرض هذه المباريات وعددها $n';

  @override
  String get dbKeepLine => 'حفظ كمباراة';

  @override
  String dbGameAdded(String id) => 'حُفظت بوصفها المباراة $id';

  @override
  String get dbWhichMove => 'أي نقلة؟';

  @override
  String get dbIndexNote =>
      'في قاعدة بهذا الحجم تغطي الشجرة أول 30 نصف نقلة من كل مباراة.';

  @override
  String dbMenToPlace(int n) => 'أحجار للوضع: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'متوسط الطول $avg نقلة، والأقصر $min، والأطول $max.';

  @override
  String get dbOpenings => 'الافتتاحيات';

  @override
  String get dbYears => 'السنوات';

  @override
  String get dbRatings => 'التصنيفات';

  @override
  String get dbEvents => 'البطولات';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n مباراة: فاز في $won، وتعادل في $drew، وخسر $lost';

  @override
  String get dbRenamePlayer => 'تصحيح الاسم';

  @override
  String get dbCopyRecord => 'نسخ السجل';

  @override
  String get dbEdit => 'تعديل';

  @override
  String get dbInTrash => 'نُقلت إلى المهملات.';

  @override
  String get dbNotes => 'ملاحظات';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'الأبيض',
    'Black' => 'الأسود',
    'Red' => 'الأحمر',
    'Attackers' => 'المهاجمون',
    'Defenders' => 'المدافعون',
    'Geese' => 'الإوز',
    'Fox' => 'الثعلب',
    'First' => 'اللاعب الأول',
    'Second' => 'اللاعب الثاني',
    _ => side,
  };
}
