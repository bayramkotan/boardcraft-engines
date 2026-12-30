// Made by tool/gen_strings.py from tool/i18n/pt.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SPt extends S {
  const SPt() : super('pt');

  @override
  String get subtitle =>
      'Motores para o BoardCraft. Instale um e o BoardCraft o encontra sozinho.';

  @override
  String get all => 'Todos';

  @override
  String game(String id) => switch (id) {
    'chess' => 'Xadrez',
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'Damas turcas',
    'intl-draughts' => 'Damas internacionais',
    'checkers' => 'Checkers',
    'shatranj' => 'Shatranj',
    'mangala' => 'Mangala',
    'morris' => 'Trilha',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'A raposa e os gansos',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'Instalar';

  @override
  String get remove => 'Remover';

  @override
  String get update => 'Atualizar';

  @override
  String get updateReady => 'Atualização disponível';

  @override
  String get test => 'Testar';

  @override
  String get installed => 'Instalado';

  @override
  String get canInstall => 'Prontos para instalar';

  @override
  String get openConsole => 'Abrir no console';

  @override
  String get strength => 'Força';

  @override
  String get licenceLabel => 'Licença';

  @override
  String get sizeLabel => 'Tamanho';

  @override
  String get useAnEngine => 'Usar um motor em outro lugar';

  @override
  String get pickEngine => 'Escolha um motor para ver sua página.';

  @override
  String sinceFirst(int d) => '+$d Elo desde a primeira versão';

  @override
  String get notForDevice => 'Sem versão para este aparelho';

  @override
  String get downloading => 'Baixando';

  @override
  String answered(String name) => 'Respondeu: $name';

  @override
  String failed(String why) => 'Falhou: $why';

  @override
  String get serverOn => 'O servidor de motores está ligado';

  @override
  String get serverOff => 'O servidor de motores está parado';

  @override
  String get oldAppTitle => 'O antigo BoardCraft Engines ainda está instalado';

  @override
  String get oldAppBody =>
      'O servidor dele atrapalha este. Remova-o e baixe os motores aqui de novo.';

  @override
  String get serverAsk => 'Iniciar o servidor de motores?';

  @override
  String get serverAskBody =>
      'O BoardCraft precisa dele para jogar com os motores instalados aqui. Ele roda em segundo plano com uma notificação até você pará-lo.';

  @override
  String get rememberChoice => 'Lembrar minha escolha';

  @override
  String get no => 'Não';

  @override
  String get start => 'Iniciar';

  @override
  String get stop => 'Parar';

  @override
  String get atOpening => 'Ao abrir';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'iniciar',
    'off' => 'não iniciar',
    _ => 'perguntar',
  };

  @override
  String get serverHint =>
      'O BoardCraft joga com os motores instalados por este servidor.';

  @override
  String get desktopHint =>
      'O BoardCraft neste computador lê os motores instalados de:';

  @override
  String get source => 'Código-fonte';

  @override
  String get homepage => 'Site';

  @override
  String get engineSites => 'Sites dos motores';

  @override
  String get engineSitesSub => 'Quem os fez, seus sites e o código-fonte';

  @override
  String get engineSitesNote =>
      'Por trás de cada um destes motores há anos de trabalho. Uma visita ou uma estrela no GitHub é um agradecimento.';

  @override
  String get forManyGames => 'Para muitos jogos';

  @override
  String get refresh => 'Atualizar o catálogo';

  @override
  String engineCount(int n, int inst) => '$inst de $n motores instalados';

  @override
  String get openSource => 'Código aberto';

  @override
  String get freeware => 'Grátis, código fechado';

  @override
  String get confirmRemove => 'Remover este motor?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get search => 'Buscar motores';

  @override
  String get ai => 'IA / neural';

  @override
  String get connect => 'Conectar';

  @override
  String get connectTitle => 'Conectar';

  @override
  String get connectSub => 'como ele inicia e como uma interface fala com ele';

  @override
  String get connectHow => 'Como funciona';

  @override
  String connectStep1(String f) =>
      'O motor é um programa sem janela. Uma interface o inicia e escreve comandos $f na entrada dele, um por linha.';

  @override
  String get connectStep2 =>
      'O motor responde na saída: o nome, as opções, depois a análise e o lance escolhido.';

  @override
  String get connectStep3 =>
      'Antes da primeira busca a interface define as opções abaixo; sem elas o motor pode jogar outro jogo ou não achar sua rede.';

  @override
  String connectStep4(String f) =>
      'Qualquer interface que fale $f pode usá-lo: indique o programa e escolha $f.';

  @override
  String get connectStart => 'Iniciar';

  @override
  String get connectProgram => 'Programa';

  @override
  String get connectCommand => 'Linha de comando (teste num terminal)';

  @override
  String get connectArgs =>
      'Estes argumentos fazem parte do comando: coloque-os também no campo "argumentos" da interface.';

  @override
  String get connectInstallFirst =>
      'Instale primeiro o motor; o programa aparece neste caminho.';

  @override
  String get connectOptions => 'Opções a definir';

  @override
  String get connectAndroid =>
      'O Android só deixa este app executar os programas que baixou, então o servidor de motores os executa: conecte-se a 127.0.0.1:$hostPort neste aparelho e envie "run <id>"; depois de "ok" a conexão é o motor.';

  @override
  String get connectAndroidShell => 'no Termux, com o servidor ligado';

  @override
  String get connectAndroidApps =>
      'Uma interface Android pode fazer o mesmo por um socket ("list" devolve todos os motores instalados em JSON). O BoardCraft faz exatamente isso.';

  @override
  String get connectMacos =>
      'Ainda não há versão para macOS. O motor compila a partir do código com make e um compilador C/C++:';

  @override
  String connectSession(String f) => 'Uma primeira sessão $f';

  @override
  String get connectOtherGuis => 'Em outras interfaces';

  @override
  String connectGuiHow(String f) =>
      'No gerenciador de motores da interface: adicione um motor, escolha o programa acima, protocolo $f, e adicione argumentos e opções se houver. Toque num nome para copiar o endereço.';

  @override
  String get connectNoGui =>
      'Nenhuma outra interface joga mancala com motores ainda. O protocolo é texto puro (veja acima): um script curto pode controlá-lo.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'O BoardCraft não precisa de nada disso: ele encontra sozinho os motores instalados (registry.json no computador, o servidor de motores no Android) e os lista na escolha de motores.';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get checksumFailed =>
      'O download está corrompido (a soma de verificação não confere); não foi instalado.';

  @override
  String get benchTitle => 'Teste de velocidade';

  @override
  String get benchRunning => 'Teste de velocidade em andamento…';

  @override
  String get benchNone => 'Este motor não tem teste de velocidade.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'Velocidade: $v nós por segundo';
  }

  @override
  String get openFolder => 'Abrir a pasta';

  @override
  String get themeLabel => 'Tema';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'escuro',
    'light' => 'claro',
    'black' => 'preto',
    _ => 'sistema',
  };

  @override
  String get navEngines => 'Motores';

  @override
  String get navConsole => 'Console';

  @override
  String get navLearn => 'Aprender';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get nothingFound => 'Nenhum motor encontrado.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 motor tem atualização' : '$n motores têm atualizações';

  @override
  String get updateAll => 'Atualizar todos';

  @override
  String get ownEngine => 'Adicionado deste computador';

  @override
  String get confirmRemoveOwn =>
      'Tirar da lista? O programa continua onde está.';

  @override
  String get notInstalled => 'Não instalado';

  @override
  String get tools => 'Ferramentas';

  @override
  String get options => 'Opções';

  @override
  String get optionsSub => 'Cada ajuste do motor';

  @override
  String optionsChanged(int n) => '$n alterados em relação ao padrão';

  @override
  String get noOptionsShort => 'Este protocolo não tem opções';

  @override
  String get consoleSub => 'Fale com ele, veja-o pensar';

  @override
  String get otherApps => 'Outros apps';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki e mais';

  @override
  String get details => 'Detalhes';

  @override
  String get arguments => 'Argumentos';

  @override
  String get authorLabel => 'Autor';

  @override
  String get buildLabel => 'Build';

  @override
  String get dataFiles => 'Arquivos de dados';

  @override
  String get stepByStep => 'Guias passo a passo';

  @override
  String get optionsHint =>
      'Lidas do próprio motor. Os valores alterados ficam no registro: o BoardCraft e outros programas que o leem iniciam o motor com eles. A variante e a rede de cada jogo são definidas para você.';

  @override
  String get optionsSaved => 'Opções salvas no registro';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'Salvar: voltar ao padrão' : 'Salvar $n alterações';

  @override
  String get unsavedTitle => 'Sair sem salvar?';

  @override
  String get unsavedBody => 'As alterações feitas aqui serão perdidas.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get readAgain => 'Ler as opções de novo';

  @override
  String get resetAll => 'Tudo no padrão';

  @override
  String get resetOption => 'Voltar ao padrão';

  @override
  String get searchOptions => 'Buscar opções';

  @override
  String get noOptions => 'Este motor não oferece opções.';

  @override
  String get commonOptions => 'Mais usadas';

  @override
  String allOptions(int n) => 'Todas as outras ($n)';

  @override
  String get defaultLabel => 'padrão';

  @override
  String get empty => 'vazio';

  @override
  String get consoleIntro =>
      'Inicie um motor e fale com ele no próprio protocolo.';

  @override
  String consoleStarted(String name) => '$name iniciado';

  @override
  String get copyLog => 'Copiar tudo';

  @override
  String get clear => 'Limpar';

  @override
  String get chooseEngine => 'Escolha um motor';

  @override
  String get consoleIdle => 'parado';

  @override
  String get hideInfo => 'Ocultar info';

  @override
  String get typeCommand => 'Digite um comando';

  @override
  String get startFirst => 'Inicie primeiro o motor';

  @override
  String get consoleEmpty =>
      'Toque em Analisar para um início pronto, ou em Iniciar e digite os comandos você mesmo. O que você envia fica dourado, as respostas do motor cinza.';

  @override
  String get consoleNoEngine =>
      'Nenhum motor instalado ainda. Instale um na página Motores e volte para falar com ele.';

  @override
  String get analyse => 'Analisar';

  @override
  String get askMove => 'Pedir lance';

  @override
  String get depthLabel => 'Profundidade';

  @override
  String get speedLabel => 'Velocidade';

  @override
  String get nodesLabel => 'Nós';

  @override
  String get timeLabel => 'Tempo';

  @override
  String bestMove(String m) => 'Melhor lance: $m';

  @override
  String get appsIntro =>
      'Todo motor daqui também funciona em outros programas. Abra um app para os passos exatos; o programa e seus argumentos estão prontos para copiar.';

  @override
  String get thisEngine => 'Este motor';

  @override
  String get assistant => 'Assistente';

  @override
  String get assistantTitle => 'Usar um motor em outro programa';

  @override
  String get assistantSub =>
      'Arena, Cute Chess, DroidFish, Sabaki… passo a passo';

  @override
  String get assistantIntro =>
      'Escolha o programa em que você joga ou analisa e um dos seus motores: você vê os passos exatos para esse programa, com o caminho e os argumentos do motor prontos para copiar.';

  @override
  String get assistantWhichApp => 'Qual programa?';

  @override
  String get assistantWhichEngine => 'Qual motor?';

  @override
  String assistantDoThis(String app) => 'No $app, faça isto';

  @override
  String get assistantAllApps => 'Mostrar também programas de outros aparelhos';

  @override
  String get assistantThisDevice => 'Só programas deste aparelho';

  @override
  String assistantNoEngine(String app) =>
      'Nenhum dos seus motores instalados joga ainda no $app. Instale um que jogue esse jogo na página Motores.';

  @override
  String get assistantAndroidNote =>
      'No Android outro app não pode iniciar sozinho um programa deste app: deixe o servidor de motores ligado (Configurações, Servidor) e conecte-se a ele, ou use a importação de motores desse app, se houver.';

  @override
  String get compareEngines => 'Comparar motores';

  @override
  String get compareSub => 'Elo, diferenças e placares esperados';

  @override
  String get compareTitle => 'Quão forte é cada motor?';

  @override
  String get compareIntro =>
      'Toque em um motor para comparar os outros com ele: a diferença de Elo e o placar previsto em um match.';

  @override
  String get ratingsChess => 'Xadrez (CCRL)';

  @override
  String get ratingsOwn => 'Motores do BoardCraft';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 min + 1 s), melhor versão de cada motor, 5 de dezembro de 2026. Os motores aqui podem ser outras versões.';

  @override
  String get ratingsOwnSource =>
      'Medido pelo BoardCraft: cada versão contra a anterior, a primeira versão medida = 1500. Não comparável com a lista de xadrez.';

  @override
  String get ratingsNotes =>
      'As notas são em muitos núcleos; num celular cada motor fica mais fraco, mais ou menos na mesma medida. O Leela Chess Zero aparece com placa de vídeo e rede grande: aqui roda no processador com rede pequena e é bem mais fraco. A Maia joga como um humano da sua nota (1100, 1500, 1900) e não está nesta lista.';

  @override
  String compareHow(String name) =>
      'Comparado com $name: + mais forte, − mais fraco; a porcentagem é o placar esperado contra ele.';

  @override
  String get reference => 'referência';

  @override
  String get ratingGpu => '(placa de vídeo)';

  @override
  String get learnIntro =>
      'Como os motores pensam e como os programas falam com eles — da primeira ideia a comandar um você mesmo.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'Primeiros passos',
    2 => 'Uso diário',
    _ => 'Indo além',
  };

  @override
  String get learnPractice => 'Pôr em prática';

  @override
  String get learnAppsSub => 'Guias passo a passo para 18 programas';

  @override
  String get learnConsoleSub => 'Digite você mesmo os comandos das lições';

  @override
  String get startHere => 'Comece aqui';

  @override
  String get continueLearning => 'Próxima lição';

  @override
  String lessonsDone(int done, int all) => '$done de $all lições lidas';

  @override
  String minutes(int n) => '$n min';

  @override
  String nextLesson(String title) => 'Próxima: $title';

  @override
  String get allLessonsDone => 'Esta foi a última lição';

  @override
  String get appearance => 'Aparência';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get systemLanguage => 'Sistema';

  @override
  String get accentLabel => 'Cor de destaque';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'Esmeralda',
    'ocean' => 'Oceano',
    'violet' => 'Violeta',
    'coral' => 'Coral',
    'slate' => 'Ardósia',
    'rose' => 'Rosa',
    'teal' => 'Verde-azulado',
    'amber' => 'Âmbar',
    _ => 'Latão',
  };

  @override
  String get engineServer => 'Servidor de motores';

  @override
  String get serverIdleNote =>
      'Depois de parar, o BoardCraft inicia-o de novo assim que precisa de um motor.';

  @override
  String get customPort => 'Porta própria';

  @override
  String get customPortNote =>
      'Desligado: a padrão 47811. Se mudar, defina a mesma porta no BoardCraft (Configurações, Motores).';

  @override
  String get portLabel => 'Porta';

  @override
  String get portInvalid => 'De 1024 a 65535';

  @override
  String get apply => 'Aplicar';

  @override
  String get ownEngines => 'Seus próprios motores';

  @override
  String get ownEnginesHint =>
      'Qualquer programa de motor deste computador pode ser adicionado: ele entra no registro, assim o BoardCraft e o console também podem usá-lo.';

  @override
  String get ownEnginesAndroid =>
      'No Android só rodam motores baixados por este app; adicionar os seus funciona no Windows, Linux e macOS.';

  @override
  String get addEngine => 'Adicionar motor';

  @override
  String get nameLabel => 'Nome';

  @override
  String get protocolLabel => 'Protocolo';

  @override
  String get useElsewhere => 'Usar em outros programas';

  @override
  String get useElsewhereDesktop =>
      'Escolha o iniciador abaixo como programa do motor em qualquer interface (Arena, Cute Chess, Sabaki, BanksiaGUI...). O caminho não muda quando o motor é atualizado, e ele inicia o motor com a sua pasta e argumentos.';

  @override
  String get useElsewhereAndroid =>
      'Outros apps chegam ao motor pelo servidor de motores: conecte-se ao endereço abaixo e envie o comando; a partir daí a conexão fala com o motor.';

  @override
  String get launcher => 'Iniciador';

  @override
  String get noConnection =>
      'sem conexão com a internet (tentado quatro vezes)';

  @override
  String get secureFailed =>
      'não foi possível estabelecer a conexão segura (verifique a data e a hora)';

  @override
  String get fileMissing =>
      'o arquivo ainda não está no servidor (tente Atualizar mais tarde)';

  @override
  String diskProblem(String why) => 'não foi possível gravar no disco: $why';

  @override
  String get serverAddress => 'Endereço';

  @override
  String get serverCommand => 'Comando';

  @override
  String get launchersTitle => 'Iniciadores para outros programas';

  @override
  String get launchersBody =>
      'Um pequeno iniciador para cada motor instalado numa pasta, com um caminho que nunca muda.';

  @override
  String get launcherFolder => 'Pasta dos iniciadores';

  @override
  String get textSize => 'Tamanho do texto';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'Pequeno',
    'large' => 'Grande',
    'larger' => 'Maior',
    _ => 'Normal',
  };

  @override
  String get densityLabel => 'Densidade';

  @override
  String densityName(String id) => id == 'compact' ? 'Compacta' : 'Confortável';

  @override
  String get behaviour => 'Comportamento';

  @override
  String get catalogAtStart => 'Baixar o catálogo ao abrir';

  @override
  String get catalogAtStartSub =>
      'Desligado: a cópia anterior é usada até tocar em Atualizar.';

  @override
  String get showClosed => 'Mostrar motores de código fechado';

  @override
  String get showClosedSub =>
      'Motores gratuitos baixados dos sites dos seus autores.';

  @override
  String get engineDefaults => 'Padrões dos motores';

  @override
  String get engineDefaultsSub =>
      'Todo motor que tem a opção recebe estes valores, a menos que você defina um próprio na página de opções dele.';

  @override
  String get threadsLabel => 'Threads';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => 'Valor do motor';

  @override
  String deviceCores(int n) => 'Este dispositivo: $n núcleos lógicos';

  @override
  String get consoleLabel => 'Console';

  @override
  String get consoleFontLabel => 'Tamanho do texto';

  @override
  String get consoleTimesLabel => 'Hora antes de cada linha';

  @override
  String get resetSettings => 'Redefinir todas as configurações';

  @override
  String get resetSettingsSub =>
      'Aparência, comportamento, padrões dos motores e console voltam ao padrão (idioma e lições ficam).';

  @override
  String get resetDone => 'Configurações redefinidas';

  @override
  String get gamesLabel => 'Jogos';

  @override
  String get optionalLabel => 'opcional';

  @override
  String get noSuchFile => 'Não há arquivo neste caminho.';

  @override
  String get storage => 'Armazenamento';

  @override
  String get appFolder => 'Pasta do app';

  @override
  String get usedSpace => 'Espaço usado pelos motores';

  @override
  String get registryNote =>
      'A lista que o BoardCraft lê; toque para copiar o caminho';

  @override
  String get catalogue => 'Catálogo';

  @override
  String catalogueVersion(int v, int n) => 'Versão $v · $n motores';

  @override
  String get about => 'Sobre';

  @override
  String get aboutBody =>
      'Baixa, testa e mantém atualizados os motores de xadrez, shogi, xiangqi, go, shatranj e mangala, e os executa para o BoardCraft e qualquer outro programa. Software livre sob a GPL.';

  @override
  String get navDatabases => 'Bancos de dados';

  @override
  String dbTotal(String n) => '$n partidas nos seus bancos de dados';

  @override
  String dbGames(String n) => '$n partidas';

  @override
  String get dbImport => 'Importar partidas';

  @override
  String get dbNew => 'Novo';

  @override
  String get dbNewTitle => 'Novo banco de dados';

  @override
  String get dbNewHint =>
      'Começa vazio: importe arquivos ou jogue uma linha na árvore de aberturas e guarde-a como partida.';

  @override
  String get dbCreate => 'Criar';

  @override
  String get dbGame => 'Jogo';

  @override
  String get dbGameAuto => 'Conforme o arquivo';

  @override
  String get dbSkipDoubles => 'Ignorar partidas que já existem';

  @override
  String get dbMissing =>
      'O programa de bancos de dados (bc-db) não está nesta versão do aplicativo.';

  @override
  String get dbRetry => 'Tentar de novo';

  @override
  String get dbEmptyTitle => 'Suas partidas, em todos os tabuleiros';

  @override
  String get dbEmptyBody =>
      'Importe arquivos PGN, PDN, SGF, KIF ou CSA, ou adicione um dos bancos prontos abaixo.';

  @override
  String get dbExamples => 'Bancos prontos';

  @override
  String get dbExamplesSub =>
      'Partidas dos nossos motores contra si mesmos; vêm com o aplicativo. Toque num tabuleiro para adicionar.';

  @override
  String dbExampleTitle(String game) => '$game: partidas de motores';

  @override
  String get dbAddAll => 'Adicionar todos';

  @override
  String get chooseGame => 'Escolher um jogo';

  @override
  String get serverIdle => 'Para sozinho';

  @override
  String get serverIdleSub =>
      'Quando nenhum motor foi usado durante este tempo.';

  @override
  String get never => 'Nunca';

  @override
  String get dbDownload => 'Baixar partidas';

  @override
  String get dbDownloadSub =>
      'De sites com licença clara, diretamente para uma base de dados.';

  @override
  String get dbNoFiles =>
      'A página não lista arquivos. Abra o site e importe um arquivo você mesmo.';

  @override
  String get openSite => 'Abrir o site';

  @override
  String get positionHint => 'FEN, SFEN ou código da posição';

  @override
  String get positionSet => 'Montar';

  @override
  String get positionBad => 'Isto não é uma posição deste jogo.';

  @override
  String get positionStart => 'Posição inicial';

  @override
  String get positionCopy => 'Copiar a posição';

  @override
  String get positionPlay => 'Jogar este lance';

  @override
  String dbDownloading(String name) => 'Baixando $name';

  @override
  String dbBigFile(String size) =>
      'Este arquivo tem $size. Baixar e importar demora um pouco.';

  @override
  String dbReading(String name) => 'Lendo para $name';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n partidas lidas, $rate por segundo';

  @override
  String dbAdded(String n) => '$n partidas adicionadas.';

  @override
  String dbDoublesLeft(String n) => '$n já existiam.';

  @override
  String dbOtherGame(String n) => '$n são de outro jogo.';

  @override
  String dbRefused(String n) => '$n não puderam ser lidas:';

  @override
  String get dbOk => 'OK';

  @override
  String get dbSave => 'Salvar';

  @override
  String get dbDelete => 'Excluir';

  @override
  String get dbTabGames => 'Partidas';

  @override
  String get dbTabTree => 'Árvore de aberturas';

  @override
  String get dbTabStats => 'Estatísticas';

  @override
  String get dbTabPlayers => 'Jogadores';

  @override
  String get dbImportMore => 'Importar mais partidas';

  @override
  String get dbExport => 'Exportar as partidas';

  @override
  String get dbExportFiltered => 'Exportar as partidas encontradas';

  @override
  String dbSaved(String n, String path) => '$n partidas salvas em $path';

  @override
  String get dbBackup => 'Fazer backup';

  @override
  String dbBackedUp(String path) => 'Backup salvo em $path';

  @override
  String get dbRename => 'Renomear';

  @override
  String get dbFindDoubles => 'Procurar duplicados';

  @override
  String get dbNoDoubles => 'Nenhum duplicado.';

  @override
  String dbDoublesFound(String n) => '$n duplicados encontrados';

  @override
  String get dbDoublesBody =>
      'Fica o registro mais completo de cada partida; os outros vão para a lixeira.';

  @override
  String get dbCheck => 'Verificar o banco';

  @override
  String get dbHealthy => 'Está tudo em ordem.';

  @override
  String get dbMended => 'Problemas encontrados e corrigidos.';

  @override
  String get dbTrash => 'Lixeira';

  @override
  String get dbTrashEmpty => 'A lixeira está vazia.';

  @override
  String get dbRestore => 'Restaurar';

  @override
  String get dbRestoreAll => 'Restaurar todas';

  @override
  String get dbEmptyTrash => 'Esvaziar a lixeira';

  @override
  String get dbEmptyTrashBody => 'Depois disso, essas partidas não voltam.';

  @override
  String get dbDeleteDatabase => 'Excluir o banco de dados';

  @override
  String dbRemoveTitle(String title) => 'Excluir $title?';

  @override
  String dbRemoveBody(String n) =>
      'As $n partidas são excluídas para sempre. Faça antes um backup se puder precisar delas.';

  @override
  String get dbSearchHint => 'Jogador, torneio, abertura, ano';

  @override
  String get dbSearchPlayer => 'Procurar jogadores';

  @override
  String get dbFilters => 'Filtros';

  @override
  String get dbSort => 'Ordenar';

  @override
  String get dbSortDate => 'Data';

  @override
  String get dbSortElo => 'Rating';

  @override
  String get dbSortPlayer => 'Jogador';

  @override
  String get dbSortEvent => 'Torneio';

  @override
  String get dbSortOpening => 'Abertura';

  @override
  String get dbSortLength => 'Duração';

  @override
  String get dbSortAdded => 'Adição';

  @override
  String dbWithPosition(String line) => 'Com a posição após $line';

  @override
  String get dbNoGames => 'Nenhuma partida corresponde.';

  @override
  String get dbNoPlayers => 'Nenhum jogador com esse nome.';

  @override
  String dbMoves(int n) => '$n lances';

  @override
  String get dbNoted => 'com notas';

  @override
  String get dbPlayer => 'Jogador';

  @override
  String get dbAgainst => 'Contra';

  @override
  String dbSideWins(String side) => 'Vence $side';

  @override
  String get dbDraw => 'Empate';

  @override
  String get dbFrom => 'Do ano';

  @override
  String get dbTo => 'Até o ano';

  @override
  String get dbMinElo => 'Rating mínimo';

  @override
  String get dbBothPlayers => 'Os dois jogadores';

  @override
  String get dbEvent => 'Torneio';

  @override
  String get dbOpening => 'Abertura';

  @override
  String get dbDate => 'Data';

  @override
  String get dbRulesLabel => 'Regras';

  @override
  String get dbOnlyNoted => 'Só partidas com notas';

  @override
  String get dbShowGames => 'Mostrar as partidas';

  @override
  String dbToMove(String side) => 'Joga $side';

  @override
  String get dbFirstPosition => 'Posição inicial';

  @override
  String get dbLastPosition => 'Posição final';

  @override
  String get dbBack => 'Um lance atrás';

  @override
  String get dbForward => 'Um lance adiante';

  @override
  String get dbNoneFromHere =>
      'Nenhuma partida continuou daqui. Jogue um lance no tabuleiro ou volte.';

  @override
  String dbMoreMoves(int n) => 'e mais $n lances';

  @override
  String dbGamesHere(String n) => 'Mostrar estas $n partidas';

  @override
  String get dbKeepLine => 'Guardar como partida';

  @override
  String dbGameAdded(String id) => 'Guardada como partida $id';

  @override
  String get dbWhichMove => 'Qual lance?';

  @override
  String get dbIndexNote =>
      'Num banco tão grande, a árvore cobre os primeiros 30 meios-lances de cada partida.';

  @override
  String dbMenToPlace(int n) => 'Peças a colocar: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'Duração média de $avg lances; a mais curta $min, a mais longa $max.';

  @override
  String get dbOpenings => 'Aberturas';

  @override
  String get dbYears => 'Anos';

  @override
  String get dbRatings => 'Ratings';

  @override
  String get dbEvents => 'Torneios';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n partidas: $won vitórias, $drew empates, $lost derrotas';

  @override
  String get dbRenamePlayer => 'Corrigir o nome';

  @override
  String get dbCopyRecord => 'Copiar a partida';

  @override
  String get dbEdit => 'Editar';

  @override
  String get dbInTrash => 'Movida para a lixeira.';

  @override
  String get dbNotes => 'Notas';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'Brancas',
    'Black' => 'Pretas',
    'Red' => 'Vermelhas',
    'Attackers' => 'Atacantes',
    'Defenders' => 'Defensores',
    'Geese' => 'Gansos',
    'Fox' => 'Raposa',
    'First' => 'Primeiro jogador',
    'Second' => 'Segundo jogador',
    _ => side,
  };
}
