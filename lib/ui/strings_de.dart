// Made by tool/gen_strings.py from tool/i18n/de.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SDe extends S {
  const SDe() : super('de');

  @override
  String get subtitle =>
      'Engines für BoardCraft. Installieren Sie eine, BoardCraft findet sie von selbst.';

  @override
  String get all => 'Alle';

  @override
  String game(String id) => switch (id) {
    'chess' => 'Schach',
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'Türkische Dame',
    'intl-draughts' => 'Internationale Dame',
    'checkers' => 'Checkers',
    'shatranj' => 'Shatranj',
    'mangala' => 'Mangala',
    'morris' => 'Mühle',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'Fuchs und Gänse',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'Installieren';

  @override
  String get remove => 'Entfernen';

  @override
  String get update => 'Aktualisieren';

  @override
  String get updateReady => 'Update verfügbar';

  @override
  String get test => 'Testen';

  @override
  String get installed => 'Installiert';

  @override
  String get canInstall => 'Bereit zur Installation';

  @override
  String get openConsole => 'In der Konsole öffnen';

  @override
  String get strength => 'Stärke';

  @override
  String get licenceLabel => 'Lizenz';

  @override
  String get sizeLabel => 'Größe';

  @override
  String get useAnEngine => 'Engine anderswo nutzen';

  @override
  String get pickEngine => 'Wählen Sie eine Engine, um ihre Seite zu sehen.';

  @override
  String sinceFirst(int d) => '+$d Elo seit der ersten Version';

  @override
  String get notForDevice => 'Kein Build für dieses Gerät';

  @override
  String get downloading => 'Wird geladen';

  @override
  String answered(String name) => 'Geantwortet: $name';

  @override
  String failed(String why) => 'Fehlgeschlagen: $why';

  @override
  String get serverOn => 'Engine-Server läuft';

  @override
  String get serverOff => 'Engine-Server ist gestoppt';

  @override
  String get oldAppTitle => 'Das alte BoardCraft Engines ist noch installiert';

  @override
  String get oldAppBody =>
      'Sein Server steht diesem im Weg. Entferne es und lade seine Engines hier neu herunter.';

  @override
  String get serverAsk => 'Engine-Server starten?';

  @override
  String get serverAskBody =>
      'BoardCraft braucht ihn, um mit den hier installierten Engines zu spielen. Er läuft mit einer Benachrichtigung im Hintergrund, bis Sie ihn stoppen.';

  @override
  String get rememberChoice => 'Auswahl merken';

  @override
  String get no => 'Nein';

  @override
  String get start => 'Starten';

  @override
  String get stop => 'Stoppen';

  @override
  String get atOpening => 'Beim Öffnen';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'starten',
    'off' => 'nicht starten',
    _ => 'fragen',
  };

  @override
  String get serverHint =>
      'BoardCraft spielt über diesen Server mit den installierten Engines.';

  @override
  String get desktopHint =>
      'BoardCraft auf diesem Computer liest die installierten Engines aus:';

  @override
  String get source => 'Quelle';

  @override
  String get homepage => 'Website';

  @override
  String get engineSites => 'Websites der Engines';

  @override
  String get engineSitesSub =>
      'Wer sie gemacht hat, ihre Websites und ihr Quellcode';

  @override
  String get engineSitesNote =>
      'Hinter jeder dieser Engines steht jahrelange Arbeit. Ein Besuch oder ein Stern auf GitHub ist ein Dankeschön.';

  @override
  String get forManyGames => 'Für viele Spiele';

  @override
  String get refresh => 'Katalog aktualisieren';

  @override
  String engineCount(int n, int inst) => '$inst von $n Engines installiert';

  @override
  String get openSource => 'Open Source';

  @override
  String get freeware => 'Kostenlos, Closed Source';

  @override
  String get confirmRemove => 'Diese Engine entfernen?';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get search => 'Engines suchen';

  @override
  String get ai => 'KI / neuronal';

  @override
  String get connect => 'Verbinden';

  @override
  String get connectTitle => 'Verbinden';

  @override
  String get connectSub =>
      'wie sie startet und wie eine Oberfläche mit ihr spricht';

  @override
  String get connectHow => 'So funktioniert es';

  @override
  String connectStep1(String f) =>
      'Die Engine ist ein Programm ohne Fenster. Eine Oberfläche startet sie und schreibt $f-Befehle in ihre Eingabe, einen pro Zeile.';

  @override
  String get connectStep2 =>
      'Die Engine antwortet in ihrer Ausgabe: ihr Name, ihre Optionen, dann ihre Analyse und der gewählte Zug.';

  @override
  String get connectStep3 =>
      'Vor der ersten Suche setzt die Oberfläche die Optionen unten; ohne sie spielt die Engine vielleicht ein anderes Spiel oder findet ihr Netz nicht.';

  @override
  String connectStep4(String f) =>
      'Jede Oberfläche, die $f spricht, kann sie nutzen: Programm angeben und $f wählen.';

  @override
  String get connectStart => 'Starten';

  @override
  String get connectProgram => 'Programm';

  @override
  String get connectCommand => 'Befehlszeile (im Terminal ausprobieren)';

  @override
  String get connectArgs =>
      'Diese Argumente gehören zum Befehl: tragen Sie sie auch in das Feld "Argumente" der Oberfläche ein.';

  @override
  String get connectInstallFirst =>
      'Installieren Sie zuerst die Engine; das Programm erscheint unter diesem Pfad.';

  @override
  String get connectOptions => 'Zu setzende Optionen';

  @override
  String get connectAndroid =>
      'Android lässt nur diese App die heruntergeladenen Programme ausführen, daher führt ihr Engine-Server sie aus: Verbinden Sie sich auf diesem Gerät mit 127.0.0.1:$hostPort und senden Sie "run <id>"; nach "ok" ist die Verbindung die Engine.';

  @override
  String get connectAndroidShell => 'in Termux, bei laufendem Server';

  @override
  String get connectAndroidApps =>
      'Eine Android-Oberfläche kann dasselbe über einen Socket tun ("list" liefert alle installierten Engines als JSON). BoardCraft macht genau das.';

  @override
  String get connectMacos =>
      'Noch kein macOS-Build. Die Engine lässt sich aus dem Quellcode mit make und einem C/C++-Compiler bauen:';

  @override
  String connectSession(String f) => 'Eine erste $f-Sitzung';

  @override
  String get connectOtherGuis => 'In anderen Oberflächen';

  @override
  String connectGuiHow(String f) =>
      'In der Engine-Verwaltung der Oberfläche: neue Engine hinzufügen, das Programm oben wählen, Protokoll $f, ggf. Argumente und Optionen ergänzen. Tippen Sie auf einen Namen, um die Adresse zu kopieren.';

  @override
  String get connectNoGui =>
      'Noch keine andere Oberfläche spielt Mancala mit Engines. Das Protokoll ist reiner Text (siehe oben): Ein kurzes Skript kann es steuern.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft braucht nichts davon: Es findet die installierten Engines selbst (registry.json am Computer, der Engine-Server unter Android) und listet sie in seiner Engine-Auswahl.';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get checksumFailed =>
      'Der Download ist beschädigt (Prüfsumme stimmt nicht); er wurde nicht installiert.';

  @override
  String get benchTitle => 'Geschwindigkeitstest';

  @override
  String get benchRunning => 'Geschwindigkeitstest läuft…';

  @override
  String get benchNone => 'Diese Engine hat keinen Geschwindigkeitstest.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'Geschwindigkeit: $v Knoten pro Sekunde';
  }

  @override
  String get openFolder => 'Ordner öffnen';

  @override
  String get themeLabel => 'Design';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'dunkel',
    'light' => 'hell',
    'black' => 'schwarz',
    _ => 'System',
  };

  @override
  String get navEngines => 'Engines';

  @override
  String get navConsole => 'Konsole';

  @override
  String get navLearn => 'Lernen';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get nothingFound => 'Keine Engine passt.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 Engine hat ein Update' : '$n Engines haben Updates';

  @override
  String get updateAll => 'Alle aktualisieren';

  @override
  String get ownEngine => 'Von diesem Computer hinzugefügt';

  @override
  String get confirmRemoveOwn =>
      'Aus der Liste entfernen? Das Programm selbst bleibt, wo es ist.';

  @override
  String get notInstalled => 'Nicht installiert';

  @override
  String get tools => 'Werkzeuge';

  @override
  String get options => 'Optionen';

  @override
  String get optionsSub => 'Jede Einstellung der Engine';

  @override
  String optionsChanged(int n) => '$n vom Standard geändert';

  @override
  String get noOptionsShort => 'Dieses Protokoll hat keine Optionen';

  @override
  String get consoleSub => 'Mit ihr sprechen, ihr beim Denken zusehen';

  @override
  String get otherApps => 'Andere Apps';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki und mehr';

  @override
  String get details => 'Details';

  @override
  String get arguments => 'Argumente';

  @override
  String get authorLabel => 'Autor';

  @override
  String get buildLabel => 'Build';

  @override
  String get dataFiles => 'Datendateien';

  @override
  String get stepByStep => 'Schritt-für-Schritt-Anleitungen';

  @override
  String get optionsHint =>
      'Direkt aus der Engine gelesen. Geänderte Werte werden in der Registry gespeichert: BoardCraft und andere Programme, die sie lesen, starten die Engine damit. Variante und Netz jedes Spiels werden für Sie gesetzt.';

  @override
  String get optionsSaved => 'Optionen in der Registry gespeichert';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'Speichern: zurück zu den Standards' : '$n Änderungen speichern';

  @override
  String get unsavedTitle => 'Ohne Speichern verlassen?';

  @override
  String get unsavedBody => 'Ihre Änderungen hier gehen verloren.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get readAgain => 'Optionen neu lesen';

  @override
  String get resetAll => 'Alle auf Standard';

  @override
  String get resetOption => 'Zurück zum Standard';

  @override
  String get searchOptions => 'Optionen suchen';

  @override
  String get noOptions => 'Diese Engine bietet keine Optionen.';

  @override
  String get commonOptions => 'Meistgenutzt';

  @override
  String allOptions(int n) => 'Alle anderen ($n)';

  @override
  String get defaultLabel => 'Standard';

  @override
  String get empty => 'leer';

  @override
  String get consoleIntro =>
      'Starten Sie eine Engine und sprechen Sie in ihrem Protokoll mit ihr.';

  @override
  String consoleStarted(String name) => '$name gestartet';

  @override
  String get copyLog => 'Alles kopieren';

  @override
  String get clear => 'Leeren';

  @override
  String get chooseEngine => 'Engine wählen';

  @override
  String get consoleIdle => 'läuft nicht';

  @override
  String get hideInfo => 'info ausblenden';

  @override
  String get typeCommand => 'Befehl eingeben';

  @override
  String get startFirst => 'Starten Sie zuerst die Engine';

  @override
  String get consoleEmpty =>
      'Tippen Sie auf Analysieren für einen fertigen Start, oder auf Starten und geben Sie Befehle selbst ein. Gesendete Zeilen sind golden, die Antworten der Engine grau.';

  @override
  String get consoleNoEngine =>
      'Noch keine Engine installiert. Installieren Sie eine auf der Seite Engines und kommen Sie zurück, um mit ihr zu sprechen.';

  @override
  String get analyse => 'Analysieren';

  @override
  String get askMove => 'Zug anfordern';

  @override
  String get depthLabel => 'Tiefe';

  @override
  String get speedLabel => 'Tempo';

  @override
  String get nodesLabel => 'Knoten';

  @override
  String get timeLabel => 'Zeit';

  @override
  String bestMove(String m) => 'Bester Zug: $m';

  @override
  String get appsIntro =>
      'Jede Engine hier funktioniert auch in anderen Programmen. Öffnen Sie eine App für die genauen Schritte; Programm und Argumente sind kopierbereit.';

  @override
  String get thisEngine => 'Diese Engine';

  @override
  String get assistant => 'Assistent';

  @override
  String get assistantTitle => 'Eine Engine in einem anderen Programm nutzen';

  @override
  String get assistantSub =>
      'Arena, Cute Chess, DroidFish, Sabaki… Schritt für Schritt';

  @override
  String get assistantIntro =>
      'Wählen Sie das Programm, in dem Sie spielen oder analysieren, und eine Ihrer Engines: Sie erhalten genau die Schritte für dieses Programm, mit Pfad und Argumenten der Engine zum Kopieren.';

  @override
  String get assistantWhichApp => 'Welches Programm?';

  @override
  String get assistantWhichEngine => 'Welche Engine?';

  @override
  String assistantDoThis(String app) => 'In $app so vorgehen';

  @override
  String get assistantAllApps => 'Auch Programme für andere Geräte zeigen';

  @override
  String get assistantThisDevice => 'Nur Programme für dieses Gerät';

  @override
  String assistantNoEngine(String app) =>
      'Noch keine Ihrer installierten Engines spielt in $app. Installieren Sie auf der Engine-Seite eine, die dieses Spiel spielt.';

  @override
  String get assistantAndroidNote =>
      'Unter Android kann eine andere App kein Programm dieser App selbst starten: Lassen Sie den Engine-Server an (Einstellungen, Server) und verbinden Sie sich damit, oder nutzen Sie den Engine-Import der App, falls vorhanden.';

  @override
  String get compareEngines => 'Engines vergleichen';

  @override
  String get compareSub => 'Elo, Unterschiede und erwartete Ergebnisse';

  @override
  String get compareTitle => 'Wie stark ist jede Engine?';

  @override
  String get compareIntro =>
      'Tippen Sie auf eine Engine, um die anderen mit ihr zu vergleichen: Elo-Unterschied und das in einem Match erwartete Ergebnis.';

  @override
  String get ratingsChess => 'Schach (CCRL)';

  @override
  String get ratingsOwn => 'BoardCraft-Engines';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 Min + 1 s), beste Version jeder Engine, 5. Dezember 2026. Die Engines hier können andere Versionen sein.';

  @override
  String get ratingsOwnSource =>
      'Von BoardCraft gemessen: jede Version gegen die vorherige, erste gemessene Version = 1500. Nicht mit der Schachliste vergleichbar.';

  @override
  String get ratingsNotes =>
      'Die Wertungen gelten für viele Kerne; auf einem Telefon ist jede Engine etwa gleich viel schwächer. Leela Chess Zero steht mit Grafikkarte und großem Netz in der Liste: hier läuft sie auf dem Prozessor mit kleinem Netz und ist viel schwächer. Maia spielt wie ein Mensch ihrer Wertung (1100, 1500, 1900) und steht nicht in dieser Liste.';

  @override
  String compareHow(String name) =>
      'Verglichen mit $name: + stärker, − schwächer; der Prozentwert ist das gegen sie erwartete Ergebnis.';

  @override
  String get reference => 'Referenz';

  @override
  String get ratingGpu => '(Grafikkarte)';

  @override
  String get learnIntro =>
      'Wie Engines denken und wie Programme mit ihnen sprechen – von der ersten Idee bis zur eigenen Steuerung.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'Erste Schritte',
    2 => 'Im Alltag',
    _ => 'Weiterführend',
  };

  @override
  String get learnPractice => 'Praxis';

  @override
  String get learnAppsSub => 'Schritt-für-Schritt-Anleitungen für 18 Programme';

  @override
  String get learnConsoleSub => 'Die Befehle der Lektionen selbst eingeben';

  @override
  String get startHere => 'Hier anfangen';

  @override
  String get continueLearning => 'Nächste Lektion';

  @override
  String lessonsDone(int done, int all) => '$done von $all Lektionen gelesen';

  @override
  String minutes(int n) => '$n Min.';

  @override
  String nextLesson(String title) => 'Weiter: $title';

  @override
  String get allLessonsDone => 'Das war die letzte Lektion';

  @override
  String get appearance => 'Darstellung';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get systemLanguage => 'System';

  @override
  String get accentLabel => 'Akzentfarbe';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'Smaragd',
    'ocean' => 'Ozean',
    'violet' => 'Violett',
    'coral' => 'Koralle',
    'slate' => 'Schiefer',
    'rose' => 'Rosé',
    'teal' => 'Petrol',
    'amber' => 'Bernstein',
    _ => 'Messing',
  };

  @override
  String get engineServer => 'Engine-Server';

  @override
  String get serverIdleNote =>
      'Danach startet BoardCraft ihn wieder, sobald es eine Engine braucht.';

  @override
  String get customPort => 'Eigener Port';

  @override
  String get customPortNote =>
      'Aus: Standard 47811. Wenn Sie ihn ändern, stellen Sie in BoardCraft denselben Port ein (Einstellungen, Engines).';

  @override
  String get portLabel => 'Port';

  @override
  String get portInvalid => '1024 bis 65535';

  @override
  String get apply => 'Übernehmen';

  @override
  String get ownEngines => 'Eigene Engines';

  @override
  String get ownEnginesHint =>
      'Jedes Engine-Programm auf diesem Computer kann hinzugefügt werden: Es kommt in die Registry, sodass BoardCraft und die Konsole es auch nutzen können.';

  @override
  String get ownEnginesAndroid =>
      'Unter Android laufen nur Engines, die diese App heruntergeladen hat; eigene hinzufügen geht unter Windows, Linux und macOS.';

  @override
  String get addEngine => 'Engine hinzufügen';

  @override
  String get nameLabel => 'Name';

  @override
  String get protocolLabel => 'Protokoll';

  @override
  String get useElsewhere => 'In anderen Programmen nutzen';

  @override
  String get useElsewhereDesktop =>
      'Wählen Sie den Starter unten in jeder Oberfläche (Arena, Cute Chess, Sabaki, BanksiaGUI...) als Engine-Programm. Sein Pfad bleibt bei Engine-Updates gleich, und er startet die Engine mit ihrem Ordner und ihren Argumenten.';

  @override
  String get useElsewhereAndroid =>
      'Andere Apps erreichen die Engine über den Engine-Server: Verbinden Sie sich mit der Adresse unten und senden Sie den Befehl; danach spricht die Verbindung direkt mit der Engine.';

  @override
  String get launcher => 'Starter';

  @override
  String get noConnection => 'keine Internetverbindung (viermal versucht)';

  @override
  String get secureFailed =>
      'die sichere Verbindung kam nicht zustande (Datum und Uhrzeit prüfen)';

  @override
  String get fileMissing =>
      'die Datei ist noch nicht auf dem Server (später Aktualisieren versuchen)';

  @override
  String diskProblem(String why) =>
      'auf die Festplatte konnte nicht geschrieben werden: $why';

  @override
  String get serverAddress => 'Adresse';

  @override
  String get serverCommand => 'Befehl';

  @override
  String get launchersTitle => 'Starter für andere Programme';

  @override
  String get launchersBody =>
      'Ein kleiner Starter je installierter Engine in einem Ordner, mit einem Pfad, der sich nie ändert.';

  @override
  String get launcherFolder => 'Starter-Ordner';

  @override
  String get textSize => 'Textgröße';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'Klein',
    'large' => 'Groß',
    'larger' => 'Größer',
    _ => 'Normal',
  };

  @override
  String get densityLabel => 'Dichte';

  @override
  String densityName(String id) => id == 'compact' ? 'Kompakt' : 'Bequem';

  @override
  String get behaviour => 'Verhalten';

  @override
  String get catalogAtStart => 'Katalog beim Start laden';

  @override
  String get catalogAtStartSub =>
      'Aus: die letzte Kopie wird benutzt, bis Sie auf Aktualisieren tippen.';

  @override
  String get showClosed => 'Closed-Source-Engines zeigen';

  @override
  String get showClosedSub =>
      'Kostenlose Engines von den Seiten ihrer Autoren.';

  @override
  String get engineDefaults => 'Engine-Standards';

  @override
  String get engineDefaultsSub =>
      'Jede Engine mit dieser Option erhält diese Werte, außer Sie setzen auf ihrer Optionsseite einen eigenen.';

  @override
  String get threadsLabel => 'Threads';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => 'Standard der Engine';

  @override
  String deviceCores(int n) => 'Dieses Gerät: $n logische Kerne';

  @override
  String get consoleLabel => 'Konsole';

  @override
  String get consoleFontLabel => 'Textgröße';

  @override
  String get consoleTimesLabel => 'Uhrzeit vor jeder Zeile';

  @override
  String get resetSettings => 'Alle Einstellungen zurücksetzen';

  @override
  String get resetSettingsSub =>
      'Aussehen, Verhalten, Engine-Standards und Konsole kehren zu den Standards zurück (Sprache und Lektionen bleiben).';

  @override
  String get resetDone => 'Einstellungen zurückgesetzt';

  @override
  String get gamesLabel => 'Spiele';

  @override
  String get optionalLabel => 'optional';

  @override
  String get noSuchFile => 'Unter diesem Pfad gibt es keine Datei.';

  @override
  String get storage => 'Speicher';

  @override
  String get appFolder => 'App-Ordner';

  @override
  String get usedSpace => 'Von Engines belegter Platz';

  @override
  String get registryNote =>
      'Die Liste, die BoardCraft liest; tippen, um ihren Pfad zu kopieren';

  @override
  String get catalogue => 'Katalog';

  @override
  String catalogueVersion(int v, int n) => 'Version $v · $n Engines';

  @override
  String get about => 'Über';

  @override
  String get aboutBody =>
      'Lädt die Engines für Schach, Shogi, Xiangqi, Go, Shatranj und Mangala herunter, testet sie, hält sie aktuell und führt sie für BoardCraft und jedes andere Programm aus. Freie Software unter der GPL.';

  @override
  String get navDatabases => 'Datenbanken';

  @override
  String dbTotal(String n) => '$n Partien in Ihren Datenbanken';

  @override
  String dbGames(String n) => '$n Partien';

  @override
  String get dbImport => 'Partien importieren';

  @override
  String get dbNew => 'Neu';

  @override
  String get dbNewTitle => 'Neue Datenbank';

  @override
  String get dbNewHint =>
      'Sie ist zuerst leer: Importieren Sie Dateien oder spielen Sie im Eröffnungsbaum eine Variante und speichern Sie sie als Partie.';

  @override
  String get dbCreate => 'Erstellen';

  @override
  String get dbGame => 'Spiel';

  @override
  String get dbGameAuto => 'Wie in der Datei';

  @override
  String get dbSkipDoubles => 'Schon vorhandene Partien weglassen';

  @override
  String get dbMissing =>
      'Das Datenbankprogramm (bc-db) fehlt in dieser Ausgabe der App.';

  @override
  String get dbRetry => 'Erneut versuchen';

  @override
  String get dbEmptyTitle => 'Ihre Partien, auf jedem Brett';

  @override
  String get dbEmptyBody =>
      'Importieren Sie PGN-, PDN-, SGF-, KIF- oder CSA-Dateien oder fügen Sie unten eine fertige Datenbank hinzu.';

  @override
  String get dbExamples => 'Fertige Datenbanken';

  @override
  String get dbExamplesSub =>
      'Partien unserer Engines gegen sich selbst; sie sind in der App enthalten. Tippen Sie zum Hinzufügen auf ein Brett.';

  @override
  String dbExampleTitle(String game) => '$game: Engine-Partien';

  @override
  String get dbAddAll => 'Alle hinzufügen';

  @override
  String get chooseGame => 'Spiel wählen';

  @override
  String get serverIdle => 'Beendet sich selbst';

  @override
  String get serverIdleSub => 'Wenn so lange keine Engine benutzt wurde.';

  @override
  String get never => 'Nie';

  @override
  String get dbDownload => 'Partien herunterladen';

  @override
  String get dbDownloadSub =>
      'Von Orten mit klarer Lizenz, direkt in eine Datenbank.';

  @override
  String get dbNoFiles =>
      'Die Seite nennt keine Dateien. Öffnen Sie die Website und importieren Sie selbst eine Datei.';

  @override
  String get openSite => 'Website öffnen';

  @override
  String get positionHint => 'FEN, SFEN oder Stellungscode';

  @override
  String get positionSet => 'Aufstellen';

  @override
  String get positionBad => 'Das ist keine Stellung dieses Spiels.';

  @override
  String get positionStart => 'Grundstellung';

  @override
  String get positionCopy => 'Stellung kopieren';

  @override
  String get positionPlay => 'Diesen Zug spielen';

  @override
  String dbDownloading(String name) => '$name wird geladen';

  @override
  String dbBigFile(String size) =>
      'Diese Datei hat $size. Herunterladen und Importieren dauern eine Weile.';

  @override
  String dbReading(String name) => 'Wird in $name eingelesen';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n Partien gelesen, $rate pro Sekunde';

  @override
  String dbAdded(String n) => '$n Partien hinzugefügt.';

  @override
  String dbDoublesLeft(String n) => '$n waren schon da.';

  @override
  String dbOtherGame(String n) => '$n gehören zu einem anderen Spiel.';

  @override
  String dbRefused(String n) => '$n konnten nicht gelesen werden:';

  @override
  String get dbOk => 'OK';

  @override
  String get dbSave => 'Speichern';

  @override
  String get dbDelete => 'Löschen';

  @override
  String get dbTabGames => 'Partien';

  @override
  String get dbTabTree => 'Eröffnungsbaum';

  @override
  String get dbTabStats => 'Statistik';

  @override
  String get dbTabPlayers => 'Spieler';

  @override
  String get dbImportMore => 'Weitere Partien importieren';

  @override
  String get dbExport => 'Partien exportieren';

  @override
  String get dbExportFiltered => 'Gefundene Partien exportieren';

  @override
  String dbSaved(String n, String path) => '$n Partien gespeichert: $path';

  @override
  String get dbBackup => 'Sichern';

  @override
  String dbBackedUp(String path) => 'Sicherung gespeichert: $path';

  @override
  String get dbRename => 'Umbenennen';

  @override
  String get dbFindDoubles => 'Doppelte finden';

  @override
  String get dbNoDoubles => 'Keine doppelten Partien.';

  @override
  String dbDoublesFound(String n) => '$n doppelte gefunden';

  @override
  String get dbDoublesBody =>
      'Von jeder Partie bleibt der vollständigste Eintrag; die anderen kommen in den Papierkorb.';

  @override
  String get dbCheck => 'Datenbank prüfen';

  @override
  String get dbHealthy => 'Alles in Ordnung.';

  @override
  String get dbMended => 'Fehler wurden gefunden und behoben.';

  @override
  String get dbTrash => 'Papierkorb';

  @override
  String get dbTrashEmpty => 'Der Papierkorb ist leer.';

  @override
  String get dbRestore => 'Wiederherstellen';

  @override
  String get dbRestoreAll => 'Alle wiederherstellen';

  @override
  String get dbEmptyTrash => 'Papierkorb leeren';

  @override
  String get dbEmptyTrashBody => 'Danach sind diese Partien endgültig weg.';

  @override
  String get dbDeleteDatabase => 'Datenbank löschen';

  @override
  String dbRemoveTitle(String title) => '$title löschen?';

  @override
  String dbRemoveBody(String n) =>
      'Die $n Partien darin werden endgültig gelöscht. Sichern Sie sie vorher, falls Sie sie noch brauchen.';

  @override
  String get dbSearchHint => 'Spieler, Turnier, Eröffnung, Jahr';

  @override
  String get dbSearchPlayer => 'Spieler suchen';

  @override
  String get dbFilters => 'Filter';

  @override
  String get dbSort => 'Sortieren';

  @override
  String get dbSortDate => 'Datum';

  @override
  String get dbSortElo => 'Wertung';

  @override
  String get dbSortPlayer => 'Spieler';

  @override
  String get dbSortEvent => 'Turnier';

  @override
  String get dbSortOpening => 'Eröffnung';

  @override
  String get dbSortLength => 'Länge';

  @override
  String get dbSortAdded => 'Hinzugefügt';

  @override
  String dbWithPosition(String line) => 'Mit der Stellung nach $line';

  @override
  String get dbNoGames => 'Keine Partie passt.';

  @override
  String get dbNoPlayers => 'Kein Spieler mit diesem Namen.';

  @override
  String dbMoves(int n) => '$n Züge';

  @override
  String get dbNoted => 'kommentiert';

  @override
  String get dbPlayer => 'Spieler';

  @override
  String get dbAgainst => 'Gegen';

  @override
  String dbSideWins(String side) => '$side gewinnt';

  @override
  String get dbDraw => 'Remis';

  @override
  String get dbFrom => 'Ab Jahr';

  @override
  String get dbTo => 'Bis Jahr';

  @override
  String get dbMinElo => 'Wertung ab';

  @override
  String get dbBothPlayers => 'Beide Spieler';

  @override
  String get dbEvent => 'Turnier';

  @override
  String get dbOpening => 'Eröffnung';

  @override
  String get dbDate => 'Datum';

  @override
  String get dbRulesLabel => 'Regeln';

  @override
  String get dbOnlyNoted => 'Nur kommentierte Partien';

  @override
  String get dbShowGames => 'Partien zeigen';

  @override
  String dbToMove(String side) => '$side am Zug';

  @override
  String get dbFirstPosition => 'Anfangsstellung';

  @override
  String get dbLastPosition => 'Schlussstellung';

  @override
  String get dbBack => 'Ein Zug zurück';

  @override
  String get dbForward => 'Ein Zug vor';

  @override
  String get dbNoneFromHere =>
      'Von hier ging keine Partie weiter. Ziehen Sie auf dem Brett oder gehen Sie zurück.';

  @override
  String dbMoreMoves(int n) => 'und $n weitere Züge';

  @override
  String dbGamesHere(String n) => 'Diese $n Partien zeigen';

  @override
  String get dbKeepLine => 'Als Partie speichern';

  @override
  String dbGameAdded(String id) => 'Als Partie $id gespeichert';

  @override
  String get dbWhichMove => 'Welcher Zug?';

  @override
  String get dbIndexNote =>
      'In einer so großen Datenbank umfasst der Baum die ersten 30 Halbzüge jeder Partie.';

  @override
  String dbMenToPlace(int n) => 'Noch zu setzen: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'Durchschnittlich $avg Züge, die kürzeste $min, die längste $max.';

  @override
  String get dbOpenings => 'Eröffnungen';

  @override
  String get dbYears => 'Jahre';

  @override
  String get dbRatings => 'Wertungen';

  @override
  String get dbEvents => 'Turniere';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n Partien: $won gewonnen, $drew remis, $lost verloren';

  @override
  String get dbRenamePlayer => 'Namen berichtigen';

  @override
  String get dbCopyRecord => 'Partie kopieren';

  @override
  String get dbEdit => 'Bearbeiten';

  @override
  String get dbInTrash => 'In den Papierkorb gelegt.';

  @override
  String get dbNotes => 'Anmerkungen';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'Weiß',
    'Black' => 'Schwarz',
    'Red' => 'Rot',
    'Attackers' => 'Angreifer',
    'Defenders' => 'Verteidiger',
    'Geese' => 'Gänse',
    'Fox' => 'Fuchs',
    'First' => 'Erster Spieler',
    'Second' => 'Zweiter Spieler',
    _ => side,
  };
}
