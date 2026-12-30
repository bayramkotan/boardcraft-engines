// Made by tool/gen_strings.py from tool/i18n/es.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SEs extends S {
  const SEs() : super('es');

  @override
  String get subtitle =>
      'Motores para BoardCraft. Instala uno y BoardCraft lo encuentra solo.';

  @override
  String get all => 'Todos';

  @override
  String game(String id) => switch (id) {
    'chess' => 'Ajedrez',
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'Damas turcas',
    'intl-draughts' => 'Damas internacionales',
    'checkers' => 'Checkers',
    'shatranj' => 'Shatranj',
    'mangala' => 'Mangala',
    'morris' => 'Juego del molino',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'El zorro y las ocas',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'Instalar';

  @override
  String get remove => 'Quitar';

  @override
  String get update => 'Actualizar';

  @override
  String get updateReady => 'Actualización disponible';

  @override
  String get test => 'Probar';

  @override
  String get installed => 'Instalado';

  @override
  String get canInstall => 'Listos para instalar';

  @override
  String get openConsole => 'Abrir en la consola';

  @override
  String get strength => 'Fuerza';

  @override
  String get licenceLabel => 'Licencia';

  @override
  String get sizeLabel => 'Tamaño';

  @override
  String get useAnEngine => 'Usar un motor en otro programa';

  @override
  String get pickEngine => 'Elija un motor para ver su página.';

  @override
  String sinceFirst(int d) => '+$d Elo desde la primera versión';

  @override
  String get notForDevice => 'No hay versión para este dispositivo';

  @override
  String get downloading => 'Descargando';

  @override
  String answered(String name) => 'Respondió: $name';

  @override
  String failed(String why) => 'Falló: $why';

  @override
  String get serverOn => 'El servidor de motores está en marcha';

  @override
  String get serverOff => 'El servidor de motores está detenido';

  @override
  String get oldAppTitle => 'El antiguo BoardCraft Engines sigue instalado';

  @override
  String get oldAppBody =>
      'Su servidor estorba a este. Elimínalo y descarga aquí de nuevo sus motores.';

  @override
  String get serverAsk => '¿Iniciar el servidor de motores?';

  @override
  String get serverAskBody =>
      'BoardCraft lo necesita para jugar con los motores instalados aquí. Funciona en segundo plano con una notificación hasta que lo detengas.';

  @override
  String get rememberChoice => 'Recordar mi elección';

  @override
  String get no => 'No';

  @override
  String get start => 'Iniciar';

  @override
  String get stop => 'Detener';

  @override
  String get atOpening => 'Al abrir';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'iniciar',
    'off' => 'no iniciar',
    _ => 'preguntar',
  };

  @override
  String get serverHint =>
      'BoardCraft juega con los motores instalados a través de este servidor.';

  @override
  String get desktopHint =>
      'BoardCraft en este ordenador lee los motores instalados de:';

  @override
  String get source => 'Código fuente';

  @override
  String get homepage => 'Sitio web';

  @override
  String get engineSites => 'Sitios web de los motores';

  @override
  String get engineSitesSub =>
      'Quién los hizo, sus sitios web y su código fuente';

  @override
  String get engineSitesNote =>
      'Detrás de cada uno de estos motores hay años de trabajo. Una visita o una estrella en GitHub es una forma de dar las gracias.';

  @override
  String get forManyGames => 'Para muchos juegos';

  @override
  String get refresh => 'Actualizar el catálogo';

  @override
  String engineCount(int n, int inst) => '$inst de $n motores instalados';

  @override
  String get openSource => 'Código abierto';

  @override
  String get freeware => 'Gratis, código cerrado';

  @override
  String get confirmRemove => '¿Quitar este motor?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get search => 'Buscar motores';

  @override
  String get ai => 'IA / neuronal';

  @override
  String get connect => 'Conectar';

  @override
  String get connectTitle => 'Conectar';

  @override
  String get connectSub => 'cómo arranca y cómo le habla cualquier interfaz';

  @override
  String get connectHow => 'Cómo funciona';

  @override
  String connectStep1(String f) =>
      'El motor es un programa sin ventana. Una interfaz lo inicia y escribe órdenes $f en su entrada, una por línea.';

  @override
  String get connectStep2 =>
      'El motor responde en su salida: su nombre, sus opciones, luego su análisis y la jugada elegida.';

  @override
  String get connectStep3 =>
      'Antes de la primera búsqueda la interfaz fija las opciones de abajo; sin ellas el motor puede jugar otro juego o no encontrar su red.';

  @override
  String connectStep4(String f) =>
      'Cualquier interfaz que hable $f puede usarlo: indica el programa y elige $f.';

  @override
  String get connectStart => 'Iniciarlo';

  @override
  String get connectProgram => 'Programa';

  @override
  String get connectCommand => 'Línea de órdenes (pruébala en un terminal)';

  @override
  String get connectArgs =>
      'Estos argumentos forman parte de la orden: escríbelos también en el campo "argumentos" de la interfaz.';

  @override
  String get connectInstallFirst =>
      'Instala primero el motor; el programa aparece en esta ruta.';

  @override
  String get connectOptions => 'Opciones que fijar';

  @override
  String get connectAndroid =>
      'Android solo deja a esta app ejecutar los programas que descargó, así que su servidor de motores los ejecuta: conéctate a 127.0.0.1:$hostPort en este dispositivo y envía "run <id>"; tras "ok" la conexión es el motor.';

  @override
  String get connectAndroidShell => 'en Termux, con el servidor en marcha';

  @override
  String get connectAndroidApps =>
      'Una interfaz de Android puede hacer lo mismo con un socket ("list" da todos los motores instalados en JSON). BoardCraft hace exactamente eso.';

  @override
  String get connectMacos =>
      'Aún no hay versión para macOS. El motor se compila desde su código con make y un compilador C/C++:';

  @override
  String connectSession(String f) => 'Una primera sesión $f';

  @override
  String get connectOtherGuis => 'En otras interfaces';

  @override
  String connectGuiHow(String f) =>
      'En el gestor de motores de la interfaz: añade un motor, elige el programa de arriba, protocolo $f, y añade argumentos y opciones si los hay. Toca un nombre para copiar su dirección.';

  @override
  String get connectNoGui =>
      'Ninguna otra interfaz juega mancala con motores todavía. El protocolo es texto plano (ver arriba): un script corto puede manejarlo.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft no necesita nada de esto: encuentra solo los motores instalados (registry.json en el ordenador, el servidor de motores en Android) y los muestra en su elección de motores.';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get checksumFailed =>
      'La descarga está dañada (la suma de comprobación no coincide); no se instaló.';

  @override
  String get benchTitle => 'Prueba de velocidad';

  @override
  String get benchRunning => 'Prueba de velocidad en curso…';

  @override
  String get benchNone => 'Este motor no tiene prueba de velocidad.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'Velocidad: $v nodos por segundo';
  }

  @override
  String get openFolder => 'Abrir la carpeta';

  @override
  String get themeLabel => 'Tema';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'oscuro',
    'light' => 'claro',
    'black' => 'negro',
    _ => 'sistema',
  };

  @override
  String get navEngines => 'Motores';

  @override
  String get navConsole => 'Consola';

  @override
  String get navLearn => 'Aprender';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get nothingFound => 'Ningún motor coincide.';

  @override
  String updatesWaiting(int n) => n == 1
      ? '1 motor tiene actualización'
      : '$n motores tienen actualizaciones';

  @override
  String get updateAll => 'Actualizar todos';

  @override
  String get ownEngine => 'Añadido desde este ordenador';

  @override
  String get confirmRemoveOwn =>
      '¿Quitarlo de la lista? El programa sigue donde está.';

  @override
  String get notInstalled => 'No instalado';

  @override
  String get tools => 'Herramientas';

  @override
  String get options => 'Opciones';

  @override
  String get optionsSub => 'Cada ajuste del motor';

  @override
  String optionsChanged(int n) => '$n cambiados respecto al valor por defecto';

  @override
  String get noOptionsShort => 'Este protocolo no tiene opciones';

  @override
  String get consoleSub => 'Háblale, mira cómo piensa';

  @override
  String get otherApps => 'Otras apps';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki y más';

  @override
  String get details => 'Detalles';

  @override
  String get arguments => 'Argumentos';

  @override
  String get authorLabel => 'Autor';

  @override
  String get buildLabel => 'Compilación';

  @override
  String get dataFiles => 'Archivos de datos';

  @override
  String get stepByStep => 'Guías paso a paso';

  @override
  String get optionsHint =>
      'Leídas del propio motor. Los valores cambiados se guardan en el registro: BoardCraft y otros programas que lo leen inician el motor con ellos. La variante y la red de cada juego se fijan por ti.';

  @override
  String get optionsSaved => 'Opciones guardadas en el registro';

  @override
  String saveOptions(int n) => n == 0
      ? 'Guardar: volver a los valores por defecto'
      : 'Guardar $n cambios';

  @override
  String get unsavedTitle => '¿Salir sin guardar?';

  @override
  String get unsavedBody => 'Se perderán los cambios hechos aquí.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get readAgain => 'Volver a leer las opciones';

  @override
  String get resetAll => 'Todo por defecto';

  @override
  String get resetOption => 'Volver al valor por defecto';

  @override
  String get searchOptions => 'Buscar opciones';

  @override
  String get noOptions => 'Este motor no ofrece opciones.';

  @override
  String get commonOptions => 'Las más usadas';

  @override
  String allOptions(int n) => 'Todas las demás ($n)';

  @override
  String get defaultLabel => 'por defecto';

  @override
  String get empty => 'vacío';

  @override
  String get consoleIntro =>
      'Inicia un motor y háblale en su propio protocolo.';

  @override
  String consoleStarted(String name) => '$name iniciado';

  @override
  String get copyLog => 'Copiar todo';

  @override
  String get clear => 'Borrar';

  @override
  String get chooseEngine => 'Elige un motor';

  @override
  String get consoleIdle => 'parado';

  @override
  String get hideInfo => 'Ocultar info';

  @override
  String get typeCommand => 'Escribe una orden';

  @override
  String get startFirst => 'Inicia primero el motor';

  @override
  String get consoleEmpty =>
      'Pulsa Analizar para un inicio listo, o Iniciar y escribe tú las órdenes. Lo que envías sale en dorado, las respuestas del motor en gris.';

  @override
  String get consoleNoEngine =>
      'Aún no hay motores instalados. Instala uno en la página Motores y vuelve para hablarle.';

  @override
  String get analyse => 'Analizar';

  @override
  String get askMove => 'Pedir jugada';

  @override
  String get depthLabel => 'Profundidad';

  @override
  String get speedLabel => 'Velocidad';

  @override
  String get nodesLabel => 'Nodos';

  @override
  String get timeLabel => 'Tiempo';

  @override
  String bestMove(String m) => 'Mejor jugada: $m';

  @override
  String get appsIntro =>
      'Todos los motores de aquí funcionan también en otros programas. Abre una app para ver los pasos exactos; el programa y sus argumentos están listos para copiar.';

  @override
  String get thisEngine => 'Este motor';

  @override
  String get assistant => 'Asistente';

  @override
  String get assistantTitle => 'Usar un motor en otro programa';

  @override
  String get assistantSub =>
      'Arena, Cute Chess, DroidFish, Sabaki… paso a paso';

  @override
  String get assistantIntro =>
      'Elija el programa en el que juega o analiza y uno de sus motores: verá los pasos exactos para ese programa, con la ruta y los argumentos del motor listos para copiar.';

  @override
  String get assistantWhichApp => '¿Qué programa?';

  @override
  String get assistantWhichEngine => '¿Qué motor?';

  @override
  String assistantDoThis(String app) => 'En $app, haga esto';

  @override
  String get assistantAllApps =>
      'Mostrar también programas de otros dispositivos';

  @override
  String get assistantThisDevice => 'Solo programas de este dispositivo';

  @override
  String assistantNoEngine(String app) =>
      'Ninguno de sus motores instalados juega aún en $app. Instale uno que juegue a ese juego desde la página Motores.';

  @override
  String get assistantAndroidNote =>
      'En Android otra app no puede iniciar por sí misma un programa de esta app: mantenga el servidor de motores encendido (Ajustes, Servidor) y conéctese a él, o use la importación de motores de esa app si la tiene.';

  @override
  String get compareEngines => 'Comparar motores';

  @override
  String get compareSub => 'Elo, diferencias y puntuaciones esperadas';

  @override
  String get compareTitle => '¿Qué tan fuerte es cada motor?';

  @override
  String get compareIntro =>
      'Toque un motor para comparar los demás con él: la diferencia de Elo y la puntuación que predice en un match.';

  @override
  String get ratingsChess => 'Ajedrez (CCRL)';

  @override
  String get ratingsOwn => 'Motores de BoardCraft';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 min + 1 s), mejor versión de cada motor, 5 de diciembre de 2026. Los motores de aquí pueden ser otras versiones.';

  @override
  String get ratingsOwnSource =>
      'Medido por BoardCraft: cada versión contra la anterior, la primera versión medida = 1500. No comparable con la lista de ajedrez.';

  @override
  String get ratingsNotes =>
      'Las puntuaciones son con muchos núcleos; en un teléfono cada motor es más débil, más o menos en la misma medida. Leela Chess Zero figura con tarjeta gráfica y una red grande: aquí corre en el procesador con una red pequeña y es mucho más débil. Maia juega como un humano de su puntuación (1100, 1500, 1900) y no está en esta lista.';

  @override
  String compareHow(String name) =>
      'Comparado con $name: + más fuerte, − más débil; el porcentaje es la puntuación esperada contra él.';

  @override
  String get reference => 'referencia';

  @override
  String get ratingGpu => '(tarjeta gráfica)';

  @override
  String get learnIntro =>
      'Cómo piensan los motores y cómo les hablan los programas: de la primera idea a manejar uno tú mismo.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'Primeros pasos',
    2 => 'Uso diario',
    _ => 'Más allá',
  };

  @override
  String get learnPractice => 'Ponlo en práctica';

  @override
  String get learnAppsSub => 'Guías paso a paso para 18 programas';

  @override
  String get learnConsoleSub => 'Escribe tú las órdenes de las lecciones';

  @override
  String get startHere => 'Empiece aquí';

  @override
  String get continueLearning => 'Siguiente lección';

  @override
  String lessonsDone(int done, int all) => '$done de $all lecciones leídas';

  @override
  String minutes(int n) => '$n min';

  @override
  String nextLesson(String title) => 'Siguiente: $title';

  @override
  String get allLessonsDone => 'Esa fue la última lección';

  @override
  String get appearance => 'Apariencia';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get systemLanguage => 'Sistema';

  @override
  String get accentLabel => 'Color de acento';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'Esmeralda',
    'ocean' => 'Océano',
    'violet' => 'Violeta',
    'coral' => 'Coral',
    'slate' => 'Pizarra',
    'rose' => 'Rosa',
    'teal' => 'Verde azulado',
    'amber' => 'Ámbar',
    _ => 'Latón',
  };

  @override
  String get engineServer => 'Servidor de motores';

  @override
  String get serverIdleNote =>
      'Cuando se ha detenido, BoardCraft lo vuelve a iniciar en cuanto necesita un motor.';

  @override
  String get customPort => 'Puerto propio';

  @override
  String get customPortNote =>
      'Apagado: el predeterminado 47811. Si lo cambia, ponga el mismo puerto en BoardCraft (Ajustes, Motores).';

  @override
  String get portLabel => 'Puerto';

  @override
  String get portInvalid => 'De 1024 a 65535';

  @override
  String get apply => 'Aplicar';

  @override
  String get ownEngines => 'Tus propios motores';

  @override
  String get ownEnginesHint =>
      'Se puede añadir cualquier programa de motor de este ordenador: entra en el registro, así BoardCraft y la consola también pueden usarlo.';

  @override
  String get ownEnginesAndroid =>
      'En Android solo pueden ejecutarse los motores que descargó esta app; añadir los tuyos funciona en Windows, Linux y macOS.';

  @override
  String get addEngine => 'Añadir un motor';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get protocolLabel => 'Protocolo';

  @override
  String get useElsewhere => 'Usar en otros programas';

  @override
  String get useElsewhereDesktop =>
      'Elija el lanzador de abajo como programa del motor en cualquier interfaz (Arena, Cute Chess, Sabaki, BanksiaGUI...). Su ruta no cambia al actualizar el motor y lo inicia con su carpeta y sus argumentos.';

  @override
  String get useElsewhereAndroid =>
      'Otras apps llegan al motor a través del servidor de motores: conéctese a la dirección de abajo y envíe el comando; desde entonces la conexión habla con el motor.';

  @override
  String get launcher => 'Lanzador';

  @override
  String get noConnection =>
      'sin conexión a internet (se intentó cuatro veces)';

  @override
  String get secureFailed =>
      'no se pudo establecer la conexión segura (revise la fecha y la hora)';

  @override
  String get fileMissing =>
      'el archivo aún no está en el servidor (pruebe Actualizar más tarde)';

  @override
  String diskProblem(String why) => 'no se pudo escribir en el disco: $why';

  @override
  String get serverAddress => 'Dirección';

  @override
  String get serverCommand => 'Comando';

  @override
  String get launchersTitle => 'Lanzadores para otros programas';

  @override
  String get launchersBody =>
      'Un pequeño lanzador por cada motor instalado en una carpeta, con una ruta que nunca cambia.';

  @override
  String get launcherFolder => 'Carpeta de lanzadores';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'Pequeño',
    'large' => 'Grande',
    'larger' => 'Más grande',
    _ => 'Normal',
  };

  @override
  String get densityLabel => 'Densidad';

  @override
  String densityName(String id) => id == 'compact' ? 'Compacta' : 'Cómoda';

  @override
  String get behaviour => 'Comportamiento';

  @override
  String get catalogAtStart => 'Descargar el catálogo al iniciar';

  @override
  String get catalogAtStartSub =>
      'Desactivado: se usa la copia anterior hasta que pulse Actualizar.';

  @override
  String get showClosed => 'Mostrar motores de código cerrado';

  @override
  String get showClosedSub =>
      'Motores gratuitos descargados de las webs de sus autores.';

  @override
  String get engineDefaults => 'Valores por defecto de los motores';

  @override
  String get engineDefaultsSub =>
      'Todo motor que tenga la opción recibe estos valores, salvo que le dé uno propio en su página de opciones.';

  @override
  String get threadsLabel => 'Hilos';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => 'Valor del motor';

  @override
  String deviceCores(int n) => 'Este dispositivo: $n núcleos lógicos';

  @override
  String get consoleLabel => 'Consola';

  @override
  String get consoleFontLabel => 'Tamaño del texto';

  @override
  String get consoleTimesLabel => 'Hora antes de cada línea';

  @override
  String get resetSettings => 'Restablecer todos los ajustes';

  @override
  String get resetSettingsSub =>
      'Aspecto, comportamiento, valores de los motores y consola vuelven a sus valores por defecto (el idioma y las lecciones se mantienen).';

  @override
  String get resetDone => 'Ajustes restablecidos';

  @override
  String get gamesLabel => 'Juegos';

  @override
  String get optionalLabel => 'opcional';

  @override
  String get noSuchFile => 'No hay ningún archivo en esta ruta.';

  @override
  String get storage => 'Almacenamiento';

  @override
  String get appFolder => 'Carpeta de la app';

  @override
  String get usedSpace => 'Espacio usado por los motores';

  @override
  String get registryNote =>
      'La lista que lee BoardCraft; toca para copiar su ruta';

  @override
  String get catalogue => 'Catálogo';

  @override
  String catalogueVersion(int v, int n) => 'Versión $v · $n motores';

  @override
  String get about => 'Acerca de';

  @override
  String get aboutBody =>
      'Descarga, prueba y mantiene al día los motores de ajedrez, shogi, xiangqi, go, shatranj y mangala, y los ejecuta para BoardCraft y cualquier otro programa. Software libre bajo la GPL.';

  @override
  String get navDatabases => 'Bases de datos';

  @override
  String dbTotal(String n) => '$n partidas en sus bases de datos';

  @override
  String dbGames(String n) => '$n partidas';

  @override
  String get dbImport => 'Importar partidas';

  @override
  String get dbNew => 'Nueva';

  @override
  String get dbNewTitle => 'Nueva base de datos';

  @override
  String get dbNewHint =>
      'Empieza vacía: importe archivos o juegue una línea en el árbol de aperturas y guárdela como partida.';

  @override
  String get dbCreate => 'Crear';

  @override
  String get dbGame => 'Juego';

  @override
  String get dbGameAuto => 'Según el archivo';

  @override
  String get dbSkipDoubles => 'Omitir las partidas que ya están';

  @override
  String get dbMissing =>
      'El programa de bases de datos (bc-db) no está en esta versión de la aplicación.';

  @override
  String get dbRetry => 'Reintentar';

  @override
  String get dbEmptyTitle => 'Sus partidas, en todos los tableros';

  @override
  String get dbEmptyBody =>
      'Importe archivos PGN, PDN, SGF, KIF o CSA, o añada una de las bases listas de abajo.';

  @override
  String get dbExamples => 'Bases listas';

  @override
  String get dbExamplesSub =>
      'Partidas de nuestros motores contra sí mismos; vienen con la aplicación. Toque un tablero para añadir una.';

  @override
  String dbExampleTitle(String game) => '$game: partidas de motores';

  @override
  String get dbAddAll => 'Añadir todas';

  @override
  String get chooseGame => 'Elige un juego';

  @override
  String get serverIdle => 'Se detiene solo';

  @override
  String get serverIdleSub =>
      'Cuando no se ha usado ningún motor durante este tiempo.';

  @override
  String get never => 'Nunca';

  @override
  String get dbDownload => 'Descargar partidas';

  @override
  String get dbDownloadSub =>
      'De sitios con licencia clara, directamente a una base de datos.';

  @override
  String get dbNoFiles =>
      'La página no muestra archivos. Abre el sitio e importa un archivo tú mismo.';

  @override
  String get openSite => 'Abrir el sitio';

  @override
  String get positionHint => 'FEN, SFEN o código de posición';

  @override
  String get positionSet => 'Poner';

  @override
  String get positionBad => 'No es una posición de este juego.';

  @override
  String get positionStart => 'Posición inicial';

  @override
  String get positionCopy => 'Copiar la posición';

  @override
  String get positionPlay => 'Jugar esta jugada';

  @override
  String dbDownloading(String name) => 'Descargando $name';

  @override
  String dbBigFile(String size) =>
      'Este archivo ocupa $size. La descarga y la importación tardan un rato.';

  @override
  String dbReading(String name) => 'Leyendo en $name';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n partidas leídas, $rate por segundo';

  @override
  String dbAdded(String n) => '$n partidas añadidas.';

  @override
  String dbDoublesLeft(String n) => '$n ya estaban.';

  @override
  String dbOtherGame(String n) => '$n son de otro juego.';

  @override
  String dbRefused(String n) => '$n no se pudieron leer:';

  @override
  String get dbOk => 'Aceptar';

  @override
  String get dbSave => 'Guardar';

  @override
  String get dbDelete => 'Eliminar';

  @override
  String get dbTabGames => 'Partidas';

  @override
  String get dbTabTree => 'Árbol de aperturas';

  @override
  String get dbTabStats => 'Estadísticas';

  @override
  String get dbTabPlayers => 'Jugadores';

  @override
  String get dbImportMore => 'Importar más partidas';

  @override
  String get dbExport => 'Exportar las partidas';

  @override
  String get dbExportFiltered => 'Exportar las partidas encontradas';

  @override
  String dbSaved(String n, String path) => '$n partidas guardadas en $path';

  @override
  String get dbBackup => 'Copia de seguridad';

  @override
  String dbBackedUp(String path) => 'Copia guardada en $path';

  @override
  String get dbRename => 'Cambiar nombre';

  @override
  String get dbFindDoubles => 'Buscar duplicados';

  @override
  String get dbNoDoubles => 'No hay duplicados.';

  @override
  String dbDoublesFound(String n) => '$n duplicados encontrados';

  @override
  String get dbDoublesBody =>
      'Queda el registro más completo de cada partida; los demás van a la papelera.';

  @override
  String get dbCheck => 'Comprobar la base';

  @override
  String get dbHealthy => 'Todo está en orden.';

  @override
  String get dbMended => 'Se encontraron problemas y se repararon.';

  @override
  String get dbTrash => 'Papelera';

  @override
  String get dbTrashEmpty => 'La papelera está vacía.';

  @override
  String get dbRestore => 'Restaurar';

  @override
  String get dbRestoreAll => 'Restaurar todas';

  @override
  String get dbEmptyTrash => 'Vaciar la papelera';

  @override
  String get dbEmptyTrashBody =>
      'Después, esas partidas no se podrán recuperar.';

  @override
  String get dbDeleteDatabase => 'Eliminar la base de datos';

  @override
  String dbRemoveTitle(String title) => '¿Eliminar $title?';

  @override
  String dbRemoveBody(String n) =>
      'Sus $n partidas se eliminan para siempre. Haga antes una copia si puede necesitarlas.';

  @override
  String get dbSearchHint => 'Jugador, torneo, apertura, año';

  @override
  String get dbSearchPlayer => 'Buscar jugadores';

  @override
  String get dbFilters => 'Filtros';

  @override
  String get dbSort => 'Ordenar';

  @override
  String get dbSortDate => 'Fecha';

  @override
  String get dbSortElo => 'Elo';

  @override
  String get dbSortPlayer => 'Jugador';

  @override
  String get dbSortEvent => 'Torneo';

  @override
  String get dbSortOpening => 'Apertura';

  @override
  String get dbSortLength => 'Duración';

  @override
  String get dbSortAdded => 'Añadida';

  @override
  String dbWithPosition(String line) => 'Con la posición tras $line';

  @override
  String get dbNoGames => 'Ninguna partida coincide.';

  @override
  String get dbNoPlayers => 'No hay jugadores con ese nombre.';

  @override
  String dbMoves(int n) => '$n jugadas';

  @override
  String get dbNoted => 'con notas';

  @override
  String get dbPlayer => 'Jugador';

  @override
  String get dbAgainst => 'Contra';

  @override
  String dbSideWins(String side) => 'Gana $side';

  @override
  String get dbDraw => 'Tablas';

  @override
  String get dbFrom => 'Desde el año';

  @override
  String get dbTo => 'Hasta el año';

  @override
  String get dbMinElo => 'Elo mínimo';

  @override
  String get dbBothPlayers => 'Ambos jugadores';

  @override
  String get dbEvent => 'Torneo';

  @override
  String get dbOpening => 'Apertura';

  @override
  String get dbDate => 'Fecha';

  @override
  String get dbRulesLabel => 'Reglas';

  @override
  String get dbOnlyNoted => 'Solo partidas con notas';

  @override
  String get dbShowGames => 'Mostrar las partidas';

  @override
  String dbToMove(String side) => 'Juega $side';

  @override
  String get dbFirstPosition => 'Posición inicial';

  @override
  String get dbLastPosition => 'Posición final';

  @override
  String get dbBack => 'Una jugada atrás';

  @override
  String get dbForward => 'Una jugada adelante';

  @override
  String get dbNoneFromHere =>
      'Ninguna partida siguió desde aquí. Juegue en el tablero para avanzar o vuelva atrás.';

  @override
  String dbMoreMoves(int n) => 'y $n jugadas más';

  @override
  String dbGamesHere(String n) => 'Mostrar estas $n partidas';

  @override
  String get dbKeepLine => 'Guardar como partida';

  @override
  String dbGameAdded(String id) => 'Guardada como partida $id';

  @override
  String get dbWhichMove => '¿Qué jugada?';

  @override
  String get dbIndexNote =>
      'En una base tan grande, el árbol abarca las primeras 30 medias jugadas de cada partida.';

  @override
  String dbMenToPlace(int n) => 'Fichas por colocar: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'Duración media: $avg jugadas; la más corta $min, la más larga $max.';

  @override
  String get dbOpenings => 'Aperturas';

  @override
  String get dbYears => 'Años';

  @override
  String get dbRatings => 'Elo';

  @override
  String get dbEvents => 'Torneos';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n partidas: $won ganadas, $drew tablas, $lost perdidas';

  @override
  String get dbRenamePlayer => 'Corregir el nombre';

  @override
  String get dbCopyRecord => 'Copiar la partida';

  @override
  String get dbEdit => 'Editar';

  @override
  String get dbInTrash => 'Movida a la papelera.';

  @override
  String get dbNotes => 'Notas';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'Blancas',
    'Black' => 'Negras',
    'Red' => 'Rojas',
    'Attackers' => 'Atacantes',
    'Defenders' => 'Defensores',
    'Geese' => 'Gansos',
    'Fox' => 'Zorro',
    'First' => 'Primer jugador',
    'Second' => 'Segundo jugador',
    _ => side,
  };
}
