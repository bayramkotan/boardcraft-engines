// Made by tool/gen_strings.py from tool/i18n/ru.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SRu extends S {
  const SRu() : super('ru');

  @override
  String get subtitle =>
      'Движки для BoardCraft. Установите движок, и BoardCraft сам его найдёт.';

  @override
  String get all => 'Все';

  @override
  String game(String id) => switch (id) {
    'chess' => 'Шахматы',
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'Турецкие шашки',
    'intl-draughts' => 'Международные шашки',
    'checkers' => 'Checkers',
    'shatranj' => 'Шатрандж',
    'mangala' => 'Mangala',
    'morris' => 'Мельница',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'Лиса и гуси',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'Установить';

  @override
  String get remove => 'Удалить';

  @override
  String get update => 'Обновить';

  @override
  String get updateReady => 'Есть обновление';

  @override
  String get test => 'Проверить';

  @override
  String get installed => 'Установлен';

  @override
  String get canInstall => 'Можно установить';

  @override
  String get openConsole => 'Открыть в консоли';

  @override
  String get strength => 'Сила';

  @override
  String get licenceLabel => 'Лицензия';

  @override
  String get sizeLabel => 'Размер';

  @override
  String get useAnEngine => 'Движок в другой программе';

  @override
  String get pickEngine => 'Выберите движок, чтобы открыть его страницу.';

  @override
  String sinceFirst(int d) => '+$d Эло с первой версии';

  @override
  String get notForDevice => 'Нет сборки для этого устройства';

  @override
  String get downloading => 'Загрузка';

  @override
  String answered(String name) => 'Ответил: $name';

  @override
  String failed(String why) => 'Ошибка: $why';

  @override
  String get serverOn => 'Сервер движков работает';

  @override
  String get serverOff => 'Сервер движков остановлен';

  @override
  String get oldAppTitle => 'Старый BoardCraft Engines ещё установлен';

  @override
  String get oldAppBody =>
      'Его сервер мешает этому. Удалите его и снова скачайте движки здесь.';

  @override
  String get serverAsk => 'Запустить сервер движков?';

  @override
  String get serverAskBody =>
      'Он нужен BoardCraft, чтобы играть с установленными здесь движками. Он работает в фоне с уведомлением, пока вы его не остановите.';

  @override
  String get rememberChoice => 'Запомнить выбор';

  @override
  String get no => 'Нет';

  @override
  String get start => 'Запустить';

  @override
  String get stop => 'Остановить';

  @override
  String get atOpening => 'При открытии';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'запускать',
    'off' => 'не запускать',
    _ => 'спрашивать',
  };

  @override
  String get serverHint =>
      'BoardCraft играет с установленными движками через этот сервер.';

  @override
  String get desktopHint =>
      'BoardCraft на этом компьютере читает установленные движки отсюда:';

  @override
  String get source => 'Исходники';

  @override
  String get homepage => 'Сайт';

  @override
  String get engineSites => 'Сайты движков';

  @override
  String get engineSitesSub => 'Кто их создал, их сайты и исходный код';

  @override
  String get engineSitesNote =>
      'За каждым из этих движков стоят годы труда. Посещение сайта или звезда на GitHub — это спасибо авторам.';

  @override
  String get forManyGames => 'Для многих игр';

  @override
  String get refresh => 'Обновить каталог';

  @override
  String engineCount(int n, int inst) => 'Установлено движков: $inst из $n';

  @override
  String get openSource => 'Открытый код';

  @override
  String get freeware => 'Бесплатный, закрытый код';

  @override
  String get confirmRemove => 'Удалить этот движок?';

  @override
  String get cancel => 'Отмена';

  @override
  String get search => 'Поиск движков';

  @override
  String get ai => 'ИИ / нейросеть';

  @override
  String get connect => 'Подключение';

  @override
  String get connectTitle => 'Подключение';

  @override
  String get connectSub =>
      'как он запускается и как с ним говорит любая оболочка';

  @override
  String get connectHow => 'Как это работает';

  @override
  String connectStep1(String f) =>
      'Движок — это программа без окна. Оболочка запускает его и пишет ему на вход команды $f, по одной в строке.';

  @override
  String get connectStep2 =>
      'Движок отвечает в свой вывод: имя, параметры, затем анализ и выбранный ход.';

  @override
  String get connectStep3 =>
      'Перед первым поиском оболочка задаёт параметры ниже; без них движок может играть в другую игру или не найти свою сеть.';

  @override
  String connectStep4(String f) =>
      'Любая оболочка, понимающая $f, может его использовать: укажите программу и выберите $f.';

  @override
  String get connectStart => 'Запуск';

  @override
  String get connectProgram => 'Программа';

  @override
  String get connectCommand => 'Командная строка (попробуйте в терминале)';

  @override
  String get connectArgs =>
      'Эти аргументы — часть команды: укажите их и в поле «аргументы» оболочки.';

  @override
  String get connectInstallFirst =>
      'Сначала установите движок; программа появится по этому пути.';

  @override
  String get connectOptions => 'Параметры для установки';

  @override
  String get connectAndroid =>
      'Android разрешает запускать скачанные программы только этому приложению, поэтому их запускает его сервер движков: подключитесь к 127.0.0.1:$hostPort на этом устройстве и отправьте «run <id>»; после «ok» соединение и есть движок.';

  @override
  String get connectAndroidShell => 'в Termux, при запущенном сервере';

  @override
  String get connectAndroidApps =>
      'Оболочка на Android может сделать то же через сокет («list» отдаёт все установленные движки в JSON). BoardCraft делает именно так.';

  @override
  String get connectMacos =>
      'Сборки для macOS пока нет. Движок собирается из исходников обычным make и компилятором C/C++:';

  @override
  String connectSession(String f) => 'Первый сеанс $f';

  @override
  String get connectOtherGuis => 'В других оболочках';

  @override
  String connectGuiHow(String f) =>
      'В менеджере движков оболочки: добавьте движок, выберите программу выше, протокол $f, добавьте аргументы и параметры, если есть. Нажмите на название, чтобы скопировать адрес.';

  @override
  String get connectNoGui =>
      'Другие оболочки пока не играют в манкалу с движками. Протокол — простой текст (см. выше): им может управлять короткий скрипт.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft ничего из этого не нужно: он сам находит установленные движки (registry.json на компьютере, сервер движков на Android) и показывает их в выборе движков.';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано';

  @override
  String get checksumFailed =>
      'Загрузка повреждена (контрольная сумма не совпадает); движок не установлен.';

  @override
  String get benchTitle => 'Тест скорости';

  @override
  String get benchRunning => 'Идёт тест скорости…';

  @override
  String get benchNone => 'У этого движка нет теста скорости.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'Скорость: $v узлов в секунду';
  }

  @override
  String get openFolder => 'Открыть папку';

  @override
  String get themeLabel => 'Тема';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'тёмная',
    'light' => 'светлая',
    'black' => 'чёрная',
    _ => 'системная',
  };

  @override
  String get navEngines => 'Движки';

  @override
  String get navConsole => 'Консоль';

  @override
  String get navLearn => 'Обучение';

  @override
  String get navSettings => 'Настройки';

  @override
  String get nothingFound => 'Ничего не найдено.';

  @override
  String updatesWaiting(int n) => n == 1
      ? 'Есть обновление для 1 движка'
      : 'Есть обновления для движков: $n';

  @override
  String get updateAll => 'Обновить все';

  @override
  String get ownEngine => 'Добавлен с этого компьютера';

  @override
  String get confirmRemoveOwn =>
      'Убрать из списка? Сама программа останется на месте.';

  @override
  String get notInstalled => 'Не установлен';

  @override
  String get tools => 'Инструменты';

  @override
  String get options => 'Параметры';

  @override
  String get optionsSub => 'Все настройки движка';

  @override
  String optionsChanged(int n) => 'Изменено параметров: $n';

  @override
  String get noOptionsShort => 'В этом протоколе нет параметров';

  @override
  String get consoleSub => 'Говорите с ним, смотрите, как он думает';

  @override
  String get otherApps => 'Другие приложения';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki и другие';

  @override
  String get details => 'Подробности';

  @override
  String get arguments => 'Аргументы';

  @override
  String get authorLabel => 'Автор';

  @override
  String get buildLabel => 'Сборка';

  @override
  String get dataFiles => 'Файлы данных';

  @override
  String get stepByStep => 'Пошаговые инструкции';

  @override
  String get optionsHint =>
      'Прочитаны из самого движка. Изменённые значения хранятся в реестре: BoardCraft и другие программы, читающие его, запускают движок с ними. Вариант и сеть каждой игры задаются за вас.';

  @override
  String get optionsSaved => 'Параметры сохранены в реестре';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'Сохранить: вернуть по умолчанию' : 'Сохранить изменения: $n';

  @override
  String get unsavedTitle => 'Выйти без сохранения?';

  @override
  String get unsavedBody => 'Сделанные здесь изменения пропадут.';

  @override
  String get discard => 'Отбросить';

  @override
  String get keepEditing => 'Продолжить';

  @override
  String get readAgain => 'Перечитать параметры';

  @override
  String get resetAll => 'Всё по умолчанию';

  @override
  String get resetOption => 'По умолчанию';

  @override
  String get searchOptions => 'Поиск параметров';

  @override
  String get noOptions => 'У этого движка нет параметров.';

  @override
  String get commonOptions => 'Самые нужные';

  @override
  String allOptions(int n) => 'Остальные ($n)';

  @override
  String get defaultLabel => 'по умолчанию';

  @override
  String get empty => 'пусто';

  @override
  String get consoleIntro =>
      'Запустите движок и говорите с ним на его протоколе.';

  @override
  String consoleStarted(String name) => '$name запущен';

  @override
  String get copyLog => 'Копировать всё';

  @override
  String get clear => 'Очистить';

  @override
  String get chooseEngine => 'Выберите движок';

  @override
  String get consoleIdle => 'не запущен';

  @override
  String get hideInfo => 'Скрыть info';

  @override
  String get typeCommand => 'Введите команду';

  @override
  String get startFirst => 'Сначала запустите движок';

  @override
  String get consoleEmpty =>
      'Нажмите «Анализ» для готового старта или «Запустить» и вводите команды сами. Ваши строки золотые, ответы движка серые.';

  @override
  String get consoleNoEngine =>
      'Движков пока нет. Установите движок на странице «Движки» и возвращайтесь поговорить с ним.';

  @override
  String get analyse => 'Анализ';

  @override
  String get askMove => 'Попросить ход';

  @override
  String get depthLabel => 'Глубина';

  @override
  String get speedLabel => 'Скорость';

  @override
  String get nodesLabel => 'Узлы';

  @override
  String get timeLabel => 'Время';

  @override
  String bestMove(String m) => 'Лучший ход: $m';

  @override
  String get appsIntro =>
      'Каждый движок здесь работает и в других программах. Откройте приложение, чтобы увидеть точные шаги; программу и аргументы можно сразу скопировать.';

  @override
  String get thisEngine => 'Этот движок';

  @override
  String get assistant => 'Помощник';

  @override
  String get assistantTitle => 'Использовать движок в другой программе';

  @override
  String get assistantSub =>
      'Arena, Cute Chess, DroidFish, Sabaki… шаг за шагом';

  @override
  String get assistantIntro =>
      'Выберите программу, в которой вы играете или анализируете, и один из своих движков: вы получите точные шаги для этой программы, с путём и аргументами движка для копирования.';

  @override
  String get assistantWhichApp => 'Какая программа?';

  @override
  String get assistantWhichEngine => 'Какой движок?';

  @override
  String assistantDoThis(String app) => 'В $app сделайте так';

  @override
  String get assistantAllApps => 'Показать и программы для других устройств';

  @override
  String get assistantThisDevice => 'Только программы для этого устройства';

  @override
  String assistantNoEngine(String app) =>
      'Ни один из установленных движков пока не играет в $app. Установите на странице «Движки» тот, что играет в эту игру.';

  @override
  String get assistantAndroidNote =>
      'На Android другое приложение не может само запустить программу этого приложения: держите сервер движков включённым (Настройки, Сервер) и подключайтесь к нему, или используйте импорт движков того приложения, если он есть.';

  @override
  String get compareEngines => 'Сравнить движки';

  @override
  String get compareSub => 'Эло, разница и ожидаемый счёт';

  @override
  String get compareTitle => 'Насколько силён каждый движок?';

  @override
  String get compareIntro =>
      'Нажмите на движок, чтобы сравнить с ним остальные: разница Эло и ожидаемый счёт в матче.';

  @override
  String get ratingsChess => 'Шахматы (CCRL)';

  @override
  String get ratingsOwn => 'Движки BoardCraft';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 мин + 1 с), лучшая версия каждого движка, 5 декабря 2026. Здесь движки могут быть других версий.';

  @override
  String get ratingsOwnSource =>
      'Измерено BoardCraft: каждая версия против предыдущей, первая измеренная версия = 1500. Нельзя сравнивать с шахматным списком.';

  @override
  String get ratingsNotes =>
      'Рейтинги на многих ядрах; на телефоне каждый движок слабее примерно на одну и ту же величину. Leela Chess Zero в списке — с видеокартой и большой сетью: здесь он работает на процессоре с маленькой сетью и намного слабее. Maia играет как человек своего рейтинга (1100, 1500, 1900) и в этот список не входит.';

  @override
  String compareHow(String name) =>
      'По сравнению с $name: + сильнее, − слабее; процент — ожидаемый счёт против него.';

  @override
  String get reference => 'эталон';

  @override
  String get ratingGpu => '(видеокарта)';

  @override
  String get learnIntro =>
      'Как думают движки и как программы с ними говорят — от первой идеи до управления движком своими руками.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'Первые шаги',
    2 => 'Каждый день',
    _ => 'Глубже',
  };

  @override
  String get learnPractice => 'На практике';

  @override
  String get learnAppsSub => 'Пошаговые инструкции для 18 программ';

  @override
  String get learnConsoleSub => 'Вводите команды из уроков сами';

  @override
  String get startHere => 'Начните здесь';

  @override
  String get continueLearning => 'Следующий урок';

  @override
  String lessonsDone(int done, int all) => 'Прочитано уроков: $done из $all';

  @override
  String minutes(int n) => '$n мин';

  @override
  String nextLesson(String title) => 'Далее: $title';

  @override
  String get allLessonsDone => 'Это был последний урок';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get languageLabel => 'Язык';

  @override
  String get systemLanguage => 'Системный';

  @override
  String get accentLabel => 'Цвет акцента';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'Изумруд',
    'ocean' => 'Океан',
    'violet' => 'Фиалка',
    'coral' => 'Коралл',
    'slate' => 'Сланец',
    'rose' => 'Розовый',
    'teal' => 'Бирюзовый',
    'amber' => 'Янтарный',
    _ => 'Латунь',
  };

  @override
  String get engineServer => 'Сервер движков';

  @override
  String get serverIdleNote =>
      'После остановки BoardCraft запустит его снова, как только понадобится движок.';

  @override
  String get customPort => 'Свой порт';

  @override
  String get customPortNote =>
      'Выключено: порт по умолчанию 47811. Если измените его, укажите тот же порт в BoardCraft (Настройки, Движки).';

  @override
  String get portLabel => 'Порт';

  @override
  String get portInvalid => 'От 1024 до 65535';

  @override
  String get apply => 'Применить';

  @override
  String get ownEngines => 'Свои движки';

  @override
  String get ownEnginesHint =>
      'Можно добавить любую программу-движок с этого компьютера: она попадёт в реестр, и BoardCraft и консоль тоже смогут её использовать.';

  @override
  String get ownEnginesAndroid =>
      'На Android работают только движки, скачанные этим приложением; добавлять свои можно в Windows, Linux и macOS.';

  @override
  String get addEngine => 'Добавить движок';

  @override
  String get nameLabel => 'Название';

  @override
  String get protocolLabel => 'Протокол';

  @override
  String get useElsewhere => 'Использовать в других программах';

  @override
  String get useElsewhereDesktop =>
      'Выберите запускатель ниже как программу движка в любой оболочке (Arena, Cute Chess, Sabaki, BanksiaGUI...). Его путь не меняется при обновлении движка, и он запускает движок с его папкой и аргументами.';

  @override
  String get useElsewhereAndroid =>
      'Другие приложения обращаются к движку через сервер движков: подключитесь к адресу ниже и отправьте команду; дальше соединение говорит прямо с движком.';

  @override
  String get launcher => 'Запускатель';

  @override
  String get noConnection => 'нет подключения к интернету (четыре попытки)';

  @override
  String get secureFailed =>
      'не удалось установить защищённое соединение (проверьте дату и время)';

  @override
  String get fileMissing =>
      'файла пока нет на сервере (попробуйте «Обновить» позже)';

  @override
  String diskProblem(String why) => 'не удалось записать на диск: $why';

  @override
  String get serverAddress => 'Адрес';

  @override
  String get serverCommand => 'Команда';

  @override
  String get launchersTitle => 'Запускатели для других программ';

  @override
  String get launchersBody =>
      'Небольшой запускатель для каждого установленного движка в одной папке, с путём, который никогда не меняется.';

  @override
  String get launcherFolder => 'Папка запускателей';

  @override
  String get textSize => 'Размер текста';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'Мелкий',
    'large' => 'Крупный',
    'larger' => 'Ещё крупнее',
    _ => 'Обычный',
  };

  @override
  String get densityLabel => 'Плотность';

  @override
  String densityName(String id) => id == 'compact' ? 'Плотная' : 'Свободная';

  @override
  String get behaviour => 'Поведение';

  @override
  String get catalogAtStart => 'Загружать каталог при запуске';

  @override
  String get catalogAtStartSub =>
      'Выключено: используется прошлая копия, пока вы не нажмёте «Обновить».';

  @override
  String get showClosed => 'Показывать движки с закрытым кодом';

  @override
  String get showClosedSub =>
      'Бесплатные движки, загружаемые с сайтов их авторов.';

  @override
  String get engineDefaults => 'Настройки движков по умолчанию';

  @override
  String get engineDefaultsSub =>
      'Каждый движок с такой опцией получает эти значения, если вы не задали ему своё на странице опций.';

  @override
  String get threadsLabel => 'Потоки';

  @override
  String get hashLabel => 'Хеш (МБ)';

  @override
  String get engineOwnDefault => 'Значение движка';

  @override
  String deviceCores(int n) => 'Это устройство: $n логических ядер';

  @override
  String get consoleLabel => 'Консоль';

  @override
  String get consoleFontLabel => 'Размер текста';

  @override
  String get consoleTimesLabel => 'Время перед каждой строкой';

  @override
  String get resetSettings => 'Сбросить все настройки';

  @override
  String get resetSettingsSub =>
      'Внешний вид, поведение, значения движков и консоль возвращаются к исходным (язык и уроки сохраняются).';

  @override
  String get resetDone => 'Настройки сброшены';

  @override
  String get gamesLabel => 'Игры';

  @override
  String get optionalLabel => 'необязательно';

  @override
  String get noSuchFile => 'По этому пути нет файла.';

  @override
  String get storage => 'Хранилище';

  @override
  String get appFolder => 'Папка приложения';

  @override
  String get usedSpace => 'Место, занятое движками';

  @override
  String get registryNote =>
      'Список, который читает BoardCraft; нажмите, чтобы скопировать путь';

  @override
  String get catalogue => 'Каталог';

  @override
  String catalogueVersion(int v, int n) => 'Версия $v · движков: $n';

  @override
  String get about => 'О приложении';

  @override
  String get aboutBody =>
      'Скачивает, проверяет и обновляет движки для шахмат, сёги, сянци, го, шатранджа и мангалы и запускает их для BoardCraft и любых других программ. Свободное ПО под GPL.';

  @override
  String get navDatabases => 'Базы';

  @override
  String dbTotal(String n) => 'Партий в ваших базах: $n';

  @override
  String dbGames(String n) => 'Партий: $n';

  @override
  String get dbImport => 'Импорт партий';

  @override
  String get dbNew => 'Новая';

  @override
  String get dbNewTitle => 'Новая база';

  @override
  String get dbNewHint =>
      'Сначала она пуста: импортируйте файлы или сыграйте вариант в дереве дебютов и сохраните его как партию.';

  @override
  String get dbCreate => 'Создать';

  @override
  String get dbGame => 'Игра';

  @override
  String get dbGameAuto => 'Определить по файлу';

  @override
  String get dbSkipDoubles => 'Пропускать уже имеющиеся партии';

  @override
  String get dbMissing =>
      'В этой сборке приложения нет программы баз данных (bc-db).';

  @override
  String get dbRetry => 'Повторить';

  @override
  String get dbEmptyTitle => 'Ваши партии на любых досках';

  @override
  String get dbEmptyBody =>
      'Импортируйте файлы PGN, PDN, SGF, KIF или CSA либо добавьте одну из готовых баз ниже.';

  @override
  String get dbExamples => 'Готовые базы';

  @override
  String get dbExamplesSub =>
      'Партии наших движков между собой, входят в приложение. Нажмите на доску, чтобы добавить.';

  @override
  String dbExampleTitle(String game) => '$game: партии движков';

  @override
  String get dbAddAll => 'Добавить все';

  @override
  String get chooseGame => 'Выбрать игру';

  @override
  String get serverIdle => 'Останавливается сам';

  @override
  String get serverIdleSub => 'Если столько времени не работал ни один движок.';

  @override
  String get never => 'Никогда';

  @override
  String get dbDownload => 'Скачать партии';

  @override
  String get dbDownloadSub => 'С сайтов с ясной лицензией, сразу в базу.';

  @override
  String get dbNoFiles =>
      'На странице нет файлов. Откройте сайт и импортируйте файл сами.';

  @override
  String get openSite => 'Открыть сайт';

  @override
  String get positionHint => 'FEN, SFEN или код позиции';

  @override
  String get positionSet => 'Задать';

  @override
  String get positionBad => 'Это не позиция этой игры.';

  @override
  String get positionStart => 'Начальная позиция';

  @override
  String get positionCopy => 'Скопировать позицию';

  @override
  String get positionPlay => 'Сделать этот ход';

  @override
  String dbDownloading(String name) => 'Загрузка: $name';

  @override
  String dbBigFile(String size) =>
      'Размер файла: $size. Загрузка и импорт займут время.';

  @override
  String dbReading(String name) => 'Чтение в «$name»';

  @override
  String dbReadSoFar(String n, String rate) =>
      'Прочитано партий: $n, в секунду: $rate';

  @override
  String dbAdded(String n) => 'Добавлено партий: $n.';

  @override
  String dbDoublesLeft(String n) => 'Уже было: $n.';

  @override
  String dbOtherGame(String n) => 'Из другой игры: $n.';

  @override
  String dbRefused(String n) => 'Не удалось прочитать: $n';

  @override
  String get dbOk => 'ОК';

  @override
  String get dbSave => 'Сохранить';

  @override
  String get dbDelete => 'Удалить';

  @override
  String get dbTabGames => 'Партии';

  @override
  String get dbTabTree => 'Дерево дебютов';

  @override
  String get dbTabStats => 'Статистика';

  @override
  String get dbTabPlayers => 'Игроки';

  @override
  String get dbImportMore => 'Импортировать ещё';

  @override
  String get dbExport => 'Экспорт партий';

  @override
  String get dbExportFiltered => 'Экспорт найденных партий';

  @override
  String dbSaved(String n, String path) => 'Сохранено партий: $n, файл $path';

  @override
  String get dbBackup => 'Резервная копия';

  @override
  String dbBackedUp(String path) => 'Копия сохранена: $path';

  @override
  String get dbRename => 'Переименовать';

  @override
  String get dbFindDoubles => 'Найти повторы';

  @override
  String get dbNoDoubles => 'Повторов нет.';

  @override
  String dbDoublesFound(String n) => 'Найдено повторов: $n';

  @override
  String get dbDoublesBody =>
      'Останется самая полная запись каждой партии, остальные попадут в корзину.';

  @override
  String get dbCheck => 'Проверить базу';

  @override
  String get dbHealthy => 'Всё в порядке.';

  @override
  String get dbMended => 'Найденные ошибки исправлены.';

  @override
  String get dbTrash => 'Корзина';

  @override
  String get dbTrashEmpty => 'Корзина пуста.';

  @override
  String get dbRestore => 'Вернуть';

  @override
  String get dbRestoreAll => 'Вернуть все';

  @override
  String get dbEmptyTrash => 'Очистить корзину';

  @override
  String get dbEmptyTrashBody => 'После этого вернуть партии будет нельзя.';

  @override
  String get dbDeleteDatabase => 'Удалить базу';

  @override
  String dbRemoveTitle(String title) => 'Удалить «$title»?';

  @override
  String dbRemoveBody(String n) =>
      'Партии ($n) будут удалены навсегда. Если они могут понадобиться, сначала сделайте копию.';

  @override
  String get dbSearchHint => 'Игрок, турнир, дебют, год';

  @override
  String get dbSearchPlayer => 'Поиск игроков';

  @override
  String get dbFilters => 'Фильтры';

  @override
  String get dbSort => 'Сортировка';

  @override
  String get dbSortDate => 'Дата';

  @override
  String get dbSortElo => 'Рейтинг';

  @override
  String get dbSortPlayer => 'Игрок';

  @override
  String get dbSortEvent => 'Турнир';

  @override
  String get dbSortOpening => 'Дебют';

  @override
  String get dbSortLength => 'Длина';

  @override
  String get dbSortAdded => 'Добавление';

  @override
  String dbWithPosition(String line) => 'С позицией после $line';

  @override
  String get dbNoGames => 'Подходящих партий нет.';

  @override
  String get dbNoPlayers => 'Игроков с таким именем нет.';

  @override
  String dbMoves(int n) => 'ходов: $n';

  @override
  String get dbNoted => 'с примечаниями';

  @override
  String get dbPlayer => 'Игрок';

  @override
  String get dbAgainst => 'Соперник';

  @override
  String dbSideWins(String side) => 'Победа: $side';

  @override
  String get dbDraw => 'Ничья';

  @override
  String get dbFrom => 'С года';

  @override
  String get dbTo => 'По год';

  @override
  String get dbMinElo => 'Рейтинг от';

  @override
  String get dbBothPlayers => 'Оба игрока';

  @override
  String get dbEvent => 'Турнир';

  @override
  String get dbOpening => 'Дебют';

  @override
  String get dbDate => 'Дата';

  @override
  String get dbRulesLabel => 'Правила';

  @override
  String get dbOnlyNoted => 'Только партии с примечаниями';

  @override
  String get dbShowGames => 'Показать партии';

  @override
  String dbToMove(String side) => 'Ход: $side';

  @override
  String get dbFirstPosition => 'Начальная позиция';

  @override
  String get dbLastPosition => 'Последняя позиция';

  @override
  String get dbBack => 'На ход назад';

  @override
  String get dbForward => 'На ход вперёд';

  @override
  String get dbNoneFromHere =>
      'Отсюда партии не продолжались. Сделайте ход на доске или вернитесь назад.';

  @override
  String dbMoreMoves(int n) => 'и ещё ходов: $n';

  @override
  String dbGamesHere(String n) => 'Показать партии ($n)';

  @override
  String get dbKeepLine => 'Сохранить как партию';

  @override
  String dbGameAdded(String id) => 'Сохранено как партия $id';

  @override
  String get dbWhichMove => 'Какой ход?';

  @override
  String get dbIndexNote =>
      'В такой большой базе дерево охватывает первые 30 полуходов каждой партии.';

  @override
  String dbMenToPlace(int n) => 'Осталось поставить: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'Средняя длина ходов: $avg, самая короткая $min, самая длинная $max.';

  @override
  String get dbOpenings => 'Дебюты';

  @override
  String get dbYears => 'Годы';

  @override
  String get dbRatings => 'Рейтинги';

  @override
  String get dbEvents => 'Турниры';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      'Партий: $n, побед $won, ничьих $drew, поражений $lost';

  @override
  String get dbRenamePlayer => 'Исправить имя';

  @override
  String get dbCopyRecord => 'Копировать запись';

  @override
  String get dbEdit => 'Изменить';

  @override
  String get dbInTrash => 'Перемещено в корзину.';

  @override
  String get dbNotes => 'Примечания';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'Белые',
    'Black' => 'Чёрные',
    'Red' => 'Красные',
    'Attackers' => 'Атакующие',
    'Defenders' => 'Защитники',
    'Geese' => 'Гуси',
    'Fox' => 'Лиса',
    'First' => 'Первый игрок',
    'Second' => 'Второй игрок',
    _ => side,
  };
}
