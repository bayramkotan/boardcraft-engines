// Made by tool/gen_strings.py from tool/i18n/it.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SIt extends S {
  const SIt() : super('it');

  @override
  String get subtitle =>
      'Motori per BoardCraft. Installane uno e BoardCraft lo trova da solo.';

  @override
  String get all => 'Tutti';

  @override
  String game(String id) => switch (id) {
    'chess' => 'Scacchi',
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'Dama turca',
    'intl-draughts' => 'Dama internazionale',
    'checkers' => 'Checkers',
    'shatranj' => 'Shatranj',
    'mangala' => 'Mangala',
    'morris' => 'Filetto',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'La volpe e le oche',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'Installa';

  @override
  String get remove => 'Rimuovi';

  @override
  String get update => 'Aggiorna';

  @override
  String get updateReady => 'Aggiornamento disponibile';

  @override
  String get test => 'Prova';

  @override
  String get installed => 'Installato';

  @override
  String get canInstall => 'Pronti da installare';

  @override
  String get openConsole => 'Apri nella console';

  @override
  String get strength => 'Forza';

  @override
  String get licenceLabel => 'Licenza';

  @override
  String get sizeLabel => 'Dimensione';

  @override
  String get useAnEngine => 'Usa un motore altrove';

  @override
  String get pickEngine => 'Scegli un motore per vedere la sua pagina.';

  @override
  String sinceFirst(int d) => '+$d Elo dalla prima versione';

  @override
  String get notForDevice => 'Nessuna versione per questo dispositivo';

  @override
  String get downloading => 'Download in corso';

  @override
  String answered(String name) => 'Ha risposto: $name';

  @override
  String failed(String why) => 'Non riuscito: $why';

  @override
  String get serverOn => 'Il server dei motori è attivo';

  @override
  String get serverOff => 'Il server dei motori è fermo';

  @override
  String get oldAppTitle => 'Il vecchio BoardCraft Engines è ancora installato';

  @override
  String get oldAppBody =>
      'Il suo server ostacola questo. Rimuovilo e scarica di nuovo qui i suoi motori.';

  @override
  String get serverAsk => 'Avviare il server dei motori?';

  @override
  String get serverAskBody =>
      'BoardCraft ne ha bisogno per giocare con i motori installati qui. Gira in background con una notifica finché non lo fermi.';

  @override
  String get rememberChoice => 'Ricorda la scelta';

  @override
  String get no => 'No';

  @override
  String get start => 'Avvia';

  @override
  String get stop => 'Ferma';

  @override
  String get atOpening => 'All\'apertura';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'avvia',
    'off' => 'non avviare',
    _ => 'chiedi',
  };

  @override
  String get serverHint =>
      'BoardCraft gioca con i motori installati tramite questo server.';

  @override
  String get desktopHint =>
      'BoardCraft su questo computer legge i motori installati da:';

  @override
  String get source => 'Sorgente';

  @override
  String get homepage => 'Sito web';

  @override
  String get engineSites => 'Siti dei motori';

  @override
  String get engineSitesSub =>
      'Chi li ha creati, i loro siti e il codice sorgente';

  @override
  String get engineSitesNote =>
      'Dietro ognuno di questi motori ci sono anni di lavoro. Una visita o una stella su GitHub è un modo per ringraziare.';

  @override
  String get forManyGames => 'Per molti giochi';

  @override
  String get refresh => 'Aggiorna il catalogo';

  @override
  String engineCount(int n, int inst) => '$inst motori installati su $n';

  @override
  String get openSource => 'Open source';

  @override
  String get freeware => 'Gratuito, sorgente chiuso';

  @override
  String get confirmRemove => 'Rimuovere questo motore?';

  @override
  String get cancel => 'Annulla';

  @override
  String get search => 'Cerca motori';

  @override
  String get ai => 'IA / neurale';

  @override
  String get connect => 'Collega';

  @override
  String get connectTitle => 'Collega';

  @override
  String get connectSub => 'come parte e come gli parla un\'interfaccia';

  @override
  String get connectHow => 'Come funziona';

  @override
  String connectStep1(String f) =>
      'Il motore è un programma senza finestra. Un\'interfaccia lo avvia e scrive comandi $f nel suo input, uno per riga.';

  @override
  String get connectStep2 =>
      'Il motore risponde nel suo output: il nome, le opzioni, poi l\'analisi e la mossa scelta.';

  @override
  String get connectStep3 =>
      'Prima della prima ricerca l\'interfaccia imposta le opzioni qui sotto; senza di esse il motore può giocare un altro gioco o non trovare la rete.';

  @override
  String connectStep4(String f) =>
      'Qualsiasi interfaccia che parla $f può usarlo: indica il programma e scegli $f.';

  @override
  String get connectStart => 'Avviarlo';

  @override
  String get connectProgram => 'Programma';

  @override
  String get connectCommand => 'Riga di comando (provala in un terminale)';

  @override
  String get connectArgs =>
      'Questi argomenti fanno parte del comando: inseriscili anche nel campo "argomenti" dell\'interfaccia.';

  @override
  String get connectInstallFirst =>
      'Installa prima il motore; il programma compare in questo percorso.';

  @override
  String get connectOptions => 'Opzioni da impostare';

  @override
  String get connectAndroid =>
      'Android permette solo a questa app di eseguire i programmi che ha scaricato, perciò li esegue il suo server dei motori: collegati a 127.0.0.1:$hostPort su questo dispositivo e invia "run <id>"; dopo "ok" la connessione è il motore.';

  @override
  String get connectAndroidShell => 'in Termux, con il server avviato';

  @override
  String get connectAndroidApps =>
      'Un\'interfaccia Android può fare lo stesso tramite un socket ("list" restituisce tutti i motori installati in JSON). BoardCraft fa proprio questo.';

  @override
  String get connectMacos =>
      'Ancora nessuna versione macOS. Il motore si compila dai sorgenti con make e un compilatore C/C++:';

  @override
  String connectSession(String f) => 'Una prima sessione $f';

  @override
  String get connectOtherGuis => 'In altre interfacce';

  @override
  String connectGuiHow(String f) =>
      'Nel gestore motori dell\'interfaccia: aggiungi un motore, scegli il programma qui sopra, protocollo $f, aggiungi argomenti e opzioni se ci sono. Tocca un nome per copiarne l\'indirizzo.';

  @override
  String get connectNoGui =>
      'Nessun\'altra interfaccia gioca ancora a mancala con i motori. Il protocollo è testo semplice (vedi sopra): un breve script può guidarlo.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'A BoardCraft non serve nulla di tutto ciò: trova da solo i motori installati (registry.json sul computer, il server dei motori su Android) e li elenca tra i suoi motori.';

  @override
  String get copy => 'Copia';

  @override
  String get copied => 'Copiato';

  @override
  String get checksumFailed =>
      'Il download è danneggiato (il checksum non corrisponde); non è stato installato.';

  @override
  String get benchTitle => 'Test di velocità';

  @override
  String get benchRunning => 'Test di velocità in corso…';

  @override
  String get benchNone => 'Questo motore non ha un test di velocità.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'Velocità: $v nodi al secondo';
  }

  @override
  String get openFolder => 'Apri la cartella';

  @override
  String get themeLabel => 'Tema';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'scuro',
    'light' => 'chiaro',
    'black' => 'nero',
    _ => 'sistema',
  };

  @override
  String get navEngines => 'Motori';

  @override
  String get navConsole => 'Console';

  @override
  String get navLearn => 'Impara';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get nothingFound => 'Nessun motore corrisponde.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 motore ha un aggiornamento' : '$n motori hanno aggiornamenti';

  @override
  String get updateAll => 'Aggiorna tutti';

  @override
  String get ownEngine => 'Aggiunto da questo computer';

  @override
  String get confirmRemoveOwn =>
      'Toglierlo dall\'elenco? Il programma resta dov\'è.';

  @override
  String get notInstalled => 'Non installato';

  @override
  String get tools => 'Strumenti';

  @override
  String get options => 'Opzioni';

  @override
  String get optionsSub => 'Ogni impostazione del motore';

  @override
  String optionsChanged(int n) => '$n modificate rispetto al predefinito';

  @override
  String get noOptionsShort => 'Questo protocollo non ha opzioni';

  @override
  String get consoleSub => 'Parlagli, guardalo pensare';

  @override
  String get otherApps => 'Altre app';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki e altre';

  @override
  String get details => 'Dettagli';

  @override
  String get arguments => 'Argomenti';

  @override
  String get authorLabel => 'Autore';

  @override
  String get buildLabel => 'Build';

  @override
  String get dataFiles => 'File di dati';

  @override
  String get stepByStep => 'Guide passo passo';

  @override
  String get optionsHint =>
      'Lette dal motore stesso. I valori modificati sono salvati nel registro: BoardCraft e gli altri programmi che lo leggono avviano il motore con essi. Variante e rete di ogni gioco sono impostate per te.';

  @override
  String get optionsSaved => 'Opzioni salvate nel registro';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'Salva: torna ai predefiniti' : 'Salva $n modifiche';

  @override
  String get unsavedTitle => 'Uscire senza salvare?';

  @override
  String get unsavedBody => 'Le modifiche fatte qui andranno perse.';

  @override
  String get discard => 'Scarta';

  @override
  String get keepEditing => 'Continua a modificare';

  @override
  String get readAgain => 'Rileggi le opzioni';

  @override
  String get resetAll => 'Tutto predefinito';

  @override
  String get resetOption => 'Torna al predefinito';

  @override
  String get searchOptions => 'Cerca opzioni';

  @override
  String get noOptions => 'Questo motore non offre opzioni.';

  @override
  String get commonOptions => 'Le più usate';

  @override
  String allOptions(int n) => 'Tutte le altre ($n)';

  @override
  String get defaultLabel => 'predefinito';

  @override
  String get empty => 'vuoto';

  @override
  String get consoleIntro => 'Avvia un motore e parlagli nel suo protocollo.';

  @override
  String consoleStarted(String name) => '$name avviato';

  @override
  String get copyLog => 'Copia tutto';

  @override
  String get clear => 'Pulisci';

  @override
  String get chooseEngine => 'Scegli un motore';

  @override
  String get consoleIdle => 'non attivo';

  @override
  String get hideInfo => 'Nascondi info';

  @override
  String get typeCommand => 'Scrivi un comando';

  @override
  String get startFirst => 'Avvia prima il motore';

  @override
  String get consoleEmpty =>
      'Premi Analizza per un avvio pronto, oppure Avvia e scrivi tu i comandi. Le righe inviate sono dorate, le risposte del motore grigie.';

  @override
  String get consoleNoEngine =>
      'Nessun motore installato. Installane uno nella pagina Motori e torna a parlargli.';

  @override
  String get analyse => 'Analizza';

  @override
  String get askMove => 'Chiedi una mossa';

  @override
  String get depthLabel => 'Profondità';

  @override
  String get speedLabel => 'Velocità';

  @override
  String get nodesLabel => 'Nodi';

  @override
  String get timeLabel => 'Tempo';

  @override
  String bestMove(String m) => 'Mossa migliore: $m';

  @override
  String get appsIntro =>
      'Ogni motore qui funziona anche in altri programmi. Apri un\'app per i passi esatti; il programma e i suoi argomenti sono pronti da copiare.';

  @override
  String get thisEngine => 'Questo motore';

  @override
  String get assistant => 'Assistente';

  @override
  String get assistantTitle => 'Usare un motore in un altro programma';

  @override
  String get assistantSub =>
      'Arena, Cute Chess, DroidFish, Sabaki… passo per passo';

  @override
  String get assistantIntro =>
      'Scegli il programma in cui giochi o analizzi e uno dei tuoi motori: ottieni i passi esatti per quel programma, con percorso e argomenti del motore pronti da copiare.';

  @override
  String get assistantWhichApp => 'Quale programma?';

  @override
  String get assistantWhichEngine => 'Quale motore?';

  @override
  String assistantDoThis(String app) => 'In $app, fai così';

  @override
  String get assistantAllApps =>
      'Mostra anche i programmi di altri dispositivi';

  @override
  String get assistantThisDevice => 'Solo i programmi di questo dispositivo';

  @override
  String assistantNoEngine(String app) =>
      'Nessuno dei tuoi motori installati gioca ancora in $app. Installane uno che giochi a quel gioco dalla pagina Motori.';

  @override
  String get assistantAndroidNote =>
      'Su Android un\'altra app non può avviare da sola un programma di questa app: tieni acceso il server dei motori (Impostazioni, Server) e collegati, oppure usa l\'importazione motori di quell\'app se c\'è.';

  @override
  String get compareEngines => 'Confronta i motori';

  @override
  String get compareSub => 'Elo, differenze e punteggi attesi';

  @override
  String get compareTitle => 'Quanto è forte ogni motore?';

  @override
  String get compareIntro =>
      'Tocca un motore per confrontare gli altri con esso: la differenza Elo e il punteggio previsto in un match.';

  @override
  String get ratingsChess => 'Scacchi (CCRL)';

  @override
  String get ratingsOwn => 'Motori BoardCraft';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 min + 1 s), versione migliore di ogni motore, 5 dicembre 2026. I motori qui possono essere altre versioni.';

  @override
  String get ratingsOwnSource =>
      'Misurato da BoardCraft: ogni versione contro la precedente, la prima versione misurata = 1500. Non confrontabile con la lista degli scacchi.';

  @override
  String get ratingsNotes =>
      'I punteggi sono su molti core; su un telefono ogni motore è più debole, all\'incirca nella stessa misura. Leela Chess Zero è in lista con scheda grafica e rete grande: qui gira sul processore con una rete piccola ed è molto più debole. Maia gioca come un umano del suo punteggio (1100, 1500, 1900) e non è in questa lista.';

  @override
  String compareHow(String name) =>
      'Rispetto a $name: + più forte, − più debole; la percentuale è il punteggio atteso contro di esso.';

  @override
  String get reference => 'riferimento';

  @override
  String get ratingGpu => '(scheda grafica)';

  @override
  String get learnIntro =>
      'Come pensano i motori e come i programmi parlano con loro: dalla prima idea a guidarne uno da soli.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'Primi passi',
    2 => 'Uso quotidiano',
    _ => 'Più a fondo',
  };

  @override
  String get learnPractice => 'Mettilo in pratica';

  @override
  String get learnAppsSub => 'Guide passo passo per 18 programmi';

  @override
  String get learnConsoleSub => 'Scrivi tu i comandi delle lezioni';

  @override
  String get startHere => 'Inizia qui';

  @override
  String get continueLearning => 'Prossima lezione';

  @override
  String lessonsDone(int done, int all) => '$done di $all lezioni lette';

  @override
  String minutes(int n) => '$n min';

  @override
  String nextLesson(String title) => 'Avanti: $title';

  @override
  String get allLessonsDone => 'Era l\'ultima lezione';

  @override
  String get appearance => 'Aspetto';

  @override
  String get languageLabel => 'Lingua';

  @override
  String get systemLanguage => 'Sistema';

  @override
  String get accentLabel => 'Colore d\'accento';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'Smeraldo',
    'ocean' => 'Oceano',
    'violet' => 'Viola',
    'coral' => 'Corallo',
    'slate' => 'Ardesia',
    'rose' => 'Rosa',
    'teal' => 'Verde acqua',
    'amber' => 'Ambra',
    _ => 'Ottone',
  };

  @override
  String get engineServer => 'Server dei motori';

  @override
  String get serverIdleNote =>
      'Quando si è fermato, BoardCraft lo riavvia appena serve un motore.';

  @override
  String get customPort => 'Porta personalizzata';

  @override
  String get customPortNote =>
      'Spento: la predefinita 47811. Se la cambi, imposta la stessa porta in BoardCraft (Impostazioni, Motori).';

  @override
  String get portLabel => 'Porta';

  @override
  String get portInvalid => 'Da 1024 a 65535';

  @override
  String get apply => 'Applica';

  @override
  String get ownEngines => 'I tuoi motori';

  @override
  String get ownEnginesHint =>
      'Qualsiasi programma motore su questo computer può essere aggiunto: entra nel registro, così anche BoardCraft e la console possono usarlo.';

  @override
  String get ownEnginesAndroid =>
      'Su Android possono girare solo i motori scaricati da questa app; aggiungere i tuoi funziona su Windows, Linux e macOS.';

  @override
  String get addEngine => 'Aggiungi un motore';

  @override
  String get nameLabel => 'Nome';

  @override
  String get protocolLabel => 'Protocollo';

  @override
  String get useElsewhere => 'Usa in altri programmi';

  @override
  String get useElsewhereDesktop =>
      'Scegli il launcher qui sotto come programma del motore in qualsiasi interfaccia (Arena, Cute Chess, Sabaki, BanksiaGUI...). Il suo percorso non cambia quando il motore si aggiorna, e avvia il motore con la sua cartella e i suoi argomenti.';

  @override
  String get useElsewhereAndroid =>
      'Le altre app raggiungono il motore tramite il server dei motori: collegati all’indirizzo qui sotto e invia il comando; da lì la connessione parla con il motore.';

  @override
  String get launcher => 'Launcher';

  @override
  String get noConnection =>
      'nessuna connessione internet (provato quattro volte)';

  @override
  String get secureFailed =>
      'impossibile stabilire la connessione sicura (controlla data e ora)';

  @override
  String get fileMissing =>
      'il file non è ancora sul server (riprova Aggiorna più tardi)';

  @override
  String diskProblem(String why) => 'impossibile scrivere sul disco: $why';

  @override
  String get serverAddress => 'Indirizzo';

  @override
  String get serverCommand => 'Comando';

  @override
  String get launchersTitle => 'Launcher per altri programmi';

  @override
  String get launchersBody =>
      'Un piccolo launcher per ogni motore installato in una cartella, con un percorso che non cambia mai.';

  @override
  String get launcherFolder => 'Cartella dei launcher';

  @override
  String get textSize => 'Dimensione del testo';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'Piccolo',
    'large' => 'Grande',
    'larger' => 'Più grande',
    _ => 'Normale',
  };

  @override
  String get densityLabel => 'Densità';

  @override
  String densityName(String id) => id == 'compact' ? 'Compatta' : 'Comoda';

  @override
  String get behaviour => 'Comportamento';

  @override
  String get catalogAtStart => 'Scarica il catalogo all’avvio';

  @override
  String get catalogAtStartSub =>
      'Disattivato: si usa la copia precedente finché non premi Aggiorna.';

  @override
  String get showClosed => 'Mostra i motori a codice chiuso';

  @override
  String get showClosedSub =>
      'Motori gratuiti scaricati dai siti dei loro autori.';

  @override
  String get engineDefaults => 'Valori predefiniti dei motori';

  @override
  String get engineDefaultsSub =>
      'Ogni motore che ha l’opzione riceve questi valori, a meno che tu non gliene dia uno nella sua pagina delle opzioni.';

  @override
  String get threadsLabel => 'Thread';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => 'Valore del motore';

  @override
  String deviceCores(int n) => 'Questo dispositivo: $n core logici';

  @override
  String get consoleLabel => 'Console';

  @override
  String get consoleFontLabel => 'Dimensione del testo';

  @override
  String get consoleTimesLabel => 'Ora prima di ogni riga';

  @override
  String get resetSettings => 'Ripristina tutte le impostazioni';

  @override
  String get resetSettingsSub =>
      'Aspetto, comportamento, valori dei motori e console tornano ai predefiniti (lingua e lezioni restano).';

  @override
  String get resetDone => 'Impostazioni ripristinate';

  @override
  String get gamesLabel => 'Giochi';

  @override
  String get optionalLabel => 'facoltativo';

  @override
  String get noSuchFile => 'Nessun file in questo percorso.';

  @override
  String get storage => 'Archiviazione';

  @override
  String get appFolder => 'Cartella dell\'app';

  @override
  String get usedSpace => 'Spazio occupato dai motori';

  @override
  String get registryNote =>
      'L\'elenco letto da BoardCraft; tocca per copiarne il percorso';

  @override
  String get catalogue => 'Catalogo';

  @override
  String catalogueVersion(int v, int n) => 'Versione $v · $n motori';

  @override
  String get about => 'Informazioni';

  @override
  String get aboutBody =>
      'Scarica, prova e tiene aggiornati i motori di scacchi, shogi, xiangqi, go, shatranj e mangala, e li esegue per BoardCraft e qualsiasi altro programma. Software libero sotto GPL.';

  @override
  String get navDatabases => 'Database';

  @override
  String dbTotal(String n) => '$n partite nei suoi database';

  @override
  String dbGames(String n) => '$n partite';

  @override
  String get dbImport => 'Importa partite';

  @override
  String get dbNew => 'Nuovo';

  @override
  String get dbNewTitle => 'Nuovo database';

  @override
  String get dbNewHint =>
      'All\'inizio è vuoto: importi dei file oppure giochi una linea nell\'albero delle aperture e la salvi come partita.';

  @override
  String get dbCreate => 'Crea';

  @override
  String get dbGame => 'Gioco';

  @override
  String get dbGameAuto => 'Come indica il file';

  @override
  String get dbSkipDoubles => 'Ignora le partite già presenti';

  @override
  String get dbMissing =>
      'Il programma dei database (bc-db) non è in questa versione dell\'app.';

  @override
  String get dbRetry => 'Riprova';

  @override
  String get dbEmptyTitle => 'Le sue partite, su ogni tavoliere';

  @override
  String get dbEmptyBody =>
      'Importi file PGN, PDN, SGF, KIF o CSA, oppure aggiunga uno dei database pronti qui sotto.';

  @override
  String get dbExamples => 'Database pronti';

  @override
  String get dbExamplesSub =>
      'Partite dei nostri motori contro sé stessi, incluse nell\'app. Tocchi un tavoliere per aggiungerne uno.';

  @override
  String dbExampleTitle(String game) => '$game: partite di motori';

  @override
  String get dbAddAll => 'Aggiungi tutti';

  @override
  String get chooseGame => 'Scegli un gioco';

  @override
  String get serverIdle => 'Si ferma da solo';

  @override
  String get serverIdleSub =>
      'Quando nessun motore viene usato per questo tempo.';

  @override
  String get never => 'Mai';

  @override
  String get dbDownload => 'Scarica partite';

  @override
  String get dbDownloadSub =>
      'Da siti con licenza chiara, direttamente in un database.';

  @override
  String get dbNoFiles =>
      'La pagina non elenca file. Apri il sito e importa un file tu stesso.';

  @override
  String get openSite => 'Apri il sito';

  @override
  String get positionHint => 'FEN, SFEN o codice della posizione';

  @override
  String get positionSet => 'Imposta';

  @override
  String get positionBad => 'Non è una posizione di questo gioco.';

  @override
  String get positionStart => 'Posizione iniziale';

  @override
  String get positionCopy => 'Copia la posizione';

  @override
  String get positionPlay => 'Gioca questa mossa';

  @override
  String dbDownloading(String name) => 'Scarico $name';

  @override
  String dbBigFile(String size) =>
      'Questo file è di $size. Scaricarlo e importarlo richiede un po’ di tempo.';

  @override
  String dbReading(String name) => 'Lettura in $name';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n partite lette, $rate al secondo';

  @override
  String dbAdded(String n) => '$n partite aggiunte.';

  @override
  String dbDoublesLeft(String n) => '$n erano già presenti.';

  @override
  String dbOtherGame(String n) => '$n sono di un altro gioco.';

  @override
  String dbRefused(String n) => '$n non si sono potute leggere:';

  @override
  String get dbOk => 'OK';

  @override
  String get dbSave => 'Salva';

  @override
  String get dbDelete => 'Elimina';

  @override
  String get dbTabGames => 'Partite';

  @override
  String get dbTabTree => 'Albero delle aperture';

  @override
  String get dbTabStats => 'Statistiche';

  @override
  String get dbTabPlayers => 'Giocatori';

  @override
  String get dbImportMore => 'Importa altre partite';

  @override
  String get dbExport => 'Esporta le partite';

  @override
  String get dbExportFiltered => 'Esporta le partite trovate';

  @override
  String dbSaved(String n, String path) => '$n partite salvate in $path';

  @override
  String get dbBackup => 'Copia di sicurezza';

  @override
  String dbBackedUp(String path) => 'Copia salvata in $path';

  @override
  String get dbRename => 'Rinomina';

  @override
  String get dbFindDoubles => 'Trova duplicati';

  @override
  String get dbNoDoubles => 'Nessun duplicato.';

  @override
  String dbDoublesFound(String n) => '$n duplicati trovati';

  @override
  String get dbDoublesBody =>
      'Di ogni partita resta la scheda più completa; le altre vanno nel cestino.';

  @override
  String get dbCheck => 'Controlla il database';

  @override
  String get dbHealthy => 'È tutto a posto.';

  @override
  String get dbMended => 'Sono stati trovati e risolti dei problemi.';

  @override
  String get dbTrash => 'Cestino';

  @override
  String get dbTrashEmpty => 'Il cestino è vuoto.';

  @override
  String get dbRestore => 'Ripristina';

  @override
  String get dbRestoreAll => 'Ripristina tutte';

  @override
  String get dbEmptyTrash => 'Svuota il cestino';

  @override
  String get dbEmptyTrashBody =>
      'Dopo, queste partite non si potranno recuperare.';

  @override
  String get dbDeleteDatabase => 'Elimina il database';

  @override
  String dbRemoveTitle(String title) => 'Eliminare $title?';

  @override
  String dbRemoveBody(String n) =>
      'Le sue $n partite vengono eliminate per sempre. Se possono servire, faccia prima una copia.';

  @override
  String get dbSearchHint => 'Giocatore, torneo, apertura, anno';

  @override
  String get dbSearchPlayer => 'Cerca giocatori';

  @override
  String get dbFilters => 'Filtri';

  @override
  String get dbSort => 'Ordina';

  @override
  String get dbSortDate => 'Data';

  @override
  String get dbSortElo => 'Elo';

  @override
  String get dbSortPlayer => 'Giocatore';

  @override
  String get dbSortEvent => 'Torneo';

  @override
  String get dbSortOpening => 'Apertura';

  @override
  String get dbSortLength => 'Lunghezza';

  @override
  String get dbSortAdded => 'Aggiunta';

  @override
  String dbWithPosition(String line) => 'Con la posizione dopo $line';

  @override
  String get dbNoGames => 'Nessuna partita corrisponde.';

  @override
  String get dbNoPlayers => 'Nessun giocatore con questo nome.';

  @override
  String dbMoves(int n) => '$n mosse';

  @override
  String get dbNoted => 'commentata';

  @override
  String get dbPlayer => 'Giocatore';

  @override
  String get dbAgainst => 'Contro';

  @override
  String dbSideWins(String side) => 'Vince $side';

  @override
  String get dbDraw => 'Patta';

  @override
  String get dbFrom => 'Dall\'anno';

  @override
  String get dbTo => 'All\'anno';

  @override
  String get dbMinElo => 'Elo minimo';

  @override
  String get dbBothPlayers => 'Entrambi i giocatori';

  @override
  String get dbEvent => 'Torneo';

  @override
  String get dbOpening => 'Apertura';

  @override
  String get dbDate => 'Data';

  @override
  String get dbRulesLabel => 'Regole';

  @override
  String get dbOnlyNoted => 'Solo partite commentate';

  @override
  String get dbShowGames => 'Mostra le partite';

  @override
  String dbToMove(String side) => 'Muove $side';

  @override
  String get dbFirstPosition => 'Posizione iniziale';

  @override
  String get dbLastPosition => 'Posizione finale';

  @override
  String get dbBack => 'Una mossa indietro';

  @override
  String get dbForward => 'Una mossa avanti';

  @override
  String get dbNoneFromHere =>
      'Nessuna partita prosegue da qui. Giochi una mossa sul tavoliere o torni indietro.';

  @override
  String dbMoreMoves(int n) => 'e altre $n mosse';

  @override
  String dbGamesHere(String n) => 'Mostra queste $n partite';

  @override
  String get dbKeepLine => 'Salva come partita';

  @override
  String dbGameAdded(String id) => 'Salvata come partita $id';

  @override
  String get dbWhichMove => 'Quale mossa?';

  @override
  String get dbIndexNote =>
      'In un database così grande l\'albero copre le prime 30 semimosse di ogni partita.';

  @override
  String dbMenToPlace(int n) => 'Pedine da mettere: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'Lunghezza media $avg mosse, la più corta $min, la più lunga $max.';

  @override
  String get dbOpenings => 'Aperture';

  @override
  String get dbYears => 'Anni';

  @override
  String get dbRatings => 'Elo';

  @override
  String get dbEvents => 'Tornei';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n partite: $won vinte, $drew patte, $lost perse';

  @override
  String get dbRenamePlayer => 'Correggi il nome';

  @override
  String get dbCopyRecord => 'Copia la partita';

  @override
  String get dbEdit => 'Modifica';

  @override
  String get dbInTrash => 'Spostata nel cestino.';

  @override
  String get dbNotes => 'Note';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'Bianco',
    'Black' => 'Nero',
    'Red' => 'Rosso',
    'Attackers' => 'Attaccanti',
    'Defenders' => 'Difensori',
    'Geese' => 'Oche',
    'Fox' => 'Volpe',
    'First' => 'Primo giocatore',
    'Second' => 'Secondo giocatore',
    _ => side,
  };
}
