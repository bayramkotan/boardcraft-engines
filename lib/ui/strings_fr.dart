// Made by tool/gen_strings.py from tool/i18n/fr.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SFr extends S {
  const SFr() : super('fr');

  @override
  String get subtitle =>
      'Des moteurs pour BoardCraft. Installez-en un, BoardCraft le trouve tout seul.';

  @override
  String get all => 'Tous';

  @override
  String game(String id) => switch (id) {
    'chess' => 'Échecs',
    'chessvariants' => _t('Chess variants', 'Satranç varyantları'),
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'Dames turques',
    'intl-draughts' => 'Dames internationales',
    'checkers' => 'Checkers',
    'shatranj' => 'Shatranj',
    'mangala' => 'Mangala',
    'morris' => 'Jeu du moulin',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'Le renard et les oies',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'Installer';

  @override
  String get remove => 'Supprimer';

  @override
  String get update => 'Mettre à jour';

  @override
  String get updateReady => 'Mise à jour disponible';

  @override
  String get test => 'Tester';

  @override
  String get installed => 'Installé';

  @override
  String get canInstall => 'Prêts à installer';

  @override
  String get openConsole => 'Ouvrir dans la console';

  @override
  String get strength => 'Force';

  @override
  String get licenceLabel => 'Licence';

  @override
  String get sizeLabel => 'Taille';

  @override
  String get useAnEngine => 'Utiliser un moteur ailleurs';

  @override
  String get pickEngine => 'Choisissez un moteur pour voir sa page.';

  @override
  String sinceFirst(int d) => '+$d Elo depuis la première version';

  @override
  String get notForDevice => 'Pas de version pour cet appareil';

  @override
  String get downloading => 'Téléchargement';

  @override
  String answered(String name) => 'A répondu : $name';

  @override
  String failed(String why) => 'Échec : $why';

  @override
  String get serverOn => 'Le serveur de moteurs tourne';

  @override
  String get serverOff => 'Le serveur de moteurs est arrêté';

  @override
  String get serverAsk => 'Démarrer le serveur de moteurs ?';

  @override
  String get serverAskBody =>
      'BoardCraft en a besoin pour jouer avec les moteurs installés ici. Il tourne en arrière-plan avec une notification jusqu\'à ce que vous l\'arrêtiez.';

  @override
  String get rememberChoice => 'Retenir mon choix';

  @override
  String get no => 'Non';

  @override
  String get start => 'Démarrer';

  @override
  String get stop => 'Arrêter';

  @override
  String get atOpening => 'À l\'ouverture';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'démarrer',
    'off' => 'ne pas démarrer',
    _ => 'demander',
  };

  @override
  String get serverHint =>
      'BoardCraft joue avec les moteurs installés via ce serveur.';

  @override
  String get desktopHint =>
      'BoardCraft sur cet ordinateur lit les moteurs installés dans :';

  @override
  String get source => 'Source';

  @override
  String get homepage => 'Site web';

  @override
  String get refresh => 'Actualiser le catalogue';

  @override
  String engineCount(int n, int inst) => '$inst moteurs installés sur $n';

  @override
  String get openSource => 'Open source';

  @override
  String get freeware => 'Gratuit, code fermé';

  @override
  String get confirmRemove => 'Supprimer ce moteur ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get search => 'Chercher des moteurs';

  @override
  String get ai => 'IA / neuronal';

  @override
  String get connect => 'Connexion';

  @override
  String get connectTitle => 'Connexion';

  @override
  String get connectSub =>
      'comment il démarre et comment une interface lui parle';

  @override
  String get connectHow => 'Fonctionnement';

  @override
  String connectStep1(String f) =>
      'Le moteur est un programme sans fenêtre. Une interface le lance et écrit des commandes $f sur son entrée, une par ligne.';

  @override
  String get connectStep2 =>
      'Le moteur répond sur sa sortie : son nom, ses options, puis son analyse et le coup choisi.';

  @override
  String get connectStep3 =>
      'Avant la première recherche l\'interface règle les options ci-dessous ; sans elles le moteur peut jouer un autre jeu ou manquer son réseau.';

  @override
  String connectStep4(String f) =>
      'Toute interface qui parle $f peut l\'utiliser : indiquez le programme et choisissez $f.';

  @override
  String get connectStart => 'Le lancer';

  @override
  String get connectProgram => 'Programme';

  @override
  String get connectCommand => 'Ligne de commande (à essayer dans un terminal)';

  @override
  String get connectArgs =>
      'Ces arguments font partie de la commande : indiquez-les aussi dans le champ « arguments » de l\'interface.';

  @override
  String get connectInstallFirst =>
      'Installez d\'abord le moteur ; le programme apparaît à cet emplacement.';

  @override
  String get connectOptions => 'Options à régler';

  @override
  String get connectAndroid =>
      'Android ne laisse que cette app exécuter les programmes qu\'elle a téléchargés, c\'est donc son serveur de moteurs qui les lance : connectez-vous à 127.0.0.1:$hostPort sur cet appareil et envoyez « run <id> » ; après « ok » la connexion est le moteur.';

  @override
  String get connectAndroidShell => 'dans Termux, serveur démarré';

  @override
  String get connectAndroidApps =>
      'Une interface Android peut faire de même par un socket (« list » donne tous les moteurs installés en JSON). BoardCraft fait exactement cela.';

  @override
  String get connectMacos =>
      'Pas encore de version macOS. Le moteur se compile depuis ses sources avec make et un compilateur C/C++ :';

  @override
  String connectSession(String f) => 'Une première session $f';

  @override
  String get connectOtherGuis => 'Dans d\'autres interfaces';

  @override
  String connectGuiHow(String f) =>
      'Dans le gestionnaire de moteurs de l\'interface : ajoutez un moteur, choisissez le programme ci-dessus, protocole $f, ajoutez arguments et options s\'il y en a. Touchez un nom pour copier son adresse.';

  @override
  String get connectNoGui =>
      'Aucune autre interface ne joue encore au mancala avec des moteurs. Le protocole est du texte brut (voir ci-dessus) : un court script peut le piloter.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft n\'a besoin de rien de tout cela : il trouve seul les moteurs installés (registry.json sur ordinateur, le serveur de moteurs sur Android) et les propose dans son choix de moteurs.';

  @override
  String get copy => 'Copier';

  @override
  String get copied => 'Copié';

  @override
  String get checksumFailed =>
      'Le téléchargement est endommagé (somme de contrôle différente) ; il n\'a pas été installé.';

  @override
  String get benchTitle => 'Test de vitesse';

  @override
  String get benchRunning => 'Test de vitesse en cours…';

  @override
  String get benchNone => 'Ce moteur n\'a pas de test de vitesse.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'Vitesse : $v nœuds par seconde';
  }

  @override
  String get openFolder => 'Ouvrir le dossier';

  @override
  String get themeLabel => 'Thème';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'sombre',
    'light' => 'clair',
    'black' => 'noir',
    _ => 'système',
  };

  @override
  String get navEngines => 'Moteurs';

  @override
  String get navConsole => 'Console';

  @override
  String get navLearn => 'Apprendre';

  @override
  String get navSettings => 'Réglages';

  @override
  String get nothingFound => 'Aucun moteur ne correspond.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 moteur a une mise à jour' : '$n moteurs ont des mises à jour';

  @override
  String get updateAll => 'Tout mettre à jour';

  @override
  String get ownEngine => 'Ajouté depuis cet ordinateur';

  @override
  String get confirmRemoveOwn =>
      'Le retirer de la liste ? Le programme lui-même reste où il est.';

  @override
  String get notInstalled => 'Non installé';

  @override
  String get tools => 'Outils';

  @override
  String get options => 'Options';

  @override
  String get optionsSub => 'Chaque réglage du moteur';

  @override
  String optionsChanged(int n) => '$n modifiés par rapport au défaut';

  @override
  String get noOptionsShort => 'Ce protocole n\'a pas d\'options';

  @override
  String get consoleSub => 'Lui parler, le regarder réfléchir';

  @override
  String get otherApps => 'Autres apps';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki et plus';

  @override
  String get details => 'Détails';

  @override
  String get arguments => 'Arguments';

  @override
  String get authorLabel => 'Auteur';

  @override
  String get buildLabel => 'Version';

  @override
  String get dataFiles => 'Fichiers de données';

  @override
  String get stepByStep => 'Guides pas à pas';

  @override
  String get optionsHint =>
      'Lues dans le moteur lui-même. Les valeurs modifiées sont gardées dans le registre : BoardCraft et les autres programmes qui le lisent lancent le moteur avec elles. La variante et le réseau de chaque jeu sont réglés pour vous.';

  @override
  String get optionsSaved => 'Options enregistrées dans le registre';

  @override
  String saveOptions(int n) => n == 0
      ? 'Enregistrer : retour aux valeurs par défaut'
      : 'Enregistrer $n modifications';

  @override
  String get unsavedTitle => 'Quitter sans enregistrer ?';

  @override
  String get unsavedBody => 'Les modifications faites ici seront perdues.';

  @override
  String get discard => 'Abandonner';

  @override
  String get keepEditing => 'Continuer';

  @override
  String get readAgain => 'Relire les options';

  @override
  String get resetAll => 'Tout par défaut';

  @override
  String get resetOption => 'Revenir au défaut';

  @override
  String get searchOptions => 'Chercher une option';

  @override
  String get noOptions => 'Ce moteur n\'offre aucune option.';

  @override
  String get commonOptions => 'Les plus utilisées';

  @override
  String allOptions(int n) => 'Toutes les autres ($n)';

  @override
  String get defaultLabel => 'défaut';

  @override
  String get empty => 'vide';

  @override
  String get consoleIntro =>
      'Lancez un moteur et parlez-lui dans son propre protocole.';

  @override
  String consoleStarted(String name) => '$name démarré';

  @override
  String get copyLog => 'Tout copier';

  @override
  String get clear => 'Effacer';

  @override
  String get chooseEngine => 'Choisir un moteur';

  @override
  String get consoleIdle => 'arrêté';

  @override
  String get hideInfo => 'Masquer info';

  @override
  String get typeCommand => 'Tapez une commande';

  @override
  String get startFirst => 'Lancez d\'abord le moteur';

  @override
  String get consoleEmpty =>
      'Touchez Analyser pour un départ tout prêt, ou Démarrer et tapez vous-même les commandes. Vos lignes sont dorées, les réponses du moteur grises.';

  @override
  String get consoleNoEngine =>
      'Aucun moteur installé pour l\'instant. Installez-en un sur la page Moteurs et revenez lui parler.';

  @override
  String get analyse => 'Analyser';

  @override
  String get askMove => 'Demander un coup';

  @override
  String get depthLabel => 'Profondeur';

  @override
  String get speedLabel => 'Vitesse';

  @override
  String get nodesLabel => 'Nœuds';

  @override
  String get timeLabel => 'Temps';

  @override
  String bestMove(String m) => 'Meilleur coup : $m';

  @override
  String get appsIntro =>
      'Chaque moteur ici fonctionne aussi dans d\'autres programmes. Ouvrez une app pour les étapes exactes ; le programme et ses arguments sont prêts à copier.';

  @override
  String get thisEngine => 'Ce moteur';

  @override
  String get assistant => 'Assistant';

  @override
  String get assistantTitle => 'Utiliser un moteur dans un autre programme';

  @override
  String get assistantSub => 'Arena, Cute Chess, DroidFish, Sabaki… pas à pas';

  @override
  String get assistantIntro =>
      'Choisissez le programme où vous jouez ou analysez et l\'un de vos moteurs : vous obtenez les étapes exactes pour ce programme, avec le chemin et les arguments du moteur prêts à copier.';

  @override
  String get assistantWhichApp => 'Quel programme ?';

  @override
  String get assistantWhichEngine => 'Quel moteur ?';

  @override
  String assistantDoThis(String app) => 'Dans $app, faites ceci';

  @override
  String get assistantAllApps =>
      'Afficher aussi les programmes d\'autres appareils';

  @override
  String get assistantThisDevice => 'Seulement les programmes de cet appareil';

  @override
  String assistantNoEngine(String app) =>
      'Aucun de vos moteurs installés ne joue encore dans $app. Installez-en un qui joue à ce jeu depuis la page Moteurs.';

  @override
  String get assistantAndroidNote =>
      'Sous Android, une autre application ne peut pas lancer elle-même un programme de cette application : laissez le serveur de moteurs allumé (Réglages, Serveur) et connectez-vous-y, ou utilisez l\'import de moteurs de cette application s\'il existe.';

  @override
  String get compareEngines => 'Comparer les moteurs';

  @override
  String get compareSub => 'Elo, écarts et scores attendus';

  @override
  String get compareTitle => 'Quelle est la force de chaque moteur ?';

  @override
  String get compareIntro =>
      'Touchez un moteur pour comparer les autres avec lui : l\'écart Elo et le score prévu dans un match.';

  @override
  String get ratingsChess => 'Échecs (CCRL)';

  @override
  String get ratingsOwn => 'Moteurs BoardCraft';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 min + 1 s), meilleure version de chaque moteur, 5 décembre 2026. Les moteurs ici peuvent être d\'autres versions.';

  @override
  String get ratingsOwnSource =>
      'Mesuré par BoardCraft : chaque version contre la précédente, la première version mesurée = 1500. Non comparable avec la liste des échecs.';

  @override
  String get ratingsNotes =>
      'Les classements sont sur plusieurs cœurs ; sur un téléphone chaque moteur est plus faible, à peu près d\'autant. Leela Chess Zero y figure avec une carte graphique et un grand réseau : ici il tourne sur le processeur avec un petit réseau et il est bien plus faible. Maia joue comme un humain de son classement (1100, 1500, 1900) et n\'est pas dans cette liste.';

  @override
  String compareHow(String name) =>
      'Comparé à $name : + plus fort, − plus faible ; le pourcentage est le score attendu contre lui.';

  @override
  String get reference => 'référence';

  @override
  String get ratingGpu => '(carte graphique)';

  @override
  String get learnIntro =>
      'Comment pensent les moteurs et comment les programmes leur parlent — de la première idée à en piloter un vous-même.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'Premiers pas',
    2 => 'Au quotidien',
    _ => 'Pour aller plus loin',
  };

  @override
  String get learnPractice => 'Mettre en pratique';

  @override
  String get learnAppsSub => 'Guides pas à pas pour 18 programmes';

  @override
  String get learnConsoleSub => 'Tapez vous-même les commandes des leçons';

  @override
  String get startHere => 'Commencez ici';

  @override
  String get continueLearning => 'Leçon suivante';

  @override
  String lessonsDone(int done, int all) => '$done leçons lues sur $all';

  @override
  String minutes(int n) => '$n min';

  @override
  String nextLesson(String title) => 'Suivant : $title';

  @override
  String get allLessonsDone => 'C\'était la dernière leçon';

  @override
  String get appearance => 'Apparence';

  @override
  String get languageLabel => 'Langue';

  @override
  String get systemLanguage => 'Système';

  @override
  String get accentLabel => 'Couleur d\'accent';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'Émeraude',
    'ocean' => 'Océan',
    'violet' => 'Violet',
    'coral' => 'Corail',
    'slate' => 'Ardoise',
    'rose' => 'Rose',
    'teal' => 'Sarcelle',
    'amber' => 'Ambre',
    _ => 'Laiton',
  };

  @override
  String get engineServer => 'Serveur de moteurs';

  @override
  String get serverIdleNote =>
      'Il s\'arrête seul après dix minutes sans moteur en marche ; BoardCraft le relance quand il en a besoin.';

  @override
  String get customPort => 'Port personnalisé';

  @override
  String get customPortNote =>
      'Désactivé : le port par défaut 47811. Si vous le changez, choisissez le même port dans BoardCraft (Réglages, Moteurs).';

  @override
  String get portLabel => 'Port';

  @override
  String get portInvalid => 'De 1024 à 65535';

  @override
  String get apply => 'Appliquer';

  @override
  String get ownEngines => 'Vos propres moteurs';

  @override
  String get ownEnginesHint =>
      'Tout programme de moteur de cet ordinateur peut être ajouté : il entre dans le registre, BoardCraft et la console peuvent donc l\'utiliser aussi.';

  @override
  String get ownEnginesAndroid =>
      'Sur Android seuls les moteurs téléchargés par cette app peuvent tourner ; ajouter les vôtres fonctionne sous Windows, Linux et macOS.';

  @override
  String get addEngine => 'Ajouter un moteur';

  @override
  String get nameLabel => 'Nom';

  @override
  String get protocolLabel => 'Protocole';

  @override
  String get useElsewhere => 'Utiliser dans d’autres programmes';

  @override
  String get useElsewhereDesktop =>
      'Choisissez le lanceur ci-dessous comme programme du moteur dans n’importe quelle interface (Arena, Cute Chess, Sabaki, BanksiaGUI...). Son chemin ne change pas quand le moteur est mis à jour, et il lance le moteur avec son dossier et ses arguments.';

  @override
  String get useElsewhereAndroid =>
      'Les autres applications atteignent le moteur par le serveur de moteurs : connectez-vous à l’adresse ci-dessous et envoyez la commande ; ensuite la connexion parle au moteur.';

  @override
  String get launcher => 'Lanceur';

  @override
  String get noConnection => 'pas de connexion internet (quatre essais)';

  @override
  String get secureFailed =>
      'la connexion sécurisée a échoué (vérifiez la date et l’heure)';

  @override
  String get fileMissing =>
      'le fichier n’est pas encore sur le serveur (réessayez Actualiser plus tard)';

  @override
  String diskProblem(String why) => 'écriture sur le disque impossible : $why';

  @override
  String get serverAddress => 'Adresse';

  @override
  String get serverCommand => 'Commande';

  @override
  String get launchersTitle => 'Lanceurs pour d’autres programmes';

  @override
  String get launchersBody =>
      'Un petit lanceur par moteur installé, dans un dossier, avec un chemin qui ne change jamais.';

  @override
  String get launcherFolder => 'Dossier des lanceurs';

  @override
  String get textSize => 'Taille du texte';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'Petit',
    'large' => 'Grand',
    'larger' => 'Plus grand',
    _ => 'Normal',
  };

  @override
  String get densityLabel => 'Densité';

  @override
  String densityName(String id) => id == 'compact' ? 'Compacte' : 'Confortable';

  @override
  String get behaviour => 'Comportement';

  @override
  String get catalogAtStart => 'Télécharger le catalogue au démarrage';

  @override
  String get catalogAtStartSub =>
      'Désactivé : la copie précédente sert jusqu’à ce que vous touchiez Actualiser.';

  @override
  String get showClosed => 'Afficher les moteurs à code fermé';

  @override
  String get showClosedSub =>
      'Moteurs gratuits téléchargés depuis les sites de leurs auteurs.';

  @override
  String get engineDefaults => 'Valeurs par défaut des moteurs';

  @override
  String get engineDefaultsSub =>
      'Chaque moteur qui a l’option reçoit ces valeurs, sauf si vous lui en donnez une sur sa page d’options.';

  @override
  String get threadsLabel => 'Threads';

  @override
  String get hashLabel => 'Hash (Mo)';

  @override
  String get engineOwnDefault => 'Valeur du moteur';

  @override
  String deviceCores(int n) => 'Cet appareil : $n cœurs logiques';

  @override
  String get consoleLabel => 'Console';

  @override
  String get consoleFontLabel => 'Taille du texte';

  @override
  String get consoleTimesLabel => 'Heure devant chaque ligne';

  @override
  String get resetSettings => 'Réinitialiser tous les réglages';

  @override
  String get resetSettingsSub =>
      'Apparence, comportement, valeurs des moteurs et console reviennent aux valeurs par défaut (la langue et les leçons restent).';

  @override
  String get resetDone => 'Réglages réinitialisés';

  @override
  String get gamesLabel => 'Jeux';

  @override
  String get optionalLabel => 'facultatif';

  @override
  String get noSuchFile => 'Aucun fichier à cet emplacement.';

  @override
  String get storage => 'Stockage';

  @override
  String get appFolder => 'Dossier de l\'app';

  @override
  String get usedSpace => 'Espace occupé par les moteurs';

  @override
  String get registryNote =>
      'La liste que lit BoardCraft ; touchez pour copier son chemin';

  @override
  String get catalogue => 'Catalogue';

  @override
  String catalogueVersion(int v, int n) => 'Version $v · $n moteurs';

  @override
  String get about => 'À propos';

  @override
  String get aboutBody =>
      'Télécharge, teste et tient à jour les moteurs d\'échecs, de shogi, de xiangqi, de go, de shatranj et de mangala, et les fait tourner pour BoardCraft et tout autre programme. Logiciel libre sous GPL.';
}
