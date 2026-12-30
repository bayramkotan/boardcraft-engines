// Made by tool/gen_strings.py from tool/i18n/zh.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SZh extends S {
  const SZh() : super('zh');

  @override
  String get subtitle => 'BoardCraft 的引擎。安装一个,BoardCraft 会自动找到它。';

  @override
  String get all => '全部';

  @override
  String game(String id) => switch (id) {
    'chess' => '国际象棋',
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => '土耳其跳棋',
    'intl-draughts' => '国际跳棋',
    'checkers' => 'Checkers',
    'shatranj' => '沙特兰兹',
    'mangala' => 'Mangala',
    'morris' => '九子棋',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => '狐狸与鹅',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => '安装';

  @override
  String get remove => '移除';

  @override
  String get update => '更新';

  @override
  String get updateReady => '有更新';

  @override
  String get test => '测试';

  @override
  String get installed => '已安装';

  @override
  String get canInstall => '可安装';

  @override
  String get openConsole => '在控制台中打开';

  @override
  String get strength => '强度';

  @override
  String get licenceLabel => '许可证';

  @override
  String get sizeLabel => '大小';

  @override
  String get useAnEngine => '在其他程序中使用';

  @override
  String get pickEngine => '选择一个引擎以查看其页面。';

  @override
  String sinceFirst(int d) => '自首个版本以来 +$d Elo';

  @override
  String get notForDevice => '没有适用于此设备的版本';

  @override
  String get downloading => '正在下载';

  @override
  String answered(String name) => '已回应:$name';

  @override
  String failed(String why) => '失败:$why';

  @override
  String get serverOn => '引擎服务器正在运行';

  @override
  String get serverOff => '引擎服务器已停止';

  @override
  String get oldAppTitle => '旧版 BoardCraft Engines 仍然存在';

  @override
  String get oldAppBody => '它的服务器会妨碍本应用。请将其卸载，并在这里重新下载引擎。';

  @override
  String get serverAsk => '启动引擎服务器?';

  @override
  String get serverAskBody => 'BoardCraft 需要它来使用这里安装的引擎对弈。在你停止之前,它会带着通知在后台运行。';

  @override
  String get rememberChoice => '记住我的选择';

  @override
  String get no => '否';

  @override
  String get start => '启动';

  @override
  String get stop => '停止';

  @override
  String get atOpening => '打开时';

  @override
  String choiceName(String c) => switch (c) {
    'start' => '启动',
    'off' => '不启动',
    _ => '询问',
  };

  @override
  String get serverHint => 'BoardCraft 通过此服务器与已安装的引擎对弈。';

  @override
  String get desktopHint => '本机的 BoardCraft 从这里读取已安装的引擎:';

  @override
  String get source => '源代码';

  @override
  String get homepage => '网站';

  @override
  String get engineSites => '引擎网站';

  @override
  String get engineSitesSub => '作者、网站和源代码';

  @override
  String get engineSitesNote => '每个引擎都凝聚着作者多年的心血。访问网站或在 GitHub 上点一颗星，就是一份感谢。';

  @override
  String get forManyGames => '适用于多种棋类';

  @override
  String get refresh => '刷新目录';

  @override
  String engineCount(int n, int inst) => '已安装 $inst / $n 个引擎';

  @override
  String get openSource => '开源';

  @override
  String get freeware => '免费,闭源';

  @override
  String get confirmRemove => '移除此引擎?';

  @override
  String get cancel => '取消';

  @override
  String get search => '搜索引擎';

  @override
  String get ai => 'AI / 神经网络';

  @override
  String get connect => '连接';

  @override
  String get connectTitle => '连接';

  @override
  String get connectSub => '如何启动,以及界面如何与它通信';

  @override
  String get connectHow => '工作原理';

  @override
  String connectStep1(String f) => '引擎是没有窗口的程序。界面启动它,并向它的输入逐行写入 $f 命令。';

  @override
  String get connectStep2 => '引擎在输出中回答:名称、选项,然后是分析和所选着法。';

  @override
  String get connectStep3 => '在第一次搜索前,界面会设置下面的选项;没有它们,引擎可能下错棋种或找不到网络。';

  @override
  String connectStep4(String f) => '任何支持 $f 的界面都能使用它:指定程序并选择 $f。';

  @override
  String get connectStart => '启动它';

  @override
  String get connectProgram => '程序';

  @override
  String get connectCommand => '命令行(可在终端中试用)';

  @override
  String get connectArgs => '这些参数是命令的一部分:也请填到界面的“参数”栏中。';

  @override
  String get connectInstallFirst => '请先安装引擎;程序会出现在此路径。';

  @override
  String get connectOptions => '需要设置的选项';

  @override
  String get connectAndroid =>
      'Android 只允许本应用运行它下载的程序,所以由它的引擎服务器来运行:在此设备上连接 127.0.0.1:$hostPort 并发送“run <id>”;收到“ok”后,这个连接就是引擎。';

  @override
  String get connectAndroidShell => '在 Termux 中,服务器已启动时';

  @override
  String get connectAndroidApps =>
      'Android 界面也可以通过套接字做同样的事(“list”以 JSON 返回所有已安装的引擎)。BoardCraft 正是这样做的。';

  @override
  String get connectMacos => '暂无 macOS 版本。引擎可从源代码用 make 和 C/C++ 编译器构建:';

  @override
  String connectSession(String f) => '第一次 $f 会话';

  @override
  String get connectOtherGuis => '在其他界面中';

  @override
  String connectGuiHow(String f) =>
      '在界面的引擎管理中:添加新引擎,选择上面的程序,协议选 $f,如有参数和选项一并添加。点按名称可复制其地址。';

  @override
  String get connectNoGui => '目前还没有其他界面能用引擎下播棋。协议是纯文本(见上):一个简短脚本即可驱动它。';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft 不需要这些:它会自动找到已安装的引擎(电脑上是 registry.json,Android 上是引擎服务器)并列在引擎选择中。';

  @override
  String get copy => '复制';

  @override
  String get copied => '已复制';

  @override
  String get checksumFailed => '下载已损坏(校验和不符);未安装。';

  @override
  String get benchTitle => '速度测试';

  @override
  String get benchRunning => '正在进行速度测试…';

  @override
  String get benchNone => '此引擎没有速度测试。';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return '速度:每秒 $v 个节点';
  }

  @override
  String get openFolder => '打开文件夹';

  @override
  String get themeLabel => '主题';

  @override
  String themeName(String t) => switch (t) {
    'dark' => '深色',
    'light' => '浅色',
    'black' => '纯黑',
    _ => '跟随系统',
  };

  @override
  String get navEngines => '引擎';

  @override
  String get navConsole => '控制台';

  @override
  String get navLearn => '学习';

  @override
  String get navSettings => '设置';

  @override
  String get nothingFound => '没有匹配的引擎。';

  @override
  String updatesWaiting(int n) => n == 1 ? '1 个引擎有更新' : '$n 个引擎有更新';

  @override
  String get updateAll => '全部更新';

  @override
  String get ownEngine => '从本机添加';

  @override
  String get confirmRemoveOwn => '从列表中移除?程序本身仍保留在原处。';

  @override
  String get notInstalled => '未安装';

  @override
  String get tools => '工具';

  @override
  String get options => '选项';

  @override
  String get optionsSub => '引擎的全部设置';

  @override
  String optionsChanged(int n) => '有 $n 项不同于默认值';

  @override
  String get noOptionsShort => '此协议没有选项';

  @override
  String get consoleSub => '和它对话,看它思考';

  @override
  String get otherApps => '其他应用';

  @override
  String get otherAppsSub => 'Arena、Cute Chess、Sabaki 等';

  @override
  String get details => '详情';

  @override
  String get arguments => '参数';

  @override
  String get authorLabel => '作者';

  @override
  String get buildLabel => '构建';

  @override
  String get dataFiles => '数据文件';

  @override
  String get stepByStep => '分步指南';

  @override
  String get optionsHint =>
      '直接从引擎读取。修改的值保存在注册表中:BoardCraft 及其他读取它的程序会用这些值启动引擎。每种棋的变体和网络会为你自动设置。';

  @override
  String get optionsSaved => '选项已保存到注册表';

  @override
  String saveOptions(int n) => n == 0 ? '保存:恢复默认值' : '保存 $n 项更改';

  @override
  String get unsavedTitle => '不保存就离开?';

  @override
  String get unsavedBody => '这里所做的更改将丢失。';

  @override
  String get discard => '放弃';

  @override
  String get keepEditing => '继续编辑';

  @override
  String get readAgain => '重新读取选项';

  @override
  String get resetAll => '全部恢复默认';

  @override
  String get resetOption => '恢复默认';

  @override
  String get searchOptions => '搜索选项';

  @override
  String get noOptions => '此引擎没有任何选项。';

  @override
  String get commonOptions => '最常用';

  @override
  String allOptions(int n) => '其他全部($n)';

  @override
  String get defaultLabel => '默认';

  @override
  String get empty => '空';

  @override
  String get consoleIntro => '启动一个引擎,用它自己的协议与它对话。';

  @override
  String consoleStarted(String name) => '$name 已启动';

  @override
  String get copyLog => '全部复制';

  @override
  String get clear => '清空';

  @override
  String get chooseEngine => '选择引擎';

  @override
  String get consoleIdle => '未运行';

  @override
  String get hideInfo => '隐藏 info';

  @override
  String get typeCommand => '输入命令';

  @override
  String get startFirst => '请先启动引擎';

  @override
  String get consoleEmpty => '点“分析”使用现成的开局,或点“启动”自己输入命令。你发送的行为金色,引擎的回答为灰色。';

  @override
  String get consoleNoEngine => '还没有安装引擎。请在“引擎”页安装一个,再回来和它对话。';

  @override
  String get analyse => '分析';

  @override
  String get askMove => '请求着法';

  @override
  String get depthLabel => '深度';

  @override
  String get speedLabel => '速度';

  @override
  String get nodesLabel => '节点';

  @override
  String get timeLabel => '时间';

  @override
  String bestMove(String m) => '最佳着法:$m';

  @override
  String get appsIntro => '这里的每个引擎也能在其他程序中使用。打开一个应用查看确切步骤;程序及其参数可直接复制。';

  @override
  String get thisEngine => '此引擎';

  @override
  String get assistant => '助手';

  @override
  String get assistantTitle => '在其他程序中使用引擎';

  @override
  String get assistantSub => 'Arena、Cute Chess、DroidFish、Sabaki… 逐步说明';

  @override
  String get assistantIntro => '选择你对弈或分析用的程序和一个引擎：会显示该程序的具体步骤，并附上可复制的引擎路径和参数。';

  @override
  String get assistantWhichApp => '哪个程序？';

  @override
  String get assistantWhichEngine => '哪个引擎？';

  @override
  String assistantDoThis(String app) => '在 $app 中这样做';

  @override
  String get assistantAllApps => '也显示其他设备的程序';

  @override
  String get assistantThisDevice => '只显示此设备的程序';

  @override
  String assistantNoEngine(String app) =>
      '你安装的引擎中还没有可用于 $app 的。请在引擎页面安装一个下该棋的引擎。';

  @override
  String get assistantAndroidNote =>
      '在 Android 上，其他应用不能自行启动本应用的程序：请保持引擎服务器开启（设置，服务器）并连接它，或使用该应用自带的引擎导入功能（如有）。';

  @override
  String get compareEngines => '比较引擎';

  @override
  String get compareSub => 'Elo、差距和预期得分';

  @override
  String get compareTitle => '每个引擎有多强？';

  @override
  String get compareIntro => '点按一个引擎，把其他引擎与它比较：Elo 差距和对局中的预期得分。';

  @override
  String get ratingsChess => '国际象棋 (CCRL)';

  @override
  String get ratingsOwn => 'BoardCraft 引擎';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz（2 分 + 1 秒），每个引擎的最佳版本，2026 年 12 月 5 日。这里的引擎可能是其他版本。';

  @override
  String get ratingsOwnSource =>
      '由 BoardCraft 测量：每个版本对上一版本，第一个测量的版本 = 1500。不能与国际象棋列表比较。';

  @override
  String get ratingsNotes =>
      '等级分基于多核；在手机上每个引擎都会弱一些，幅度大致相同。Leela Chess Zero 在列表中使用显卡和大网络：在这里它用处理器和小网络运行，弱得多。Maia 像相应等级分的人类一样下棋（1100、1500、1900），不在此列表中。';

  @override
  String compareHow(String name) => '与 $name 比较：+ 更强，− 更弱；百分比是对它的预期得分。';

  @override
  String get reference => '基准';

  @override
  String get ratingGpu => '（显卡）';

  @override
  String get learnIntro => '引擎如何思考,程序如何与它们对话——从最初的概念到亲手驱动一个引擎。';

  @override
  String learnLevel(int level) => switch (level) {
    1 => '入门',
    2 => '日常使用',
    _ => '深入',
  };

  @override
  String get learnPractice => '动手实践';

  @override
  String get learnAppsSub => '18 个程序的分步指南';

  @override
  String get learnConsoleSub => '亲手输入课程中的命令';

  @override
  String get startHere => '从这里开始';

  @override
  String get continueLearning => '下一课';

  @override
  String lessonsDone(int done, int all) => '已读 $done / $all 课';

  @override
  String minutes(int n) => '$n 分钟';

  @override
  String nextLesson(String title) => '下一课:$title';

  @override
  String get allLessonsDone => '这是最后一课';

  @override
  String get appearance => '外观';

  @override
  String get languageLabel => '语言';

  @override
  String get systemLanguage => '跟随系统';

  @override
  String get accentLabel => '强调色';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => '翡翠',
    'ocean' => '海洋',
    'violet' => '紫罗兰',
    'coral' => '珊瑚',
    'slate' => '石板',
    'rose' => '玫瑰',
    'teal' => '青绿',
    'amber' => '琥珀',
    _ => '黄铜',
  };

  @override
  String get engineServer => '引擎服务器';

  @override
  String get serverIdleNote => '停止后，BoardCraft 需要引擎时会重新启动它。';

  @override
  String get customPort => '自定义端口';

  @override
  String get customPortNote =>
      '关闭：使用默认端口 47811。若更改，请在 BoardCraft 中设置相同端口（设置，引擎）。';

  @override
  String get portLabel => '端口';

  @override
  String get portInvalid => '1024 到 65535';

  @override
  String get apply => '应用';

  @override
  String get ownEngines => '你自己的引擎';

  @override
  String get ownEnginesHint => '可以添加本机上的任何引擎程序:它会进入注册表,BoardCraft 和控制台也能使用。';

  @override
  String get ownEnginesAndroid =>
      '在 Android 上只能运行本应用下载的引擎;添加自己的引擎可在 Windows、Linux 和 macOS 上进行。';

  @override
  String get addEngine => '添加引擎';

  @override
  String get nameLabel => '名称';

  @override
  String get protocolLabel => '协议';

  @override
  String get useElsewhere => '在其他程序中使用';

  @override
  String get useElsewhereDesktop =>
      '在任意界面（Arena、Cute Chess、Sabaki、BanksiaGUI 等）中选择下面的启动器作为引擎程序。引擎更新后路径不变，并会以引擎自己的文件夹和参数启动它。';

  @override
  String get useElsewhereAndroid =>
      '其他应用通过引擎服务器连接引擎：连接下面的地址并发送命令，之后该连接就直接与引擎通信。';

  @override
  String get launcher => '启动器';

  @override
  String get noConnection => '没有网络连接（已尝试四次）';

  @override
  String get secureFailed => '无法建立安全连接（请检查日期和时间）';

  @override
  String get fileMissing => '服务器上还没有该文件（稍后再试“刷新”）';

  @override
  String diskProblem(String why) => '无法写入磁盘：$why';

  @override
  String get serverAddress => '地址';

  @override
  String get serverCommand => '命令';

  @override
  String get launchersTitle => '供其他程序使用的启动器';

  @override
  String get launchersBody => '为每个已安装的引擎在同一个文件夹里生成一个小启动器，路径永不改变。';

  @override
  String get launcherFolder => '启动器文件夹';

  @override
  String get textSize => '文字大小';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => '小',
    'large' => '大',
    'larger' => '更大',
    _ => '标准',
  };

  @override
  String get densityLabel => '密度';

  @override
  String densityName(String id) => id == 'compact' ? '紧凑' : '舒适';

  @override
  String get behaviour => '行为';

  @override
  String get catalogAtStart => '启动时获取目录';

  @override
  String get catalogAtStartSub => '关闭：在点“刷新”之前使用上次的副本。';

  @override
  String get showClosed => '显示闭源引擎';

  @override
  String get showClosedSub => '从作者网站下载的免费引擎。';

  @override
  String get engineDefaults => '引擎默认值';

  @override
  String get engineDefaultsSub => '所有具有该选项的引擎都会使用这些值，除非您在其选项页中单独设置。';

  @override
  String get threadsLabel => '线程';

  @override
  String get hashLabel => '哈希 (MB)';

  @override
  String get engineOwnDefault => '引擎默认';

  @override
  String deviceCores(int n) => '本设备：$n 个逻辑核心';

  @override
  String get consoleLabel => '控制台';

  @override
  String get consoleFontLabel => '文字大小';

  @override
  String get consoleTimesLabel => '每行前显示时间';

  @override
  String get resetSettings => '重置所有设置';

  @override
  String get resetSettingsSub => '外观、行为、引擎默认值和控制台恢复默认（语言和课程保留）。';

  @override
  String get resetDone => '设置已重置';

  @override
  String get gamesLabel => '棋类';

  @override
  String get optionalLabel => '可选';

  @override
  String get noSuchFile => '此路径下没有文件。';

  @override
  String get storage => '存储';

  @override
  String get appFolder => '应用文件夹';

  @override
  String get usedSpace => '引擎占用的空间';

  @override
  String get registryNote => 'BoardCraft 读取的列表;点按复制其路径';

  @override
  String get catalogue => '目录';

  @override
  String catalogueVersion(int v, int n) => '版本 $v · $n 个引擎';

  @override
  String get about => '关于';

  @override
  String get aboutBody =>
      '下载、测试并更新国际象棋、将棋、象棋、围棋、沙特兰兹和曼卡拉的引擎,并为 BoardCraft 及任何其他程序运行它们。GPL 自由软件。';

  @override
  String get navDatabases => '数据库';

  @override
  String dbTotal(String n) => '数据库中共有 $n 局棋';

  @override
  String dbGames(String n) => '$n 局';

  @override
  String get dbImport => '导入棋谱';

  @override
  String get dbNew => '新建';

  @override
  String get dbNewTitle => '新建数据库';

  @override
  String get dbNewHint => '新数据库是空的：可以导入文件，或在开局树上走出一条变化并存为一局棋。';

  @override
  String get dbCreate => '创建';

  @override
  String get dbGame => '棋种';

  @override
  String get dbGameAuto => '根据文件判断';

  @override
  String get dbSkipDoubles => '跳过已有的棋局';

  @override
  String get dbMissing => '此版本的应用中没有数据库程序（bc-db）。';

  @override
  String get dbRetry => '重试';

  @override
  String get dbEmptyTitle => '每一种棋盘上的棋局';

  @override
  String get dbEmptyBody => '导入 PGN、PDN、SGF、KIF 或 CSA 文件，或添加下面的现成数据库。';

  @override
  String get dbExamples => '现成数据库';

  @override
  String get dbExamplesSub => '随应用附带的我们引擎的自对弈棋局。点按棋盘即可添加。';

  @override
  String dbExampleTitle(String game) => '$game：引擎对局';

  @override
  String get dbAddAll => '全部添加';

  @override
  String get chooseGame => '选择棋种';

  @override
  String get serverIdle => '自动停止';

  @override
  String get serverIdleSub => '在这段时间内没有使用任何引擎时。';

  @override
  String get never => '从不';

  @override
  String get dbDownload => '下载棋谱';

  @override
  String get dbDownloadSub => '来自许可明确的网站，直接导入数据库。';

  @override
  String get dbNoFiles => '页面上没有文件。请打开网站自行导入文件。';

  @override
  String get openSite => '打开网站';

  @override
  String get positionHint => 'FEN、SFEN 或局面代码';

  @override
  String get positionSet => '设置';

  @override
  String get positionBad => '这不是该棋种的局面。';

  @override
  String get positionStart => '初始局面';

  @override
  String get positionCopy => '复制局面';

  @override
  String get positionPlay => '走这一步';

  @override
  String dbDownloading(String name) => '正在下载 $name';

  @override
  String dbBigFile(String size) => '该文件大小为 $size。下载和导入需要一些时间。';

  @override
  String dbReading(String name) => '正在读入 $name';

  @override
  String dbReadSoFar(String n, String rate) => '已读 $n 局，每秒 $rate 局';

  @override
  String dbAdded(String n) => '已添加 $n 局。';

  @override
  String dbDoublesLeft(String n) => '$n 局已存在。';

  @override
  String dbOtherGame(String n) => '$n 局属于其他棋种。';

  @override
  String dbRefused(String n) => '$n 局无法读取：';

  @override
  String get dbOk => '好';

  @override
  String get dbSave => '保存';

  @override
  String get dbDelete => '删除';

  @override
  String get dbTabGames => '棋局';

  @override
  String get dbTabTree => '开局树';

  @override
  String get dbTabStats => '统计';

  @override
  String get dbTabPlayers => '棋手';

  @override
  String get dbImportMore => '导入更多棋局';

  @override
  String get dbExport => '导出棋局';

  @override
  String get dbExportFiltered => '导出找到的棋局';

  @override
  String dbSaved(String n, String path) => '已保存 $n 局：$path';

  @override
  String get dbBackup => '备份';

  @override
  String dbBackedUp(String path) => '备份已保存：$path';

  @override
  String get dbRename => '重命名';

  @override
  String get dbFindDoubles => '查找重复';

  @override
  String get dbNoDoubles => '没有重复。';

  @override
  String dbDoublesFound(String n) => '找到 $n 局重复';

  @override
  String get dbDoublesBody => '保留每局最完整的记录，其余移入回收站。';

  @override
  String get dbCheck => '检查数据库';

  @override
  String get dbHealthy => '一切正常。';

  @override
  String get dbMended => '发现问题并已修复。';

  @override
  String get dbTrash => '回收站';

  @override
  String get dbTrashEmpty => '回收站是空的。';

  @override
  String get dbRestore => '恢复';

  @override
  String get dbRestoreAll => '全部恢复';

  @override
  String get dbEmptyTrash => '清空回收站';

  @override
  String get dbEmptyTrashBody => '之后这些棋局将无法恢复。';

  @override
  String get dbDeleteDatabase => '删除数据库';

  @override
  String dbRemoveTitle(String title) => '删除 $title？';

  @override
  String dbRemoveBody(String n) => '其中的 $n 局将被永久删除。如可能需要，请先备份。';

  @override
  String get dbSearchHint => '棋手、赛事、开局、年份';

  @override
  String get dbSearchPlayer => '搜索棋手';

  @override
  String get dbFilters => '筛选';

  @override
  String get dbSort => '排序';

  @override
  String get dbSortDate => '日期';

  @override
  String get dbSortElo => '等级分';

  @override
  String get dbSortPlayer => '棋手';

  @override
  String get dbSortEvent => '赛事';

  @override
  String get dbSortOpening => '开局';

  @override
  String get dbSortLength => '步数';

  @override
  String get dbSortAdded => '添加顺序';

  @override
  String dbWithPosition(String line) => '出现 $line 之后局面的棋局';

  @override
  String get dbNoGames => '没有符合的棋局。';

  @override
  String get dbNoPlayers => '没有该名字的棋手。';

  @override
  String dbMoves(int n) => '$n 回合';

  @override
  String get dbNoted => '有注解';

  @override
  String get dbPlayer => '棋手';

  @override
  String get dbAgainst => '对手';

  @override
  String dbSideWins(String side) => '$side胜';

  @override
  String get dbDraw => '和棋';

  @override
  String get dbFrom => '起始年份';

  @override
  String get dbTo => '截止年份';

  @override
  String get dbMinElo => '最低等级分';

  @override
  String get dbBothPlayers => '双方均需';

  @override
  String get dbEvent => '赛事';

  @override
  String get dbOpening => '开局';

  @override
  String get dbDate => '日期';

  @override
  String get dbRulesLabel => '规则';

  @override
  String get dbOnlyNoted => '仅有注解的棋局';

  @override
  String get dbShowGames => '显示棋局';

  @override
  String dbToMove(String side) => '轮到$side';

  @override
  String get dbFirstPosition => '初始局面';

  @override
  String get dbLastPosition => '最终局面';

  @override
  String get dbBack => '后退一步';

  @override
  String get dbForward => '前进一步';

  @override
  String get dbNoneFromHere => '没有棋局从这里继续。可在棋盘上走一步继续，或后退。';

  @override
  String dbMoreMoves(int n) => '还有 $n 种走法';

  @override
  String dbGamesHere(String n) => '显示这 $n 局';

  @override
  String get dbKeepLine => '存为一局';

  @override
  String dbGameAdded(String id) => '已存为第 $id 局';

  @override
  String get dbWhichMove => '哪一步？';

  @override
  String get dbIndexNote => '对于这么大的数据库，开局树只包含每局的前 30 步。';

  @override
  String dbMenToPlace(int n) => '待放棋子：$n';

  @override
  String dbLengths(int avg, int min, int max) => '平均 $avg 回合，最短 $min，最长 $max。';

  @override
  String get dbOpenings => '开局';

  @override
  String get dbYears => '年份';

  @override
  String get dbRatings => '等级分';

  @override
  String get dbEvents => '赛事';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n 局：胜 $won，和 $drew，负 $lost';

  @override
  String get dbRenamePlayer => '更正姓名';

  @override
  String get dbCopyRecord => '复制棋谱';

  @override
  String get dbEdit => '编辑';

  @override
  String get dbInTrash => '已移入回收站。';

  @override
  String get dbNotes => '注解';

  @override
  String dbSide(String side) => switch (side) {
    'White' => '白方',
    'Black' => '黑方',
    'Red' => '红方',
    'Attackers' => '攻方',
    'Defenders' => '守方',
    'Geese' => '鹅',
    'Fox' => '狐狸',
    'First' => '先手',
    'Second' => '后手',
    _ => side,
  };
}
