// Made by tool/gen_strings.py from tool/i18n/ja.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SJa extends S {
  const SJa() : super('ja');

  @override
  String get subtitle => 'BoardCraft のためのエンジン。インストールすれば BoardCraft が自動で見つけます。';

  @override
  String get all => 'すべて';

  @override
  String game(String id) => switch (id) {
    'chess' => 'チェス',
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'トルコ式ドラフツ',
    'intl-draughts' => '国際ドラフツ',
    'checkers' => 'Checkers',
    'shatranj' => 'シャトランジ',
    'mangala' => 'Mangala',
    'morris' => 'ナイン・メンズ・モリス',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'キツネとガチョウ',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'インストール';

  @override
  String get remove => '削除';

  @override
  String get update => '更新';

  @override
  String get updateReady => '更新あり';

  @override
  String get test => 'テスト';

  @override
  String get installed => 'インストール済み';

  @override
  String get canInstall => 'インストールできます';

  @override
  String get openConsole => 'コンソールで開く';

  @override
  String get strength => '強さ';

  @override
  String get licenceLabel => 'ライセンス';

  @override
  String get sizeLabel => 'サイズ';

  @override
  String get useAnEngine => '他のアプリで使う';

  @override
  String get pickEngine => 'エンジンを選ぶとそのページが表示されます。';

  @override
  String sinceFirst(int d) => '最初の版から +$d Elo';

  @override
  String get notForDevice => 'この端末向けのビルドはありません';

  @override
  String get downloading => 'ダウンロード中';

  @override
  String answered(String name) => '応答: $name';

  @override
  String failed(String why) => '失敗: $why';

  @override
  String get serverOn => 'エンジンサーバー稼働中';

  @override
  String get serverOff => 'エンジンサーバー停止中';

  @override
  String get oldAppTitle => '古い BoardCraft Engines がまだ入っています';

  @override
  String get oldAppBody => '古いサーバーがこのサーバーの邪魔をしています。削除して、エンジンをここで再ダウンロードしてください。';

  @override
  String get serverAsk => 'エンジンサーバーを起動しますか?';

  @override
  String get serverAskBody =>
      'ここにインストールしたエンジンで BoardCraft が対局するために必要です。停止するまで通知付きでバックグラウンドで動きます。';

  @override
  String get rememberChoice => '選択を記憶';

  @override
  String get no => 'いいえ';

  @override
  String get start => '起動';

  @override
  String get stop => '停止';

  @override
  String get atOpening => '起動時';

  @override
  String choiceName(String c) => switch (c) {
    'start' => '起動する',
    'off' => '起動しない',
    _ => '確認する',
  };

  @override
  String get serverHint => 'BoardCraft はこのサーバーを通じてインストール済みエンジンと対局します。';

  @override
  String get desktopHint => 'このコンピューターの BoardCraft はインストール済みエンジンをここから読みます:';

  @override
  String get source => 'ソース';

  @override
  String get homepage => 'ウェブサイト';

  @override
  String get engineSites => 'エンジンのウェブサイト';

  @override
  String get engineSitesSub => '作者、ウェブサイト、ソースコード';

  @override
  String get engineSitesNote =>
      'どのエンジンも、作者が何年もかけて作ったものです。サイトを訪ねたり GitHub でスターを付けたりすると、感謝が伝わります。';

  @override
  String get forManyGames => '多くのゲーム';

  @override
  String get refresh => 'カタログを更新';

  @override
  String engineCount(int n, int inst) => '$n 個中 $inst 個のエンジンをインストール済み';

  @override
  String get openSource => 'オープンソース';

  @override
  String get freeware => '無料・クローズドソース';

  @override
  String get confirmRemove => 'このエンジンを削除しますか?';

  @override
  String get cancel => 'キャンセル';

  @override
  String get search => 'エンジンを検索';

  @override
  String get ai => 'AI / ニューラル';

  @override
  String get connect => '接続';

  @override
  String get connectTitle => '接続';

  @override
  String get connectSub => '起動方法と GUI との通信方法';

  @override
  String get connectHow => '仕組み';

  @override
  String connectStep1(String f) =>
      'エンジンはウィンドウのないプログラムです。GUI がそれを起動し、入力に $f コマンドを 1 行ずつ書き込みます。';

  @override
  String get connectStep2 => 'エンジンは出力に答えます:名前、オプション、そして解析と選んだ手。';

  @override
  String get connectStep3 =>
      '最初の探索の前に GUI は下のオプションを設定します。ないと別のゲームを指したりネットワークを見つけられなかったりします。';

  @override
  String connectStep4(String f) =>
      '$f を話す GUI ならどれでも使えます:プログラムを指定して $f を選んでください。';

  @override
  String get connectStart => '起動';

  @override
  String get connectProgram => 'プログラム';

  @override
  String get connectCommand => 'コマンドライン(ターミナルで試せます)';

  @override
  String get connectArgs => 'これらの引数はコマンドの一部です:GUI の「引数」欄にも入れてください。';

  @override
  String get connectInstallFirst => 'まずエンジンをインストールしてください。プログラムはこのパスに置かれます。';

  @override
  String get connectOptions => '設定するオプション';

  @override
  String get connectAndroid =>
      'Android ではダウンロードしたプログラムを実行できるのはこのアプリだけなので、エンジンサーバーが実行します:この端末で 127.0.0.1:$hostPort に接続し「run <id>」を送ってください。「ok」の後、接続がそのままエンジンになります。';

  @override
  String get connectAndroidShell => 'Termux で、サーバー起動中に';

  @override
  String get connectAndroidApps =>
      'Android の GUI もソケットで同じことができます(「list」でインストール済みエンジンを JSON で返します)。BoardCraft はまさにこうしています。';

  @override
  String get connectMacos =>
      'macOS 版はまだありません。エンジンはソースから make と C/C++ コンパイラーでビルドできます:';

  @override
  String connectSession(String f) => '最初の $f セッション';

  @override
  String get connectOtherGuis => '他の GUI で';

  @override
  String connectGuiHow(String f) =>
      'GUI のエンジン管理で:新しいエンジンを追加し、上のプログラムを選び、プロトコルは $f、必要なら引数とオプションを追加します。名前をタップするとアドレスをコピーします。';

  @override
  String get connectNoGui =>
      'エンジンでマンカラを指せる GUI はまだありません。プロトコルはプレーンテキスト(上記)なので、短いスクリプトで操作できます。';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft にはどれも不要です:インストール済みエンジンを自動で見つけ(PC では registry.json、Android ではエンジンサーバー)、エンジン選択に表示します。';

  @override
  String get copy => 'コピー';

  @override
  String get copied => 'コピーしました';

  @override
  String get checksumFailed => 'ダウンロードが壊れています(チェックサム不一致)。インストールしませんでした。';

  @override
  String get benchTitle => '速度テスト';

  @override
  String get benchRunning => '速度テスト実行中…';

  @override
  String get benchNone => 'このエンジンには速度テストがありません。';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return '速度: 毎秒 $v ノード';
  }

  @override
  String get openFolder => 'フォルダーを開く';

  @override
  String get themeLabel => 'テーマ';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'ダーク',
    'light' => 'ライト',
    'black' => 'ブラック',
    _ => 'システム',
  };

  @override
  String get navEngines => 'エンジン';

  @override
  String get navConsole => 'コンソール';

  @override
  String get navLearn => '学ぶ';

  @override
  String get navSettings => '設定';

  @override
  String get nothingFound => '一致するエンジンはありません。';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 個のエンジンに更新があります' : '$n 個のエンジンに更新があります';

  @override
  String get updateAll => 'すべて更新';

  @override
  String get ownEngine => 'このコンピューターから追加';

  @override
  String get confirmRemoveOwn => '一覧から外しますか?プログラム自体はそのまま残ります。';

  @override
  String get notInstalled => '未インストール';

  @override
  String get tools => 'ツール';

  @override
  String get options => 'オプション';

  @override
  String get optionsSub => 'エンジンのすべての設定';

  @override
  String optionsChanged(int n) => '既定値から $n 個変更';

  @override
  String get noOptionsShort => 'このプロトコルにはオプションがありません';

  @override
  String get consoleSub => '話しかけて、考える様子を見る';

  @override
  String get otherApps => '他のアプリ';

  @override
  String get otherAppsSub => 'Arena、Cute Chess、Sabaki など';

  @override
  String get details => '詳細';

  @override
  String get arguments => '引数';

  @override
  String get authorLabel => '作者';

  @override
  String get buildLabel => 'ビルド';

  @override
  String get dataFiles => 'データファイル';

  @override
  String get stepByStep => 'ステップごとのガイド';

  @override
  String get optionsHint =>
      'エンジン自身から読み取りました。変更した値はレジストリに保存され、BoardCraft やそれを読む他のプログラムはこの値でエンジンを起動します。各ゲームのバリアントとネットワークは自動で設定されます。';

  @override
  String get optionsSaved => 'オプションをレジストリに保存しました';

  @override
  String saveOptions(int n) => n == 0 ? '保存:既定値に戻す' : '$n 個の変更を保存';

  @override
  String get unsavedTitle => '保存せずに戻りますか?';

  @override
  String get unsavedBody => 'ここでの変更は失われます。';

  @override
  String get discard => '破棄';

  @override
  String get keepEditing => '編集を続ける';

  @override
  String get readAgain => 'オプションを再読み込み';

  @override
  String get resetAll => 'すべて既定値に';

  @override
  String get resetOption => '既定値に戻す';

  @override
  String get searchOptions => 'オプションを検索';

  @override
  String get noOptions => 'このエンジンにはオプションがありません。';

  @override
  String get commonOptions => 'よく使うもの';

  @override
  String allOptions(int n) => 'その他($n)';

  @override
  String get defaultLabel => '既定';

  @override
  String get empty => '空';

  @override
  String get consoleIntro => 'エンジンを起動し、そのプロトコルで話しかけましょう。';

  @override
  String consoleStarted(String name) => '$name を起動しました';

  @override
  String get copyLog => 'すべてコピー';

  @override
  String get clear => 'クリア';

  @override
  String get chooseEngine => 'エンジンを選択';

  @override
  String get consoleIdle => '停止中';

  @override
  String get hideInfo => 'info を隠す';

  @override
  String get typeCommand => 'コマンドを入力';

  @override
  String get startFirst => '先にエンジンを起動してください';

  @override
  String get consoleEmpty =>
      '「解析」で準備済みの開始、または「起動」してコマンドを自分で入力。送った行は金色、エンジンの応答は灰色です。';

  @override
  String get consoleNoEngine =>
      'まだエンジンがありません。「エンジン」ページでインストールして、話しかけに戻ってきてください。';

  @override
  String get analyse => '解析';

  @override
  String get askMove => '手を求める';

  @override
  String get depthLabel => '深さ';

  @override
  String get speedLabel => '速度';

  @override
  String get nodesLabel => '局面数';

  @override
  String get timeLabel => '時間';

  @override
  String bestMove(String m) => '最善手: $m';

  @override
  String get appsIntro =>
      'ここのエンジンはどれも他のプログラムでも動きます。アプリを開くと正確な手順が見られ、プログラムと引数はすぐコピーできます。';

  @override
  String get thisEngine => 'このエンジン';

  @override
  String get assistant => 'アシスタント';

  @override
  String get assistantTitle => 'エンジンを他のプログラムで使う';

  @override
  String get assistantSub => 'Arena、Cute Chess、DroidFish、Sabaki… 手順どおりに';

  @override
  String get assistantIntro =>
      '対局や解析に使うプログラムと、インストール済みのエンジンを選んでください。そのプログラム用の正確な手順が、エンジンのパスと引数をコピーできる形で表示されます。';

  @override
  String get assistantWhichApp => 'どのプログラム?';

  @override
  String get assistantWhichEngine => 'どのエンジン?';

  @override
  String assistantDoThis(String app) => '$app での手順';

  @override
  String get assistantAllApps => '他の端末用のプログラムも表示';

  @override
  String get assistantThisDevice => 'この端末用のプログラムのみ';

  @override
  String assistantNoEngine(String app) =>
      'インストール済みのエンジンで $app に対応するものはまだありません。エンジンページから、そのゲームを指すエンジンをインストールしてください。';

  @override
  String get assistantAndroidNote =>
      'Android では他のアプリがこのアプリのプログラムを直接起動できません。エンジンサーバーをオンにして(設定、サーバー)接続するか、そのアプリにエンジン取り込み機能があれば使ってください。';

  @override
  String get compareEngines => 'エンジンを比較';

  @override
  String get compareSub => 'Elo、差、期待スコア';

  @override
  String get compareTitle => '各エンジンの強さは?';

  @override
  String get compareIntro => 'エンジンをタップすると、他のエンジンとの Elo 差と対戦での期待スコアが表示されます。';

  @override
  String get ratingsChess => 'チェス (CCRL)';

  @override
  String get ratingsOwn => 'BoardCraft のエンジン';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 分 + 1 秒)、各エンジンの最良バージョン、2026 年 12 月 5 日。ここのエンジンは別のバージョンの場合があります。';

  @override
  String get ratingsOwnSource =>
      'BoardCraft による測定:各バージョンを前のバージョンと対戦させ、最初に測ったバージョン = 1500。チェスのリストとは比較できません。';

  @override
  String get ratingsNotes =>
      'レーティングは多コアでの値です。スマートフォンではどのエンジンもほぼ同じ程度弱くなります。Leela Chess Zero はグラフィックカードと大きなネットワークでの値で、ここでは CPU と小さなネットワークで動くためはるかに弱くなります。Maia はそのレーティングの人間のように指し(1100、1500、1900)、このリストにはありません。';

  @override
  String compareHow(String name) =>
      '$name との比較:+ は強い、− は弱い。パーセントはそれに対する期待スコアです。';

  @override
  String get reference => '基準';

  @override
  String get ratingGpu => '(グラフィックカード)';

  @override
  String get learnIntro => 'エンジンはどう考え、プログラムはどう話しかけるのか — 最初の考え方から自分で動かすまで。';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'はじめの一歩',
    2 => '日々の使い方',
    _ => 'さらに深く',
  };

  @override
  String get learnPractice => '実践する';

  @override
  String get learnAppsSub => '18 本のプログラムのステップガイド';

  @override
  String get learnConsoleSub => 'レッスンのコマンドを自分で入力';

  @override
  String get startHere => 'ここから始めましょう';

  @override
  String get continueLearning => '次のレッスン';

  @override
  String lessonsDone(int done, int all) => '$all 中 $done レッスンを読了';

  @override
  String minutes(int n) => '$n 分';

  @override
  String nextLesson(String title) => '次: $title';

  @override
  String get allLessonsDone => 'これが最後のレッスンです';

  @override
  String get appearance => '外観';

  @override
  String get languageLabel => '言語';

  @override
  String get systemLanguage => 'システム';

  @override
  String get accentLabel => 'アクセントカラー';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'エメラルド',
    'ocean' => 'オーシャン',
    'violet' => 'バイオレット',
    'coral' => 'コーラル',
    'slate' => 'スレート',
    'rose' => 'ローズ',
    'teal' => 'ティール',
    'amber' => 'アンバー',
    _ => 'ブラス',
  };

  @override
  String get engineServer => 'エンジンサーバー';

  @override
  String get serverIdleNote => '停止後は、BoardCraftがエンジンを必要としたときに再び起動します。';

  @override
  String get customPort => 'ポートを指定';

  @override
  String get customPortNote =>
      'オフ: 既定の 47811。変更した場合は BoardCraft でも同じポートを設定してください（設定、エンジン）。';

  @override
  String get portLabel => 'ポート';

  @override
  String get portInvalid => '1024〜65535';

  @override
  String get apply => '適用';

  @override
  String get ownEngines => '自分のエンジン';

  @override
  String get ownEnginesHint =>
      'このコンピューターのエンジンプログラムはどれでも追加できます。レジストリに入るので BoardCraft やコンソールでも使えます。';

  @override
  String get ownEnginesAndroid =>
      'Android ではこのアプリがダウンロードしたエンジンしか動きません。自分のエンジンの追加は Windows、Linux、macOS でできます。';

  @override
  String get addEngine => 'エンジンを追加';

  @override
  String get nameLabel => '名前';

  @override
  String get protocolLabel => 'プロトコル';

  @override
  String get useElsewhere => '他のプログラムで使う';

  @override
  String get useElsewhereDesktop =>
      '下のランチャーを任意のGUI（Arena、Cute Chess、Sabaki、BanksiaGUI など）でエンジンのプログラムとして選んでください。エンジンを更新してもパスは変わらず、エンジンを自分のフォルダと引数で起動します。';

  @override
  String get useElsewhereAndroid =>
      '他のアプリはエンジンサーバー経由でエンジンに接続します。下のアドレスに接続してコマンドを送ると、その後は接続がエンジンと直接やり取りします。';

  @override
  String get launcher => 'ランチャー';

  @override
  String get noConnection => 'インターネットに接続できません（4回試行）';

  @override
  String get secureFailed => '安全な接続を確立できませんでした（日付と時刻を確認してください）';

  @override
  String get fileMissing => 'ファイルはまだサーバーにありません（しばらくして「更新」を試してください）';

  @override
  String diskProblem(String why) => 'ディスクに書き込めませんでした：$why';

  @override
  String get serverAddress => 'アドレス';

  @override
  String get serverCommand => 'コマンド';

  @override
  String get launchersTitle => '他のプログラム用ランチャー';

  @override
  String get launchersBody => 'インストールしたエンジンごとに小さなランチャーを1つのフォルダに作ります。パスは変わりません。';

  @override
  String get launcherFolder => 'ランチャーのフォルダ';

  @override
  String get textSize => '文字サイズ';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => '小',
    'large' => '大',
    'larger' => '特大',
    _ => '標準',
  };

  @override
  String get densityLabel => '表示密度';

  @override
  String densityName(String id) => id == 'compact' ? '詰める' : 'ゆったり';

  @override
  String get behaviour => '動作';

  @override
  String get catalogAtStart => '起動時にカタログを取得';

  @override
  String get catalogAtStartSub => 'オフ：「更新」を押すまで前回のコピーを使います。';

  @override
  String get showClosed => 'クローズドソースのエンジンを表示';

  @override
  String get showClosedSub => '作者のサイトからダウンロードする無料エンジン。';

  @override
  String get engineDefaults => 'エンジンの既定値';

  @override
  String get engineDefaultsSub =>
      'このオプションを持つすべてのエンジンに適用されます。オプションページで個別の値を設定した場合はそちらが優先です。';

  @override
  String get threadsLabel => 'スレッド';

  @override
  String get hashLabel => 'ハッシュ (MB)';

  @override
  String get engineOwnDefault => 'エンジンの既定値';

  @override
  String deviceCores(int n) => 'この端末：論理コア $n';

  @override
  String get consoleLabel => 'コンソール';

  @override
  String get consoleFontLabel => '文字サイズ';

  @override
  String get consoleTimesLabel => '各行の前に時刻';

  @override
  String get resetSettings => 'すべての設定をリセット';

  @override
  String get resetSettingsSub => '外観、動作、エンジンの既定値、コンソールが初期値に戻ります（言語とレッスンは残ります）。';

  @override
  String get resetDone => '設定をリセットしました';

  @override
  String get gamesLabel => 'ゲーム';

  @override
  String get optionalLabel => '任意';

  @override
  String get noSuchFile => 'このパスにファイルがありません。';

  @override
  String get storage => 'ストレージ';

  @override
  String get appFolder => 'アプリのフォルダー';

  @override
  String get usedSpace => 'エンジンの使用容量';

  @override
  String get registryNote => 'BoardCraft が読む一覧。タップでパスをコピー';

  @override
  String get catalogue => 'カタログ';

  @override
  String catalogueVersion(int v, int n) => 'バージョン $v · エンジン $n 個';

  @override
  String get about => 'このアプリについて';

  @override
  String get aboutBody =>
      'チェス、将棋、シャンチー、囲碁、シャトランジ、マンガラのエンジンをダウンロード・テスト・更新し、BoardCraft や他のプログラムのために動かします。GPL のフリーソフトウェアです。';

  @override
  String get navDatabases => 'データベース';

  @override
  String dbTotal(String n) => 'データベースの対局数：$n';

  @override
  String dbGames(String n) => '$n 局';

  @override
  String get dbImport => '対局を取り込む';

  @override
  String get dbNew => '新規';

  @override
  String get dbNewTitle => '新しいデータベース';

  @override
  String get dbNewHint => '最初は空です。ファイルを取り込むか、定跡ツリーで手順を指して対局として保存してください。';

  @override
  String get dbCreate => '作成';

  @override
  String get dbGame => 'ゲーム';

  @override
  String get dbGameAuto => 'ファイルから判別';

  @override
  String get dbSkipDoubles => 'すでにある対局は取り込まない';

  @override
  String get dbMissing => 'このビルドにはデータベース用プログラム（bc-db）が含まれていません。';

  @override
  String get dbRetry => '再試行';

  @override
  String get dbEmptyTitle => 'あらゆる盤の対局をひとつに';

  @override
  String get dbEmptyBody =>
      'PGN・PDN・SGF・KIF・CSA ファイルを取り込むか、下の用意されたデータベースを追加してください。';

  @override
  String get dbExamples => '用意されたデータベース';

  @override
  String get dbExamplesSub => 'アプリに付属する、当アプリのエンジン同士の対局です。盤をタップすると追加します。';

  @override
  String dbExampleTitle(String game) => '$game：エンジン対局';

  @override
  String get dbAddAll => 'すべて追加';

  @override
  String get chooseGame => 'ゲームを選ぶ';

  @override
  String get serverIdle => '自動停止';

  @override
  String get serverIdleSub => 'この時間エンジンが使われなかったとき。';

  @override
  String get never => 'しない';

  @override
  String get dbDownload => '棋譜をダウンロード';

  @override
  String get dbDownloadSub => 'ライセンスが明確なサイトから、直接データベースへ。';

  @override
  String get dbNoFiles => 'ページにファイルがありません。サイトを開いて自分で取り込んでください。';

  @override
  String get openSite => 'サイトを開く';

  @override
  String get positionHint => 'FEN、SFEN、局面コード';

  @override
  String get positionSet => '設定';

  @override
  String get positionBad => 'このゲームの局面ではありません。';

  @override
  String get positionStart => '初期局面';

  @override
  String get positionCopy => '局面をコピー';

  @override
  String get positionPlay => 'この手を指す';

  @override
  String dbDownloading(String name) => '$name をダウンロード中';

  @override
  String dbBigFile(String size) => 'このファイルは$sizeです。ダウンロードと取り込みに時間がかかります。';

  @override
  String dbReading(String name) => '$name に読み込み中';

  @override
  String dbReadSoFar(String n, String rate) => '$n 局を読み込み、毎秒 $rate 局';

  @override
  String dbAdded(String n) => '$n 局を追加しました。';

  @override
  String dbDoublesLeft(String n) => '$n 局はすでにありました。';

  @override
  String dbOtherGame(String n) => '$n 局は別のゲームのものです。';

  @override
  String dbRefused(String n) => '$n 局は読み込めませんでした：';

  @override
  String get dbOk => 'OK';

  @override
  String get dbSave => '保存';

  @override
  String get dbDelete => '削除';

  @override
  String get dbTabGames => '対局';

  @override
  String get dbTabTree => '定跡ツリー';

  @override
  String get dbTabStats => '統計';

  @override
  String get dbTabPlayers => '対局者';

  @override
  String get dbImportMore => '対局をさらに取り込む';

  @override
  String get dbExport => '対局を書き出す';

  @override
  String get dbExportFiltered => '見つかった対局を書き出す';

  @override
  String dbSaved(String n, String path) => '$n 局を保存しました：$path';

  @override
  String get dbBackup => 'バックアップ';

  @override
  String dbBackedUp(String path) => 'バックアップを保存しました：$path';

  @override
  String get dbRename => '名前を変更';

  @override
  String get dbFindDoubles => '重複を探す';

  @override
  String get dbNoDoubles => '重複はありません。';

  @override
  String dbDoublesFound(String n) => '重複が $n 局あります';

  @override
  String get dbDoublesBody => '各対局の最も詳しい記録を残し、ほかはごみ箱へ移します。';

  @override
  String get dbCheck => 'データベースを検査';

  @override
  String get dbHealthy => '問題ありません。';

  @override
  String get dbMended => '問題を見つけて修復しました。';

  @override
  String get dbTrash => 'ごみ箱';

  @override
  String get dbTrashEmpty => 'ごみ箱は空です。';

  @override
  String get dbRestore => '元に戻す';

  @override
  String get dbRestoreAll => 'すべて戻す';

  @override
  String get dbEmptyTrash => 'ごみ箱を空にする';

  @override
  String get dbEmptyTrashBody => 'この操作のあと、対局は元に戻せません。';

  @override
  String get dbDeleteDatabase => 'データベースを削除';

  @override
  String dbRemoveTitle(String title) => '$title を削除しますか？';

  @override
  String dbRemoveBody(String n) => '中の $n 局は完全に削除されます。必要になりそうなら先にバックアップしてください。';

  @override
  String get dbSearchHint => '対局者・大会・定跡・年';

  @override
  String get dbSearchPlayer => '対局者を探す';

  @override
  String get dbFilters => '絞り込み';

  @override
  String get dbSort => '並べ替え';

  @override
  String get dbSortDate => '日付';

  @override
  String get dbSortElo => 'レーティング';

  @override
  String get dbSortPlayer => '対局者';

  @override
  String get dbSortEvent => '大会';

  @override
  String get dbSortOpening => '定跡';

  @override
  String get dbSortLength => '手数';

  @override
  String get dbSortAdded => '追加順';

  @override
  String dbWithPosition(String line) => '$line のあとの局面を含む対局';

  @override
  String get dbNoGames => '該当する対局はありません。';

  @override
  String get dbNoPlayers => 'その名前の対局者はいません。';

  @override
  String dbMoves(int n) => '$n 手';

  @override
  String get dbNoted => '注釈つき';

  @override
  String get dbPlayer => '対局者';

  @override
  String get dbAgainst => '相手';

  @override
  String dbSideWins(String side) => '$side勝ち';

  @override
  String get dbDraw => '引き分け';

  @override
  String get dbFrom => '開始年';

  @override
  String get dbTo => '終了年';

  @override
  String get dbMinElo => '最低レーティング';

  @override
  String get dbBothPlayers => '両対局者とも';

  @override
  String get dbEvent => '大会';

  @override
  String get dbOpening => '定跡';

  @override
  String get dbDate => '日付';

  @override
  String get dbRulesLabel => 'ルール';

  @override
  String get dbOnlyNoted => '注釈のある対局のみ';

  @override
  String get dbShowGames => '対局を表示';

  @override
  String dbToMove(String side) => '手番：$side';

  @override
  String get dbFirstPosition => '最初の局面';

  @override
  String get dbLastPosition => '最後の局面';

  @override
  String get dbBack => '一手戻す';

  @override
  String get dbForward => '一手進める';

  @override
  String get dbNoneFromHere => 'ここから続いた対局はありません。盤上で手を進めるか、戻ってください。';

  @override
  String dbMoreMoves(int n) => 'ほか $n 手';

  @override
  String dbGamesHere(String n) => 'この $n 局を表示';

  @override
  String get dbKeepLine => '対局として保存';

  @override
  String dbGameAdded(String id) => '対局 $id として保存しました';

  @override
  String get dbWhichMove => 'どの手ですか？';

  @override
  String get dbIndexNote => 'この規模のデータベースでは、ツリーは各対局の最初の 30 手までです。';

  @override
  String dbMenToPlace(int n) => '残りの駒：$n';

  @override
  String dbLengths(int avg, int min, int max) =>
      '平均 $avg 手、最短 $min 手、最長 $max 手。';

  @override
  String get dbOpenings => '定跡';

  @override
  String get dbYears => '年';

  @override
  String get dbRatings => 'レーティング';

  @override
  String get dbEvents => '大会';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n 局：$won 勝 $drew 分 $lost 敗';

  @override
  String get dbRenamePlayer => '名前を直す';

  @override
  String get dbCopyRecord => '棋譜をコピー';

  @override
  String get dbEdit => '編集';

  @override
  String get dbInTrash => 'ごみ箱へ移しました。';

  @override
  String get dbNotes => '注釈';

  @override
  String dbSide(String side) => switch (side) {
    'White' => '白',
    'Black' => '黒',
    'Red' => '赤',
    'Attackers' => '攻撃側',
    'Defenders' => '守備側',
    'Geese' => 'ガチョウ',
    'Fox' => 'キツネ',
    'First' => '先手',
    'Second' => '後手',
    _ => side,
  };
}
