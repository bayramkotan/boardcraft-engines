// Made by tool/gen_strings.py from tool/i18n/ko.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SKo extends S {
  const SKo() : super('ko');

  @override
  String get subtitle => 'BoardCraft용 엔진입니다. 하나를 설치하면 BoardCraft가 스스로 찾습니다.';

  @override
  String get all => '전체';

  @override
  String game(String id) => switch (id) {
    'chess' => '체스',
    'chessvariants' => '변형 체스',
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => '터키 드래프츠',
    'intl-draughts' => '국제 드래프츠',
    'checkers' => 'Checkers',
    'shatranj' => '샤트란지',
    'mangala' => 'Mangala',
    'morris' => '나인 멘스 모리스',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => '여우와 거위',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => '설치';

  @override
  String get remove => '제거';

  @override
  String get update => '업데이트';

  @override
  String get updateReady => '업데이트 있음';

  @override
  String get test => '테스트';

  @override
  String get installed => '설치됨';

  @override
  String get canInstall => '설치 가능';

  @override
  String get openConsole => '콘솔에서 열기';

  @override
  String get strength => '세기';

  @override
  String get licenceLabel => '라이선스';

  @override
  String get sizeLabel => '크기';

  @override
  String get useAnEngine => '다른 곳에서 엔진 쓰기';

  @override
  String get pickEngine => '엔진을 선택하면 해당 페이지가 보입니다.';

  @override
  String sinceFirst(int d) => '첫 버전보다 +$d Elo';

  @override
  String get notForDevice => '이 기기용 빌드가 없습니다';

  @override
  String get downloading => '다운로드 중';

  @override
  String answered(String name) => '응답: $name';

  @override
  String failed(String why) => '실패: $why';

  @override
  String get serverOn => '엔진 서버 실행 중';

  @override
  String get serverOff => '엔진 서버 중지됨';

  @override
  String get oldAppTitle => '이전 BoardCraft Engines가 아직 설치되어 있습니다';

  @override
  String get oldAppBody => '이전 앱의 서버가 이 서버를 방해합니다. 제거한 뒤 엔진을 여기서 다시 받으세요.';

  @override
  String get serverAsk => '엔진 서버를 시작할까요?';

  @override
  String get serverAskBody =>
      'BoardCraft가 여기에 설치된 엔진과 두려면 필요합니다. 중지할 때까지 알림과 함께 백그라운드에서 실행됩니다.';

  @override
  String get rememberChoice => '선택 기억하기';

  @override
  String get no => '아니요';

  @override
  String get start => '시작';

  @override
  String get stop => '중지';

  @override
  String get atOpening => '앱을 열 때';

  @override
  String choiceName(String c) => switch (c) {
    'start' => '시작',
    'off' => '시작 안 함',
    _ => '묻기',
  };

  @override
  String get serverHint => 'BoardCraft는 이 서버를 통해 설치된 엔진과 둡니다.';

  @override
  String get desktopHint => '이 컴퓨터의 BoardCraft가 설치된 엔진을 읽는 위치:';

  @override
  String get source => '소스';

  @override
  String get homepage => '웹사이트';

  @override
  String get engineSites => '엔진 웹사이트';

  @override
  String get engineSitesSub => '만든 사람, 웹사이트와 소스 코드';

  @override
  String get engineSitesNote =>
      '모든 엔진은 여러 해를 바친 사람들의 작품입니다. 방문이나 GitHub 별 하나가 감사 인사가 됩니다.';

  @override
  String get forManyGames => '여러 게임용';

  @override
  String get refresh => '목록 새로 고침';

  @override
  String engineCount(int n, int inst) => '엔진 $n개 중 $inst개 설치됨';

  @override
  String get openSource => '오픈 소스';

  @override
  String get freeware => '무료, 비공개 소스';

  @override
  String get confirmRemove => '이 엔진을 제거할까요?';

  @override
  String get cancel => '취소';

  @override
  String get search => '엔진 검색';

  @override
  String get ai => 'AI / 신경망';

  @override
  String get connect => '연결';

  @override
  String get connectTitle => '연결';

  @override
  String get connectSub => '시작 방법과 GUI가 엔진과 대화하는 방법';

  @override
  String get connectHow => '작동 방식';

  @override
  String connectStep1(String f) =>
      '엔진은 창이 없는 프로그램입니다. GUI가 엔진을 시작하고 입력에 $f 명령을 한 줄에 하나씩 씁니다.';

  @override
  String get connectStep2 => '엔진은 출력으로 답합니다: 이름, 옵션, 그다음 분석과 고른 수입니다.';

  @override
  String get connectStep3 =>
      '첫 탐색 전에 GUI가 아래 옵션을 설정합니다. 설정하지 않으면 다른 게임을 두거나 신경망을 찾지 못할 수 있습니다.';

  @override
  String connectStep4(String f) =>
      '$f를 지원하는 GUI라면 모두 쓸 수 있습니다: 프로그램을 지정하고 $f를 선택하세요.';

  @override
  String get connectStart => '시작하기';

  @override
  String get connectProgram => '프로그램';

  @override
  String get connectCommand => '명령줄 (터미널에서 시험해 보세요)';

  @override
  String get connectArgs => '이 인수는 명령의 일부입니다: GUI의 "arguments" 칸에도 입력하세요.';

  @override
  String get connectInstallFirst => '먼저 엔진을 설치하세요. 프로그램이 이 경로에 나타납니다.';

  @override
  String get connectOptions => '설정할 옵션';

  @override
  String get connectAndroid =>
      'Android에서는 이 앱만 자신이 받은 프로그램을 실행할 수 있어 엔진 서버가 대신 실행합니다: 이 기기에서 127.0.0.1:$hostPort에 연결해 "run <id>"를 보내세요. "ok" 다음부터는 그 연결이 곧 엔진입니다.';

  @override
  String get connectAndroidShell => 'Termux에서, 서버를 켠 상태로';

  @override
  String get connectAndroidApps =>
      'Android GUI도 소켓으로 똑같이 할 수 있습니다("list"는 설치된 모든 엔진을 JSON으로 줍니다). BoardCraft가 바로 이렇게 합니다.';

  @override
  String get connectMacos =>
      '아직 macOS 빌드가 없습니다. 일반적인 make와 C/C++ 컴파일러로 소스에서 빌드할 수 있습니다:';

  @override
  String connectSession(String f) => '첫 $f 대화';

  @override
  String get connectOtherGuis => '다른 GUI에서';

  @override
  String connectGuiHow(String f) =>
      'GUI의 엔진 관리자에서: 새 엔진을 추가하고 위 프로그램과 프로토콜 $f를 선택한 뒤, 인수와 옵션이 있으면 추가하세요. 이름을 누르면 주소가 복사됩니다.';

  @override
  String get connectNoGui =>
      '아직 엔진으로 만칼라를 두는 다른 GUI가 없습니다. 프로토콜은 일반 텍스트(위 참고)라 짧은 스크립트로 다룰 수 있습니다.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft에는 이런 설정이 필요 없습니다: 설치된 엔진을 스스로 찾아(컴퓨터는 registry.json, Android는 엔진 서버) 엔진 선택에 보여 줍니다.';

  @override
  String get copy => '복사';

  @override
  String get copied => '복사됨';

  @override
  String get checksumFailed => '다운로드가 손상되어(체크섬 불일치) 설치하지 않았습니다.';

  @override
  String get benchTitle => '속도 테스트';

  @override
  String get benchRunning => '속도 테스트 중…';

  @override
  String get benchNone => '이 엔진에는 속도 테스트가 없습니다.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return '속도: 초당 $v노드';
  }

  @override
  String get openFolder => '폴더 열기';

  @override
  String get themeLabel => '테마';

  @override
  String themeName(String t) => switch (t) {
    'dark' => '어둡게',
    'light' => '밝게',
    'black' => '검정',
    _ => '시스템',
  };

  @override
  String get navEngines => '엔진';

  @override
  String get navConsole => '콘솔';

  @override
  String get navLearn => '배우기';

  @override
  String get navSettings => '설정';

  @override
  String get nothingFound => '맞는 엔진이 없습니다.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '엔진 1개에 업데이트가 있습니다' : '엔진 $n개에 업데이트가 있습니다';

  @override
  String get updateAll => '모두 업데이트';

  @override
  String get ownEngine => '이 컴퓨터에서 추가함';

  @override
  String get confirmRemoveOwn => '목록에서 제거할까요? 프로그램 자체는 그대로 남습니다.';

  @override
  String get notInstalled => '설치 안 됨';

  @override
  String get tools => '도구';

  @override
  String get options => '옵션';

  @override
  String get optionsSub => '엔진의 모든 설정';

  @override
  String optionsChanged(int n) => '기본값과 다른 항목 $n개';

  @override
  String get noOptionsShort => '이 프로토콜에는 옵션이 없습니다';

  @override
  String get consoleSub => '대화하고 생각하는 모습을 보세요';

  @override
  String get otherApps => '다른 앱';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki 등';

  @override
  String get details => '자세히';

  @override
  String get arguments => '인수';

  @override
  String get authorLabel => '만든 사람';

  @override
  String get buildLabel => '빌드';

  @override
  String get dataFiles => '데이터 파일';

  @override
  String get stepByStep => '단계별 안내';

  @override
  String get optionsHint =>
      '엔진에서 직접 읽었습니다. 바꾼 값은 레지스트리에 저장되며, BoardCraft와 이를 읽는 다른 프로그램이 그 값으로 엔진을 시작합니다. 게임별 변형과 신경망은 자동으로 설정됩니다.';

  @override
  String get optionsSaved => '옵션을 레지스트리에 저장했습니다';

  @override
  String saveOptions(int n) => n == 0 ? '저장: 기본값으로 되돌리기' : '변경 $n개 저장';

  @override
  String get unsavedTitle => '저장하지 않고 나갈까요?';

  @override
  String get unsavedBody => '여기서 바꾼 내용이 사라집니다.';

  @override
  String get discard => '버리기';

  @override
  String get keepEditing => '계속 편집';

  @override
  String get readAgain => '옵션 다시 읽기';

  @override
  String get resetAll => '모두 기본값으로';

  @override
  String get resetOption => '기본값으로';

  @override
  String get searchOptions => '옵션 검색';

  @override
  String get noOptions => '이 엔진은 옵션을 제공하지 않습니다.';

  @override
  String get commonOptions => '자주 쓰는 옵션';

  @override
  String allOptions(int n) => '나머지 전부 ($n)';

  @override
  String get defaultLabel => '기본값';

  @override
  String get empty => '비어 있음';

  @override
  String get consoleIntro => '엔진을 시작하고 엔진의 프로토콜로 대화하세요.';

  @override
  String consoleStarted(String name) => '$name 시작됨';

  @override
  String get copyLog => '모두 복사';

  @override
  String get clear => '지우기';

  @override
  String get chooseEngine => '엔진 선택';

  @override
  String get consoleIdle => '실행 중 아님';

  @override
  String get hideInfo => 'info 숨기기';

  @override
  String get typeCommand => '명령 입력';

  @override
  String get startFirst => '먼저 엔진을 시작하세요';

  @override
  String get consoleEmpty =>
      '준비된 시작은 분석을, 직접 명령을 입력하려면 시작을 누르세요. 보낸 줄은 금색, 엔진의 답은 회색입니다.';

  @override
  String get consoleNoEngine => '아직 설치된 엔진이 없습니다. 엔진 페이지에서 설치한 뒤 돌아와 대화하세요.';

  @override
  String get analyse => '분석';

  @override
  String get askMove => '수 물어보기';

  @override
  String get depthLabel => '깊이';

  @override
  String get speedLabel => '속도';

  @override
  String get nodesLabel => '노드';

  @override
  String get timeLabel => '시간';

  @override
  String bestMove(String m) => '최선의 수: $m';

  @override
  String get appsIntro =>
      '여기의 모든 엔진은 다른 프로그램에서도 작동합니다. 앱을 열면 정확한 단계가 나오고, 프로그램과 인수를 바로 복사할 수 있습니다.';

  @override
  String get thisEngine => '이 엔진';

  @override
  String get assistant => '도우미';

  @override
  String get assistantTitle => '다른 프로그램에서 엔진 쓰기';

  @override
  String get assistantSub => 'Arena, Cute Chess, DroidFish, Sabaki… 단계별로';

  @override
  String get assistantIntro =>
      '두거나 분석하는 프로그램과 엔진 하나를 고르세요: 그 프로그램에 맞는 정확한 단계와 바로 복사할 수 있는 엔진 경로, 인수가 나옵니다.';

  @override
  String get assistantWhichApp => '어떤 프로그램인가요?';

  @override
  String get assistantWhichEngine => '어떤 엔진인가요?';

  @override
  String assistantDoThis(String app) => '$app에서 이렇게 하세요';

  @override
  String get assistantAllApps => '다른 기기용 프로그램도 보기';

  @override
  String get assistantThisDevice => '이 기기용 프로그램만';

  @override
  String assistantNoEngine(String app) =>
      '설치된 엔진 중 $app에서 둘 수 있는 것이 아직 없습니다. 엔진 페이지에서 해당 게임을 두는 엔진을 설치하세요.';

  @override
  String get assistantAndroidNote =>
      'Android에서는 다른 앱이 이 앱의 프로그램을 직접 시작할 수 없습니다: 엔진 서버를 켜 두고(설정, 서버) 연결하거나, 그 앱에 엔진 가져오기가 있으면 사용하세요.';

  @override
  String get compareEngines => '엔진 비교';

  @override
  String get compareSub => 'Elo, 차이, 예상 점수';

  @override
  String get compareTitle => '각 엔진은 얼마나 센가요?';

  @override
  String get compareIntro => '엔진을 누르면 나머지와 비교합니다: Elo 차이와 대국에서 예상되는 점수입니다.';

  @override
  String get ratingsChess => '체스 (CCRL)';

  @override
  String get ratingsOwn => 'BoardCraft 엔진';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2분 + 1초), 엔진별 최고 버전, 2026년 12월 5일. 여기의 엔진은 다른 버전일 수 있습니다.';

  @override
  String get ratingsOwnSource =>
      'BoardCraft 측정: 각 버전을 이전 버전과 비교, 처음 측정한 버전 = 1500. 체스 목록과 비교할 수 없습니다.';

  @override
  String get ratingsNotes =>
      '레이팅은 많은 코어에서 측정한 값입니다. 휴대폰에서는 모든 엔진이 비슷한 만큼 약해집니다. Leela Chess Zero는 그래픽 카드와 큰 신경망 기준입니다: 여기서는 프로세서에서 작은 신경망으로 실행되어 훨씬 약합니다. Maia는 해당 레이팅(1100, 1500, 1900)의 사람처럼 두며 이 목록에 없습니다.';

  @override
  String compareHow(String name) =>
      '$name 기준: + 더 셈, − 더 약함. 백분율은 이 엔진을 상대로 예상되는 점수입니다.';

  @override
  String get reference => '기준';

  @override
  String get ratingGpu => '(그래픽 카드)';

  @override
  String get learnIntro => '엔진이 생각하는 방법과 프로그램이 엔진과 대화하는 방법 — 첫 개념부터 직접 다루기까지.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => '첫걸음',
    2 => '일상 사용',
    _ => '더 깊이',
  };

  @override
  String get learnPractice => '활용하기';

  @override
  String get learnAppsSub => '프로그램 18개의 단계별 안내';

  @override
  String get learnConsoleSub => '수업의 명령을 직접 입력해 보세요';

  @override
  String get startHere => '여기서 시작';

  @override
  String get continueLearning => '다음 수업';

  @override
  String lessonsDone(int done, int all) => '수업 $all개 중 $done개 읽음';

  @override
  String minutes(int n) => '$n분';

  @override
  String nextLesson(String title) => '다음: $title';

  @override
  String get allLessonsDone => '마지막 수업이었습니다';

  @override
  String get appearance => '모양';

  @override
  String get languageLabel => '언어';

  @override
  String get systemLanguage => '시스템';

  @override
  String get accentLabel => '강조 색';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => '에메랄드',
    'ocean' => '바다',
    'violet' => '보라',
    'coral' => '산호',
    'slate' => '슬레이트',
    'rose' => '장미',
    'teal' => '청록',
    'amber' => '호박',
    _ => '황동',
  };

  @override
  String get engineServer => '엔진 서버';

  @override
  String get serverIdleNote => '중지되어 있어도 BoardCraft가 엔진이 필요할 때 다시 시작합니다.';

  @override
  String get customPort => '사용자 지정 포트';

  @override
  String get customPortNote =>
      '끔: 기본값 47811. 바꾸면 BoardCraft(설정, 엔진)에도 같은 포트를 설정하세요.';

  @override
  String get portLabel => '포트';

  @override
  String get portInvalid => '1024~65535';

  @override
  String get apply => '적용';

  @override
  String get ownEngines => '내 엔진';

  @override
  String get ownEnginesHint =>
      '이 컴퓨터의 어떤 엔진 프로그램이든 추가할 수 있습니다: 레지스트리에 등록되어 BoardCraft와 콘솔에서도 쓸 수 있습니다.';

  @override
  String get ownEnginesAndroid =>
      'Android에서는 이 앱이 받은 엔진만 실행할 수 있습니다. 내 엔진 추가는 Windows, Linux, macOS에서 됩니다.';

  @override
  String get addEngine => '엔진 추가';

  @override
  String get nameLabel => '이름';

  @override
  String get protocolLabel => '프로토콜';

  @override
  String get useElsewhere => '다른 프로그램에서 사용';

  @override
  String get useElsewhereDesktop =>
      '어떤 GUI에서든(Arena, Cute Chess, Sabaki, BanksiaGUI...) 아래 실행기를 엔진 프로그램으로 선택하세요. 엔진을 업데이트해도 경로가 그대로이며, 폴더와 인수까지 갖춰 엔진을 시작합니다.';

  @override
  String get useElsewhereAndroid =>
      '다른 앱은 엔진 서버를 통해 엔진에 연결합니다: 아래 주소에 연결해 명령을 보내면 그다음부터 연결이 엔진과 대화합니다.';

  @override
  String get launcher => '실행기';

  @override
  String get noConnection => '인터넷 연결 없음 (네 번 시도함)';

  @override
  String get secureFailed => '보안 연결을 만들 수 없습니다 (날짜와 시간을 확인하세요)';

  @override
  String get fileMissing => '파일이 아직 서버에 없습니다 (나중에 새로 고침하세요)';

  @override
  String diskProblem(String why) => '디스크에 쓸 수 없습니다: $why';

  @override
  String get serverAddress => '주소';

  @override
  String get serverCommand => '명령';

  @override
  String get launchersTitle => '다른 프로그램용 실행기';

  @override
  String get launchersBody => '설치된 엔진마다 작은 실행기 하나씩, 한 폴더에 있고 경로가 바뀌지 않습니다.';

  @override
  String get launcherFolder => '실행기 폴더';

  @override
  String get textSize => '글자 크기';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => '작게',
    'large' => '크게',
    'larger' => '더 크게',
    _ => '보통',
  };

  @override
  String get densityLabel => '간격';

  @override
  String densityName(String id) => id == 'compact' ? '좁게' : '넓게';

  @override
  String get behaviour => '동작';

  @override
  String get catalogAtStart => '시작할 때 목록 받기';

  @override
  String get catalogAtStartSub => '끔: 새로 고침을 누를 때까지 지난번 목록을 씁니다.';

  @override
  String get showClosed => '비공개 소스 엔진 보기';

  @override
  String get showClosedSub => '만든 사람의 사이트에서 받는 무료 엔진입니다.';

  @override
  String get engineDefaults => '엔진 기본값';

  @override
  String get engineDefaultsSub =>
      '이 옵션이 있는 모든 엔진에 적용됩니다. 옵션 페이지에서 따로 정하면 그 값을 씁니다.';

  @override
  String get threadsLabel => '스레드';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => '엔진 기본값';

  @override
  String deviceCores(int n) => '이 기기: 논리 코어 $n개';

  @override
  String get consoleLabel => '콘솔';

  @override
  String get consoleFontLabel => '글자 크기';

  @override
  String get consoleTimesLabel => '줄마다 앞에 시각 표시';

  @override
  String get resetSettings => '모든 설정 초기화';

  @override
  String get resetSettingsSub =>
      '모양, 동작, 엔진 기본값, 콘솔이 처음 상태로 돌아갑니다(언어와 수업은 유지).';

  @override
  String get resetDone => '설정을 초기화했습니다';

  @override
  String get gamesLabel => '게임';

  @override
  String get optionalLabel => '선택 사항';

  @override
  String get noSuchFile => '이 경로에 파일이 없습니다.';

  @override
  String get storage => '저장 공간';

  @override
  String get appFolder => '앱 폴더';

  @override
  String get usedSpace => '엔진이 쓰는 공간';

  @override
  String get registryNote => 'BoardCraft가 읽는 목록. 누르면 경로가 복사됩니다';

  @override
  String get catalogue => '목록';

  @override
  String catalogueVersion(int v, int n) => '버전 $v · 엔진 $n개';

  @override
  String get about => '정보';

  @override
  String get aboutBody =>
      '체스, 쇼기, 샹치, 바둑, 샤트란지, 만칼라 엔진을 받아 테스트하고 보관하며, BoardCraft와 다른 프로그램을 위해 실행합니다. GPL 자유 소프트웨어입니다.';

  @override
  String get navDatabases => '데이터베이스';

  @override
  String dbTotal(String n) => '데이터베이스에 대국 $n개';

  @override
  String dbGames(String n) => '대국 $n개';

  @override
  String get dbImport => '대국 가져오기';

  @override
  String get dbNew => '새로 만들기';

  @override
  String get dbNewTitle => '새 데이터베이스';

  @override
  String get dbNewHint => '빈 상태로 시작합니다: 파일을 가져오거나, 오프닝 트리에서 수순을 두고 대국으로 저장하세요.';

  @override
  String get dbCreate => '만들기';

  @override
  String get dbGame => '게임';

  @override
  String get dbGameAuto => '파일에 적힌 대로';

  @override
  String get dbSkipDoubles => '이미 있는 대국은 제외';

  @override
  String get dbMissing => '이 앱 빌드에는 데이터베이스 프로그램(bc-db)이 없습니다.';

  @override
  String get dbRetry => '다시 시도';

  @override
  String get dbEmptyTitle => '모든 판의 내 대국';

  @override
  String get dbEmptyBody =>
      'PGN, PDN, SGF, KIF, CSA 파일을 가져오거나 아래의 준비된 데이터베이스를 추가하세요.';

  @override
  String get dbExamples => '준비된 데이터베이스';

  @override
  String get dbExamplesSub => '우리 엔진끼리 둔 대국으로 앱에 들어 있습니다. 판을 누르면 추가됩니다.';

  @override
  String dbExampleTitle(String game) => '$game: 엔진 대국';

  @override
  String get dbAddAll => '모두 추가';

  @override
  String get chooseGame => '게임 선택';

  @override
  String get serverIdle => '자동 중지';

  @override
  String get serverIdleSub => '이 시간 동안 엔진을 쓰지 않았을 때.';

  @override
  String get never => '안 함';

  @override
  String get dbDownload => '대국 다운로드';

  @override
  String get dbDownloadSub => '라이선스가 분명한 곳에서 데이터베이스로 바로 받습니다.';

  @override
  String get dbNoFiles => '페이지에 파일이 없습니다. 사이트를 열어 직접 가져오세요.';

  @override
  String get openSite => '사이트 열기';

  @override
  String get positionHint => 'FEN, SFEN 또는 국면 코드';

  @override
  String get positionSet => '설정';

  @override
  String get positionBad => '이 게임의 국면이 아닙니다.';

  @override
  String get positionStart => '시작 국면';

  @override
  String get positionCopy => '국면 복사';

  @override
  String get positionPlay => '이 수 두기';

  @override
  String dbDownloading(String name) => '$name 다운로드 중';

  @override
  String dbBigFile(String size) => '이 파일은 $size입니다. 다운로드와 가져오기에 시간이 걸립니다.';

  @override
  String dbReading(String name) => '$name에 읽어 들이는 중';

  @override
  String dbReadSoFar(String n, String rate) => '대국 $n개 읽음, 초당 $rate개';

  @override
  String dbAdded(String n) => '대국 $n개를 추가했습니다.';

  @override
  String dbDoublesLeft(String n) => '$n개는 이미 있었습니다.';

  @override
  String dbOtherGame(String n) => '$n개는 다른 게임입니다.';

  @override
  String dbRefused(String n) => '$n개를 읽지 못했습니다:';

  @override
  String get dbOk => '확인';

  @override
  String get dbSave => '저장';

  @override
  String get dbDelete => '삭제';

  @override
  String get dbTabGames => '대국 목록';

  @override
  String get dbTabTree => '오프닝 트리';

  @override
  String get dbTabStats => '통계';

  @override
  String get dbTabPlayers => '기사';

  @override
  String get dbImportMore => '대국 더 가져오기';

  @override
  String get dbExport => '대국 내보내기';

  @override
  String get dbExportFiltered => '찾은 대국 내보내기';

  @override
  String dbSaved(String n, String path) => '대국 $n개를 $path에 저장했습니다';

  @override
  String get dbBackup => '백업';

  @override
  String dbBackedUp(String path) => '백업을 $path에 저장했습니다';

  @override
  String get dbRename => '이름 바꾸기';

  @override
  String get dbFindDoubles => '중복 찾기';

  @override
  String get dbNoDoubles => '중복이 없습니다.';

  @override
  String dbDoublesFound(String n) => '중복 $n개를 찾았습니다';

  @override
  String get dbDoublesBody => '대국마다 가장 완전한 기록이 남고 나머지는 휴지통으로 갑니다.';

  @override
  String get dbCheck => '데이터베이스 검사';

  @override
  String get dbHealthy => '모두 정상입니다.';

  @override
  String get dbMended => '문제를 찾아 고쳤습니다.';

  @override
  String get dbTrash => '휴지통';

  @override
  String get dbTrashEmpty => '휴지통이 비어 있습니다.';

  @override
  String get dbRestore => '되돌리기';

  @override
  String get dbRestoreAll => '모두 되돌리기';

  @override
  String get dbEmptyTrash => '휴지통 비우기';

  @override
  String get dbEmptyTrashBody => '비우면 이 대국들은 영구히 사라집니다.';

  @override
  String get dbDeleteDatabase => '데이터베이스 삭제';

  @override
  String dbRemoveTitle(String title) => '$title을(를) 삭제할까요?';

  @override
  String dbRemoveBody(String n) => '대국 $n개가 영구히 삭제됩니다. 필요할 수 있으면 먼저 백업하세요.';

  @override
  String get dbSearchHint => '기사, 대회, 오프닝, 연도';

  @override
  String get dbSearchPlayer => '기사 검색';

  @override
  String get dbFilters => '필터';

  @override
  String get dbSort => '정렬';

  @override
  String get dbSortDate => '날짜';

  @override
  String get dbSortElo => '레이팅';

  @override
  String get dbSortPlayer => '기사';

  @override
  String get dbSortEvent => '대회';

  @override
  String get dbSortOpening => '오프닝';

  @override
  String get dbSortLength => '길이';

  @override
  String get dbSortAdded => '추가한 날';

  @override
  String dbWithPosition(String line) => '$line 이후의 국면이 있는 대국';

  @override
  String get dbNoGames => '맞는 대국이 없습니다.';

  @override
  String get dbNoPlayers => '그 이름의 기사가 없습니다.';

  @override
  String dbMoves(int n) => '$n수';

  @override
  String get dbNoted => '메모 있음';

  @override
  String get dbPlayer => '기사';

  @override
  String get dbAgainst => '상대';

  @override
  String dbSideWins(String side) => '$side 승';

  @override
  String get dbDraw => '무승부';

  @override
  String get dbFrom => '시작 연도';

  @override
  String get dbTo => '끝 연도';

  @override
  String get dbMinElo => '최소 레이팅';

  @override
  String get dbBothPlayers => '두 기사 모두';

  @override
  String get dbEvent => '대회';

  @override
  String get dbOpening => '오프닝';

  @override
  String get dbDate => '날짜';

  @override
  String get dbRulesLabel => '규칙';

  @override
  String get dbOnlyNoted => '메모 있는 대국만';

  @override
  String get dbShowGames => '대국 보기';

  @override
  String dbToMove(String side) => '$side 차례';

  @override
  String get dbFirstPosition => '첫 국면';

  @override
  String get dbLastPosition => '마지막 국면';

  @override
  String get dbBack => '한 수 뒤로';

  @override
  String get dbForward => '한 수 앞으로';

  @override
  String get dbNoneFromHere => '여기서 이어진 대국이 없습니다. 판에서 수를 두어 계속하거나 뒤로 가세요.';

  @override
  String dbMoreMoves(int n) => '그리고 $n수 더';

  @override
  String dbGamesHere(String n) => '이 대국 $n개 보기';

  @override
  String get dbKeepLine => '대국으로 저장';

  @override
  String dbGameAdded(String id) => '대국 $id번으로 저장했습니다';

  @override
  String get dbWhichMove => '어떤 수인가요?';

  @override
  String get dbIndexNote => '이렇게 큰 데이터베이스에서는 트리가 각 대국의 처음 30수를 다룹니다.';

  @override
  String dbMenToPlace(int n) => '놓을 말: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      '평균 길이 $avg수, 가장 짧은 대국 $min, 가장 긴 대국 $max.';

  @override
  String get dbOpenings => '오프닝';

  @override
  String get dbYears => '연도';

  @override
  String get dbRatings => '레이팅';

  @override
  String get dbEvents => '대회';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '대국 $n개: $won승 $drew무 $lost패';

  @override
  String get dbRenamePlayer => '이름 고치기';

  @override
  String get dbCopyRecord => '기록 복사';

  @override
  String get dbEdit => '편집';

  @override
  String get dbInTrash => '휴지통으로 옮겼습니다.';

  @override
  String get dbNotes => '메모';

  @override
  String dbSide(String side) => switch (side) {
    'White' => '백',
    'Black' => '흑',
    'Red' => '홍',
    'Attackers' => '공격 측',
    'Defenders' => '수비 측',
    'Geese' => '거위',
    'Fox' => '여우',
    'First' => '첫 번째 기사',
    'Second' => '두 번째 기사',
    _ => side,
  };
}
