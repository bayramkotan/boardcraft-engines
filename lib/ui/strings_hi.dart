// Made by tool/gen_strings.py from tool/i18n/hi.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SHi extends S {
  const SHi() : super('hi');

  @override
  String get subtitle =>
      'BoardCraft के लिए इंजन। कोई एक इंस्टॉल करें, BoardCraft उसे खुद ढूँढ लेगा।';

  @override
  String get all => 'सभी';

  @override
  String game(String id) => switch (id) {
    'chess' => 'शतरंज',
    'chessvariants' => 'शतरंज के रूप',
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'तुर्की ड्राफ़्ट्स',
    'intl-draughts' => 'अंतरराष्ट्रीय ड्राफ़्ट्स',
    'checkers' => 'Checkers',
    'shatranj' => 'शतरंज (प्राचीन)',
    'mangala' => 'Mangala',
    'morris' => 'नौ गोटी',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'लोमड़ी और हंस',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'इंस्टॉल करें';

  @override
  String get remove => 'हटाएँ';

  @override
  String get update => 'अपडेट करें';

  @override
  String get updateReady => 'अपडेट उपलब्ध है';

  @override
  String get test => 'जाँच';

  @override
  String get installed => 'इंस्टॉल किए हुए';

  @override
  String get canInstall => 'इंस्टॉल के लिए तैयार';

  @override
  String get openConsole => 'कंसोल में खोलें';

  @override
  String get strength => 'ताकत';

  @override
  String get licenceLabel => 'लाइसेंस';

  @override
  String get sizeLabel => 'आकार';

  @override
  String get useAnEngine => 'इंजन को कहीं और इस्तेमाल करें';

  @override
  String get pickEngine => 'इंजन का पेज देखने के लिए उसे चुनें।';

  @override
  String sinceFirst(int d) => 'पहले संस्करण से +$d Elo';

  @override
  String get notForDevice => 'इस डिवाइस के लिए बिल्ड नहीं है';

  @override
  String get downloading => 'डाउनलोड हो रहा है';

  @override
  String answered(String name) => 'जवाब मिला: $name';

  @override
  String failed(String why) => 'विफल: $why';

  @override
  String get serverOn => 'इंजन सर्वर चल रहा है';

  @override
  String get serverOff => 'इंजन सर्वर बंद है';

  @override
  String get oldAppTitle => 'पुराना BoardCraft Engines अभी भी इंस्टॉल है';

  @override
  String get oldAppBody =>
      'उसका सर्वर इस सर्वर के आड़े आता है। उसे हटाएँ और उसके इंजन यहाँ फिर से डाउनलोड करें।';

  @override
  String get serverAsk => 'इंजन सर्वर शुरू करें?';

  @override
  String get serverAskBody =>
      'यहाँ इंस्टॉल किए इंजनों से खेलने के लिए BoardCraft को इसकी ज़रूरत है। जब तक आप बंद न करें, यह एक सूचना के साथ बैकग्राउंड में चलता है।';

  @override
  String get rememberChoice => 'मेरी पसंद याद रखें';

  @override
  String get no => 'नहीं';

  @override
  String get start => 'शुरू करें';

  @override
  String get stop => 'रोकें';

  @override
  String get atOpening => 'खुलने पर';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'शुरू करे',
    'off' => 'शुरू न करे',
    _ => 'पूछे',
  };

  @override
  String get serverHint =>
      'BoardCraft इसी सर्वर से इंस्टॉल किए इंजनों के साथ खेलता है।';

  @override
  String get desktopHint =>
      'इस कंप्यूटर पर BoardCraft इंस्टॉल किए इंजन यहाँ से पढ़ता है:';

  @override
  String get source => 'स्रोत';

  @override
  String get homepage => 'वेबसाइट';

  @override
  String get engineSites => 'इंजनों की वेबसाइटें';

  @override
  String get engineSitesSub => 'बनाने वाले, उनकी वेबसाइटें और सोर्स कोड';

  @override
  String get engineSitesNote =>
      'इनमें से हर इंजन के पीछे लोगों की बरसों की मेहनत है। उनकी साइट देखना या GitHub पर स्टार देना ही धन्यवाद है।';

  @override
  String get forManyGames => 'कई खेलों के लिए';

  @override
  String get refresh => 'सूची ताज़ा करें';

  @override
  String engineCount(int n, int inst) => '$n में से $inst इंजन इंस्टॉल हैं';

  @override
  String get openSource => 'ओपन सोर्स';

  @override
  String get freeware => 'मुफ़्त, बंद सोर्स';

  @override
  String get confirmRemove => 'यह इंजन हटाएँ?';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get search => 'इंजन खोजें';

  @override
  String get ai => 'AI / न्यूरल';

  @override
  String get connect => 'जोड़ें';

  @override
  String get connectTitle => 'जोड़ें';

  @override
  String get connectSub =>
      'यह कैसे शुरू होता है और कोई GUI इससे कैसे बात करता है';

  @override
  String get connectHow => 'यह कैसे काम करता है';

  @override
  String connectStep1(String f) =>
      'इंजन बिना विंडो का प्रोग्राम है। GUI उसे चलाता है और उसके इनपुट में $f कमांड लिखता है, हर लाइन में एक।';

  @override
  String get connectStep2 =>
      'इंजन अपने आउटपुट पर जवाब देता है: अपना नाम, अपने विकल्प, फिर अपना विश्लेषण और चुनी हुई चाल।';

  @override
  String get connectStep3 =>
      'पहली खोज से पहले GUI नीचे के विकल्प लगाता है; इनके बिना इंजन कोई दूसरा खेल खेल सकता है या अपना नेटवर्क नहीं पाएगा।';

  @override
  String connectStep4(String f) =>
      'जो भी GUI $f जानता है वह इसे इस्तेमाल कर सकता है: उसे प्रोग्राम दिखाएँ और $f चुनें।';

  @override
  String get connectStart => 'चलाना';

  @override
  String get connectProgram => 'प्रोग्राम';

  @override
  String get connectCommand => 'कमांड लाइन (टर्मिनल में आज़माएँ)';

  @override
  String get connectArgs =>
      'ये आर्ग्युमेंट कमांड का हिस्सा हैं: इन्हें GUI के "arguments" खाने में भी लिखें।';

  @override
  String get connectInstallFirst =>
      'पहले इंजन इंस्टॉल करें; प्रोग्राम इसी पाथ पर दिखेगा।';

  @override
  String get connectOptions => 'लगाने के विकल्प';

  @override
  String get connectAndroid =>
      'Android सिर्फ़ इसी ऐप को उसके डाउनलोड किए प्रोग्राम चलाने देता है, इसलिए इंजन सर्वर उन्हें चलाता है: इसी डिवाइस पर 127.0.0.1:$hostPort से जुड़ें और "run <id>" भेजें; "ok" के बाद कनेक्शन ही इंजन है।';

  @override
  String get connectAndroidShell => 'Termux में, सर्वर चालू करके';

  @override
  String get connectAndroidApps =>
      'Android का कोई GUI भी सॉकेट से यही कर सकता है ("list" सभी इंस्टॉल इंजन JSON में देता है)। BoardCraft ठीक यही करता है।';

  @override
  String get connectMacos =>
      'अभी macOS बिल्ड नहीं है। इंजन अपने सोर्स से सामान्य make और C/C++ कंपाइलर से बनता है:';

  @override
  String connectSession(String f) => 'पहली $f बातचीत';

  @override
  String get connectOtherGuis => 'दूसरे GUI में';

  @override
  String connectGuiHow(String f) =>
      'GUI के इंजन मैनेजर में: नया इंजन जोड़ें, ऊपर वाला प्रोग्राम और प्रोटोकॉल $f चुनें, आर्ग्युमेंट और विकल्प हों तो जोड़ें। पता कॉपी करने के लिए नाम पर टैप करें।';

  @override
  String get connectNoGui =>
      'अभी कोई दूसरा GUI इंजन के साथ मनकला नहीं खेलता। प्रोटोकॉल सादा टेक्स्ट है (ऊपर देखें): एक छोटी स्क्रिप्ट उसे चला सकती है।';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft को इनमें से कुछ नहीं चाहिए: वह इंस्टॉल इंजन खुद ढूँढता है (कंप्यूटर पर registry.json, Android पर इंजन सर्वर) और इंजन की पसंद में दिखाता है।';

  @override
  String get copy => 'कॉपी करें';

  @override
  String get copied => 'कॉपी हो गया';

  @override
  String get checksumFailed =>
      'डाउनलोड ख़राब है (चेकसम मेल नहीं खाता); इंस्टॉल नहीं किया गया।';

  @override
  String get benchTitle => 'गति की जाँच';

  @override
  String get benchRunning => 'गति की जाँच चल रही है…';

  @override
  String get benchNone => 'इस इंजन में गति की जाँच नहीं है।';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'गति: $v नोड प्रति सेकंड';
  }

  @override
  String get openFolder => 'फ़ोल्डर खोलें';

  @override
  String get themeLabel => 'थीम';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'गहरा',
    'light' => 'हल्का',
    'black' => 'काला',
    _ => 'सिस्टम',
  };

  @override
  String get navEngines => 'इंजन';

  @override
  String get navConsole => 'कंसोल';

  @override
  String get navLearn => 'सीखें';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get nothingFound => 'कोई इंजन नहीं मिला।';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 इंजन का अपडेट है' : '$n इंजनों के अपडेट हैं';

  @override
  String get updateAll => 'सब अपडेट करें';

  @override
  String get ownEngine => 'इस कंप्यूटर से जोड़ा गया';

  @override
  String get confirmRemoveOwn => 'सूची से हटाएँ? प्रोग्राम अपनी जगह पर रहेगा।';

  @override
  String get notInstalled => 'इंस्टॉल नहीं है';

  @override
  String get tools => 'औज़ार';

  @override
  String get options => 'विकल्प';

  @override
  String get optionsSub => 'इंजन की हर सेटिंग';

  @override
  String optionsChanged(int n) => '$n डिफ़ॉल्ट से अलग';

  @override
  String get noOptionsShort => 'इस प्रोटोकॉल में विकल्प नहीं हैं';

  @override
  String get consoleSub => 'इससे बात करें, इसे सोचते देखें';

  @override
  String get otherApps => 'दूसरे ऐप';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki और अन्य';

  @override
  String get details => 'विवरण';

  @override
  String get arguments => 'आर्ग्युमेंट';

  @override
  String get authorLabel => 'लेखक';

  @override
  String get buildLabel => 'बिल्ड';

  @override
  String get dataFiles => 'डेटा फ़ाइलें';

  @override
  String get stepByStep => 'क़दम-दर-क़दम गाइड';

  @override
  String get optionsHint =>
      'खुद इंजन से पढ़े गए। बदले हुए मान रजिस्ट्री में रहते हैं: BoardCraft और उसे पढ़ने वाले दूसरे प्रोग्राम इंजन को इन्हीं के साथ चलाते हैं। हर खेल का रूप और नेटवर्क आपके लिए लगा दिया जाता है।';

  @override
  String get optionsSaved => 'विकल्प रजिस्ट्री में सहेजे गए';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'सहेजें: वापस डिफ़ॉल्ट पर' : '$n बदलाव सहेजें';

  @override
  String get unsavedTitle => 'बिना सहेजे जाएँ?';

  @override
  String get unsavedBody => 'यहाँ किए गए बदलाव खो जाएँगे।';

  @override
  String get discard => 'छोड़ दें';

  @override
  String get keepEditing => 'बदलना जारी रखें';

  @override
  String get readAgain => 'विकल्प फिर से पढ़ें';

  @override
  String get resetAll => 'सब डिफ़ॉल्ट पर';

  @override
  String get resetOption => 'वापस डिफ़ॉल्ट पर';

  @override
  String get searchOptions => 'विकल्प खोजें';

  @override
  String get noOptions => 'यह इंजन कोई विकल्प नहीं देता।';

  @override
  String get commonOptions => 'सबसे ज़्यादा इस्तेमाल';

  @override
  String allOptions(int n) => 'बाकी सब ($n)';

  @override
  String get defaultLabel => 'डिफ़ॉल्ट';

  @override
  String get empty => 'खाली';

  @override
  String get consoleIntro =>
      'कोई इंजन शुरू करें और उसके अपने प्रोटोकॉल में बात करें।';

  @override
  String consoleStarted(String name) => '$name शुरू हुआ';

  @override
  String get copyLog => 'सब कॉपी करें';

  @override
  String get clear => 'साफ़ करें';

  @override
  String get chooseEngine => 'इंजन चुनें';

  @override
  String get consoleIdle => 'चल नहीं रहा';

  @override
  String get hideInfo => 'info छिपाएँ';

  @override
  String get typeCommand => 'कमांड लिखें';

  @override
  String get startFirst => 'पहले इंजन शुरू करें';

  @override
  String get consoleEmpty =>
      'तैयार शुरुआत के लिए «विश्लेषण» दबाएँ, या «शुरू करें» दबाकर खुद कमांड लिखें। आपकी भेजी लाइनें सुनहरी और इंजन के जवाब स्लेटी हैं।';

  @override
  String get consoleNoEngine =>
      'अभी कोई इंजन इंस्टॉल नहीं है। इंजन पेज से एक इंस्टॉल करें और बात करने लौटें।';

  @override
  String get analyse => 'विश्लेषण';

  @override
  String get askMove => 'चाल पूछें';

  @override
  String get depthLabel => 'गहराई';

  @override
  String get speedLabel => 'गति';

  @override
  String get nodesLabel => 'नोड';

  @override
  String get timeLabel => 'समय';

  @override
  String bestMove(String m) => 'सबसे अच्छी चाल: $m';

  @override
  String get appsIntro =>
      'यहाँ का हर इंजन दूसरे प्रोग्रामों में भी चलता है। ठीक क़दमों के लिए ऐप खोलें; प्रोग्राम और उसके आर्ग्युमेंट कॉपी के लिए तैयार हैं।';

  @override
  String get thisEngine => 'यह इंजन';

  @override
  String get assistant => 'सहायक';

  @override
  String get assistantTitle => 'इंजन को दूसरे प्रोग्राम में इस्तेमाल करें';

  @override
  String get assistantSub =>
      'Arena, Cute Chess, DroidFish, Sabaki… क़दम-दर-क़दम';

  @override
  String get assistantIntro =>
      'वह प्रोग्राम चुनें जिसमें आप खेलते या विश्लेषण करते हैं, और अपना एक इंजन: आपको उसी प्रोग्राम के ठीक क़दम मिलेंगे, इंजन का पाथ और आर्ग्युमेंट कॉपी के लिए तैयार।';

  @override
  String get assistantWhichApp => 'कौन सा प्रोग्राम?';

  @override
  String get assistantWhichEngine => 'कौन सा इंजन?';

  @override
  String assistantDoThis(String app) => '$app में यह करें';

  @override
  String get assistantAllApps => 'दूसरे डिवाइस के प्रोग्राम भी दिखाएँ';

  @override
  String get assistantThisDevice => 'सिर्फ़ इस डिवाइस के प्रोग्राम';

  @override
  String assistantNoEngine(String app) =>
      'आपका कोई इंस्टॉल इंजन अभी $app में नहीं खेलता। इंजन पेज से उसका खेल खेलने वाला इंजन इंस्टॉल करें।';

  @override
  String get assistantAndroidNote =>
      'Android पर दूसरा ऐप इस ऐप का प्रोग्राम खुद नहीं चला सकता: इंजन सर्वर चालू रखें (सेटिंग्स, सर्वर) और उससे जुड़ें, या उस ऐप में इंजन आयात हो तो वह इस्तेमाल करें।';

  @override
  String get compareEngines => 'इंजनों की तुलना';

  @override
  String get compareSub => 'Elo, अंतर और अनुमानित स्कोर';

  @override
  String get compareTitle => 'हर इंजन कितना मज़बूत है?';

  @override
  String get compareIntro =>
      'किसी इंजन पर टैप करें और बाकियों से उसकी तुलना देखें: Elo का अंतर और मैच में अनुमानित स्कोर।';

  @override
  String get ratingsChess => 'शतरंज (CCRL)';

  @override
  String get ratingsOwn => 'BoardCraft के इंजन';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 मिनट + 1 सेकंड), हर इंजन का सबसे अच्छा संस्करण, 5 दिसंबर 2026। यहाँ के इंजन दूसरे संस्करण हो सकते हैं।';

  @override
  String get ratingsOwnSource =>
      'BoardCraft की माप: हर संस्करण पिछले के ख़िलाफ़, पहला मापा संस्करण = 1500। शतरंज की सूची से तुलना न करें।';

  @override
  String get ratingsNotes =>
      'रेटिंग कई कोर पर है; फ़ोन पर हर इंजन लगभग एक जितना कमज़ोर होता है। Leela Chess Zero ग्राफ़िक्स कार्ड और बड़े नेटवर्क के साथ दर्ज है: यहाँ वह प्रोसेसर पर छोटे नेटवर्क से चलता है और काफ़ी कमज़ोर है। Maia अपनी रेटिंग (1100, 1500, 1900) के इंसान की तरह खेलता है और इस सूची में नहीं है।';

  @override
  String compareHow(String name) =>
      '$name की तुलना में: + मज़बूत, − कमज़ोर; प्रतिशत उसके ख़िलाफ़ अनुमानित स्कोर है।';

  @override
  String get reference => 'आधार';

  @override
  String get ratingGpu => '(ग्राफ़िक्स कार्ड)';

  @override
  String get learnIntro =>
      'इंजन कैसे सोचते हैं और प्रोग्राम उनसे कैसे बात करते हैं — पहले विचार से खुद इंजन चलाने तक।';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'पहले क़दम',
    2 => 'रोज़ का इस्तेमाल',
    _ => 'और आगे',
  };

  @override
  String get learnPractice => 'काम में लगाएँ';

  @override
  String get learnAppsSub => '18 प्रोग्रामों के लिए क़दम-दर-क़दम गाइड';

  @override
  String get learnConsoleSub => 'पाठों के कमांड खुद लिखें';

  @override
  String get startHere => 'यहाँ से शुरू करें';

  @override
  String get continueLearning => 'अगला पाठ';

  @override
  String lessonsDone(int done, int all) => '$all में से $done पाठ पढ़े';

  @override
  String minutes(int n) => '$n मिनट';

  @override
  String nextLesson(String title) => 'अगला: $title';

  @override
  String get allLessonsDone => 'यह आख़िरी पाठ था';

  @override
  String get appearance => 'रूप';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get systemLanguage => 'सिस्टम';

  @override
  String get accentLabel => 'मुख्य रंग';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'पन्ना',
    'ocean' => 'सागर',
    'violet' => 'बैंगनी',
    'coral' => 'मूँगा',
    'slate' => 'स्लेट',
    'rose' => 'गुलाबी',
    'teal' => 'नीला-हरा',
    'amber' => 'अंबर',
    _ => 'पीतल',
  };

  @override
  String get engineServer => 'इंजन सर्वर';

  @override
  String get serverIdleNote =>
      'अगर यह रुक गया हो तो इंजन की ज़रूरत पड़ते ही BoardCraft इसे फिर शुरू कर देता है।';

  @override
  String get customPort => 'अपना पोर्ट';

  @override
  String get customPortNote =>
      'बंद: डिफ़ॉल्ट 47811। बदलें तो BoardCraft में भी वही पोर्ट रखें (सेटिंग्स, इंजन)।';

  @override
  String get portLabel => 'पोर्ट';

  @override
  String get portInvalid => '1024 से 65535';

  @override
  String get apply => 'लागू करें';

  @override
  String get ownEngines => 'आपके अपने इंजन';

  @override
  String get ownEnginesHint =>
      'इस कंप्यूटर का कोई भी इंजन प्रोग्राम जोड़ा जा सकता है: वह रजिस्ट्री में आ जाता है, तो BoardCraft और कंसोल भी उसे इस्तेमाल कर सकते हैं।';

  @override
  String get ownEnginesAndroid =>
      'Android पर सिर्फ़ इस ऐप के डाउनलोड किए इंजन चल सकते हैं; अपना इंजन जोड़ना Windows, Linux और macOS पर चलता है।';

  @override
  String get addEngine => 'इंजन जोड़ें';

  @override
  String get nameLabel => 'नाम';

  @override
  String get protocolLabel => 'प्रोटोकॉल';

  @override
  String get useElsewhere => 'दूसरे प्रोग्रामों में इस्तेमाल';

  @override
  String get useElsewhereDesktop =>
      'किसी भी GUI (Arena, Cute Chess, Sabaki, BanksiaGUI...) में नीचे वाला लॉन्चर इंजन प्रोग्राम के रूप में चुनें। इंजन अपडेट होने पर उसका पाथ वही रहता है, और वह इंजन को उसके फ़ोल्डर और आर्ग्युमेंट के साथ चलाता है।';

  @override
  String get useElsewhereAndroid =>
      'दूसरे ऐप इंजन सर्वर से इंजन तक पहुँचते हैं: नीचे के पते से जुड़ें और कमांड भेजें; उसके बाद कनेक्शन इंजन से बात करता है।';

  @override
  String get launcher => 'लॉन्चर';

  @override
  String get noConnection => 'इंटरनेट नहीं है (चार बार कोशिश की)';

  @override
  String get secureFailed => 'सुरक्षित कनेक्शन नहीं बना (तारीख़ और समय देखें)';

  @override
  String get fileMissing => 'फ़ाइल अभी सर्वर पर नहीं है (बाद में ताज़ा करें)';

  @override
  String diskProblem(String why) => 'डिस्क पर नहीं लिखा जा सका: $why';

  @override
  String get serverAddress => 'पता';

  @override
  String get serverCommand => 'कमांड';

  @override
  String get launchersTitle => 'दूसरे प्रोग्रामों के लिए लॉन्चर';

  @override
  String get launchersBody =>
      'एक फ़ोल्डर में हर इंस्टॉल इंजन का छोटा लॉन्चर, ऐसे पाथ के साथ जो कभी नहीं बदलता।';

  @override
  String get launcherFolder => 'लॉन्चर फ़ोल्डर';

  @override
  String get textSize => 'टेक्स्ट का आकार';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'छोटा',
    'large' => 'बड़ा',
    'larger' => 'और बड़ा',
    _ => 'सामान्य',
  };

  @override
  String get densityLabel => 'घनत्व';

  @override
  String densityName(String id) => id == 'compact' ? 'सघन' : 'खुला';

  @override
  String get behaviour => 'व्यवहार';

  @override
  String get catalogAtStart => 'शुरू में सूची लाएँ';

  @override
  String get catalogAtStartSub =>
      'बंद: जब तक आप ताज़ा न करें पिछली बार की प्रति इस्तेमाल होती है।';

  @override
  String get showClosed => 'बंद सोर्स इंजन दिखाएँ';

  @override
  String get showClosedSub =>
      'मुफ़्त इंजन जो उनके बनाने वालों की साइट से आते हैं।';

  @override
  String get engineDefaults => 'इंजनों के डिफ़ॉल्ट';

  @override
  String get engineDefaultsSub =>
      'जिस इंजन में यह विकल्प हो वह यही लेता है, जब तक आप उसके विकल्प पेज पर अलग मान न रखें।';

  @override
  String get threadsLabel => 'थ्रेड';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => 'इंजन का अपना मान';

  @override
  String deviceCores(int n) => 'यह डिवाइस: $n लॉजिकल कोर';

  @override
  String get consoleLabel => 'कंसोल';

  @override
  String get consoleFontLabel => 'टेक्स्ट का आकार';

  @override
  String get consoleTimesLabel => 'हर लाइन से पहले समय';

  @override
  String get resetSettings => 'सभी सेटिंग्स रीसेट करें';

  @override
  String get resetSettingsSub =>
      'रूप, व्यवहार, इंजनों के डिफ़ॉल्ट और कंसोल पहले जैसे हो जाते हैं (भाषा और पाठ बने रहते हैं)।';

  @override
  String get resetDone => 'सेटिंग्स रीसेट हो गईं';

  @override
  String get gamesLabel => 'खेल';

  @override
  String get optionalLabel => 'वैकल्पिक';

  @override
  String get noSuchFile => 'इस पाथ पर कोई फ़ाइल नहीं है।';

  @override
  String get storage => 'स्टोरेज';

  @override
  String get appFolder => 'ऐप फ़ोल्डर';

  @override
  String get usedSpace => 'इंजनों की जगह';

  @override
  String get registryNote =>
      'वह सूची जो BoardCraft पढ़ता है; पाथ कॉपी करने के लिए टैप करें';

  @override
  String get catalogue => 'सूची';

  @override
  String catalogueVersion(int v, int n) => 'संस्करण $v · $n इंजन';

  @override
  String get about => 'परिचय';

  @override
  String get aboutBody =>
      'शतरंज, शोगी, शियांगची, गो, प्राचीन शतरंज और मनकला के इंजन डाउनलोड करता, जाँचता और रखता है, और BoardCraft तथा किसी भी दूसरे प्रोग्राम के लिए चलाता है। GPL के तहत मुक्त सॉफ़्टवेयर।';

  @override
  String get navDatabases => 'डेटाबेस';

  @override
  String dbTotal(String n) => 'आपके डेटाबेस में $n बाज़ियाँ';

  @override
  String dbGames(String n) => '$n बाज़ियाँ';

  @override
  String get dbImport => 'बाज़ियाँ आयात करें';

  @override
  String get dbNew => 'नया';

  @override
  String get dbNewTitle => 'नया डेटाबेस';

  @override
  String get dbNewHint =>
      'यह खाली शुरू होता है: इसमें फ़ाइलें आयात करें, या ओपनिंग ट्री पर एक लाइन खेलकर उसे बाज़ी के रूप में रखें।';

  @override
  String get dbCreate => 'बनाएँ';

  @override
  String get dbGame => 'खेल';

  @override
  String get dbGameAuto => 'जैसा फ़ाइल कहे';

  @override
  String get dbSkipDoubles => 'पहले से मौजूद बाज़ियाँ छोड़ें';

  @override
  String get dbMissing =>
      'डेटाबेस प्रोग्राम (bc-db) ऐप के इस बिल्ड में नहीं है।';

  @override
  String get dbRetry => 'फिर कोशिश करें';

  @override
  String get dbEmptyTitle => 'आपकी बाज़ियाँ, हर बोर्ड पर';

  @override
  String get dbEmptyBody =>
      'PGN, PDN, SGF, KIF या CSA फ़ाइलें आयात करें, या नीचे का कोई तैयार डेटाबेस जोड़ें।';

  @override
  String get dbExamples => 'तैयार डेटाबेस';

  @override
  String get dbExamplesSub =>
      'हमारे इंजनों की आपसी बाज़ियाँ; ऐप के साथ आती हैं। जोड़ने के लिए बोर्ड पर टैप करें।';

  @override
  String dbExampleTitle(String game) => '$game: इंजनों की बाज़ियाँ';

  @override
  String get dbAddAll => 'सब जोड़ें';

  @override
  String get chooseGame => 'खेल चुनें';

  @override
  String get serverIdle => 'अपने आप रुकना';

  @override
  String get serverIdleSub => 'जब इतनी देर कोई इंजन इस्तेमाल न हुआ हो।';

  @override
  String get never => 'कभी नहीं';

  @override
  String get dbDownload => 'बाज़ियाँ डाउनलोड करें';

  @override
  String get dbDownloadSub => 'साफ़ लाइसेंस वाली जगहों से, सीधे डेटाबेस में।';

  @override
  String get dbNoFiles =>
      'पेज पर कोई फ़ाइल नहीं है। साइट खोलें और खुद फ़ाइल आयात करें।';

  @override
  String get openSite => 'साइट खोलें';

  @override
  String get positionHint => 'FEN, SFEN या स्थिति कोड';

  @override
  String get positionSet => 'लगाएँ';

  @override
  String get positionBad => 'यह इस खेल की स्थिति नहीं है।';

  @override
  String get positionStart => 'शुरुआती स्थिति';

  @override
  String get positionCopy => 'स्थिति कॉपी करें';

  @override
  String get positionPlay => 'यह चाल चलें';

  @override
  String dbDownloading(String name) => '$name डाउनलोड हो रहा है';

  @override
  String dbBigFile(String size) =>
      'इस फ़ाइल का आकार $size है। डाउनलोड और आयात में कुछ समय लगेगा।';

  @override
  String dbReading(String name) => '$name में पढ़ा जा रहा है';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n बाज़ियाँ पढ़ीं, $rate प्रति सेकंड';

  @override
  String dbAdded(String n) => '$n बाज़ियाँ जोड़ी गईं।';

  @override
  String dbDoublesLeft(String n) => '$n पहले से मौजूद थीं।';

  @override
  String dbOtherGame(String n) => '$n किसी दूसरे खेल की हैं।';

  @override
  String dbRefused(String n) => '$n पढ़ी नहीं जा सकीं:';

  @override
  String get dbOk => 'ठीक है';

  @override
  String get dbSave => 'सहेजें';

  @override
  String get dbDelete => 'मिटाएँ';

  @override
  String get dbTabGames => 'बाज़ियों की सूची';

  @override
  String get dbTabTree => 'ओपनिंग ट्री';

  @override
  String get dbTabStats => 'आँकड़े';

  @override
  String get dbTabPlayers => 'खिलाड़ी';

  @override
  String get dbImportMore => 'और बाज़ियाँ आयात करें';

  @override
  String get dbExport => 'बाज़ियाँ निर्यात करें';

  @override
  String get dbExportFiltered => 'मिली हुई बाज़ियाँ निर्यात करें';

  @override
  String dbSaved(String n, String path) => '$n बाज़ियाँ $path में सहेजी गईं';

  @override
  String get dbBackup => 'बैकअप';

  @override
  String dbBackedUp(String path) => 'बैकअप $path में सहेजा गया';

  @override
  String get dbRename => 'नाम बदलें';

  @override
  String get dbFindDoubles => 'दोहराव ढूँढें';

  @override
  String get dbNoDoubles => 'कोई दोहराव नहीं।';

  @override
  String dbDoublesFound(String n) => '$n दोहराव मिले';

  @override
  String get dbDoublesBody =>
      'हर बाज़ी का सबसे पूरा रिकॉर्ड रहता है; बाकी कूड़ेदान में जाते हैं।';

  @override
  String get dbCheck => 'डेटाबेस जाँचें';

  @override
  String get dbHealthy => 'सब कुछ ठीक है।';

  @override
  String get dbMended => 'समस्याएँ मिलीं और ठीक कर दी गईं।';

  @override
  String get dbTrash => 'कूड़ेदान';

  @override
  String get dbTrashEmpty => 'कूड़ेदान खाली है।';

  @override
  String get dbRestore => 'वापस लाएँ';

  @override
  String get dbRestoreAll => 'सब वापस लाएँ';

  @override
  String get dbEmptyTrash => 'कूड़ेदान खाली करें';

  @override
  String get dbEmptyTrashBody =>
      'इसके बाद ये बाज़ियाँ हमेशा के लिए चली जाएँगी।';

  @override
  String get dbDeleteDatabase => 'डेटाबेस मिटाएँ';

  @override
  String dbRemoveTitle(String title) => '$title मिटाएँ?';

  @override
  String dbRemoveBody(String n) =>
      'इसकी $n बाज़ियाँ हमेशा के लिए मिट जाएँगी। ज़रूरत पड़ सकती हो तो पहले बैकअप लें।';

  @override
  String get dbSearchHint => 'खिलाड़ी, प्रतियोगिता, ओपनिंग, साल';

  @override
  String get dbSearchPlayer => 'खिलाड़ी खोजें';

  @override
  String get dbFilters => 'फ़िल्टर';

  @override
  String get dbSort => 'क्रम';

  @override
  String get dbSortDate => 'तारीख़';

  @override
  String get dbSortElo => 'रेटिंग';

  @override
  String get dbSortPlayer => 'खिलाड़ी';

  @override
  String get dbSortEvent => 'प्रतियोगिता';

  @override
  String get dbSortOpening => 'ओपनिंग';

  @override
  String get dbSortLength => 'लंबाई';

  @override
  String get dbSortAdded => 'जोड़ने का समय';

  @override
  String dbWithPosition(String line) => '$line के बाद की स्थिति वाली';

  @override
  String get dbNoGames => 'कोई बाज़ी नहीं मिली।';

  @override
  String get dbNoPlayers => 'इस नाम का कोई खिलाड़ी नहीं।';

  @override
  String dbMoves(int n) => '$n चालें';

  @override
  String get dbNoted => 'नोट के साथ';

  @override
  String get dbPlayer => 'खिलाड़ी';

  @override
  String get dbAgainst => 'विरुद्ध';

  @override
  String dbSideWins(String side) => '$side की जीत';

  @override
  String get dbDraw => 'बराबरी';

  @override
  String get dbFrom => 'साल से';

  @override
  String get dbTo => 'साल तक';

  @override
  String get dbMinElo => 'रेटिंग कम से कम';

  @override
  String get dbBothPlayers => 'दोनों खिलाड़ी';

  @override
  String get dbEvent => 'प्रतियोगिता';

  @override
  String get dbOpening => 'ओपनिंग';

  @override
  String get dbDate => 'तारीख़';

  @override
  String get dbRulesLabel => 'नियम';

  @override
  String get dbOnlyNoted => 'सिर्फ़ नोट वाली बाज़ियाँ';

  @override
  String get dbShowGames => 'बाज़ियाँ दिखाएँ';

  @override
  String dbToMove(String side) => '$side की बारी';

  @override
  String get dbFirstPosition => 'पहली स्थिति';

  @override
  String get dbLastPosition => 'आख़िरी स्थिति';

  @override
  String get dbBack => 'एक चाल पीछे';

  @override
  String get dbForward => 'एक चाल आगे';

  @override
  String get dbNoneFromHere =>
      'यहाँ से कोई बाज़ी आगे नहीं गई। आगे जाने के लिए बोर्ड पर चाल चलें, या पीछे जाएँ।';

  @override
  String dbMoreMoves(int n) => 'और $n चालें';

  @override
  String dbGamesHere(String n) => 'ये $n बाज़ियाँ दिखाएँ';

  @override
  String get dbKeepLine => 'बाज़ी के रूप में रखें';

  @override
  String dbGameAdded(String id) => 'बाज़ी $id के रूप में रखी गई';

  @override
  String get dbWhichMove => 'कौन सी चाल?';

  @override
  String get dbIndexNote =>
      'इतने बड़े डेटाबेस में ट्री हर बाज़ी की पहली 30 आधी चालें दिखाता है।';

  @override
  String dbMenToPlace(int n) => 'रखने की गोटियाँ: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'औसत लंबाई $avg चालें, सबसे छोटी $min, सबसे लंबी $max।';

  @override
  String get dbOpenings => 'ओपनिंग';

  @override
  String get dbYears => 'साल';

  @override
  String get dbRatings => 'रेटिंग';

  @override
  String get dbEvents => 'प्रतियोगिताएँ';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n बाज़ियाँ: $won जीतीं, $drew बराबर, $lost हारीं';

  @override
  String get dbRenamePlayer => 'नाम सुधारें';

  @override
  String get dbCopyRecord => 'रिकॉर्ड कॉपी करें';

  @override
  String get dbEdit => 'बदलें';

  @override
  String get dbInTrash => 'कूड़ेदान में भेजी गई।';

  @override
  String get dbNotes => 'नोट';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'सफ़ेद',
    'Black' => 'काला',
    'Red' => 'लाल',
    'Attackers' => 'हमलावर',
    'Defenders' => 'रक्षक',
    'Geese' => 'हंस',
    'Fox' => 'लोमड़ी',
    'First' => 'पहला खिलाड़ी',
    'Second' => 'दूसरा खिलाड़ी',
    _ => side,
  };
}
