// Made by tool/gen_strings.py from tool/i18n/id.json; do not edit.
// ignore_for_file: annotate_overrides, unnecessary_brace_in_string_interps

part of 'strings.dart';

class SId extends S {
  const SId() : super('id');

  @override
  String get subtitle =>
      'Mesin untuk BoardCraft. Pasang satu dan BoardCraft menemukannya sendiri.';

  @override
  String get all => 'Semua';

  @override
  String game(String id) => switch (id) {
    'chess' => 'Catur',
    'chessvariants' => 'Varian catur',
    'shogi' => 'Shogi',
    'xiangqi' => 'Xiangqi',
    'janggi' => 'Janggi',
    'go' => 'Go',
    'tr-draughts' => 'Dam Turki',
    'intl-draughts' => 'Dam internasional',
    'checkers' => 'Checkers',
    'shatranj' => 'Shatranj',
    'mangala' => 'Mangala',
    'morris' => 'Dam-daman sembilan',
    'hnefatafl' => 'Hnefatafl',
    'alquerque' => 'Alquerque',
    'fanorona' => 'Fanorona',
    'foxgeese' => 'Rubah dan angsa',
    'konane' => 'Konane',
    'gomoku' => 'Gomoku',
    _ => id,
  };

  @override
  String get install => 'Pasang';

  @override
  String get remove => 'Hapus';

  @override
  String get update => 'Perbarui';

  @override
  String get updateReady => 'Pembaruan tersedia';

  @override
  String get test => 'Uji';

  @override
  String get installed => 'Terpasang';

  @override
  String get canInstall => 'Siap dipasang';

  @override
  String get openConsole => 'Buka di konsol';

  @override
  String get strength => 'Kekuatan';

  @override
  String get licenceLabel => 'Lisensi';

  @override
  String get sizeLabel => 'Ukuran';

  @override
  String get useAnEngine => 'Pakai mesin di tempat lain';

  @override
  String get pickEngine => 'Pilih mesin untuk melihat halamannya.';

  @override
  String sinceFirst(int d) => '+$d Elo sejak versi pertama';

  @override
  String get notForDevice => 'Tidak ada build untuk perangkat ini';

  @override
  String get downloading => 'Mengunduh';

  @override
  String answered(String name) => 'Menjawab: $name';

  @override
  String failed(String why) => 'Gagal: $why';

  @override
  String get serverOn => 'Server mesin berjalan';

  @override
  String get serverOff => 'Server mesin berhenti';

  @override
  String get oldAppTitle => 'BoardCraft Engines lama masih terpasang';

  @override
  String get oldAppBody =>
      'Servernya mengganggu server ini. Hapus, lalu unduh lagi mesinnya di sini.';

  @override
  String get serverAsk => 'Jalankan server mesin?';

  @override
  String get serverAskBody =>
      'BoardCraft membutuhkannya untuk bermain dengan mesin yang terpasang di sini. Server berjalan di latar belakang dengan notifikasi sampai Anda menghentikannya.';

  @override
  String get rememberChoice => 'Ingat pilihan saya';

  @override
  String get no => 'Tidak';

  @override
  String get start => 'Mulai';

  @override
  String get stop => 'Berhenti';

  @override
  String get atOpening => 'Saat dibuka';

  @override
  String choiceName(String c) => switch (c) {
    'start' => 'jalankan',
    'off' => 'jangan jalankan',
    _ => 'tanya',
  };

  @override
  String get serverHint =>
      'BoardCraft bermain dengan mesin terpasang melalui server ini.';

  @override
  String get desktopHint =>
      'BoardCraft di komputer ini membaca mesin terpasang dari:';

  @override
  String get source => 'Sumber';

  @override
  String get homepage => 'Situs web';

  @override
  String get engineSites => 'Situs web mesin';

  @override
  String get engineSitesSub => 'Pembuatnya, situs web, dan kode sumbernya';

  @override
  String get engineSitesNote =>
      'Setiap mesin ini adalah hasil kerja bertahun-tahun pembuatnya. Kunjungan atau bintang di GitHub adalah ucapan terima kasih.';

  @override
  String get forManyGames => 'Untuk banyak permainan';

  @override
  String get refresh => 'Segarkan katalog';

  @override
  String engineCount(int n, int inst) => '$inst dari $n mesin terpasang';

  @override
  String get openSource => 'Sumber terbuka';

  @override
  String get freeware => 'Gratis, sumber tertutup';

  @override
  String get confirmRemove => 'Hapus mesin ini?';

  @override
  String get cancel => 'Batal';

  @override
  String get search => 'Cari mesin';

  @override
  String get ai => 'AI / neural';

  @override
  String get connect => 'Hubungkan';

  @override
  String get connectTitle => 'Hubungkan';

  @override
  String get connectSub =>
      'cara menjalankannya dan cara GUI berbicara dengannya';

  @override
  String get connectHow => 'Cara kerjanya';

  @override
  String connectStep1(String f) =>
      'Mesin adalah program tanpa jendela. GUI menjalankannya dan menulis perintah $f ke masukannya, satu per baris.';

  @override
  String get connectStep2 =>
      'Mesin menjawab di keluarannya: namanya, opsinya, lalu analisis dan langkah pilihannya.';

  @override
  String get connectStep3 =>
      'Sebelum pencarian pertama GUI menetapkan opsi di bawah; tanpanya mesin bisa memainkan permainan lain atau tidak menemukan jaringannya.';

  @override
  String connectStep4(String f) =>
      'Setiap GUI yang memahami $f dapat memakainya: arahkan ke program ini dan pilih $f.';

  @override
  String get connectStart => 'Menjalankannya';

  @override
  String get connectProgram => 'Program';

  @override
  String get connectCommand => 'Baris perintah (coba di terminal)';

  @override
  String get connectArgs =>
      'Argumen ini bagian dari perintah: isikan juga di kolom "arguments" pada GUI.';

  @override
  String get connectInstallFirst =>
      'Pasang mesinnya dulu; programnya muncul di lokasi ini.';

  @override
  String get connectOptions => 'Opsi yang perlu diatur';

  @override
  String get connectAndroid =>
      'Android hanya mengizinkan aplikasi ini menjalankan program yang diunduhnya, jadi server mesin yang menjalankannya: hubungkan ke 127.0.0.1:$hostPort di perangkat ini dan kirim "run <id>"; setelah "ok" sambungan itu adalah mesinnya.';

  @override
  String get connectAndroidShell => 'di Termux, dengan server berjalan';

  @override
  String get connectAndroidApps =>
      'GUI Android dapat melakukan hal yang sama lewat soket ("list" memberi semua mesin terpasang sebagai JSON). BoardCraft melakukan persis itu.';

  @override
  String get connectMacos =>
      'Belum ada build macOS. Mesin dibangun dari sumbernya dengan make biasa dan kompiler C/C++:';

  @override
  String connectSession(String f) => 'Sesi $f pertama';

  @override
  String get connectOtherGuis => 'Di GUI lain';

  @override
  String connectGuiHow(String f) =>
      'Di pengelola mesin GUI: tambahkan mesin baru, pilih program di atas dan protokol $f, tambahkan argumen dan opsi bila ada. Ketuk nama untuk menyalin alamatnya.';

  @override
  String get connectNoGui =>
      'Belum ada GUI lain yang memainkan mankala dengan mesin. Protokolnya teks biasa (lihat di atas): skrip pendek bisa menjalankannya.';

  @override
  String get connectBoardCraft => 'BoardCraft';

  @override
  String get connectBoardCraftBody =>
      'BoardCraft tidak memerlukan semua ini: ia menemukan sendiri mesin terpasang (registry.json di komputer, server mesin di Android) dan menampilkannya di pilihan mesin.';

  @override
  String get copy => 'Salin';

  @override
  String get copied => 'Disalin';

  @override
  String get checksumFailed =>
      'Unduhan rusak (checksum tidak cocok); tidak dipasang.';

  @override
  String get benchTitle => 'Uji kecepatan';

  @override
  String get benchRunning => 'Uji kecepatan berjalan…';

  @override
  String get benchNone => 'Mesin ini tidak punya uji kecepatan.';

  @override
  String benchResult(int nps) {
    final v = nps >= 1000000
        ? '${(nps / 1000000).toStringAsFixed(2)} M'
        : '${(nps / 1000).toStringAsFixed(0)} k';
    return 'Kecepatan: $v simpul per detik';
  }

  @override
  String get openFolder => 'Buka folder';

  @override
  String get themeLabel => 'Tema';

  @override
  String themeName(String t) => switch (t) {
    'dark' => 'gelap',
    'light' => 'terang',
    'black' => 'hitam',
    _ => 'sistem',
  };

  @override
  String get navEngines => 'Mesin';

  @override
  String get navConsole => 'Konsol';

  @override
  String get navLearn => 'Belajar';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get nothingFound => 'Tidak ada mesin yang cocok.';

  @override
  String updatesWaiting(int n) =>
      n == 1 ? '1 mesin punya pembaruan' : '$n mesin punya pembaruan';

  @override
  String get updateAll => 'Perbarui semua';

  @override
  String get ownEngine => 'Ditambahkan dari komputer ini';

  @override
  String get confirmRemoveOwn =>
      'Hapus dari daftar? Programnya tetap di tempatnya.';

  @override
  String get notInstalled => 'Belum terpasang';

  @override
  String get tools => 'Alat';

  @override
  String get options => 'Opsi';

  @override
  String get optionsSub => 'Semua pengaturan mesin';

  @override
  String optionsChanged(int n) => '$n berbeda dari bawaan';

  @override
  String get noOptionsShort => 'Protokol ini tidak punya opsi';

  @override
  String get consoleSub => 'Bicara dengannya, lihat ia berpikir';

  @override
  String get otherApps => 'Aplikasi lain';

  @override
  String get otherAppsSub => 'Arena, Cute Chess, Sabaki, dan lainnya';

  @override
  String get details => 'Rincian';

  @override
  String get arguments => 'Argumen';

  @override
  String get authorLabel => 'Pembuat';

  @override
  String get buildLabel => 'Build';

  @override
  String get dataFiles => 'Berkas data';

  @override
  String get stepByStep => 'Panduan langkah demi langkah';

  @override
  String get optionsHint =>
      'Dibaca dari mesinnya sendiri. Nilai yang diubah disimpan di registry: BoardCraft dan program lain yang membacanya menjalankan mesin dengan nilai itu. Varian dan jaringan tiap permainan diatur untuk Anda.';

  @override
  String get optionsSaved => 'Opsi disimpan ke registry';

  @override
  String saveOptions(int n) =>
      n == 0 ? 'Simpan: kembali ke bawaan' : 'Simpan $n perubahan';

  @override
  String get unsavedTitle => 'Keluar tanpa menyimpan?';

  @override
  String get unsavedBody => 'Perubahan yang Anda buat di sini akan hilang.';

  @override
  String get discard => 'Buang';

  @override
  String get keepEditing => 'Lanjut mengubah';

  @override
  String get readAgain => 'Baca lagi opsinya';

  @override
  String get resetAll => 'Semua ke bawaan';

  @override
  String get resetOption => 'Kembali ke bawaan';

  @override
  String get searchOptions => 'Cari opsi';

  @override
  String get noOptions => 'Mesin ini tidak menawarkan opsi.';

  @override
  String get commonOptions => 'Paling sering dipakai';

  @override
  String allOptions(int n) => 'Semua lainnya ($n)';

  @override
  String get defaultLabel => 'bawaan';

  @override
  String get empty => 'kosong';

  @override
  String get consoleIntro =>
      'Jalankan mesin dan bicara dengannya dalam protokolnya sendiri.';

  @override
  String consoleStarted(String name) => '$name dimulai';

  @override
  String get copyLog => 'Salin semuanya';

  @override
  String get clear => 'Bersihkan';

  @override
  String get chooseEngine => 'Pilih mesin';

  @override
  String get consoleIdle => 'tidak berjalan';

  @override
  String get hideInfo => 'Sembunyikan info';

  @override
  String get typeCommand => 'Ketik perintah';

  @override
  String get startFirst => 'Jalankan mesin dulu';

  @override
  String get consoleEmpty =>
      'Tekan Analisis untuk permulaan siap pakai, atau Mulai dan ketik perintah sendiri. Baris yang Anda kirim berwarna emas, jawaban mesin abu-abu.';

  @override
  String get consoleNoEngine =>
      'Belum ada mesin terpasang. Pasang satu di halaman Mesin lalu kembali untuk berbicara dengannya.';

  @override
  String get analyse => 'Analisis';

  @override
  String get askMove => 'Minta langkah';

  @override
  String get depthLabel => 'Kedalaman';

  @override
  String get speedLabel => 'Kecepatan';

  @override
  String get nodesLabel => 'Simpul';

  @override
  String get timeLabel => 'Waktu';

  @override
  String bestMove(String m) => 'Langkah terbaik: $m';

  @override
  String get appsIntro =>
      'Setiap mesin di sini juga bekerja di program lain. Buka aplikasi untuk langkah persisnya; program dan argumennya siap disalin.';

  @override
  String get thisEngine => 'Mesin ini';

  @override
  String get assistant => 'Asisten';

  @override
  String get assistantTitle => 'Pakai mesin di program lain';

  @override
  String get assistantSub =>
      'Arena, Cute Chess, DroidFish, Sabaki… langkah demi langkah';

  @override
  String get assistantIntro =>
      'Pilih program tempat Anda bermain atau menganalisis dan salah satu mesin Anda: Anda mendapat langkah persis untuk program itu, dengan lokasi dan argumen mesin siap disalin.';

  @override
  String get assistantWhichApp => 'Program yang mana?';

  @override
  String get assistantWhichEngine => 'Mesin yang mana?';

  @override
  String assistantDoThis(String app) => 'Di $app, lakukan ini';

  @override
  String get assistantAllApps => 'Tampilkan juga program untuk perangkat lain';

  @override
  String get assistantThisDevice => 'Hanya program untuk perangkat ini';

  @override
  String assistantNoEngine(String app) =>
      'Belum ada mesin terpasang Anda yang bermain di $app. Pasang mesin yang memainkan permainannya dari halaman Mesin.';

  @override
  String get assistantAndroidNote =>
      'Di Android aplikasi lain tidak bisa menjalankan program aplikasi ini sendiri: biarkan server mesin menyala (Pengaturan, Server) dan hubungkan ke sana, atau pakai impor mesin milik aplikasi itu bila ada.';

  @override
  String get compareEngines => 'Bandingkan mesin';

  @override
  String get compareSub => 'Elo, selisih, dan skor yang diharapkan';

  @override
  String get compareTitle => 'Seberapa kuat tiap mesin?';

  @override
  String get compareIntro =>
      'Ketuk mesin untuk membandingkan yang lain dengannya: selisih Elo dan skor yang diperkirakan dalam pertandingan.';

  @override
  String get ratingsChess => 'Catur (CCRL)';

  @override
  String get ratingsOwn => 'Mesin BoardCraft';

  @override
  String get ratingsChessSource =>
      'CCRL Blitz (2 mnt + 1 dtk), versi terbaik tiap mesin, 5 Desember 2026. Mesin di sini bisa jadi versi lain.';

  @override
  String get ratingsOwnSource =>
      'Diukur oleh BoardCraft: tiap versi melawan versi sebelumnya, versi terukur pertama = 1500. Tidak bisa dibandingkan dengan daftar catur.';

  @override
  String get ratingsNotes =>
      'Peringkat diukur dengan banyak inti; di ponsel setiap mesin lebih lemah, kira-kira sama besar. Leela Chess Zero tercatat dengan kartu grafis dan jaringan besar: di sini ia berjalan di prosesor dengan jaringan kecil dan jauh lebih lemah. Maia bermain seperti manusia dengan peringkatnya (1100, 1500, 1900) dan tidak ada di daftar ini.';

  @override
  String compareHow(String name) =>
      'Dibanding $name: + lebih kuat, − lebih lemah; persentase adalah skor yang diharapkan melawannya.';

  @override
  String get reference => 'acuan';

  @override
  String get ratingGpu => '(kartu grafis)';

  @override
  String get learnIntro =>
      'Cara mesin berpikir dan cara program berbicara dengannya — dari gagasan pertama sampai menjalankannya sendiri.';

  @override
  String learnLevel(int level) => switch (level) {
    1 => 'Langkah pertama',
    2 => 'Pemakaian sehari-hari',
    _ => 'Lebih jauh',
  };

  @override
  String get learnPractice => 'Gunakan';

  @override
  String get learnAppsSub => 'Panduan langkah demi langkah untuk 18 program';

  @override
  String get learnConsoleSub => 'Ketik sendiri perintah dari pelajaran';

  @override
  String get startHere => 'Mulai di sini';

  @override
  String get continueLearning => 'Pelajaran berikutnya';

  @override
  String lessonsDone(int done, int all) => '$done dari $all pelajaran dibaca';

  @override
  String minutes(int n) => '$n mnt';

  @override
  String nextLesson(String title) => 'Berikutnya: $title';

  @override
  String get allLessonsDone => 'Itu pelajaran terakhir';

  @override
  String get appearance => 'Tampilan';

  @override
  String get languageLabel => 'Bahasa';

  @override
  String get systemLanguage => 'Sistem';

  @override
  String get accentLabel => 'Warna aksen';

  @override
  String accentName(String a) => switch (a) {
    'emerald' => 'Zamrud',
    'ocean' => 'Samudra',
    'violet' => 'Ungu',
    'coral' => 'Koral',
    'slate' => 'Batu tulis',
    'rose' => 'Mawar',
    'teal' => 'Hijau kebiruan',
    'amber' => 'Amber',
    _ => 'Kuningan',
  };

  @override
  String get engineServer => 'Server mesin';

  @override
  String get serverIdleNote =>
      'Bila berhenti, BoardCraft menjalankannya lagi begitu membutuhkan mesin.';

  @override
  String get customPort => 'Port sendiri';

  @override
  String get customPortNote =>
      'Mati: bawaan 47811. Bila diubah, atur port yang sama di BoardCraft (Pengaturan, Mesin).';

  @override
  String get portLabel => 'Port';

  @override
  String get portInvalid => '1024 sampai 65535';

  @override
  String get apply => 'Terapkan';

  @override
  String get ownEngines => 'Mesin Anda sendiri';

  @override
  String get ownEnginesHint =>
      'Program mesin apa pun di komputer ini dapat ditambahkan: ia masuk ke registry, sehingga BoardCraft dan konsol juga bisa memakainya.';

  @override
  String get ownEnginesAndroid =>
      'Di Android hanya mesin yang diunduh aplikasi ini yang bisa berjalan; menambah mesin sendiri bisa di Windows, Linux, dan macOS.';

  @override
  String get addEngine => 'Tambah mesin';

  @override
  String get nameLabel => 'Nama';

  @override
  String get protocolLabel => 'Protokol';

  @override
  String get useElsewhere => 'Pakai di program lain';

  @override
  String get useElsewhereDesktop =>
      'Pilih peluncur di bawah sebagai program mesin di GUI mana pun (Arena, Cute Chess, Sabaki, BanksiaGUI...). Lokasinya tetap sama saat mesin diperbarui, dan ia menjalankan mesin dengan folder dan argumennya.';

  @override
  String get useElsewhereAndroid =>
      'Aplikasi lain mencapai mesin lewat server mesin: hubungkan ke alamat di bawah dan kirim perintahnya; setelah itu sambungan berbicara dengan mesin.';

  @override
  String get launcher => 'Peluncur';

  @override
  String get noConnection => 'tidak ada koneksi internet (dicoba empat kali)';

  @override
  String get secureFailed =>
      'koneksi aman gagal dibuat (periksa tanggal dan waktu)';

  @override
  String get fileMissing => 'berkas belum ada di server (coba Segarkan nanti)';

  @override
  String diskProblem(String why) => 'gagal menulis ke disk: $why';

  @override
  String get serverAddress => 'Alamat';

  @override
  String get serverCommand => 'Perintah';

  @override
  String get launchersTitle => 'Peluncur untuk program lain';

  @override
  String get launchersBody =>
      'Satu peluncur kecil per mesin terpasang dalam satu folder, dengan lokasi yang tidak pernah berubah.';

  @override
  String get launcherFolder => 'Folder peluncur';

  @override
  String get textSize => 'Ukuran teks';

  @override
  String textSizeName(String id) => switch (id) {
    'small' => 'Kecil',
    'large' => 'Besar',
    'larger' => 'Lebih besar',
    _ => 'Normal',
  };

  @override
  String get densityLabel => 'Kerapatan';

  @override
  String densityName(String id) => id == 'compact' ? 'Rapat' : 'Lega';

  @override
  String get behaviour => 'Perilaku';

  @override
  String get catalogAtStart => 'Ambil katalog saat mulai';

  @override
  String get catalogAtStartSub =>
      'Mati: salinan terakhir dipakai sampai Anda menekan Segarkan.';

  @override
  String get showClosed => 'Tampilkan mesin sumber tertutup';

  @override
  String get showClosedSub =>
      'Mesin gratis yang diunduh dari situs pembuatnya.';

  @override
  String get engineDefaults => 'Bawaan mesin';

  @override
  String get engineDefaultsSub =>
      'Setiap mesin yang punya opsinya memakai nilai ini, kecuali Anda menetapkan nilai sendiri di halaman opsinya.';

  @override
  String get threadsLabel => 'Thread';

  @override
  String get hashLabel => 'Hash (MB)';

  @override
  String get engineOwnDefault => 'Bawaan mesin';

  @override
  String deviceCores(int n) => 'Perangkat ini: $n inti logis';

  @override
  String get consoleLabel => 'Konsol';

  @override
  String get consoleFontLabel => 'Ukuran teks';

  @override
  String get consoleTimesLabel => 'Waktu sebelum setiap baris';

  @override
  String get resetSettings => 'Atur ulang semua pengaturan';

  @override
  String get resetSettingsSub =>
      'Tampilan, perilaku, bawaan mesin, dan konsol kembali ke semula (bahasa dan pelajaran tetap).';

  @override
  String get resetDone => 'Pengaturan diatur ulang';

  @override
  String get gamesLabel => 'Permainan';

  @override
  String get optionalLabel => 'opsional';

  @override
  String get noSuchFile => 'Tidak ada berkas di lokasi ini.';

  @override
  String get storage => 'Penyimpanan';

  @override
  String get appFolder => 'Folder aplikasi';

  @override
  String get usedSpace => 'Ruang yang dipakai mesin';

  @override
  String get registryNote =>
      'Daftar yang dibaca BoardCraft; ketuk untuk menyalin lokasinya';

  @override
  String get catalogue => 'Katalog';

  @override
  String catalogueVersion(int v, int n) => 'Versi $v · $n mesin';

  @override
  String get about => 'Tentang';

  @override
  String get aboutBody =>
      'Mengunduh, menguji, dan menyimpan mesin catur, shogi, xiangqi, go, shatranj, dan mankala, serta menjalankannya untuk BoardCraft dan program lain. Perangkat lunak bebas berlisensi GPL.';

  @override
  String get navDatabases => 'Basis data';

  @override
  String dbTotal(String n) => '$n partai di basis data Anda';

  @override
  String dbGames(String n) => '$n partai';

  @override
  String get dbImport => 'Impor partai';

  @override
  String get dbNew => 'Baru';

  @override
  String get dbNewTitle => 'Basis data baru';

  @override
  String get dbNewHint =>
      'Dimulai kosong: impor berkas ke dalamnya, atau mainkan varian di pohon pembukaan dan simpan sebagai partai.';

  @override
  String get dbCreate => 'Buat';

  @override
  String get dbGame => 'Permainan';

  @override
  String get dbGameAuto => 'Sesuai isi berkas';

  @override
  String get dbSkipDoubles => 'Lewati partai yang sudah ada';

  @override
  String get dbMissing =>
      'Program basis data (bc-db) tidak ada di build aplikasi ini.';

  @override
  String get dbRetry => 'Coba lagi';

  @override
  String get dbEmptyTitle => 'Partai Anda, di setiap papan';

  @override
  String get dbEmptyBody =>
      'Impor berkas PGN, PDN, SGF, KIF, atau CSA, atau tambahkan salah satu basis data siap pakai di bawah.';

  @override
  String get dbExamples => 'Basis data siap pakai';

  @override
  String get dbExamplesSub =>
      'Partai mesin kami melawan dirinya sendiri; disertakan dalam aplikasi. Ketuk papan untuk menambahkannya.';

  @override
  String dbExampleTitle(String game) => '$game: partai mesin';

  @override
  String get dbAddAll => 'Tambah semua';

  @override
  String get chooseGame => 'Pilih permainan';

  @override
  String get serverIdle => 'Berhenti sendiri';

  @override
  String get serverIdleSub => 'Bila tidak ada mesin yang dipakai selama ini.';

  @override
  String get never => 'Tidak pernah';

  @override
  String get dbDownload => 'Unduh partai';

  @override
  String get dbDownloadSub =>
      'Dari tempat dengan lisensi jelas, langsung ke basis data.';

  @override
  String get dbNoFiles =>
      'Halaman itu tidak memuat berkas. Buka situsnya dan impor berkas sendiri.';

  @override
  String get openSite => 'Buka situs';

  @override
  String get positionHint => 'FEN, SFEN, atau kode posisi';

  @override
  String get positionSet => 'Terapkan';

  @override
  String get positionBad => 'Ini bukan posisi permainan ini.';

  @override
  String get positionStart => 'Posisi awal';

  @override
  String get positionCopy => 'Salin posisi';

  @override
  String get positionPlay => 'Mainkan langkah ini';

  @override
  String dbDownloading(String name) => 'Mengunduh $name';

  @override
  String dbBigFile(String size) =>
      'Berkas ini berukuran $size. Unduhan dan impor perlu waktu.';

  @override
  String dbReading(String name) => 'Membaca ke $name';

  @override
  String dbReadSoFar(String n, String rate) =>
      '$n partai dibaca, $rate per detik';

  @override
  String dbAdded(String n) => '$n partai ditambahkan.';

  @override
  String dbDoublesLeft(String n) => '$n sudah ada.';

  @override
  String dbOtherGame(String n) => '$n dari permainan lain.';

  @override
  String dbRefused(String n) => '$n tidak bisa dibaca:';

  @override
  String get dbOk => 'OK';

  @override
  String get dbSave => 'Simpan';

  @override
  String get dbDelete => 'Hapus';

  @override
  String get dbTabGames => 'Daftar partai';

  @override
  String get dbTabTree => 'Pohon pembukaan';

  @override
  String get dbTabStats => 'Statistik';

  @override
  String get dbTabPlayers => 'Pemain';

  @override
  String get dbImportMore => 'Impor partai lagi';

  @override
  String get dbExport => 'Ekspor partai';

  @override
  String get dbExportFiltered => 'Ekspor partai yang ditemukan';

  @override
  String dbSaved(String n, String path) => '$n partai disimpan ke $path';

  @override
  String get dbBackup => 'Cadangkan';

  @override
  String dbBackedUp(String path) => 'Cadangan disimpan ke $path';

  @override
  String get dbRename => 'Ganti nama';

  @override
  String get dbFindDoubles => 'Cari duplikat';

  @override
  String get dbNoDoubles => 'Tidak ada duplikat.';

  @override
  String dbDoublesFound(String n) => '$n duplikat ditemukan';

  @override
  String get dbDoublesBody =>
      'Catatan terlengkap tiap partai tetap ada; yang lain masuk tempat sampah.';

  @override
  String get dbCheck => 'Periksa basis data';

  @override
  String get dbHealthy => 'Semuanya baik.';

  @override
  String get dbMended => 'Masalah ditemukan dan diperbaiki.';

  @override
  String get dbTrash => 'Tempat sampah';

  @override
  String get dbTrashEmpty => 'Tempat sampah kosong.';

  @override
  String get dbRestore => 'Kembalikan';

  @override
  String get dbRestoreAll => 'Kembalikan semua';

  @override
  String get dbEmptyTrash => 'Kosongkan tempat sampah';

  @override
  String get dbEmptyTrashBody => 'Setelah itu partai ini hilang selamanya.';

  @override
  String get dbDeleteDatabase => 'Hapus basis data';

  @override
  String dbRemoveTitle(String title) => 'Hapus $title?';

  @override
  String dbRemoveBody(String n) =>
      '$n partainya dihapus selamanya. Buat cadangan dulu bila mungkin Anda perlukan.';

  @override
  String get dbSearchHint => 'Pemain, turnamen, pembukaan, tahun';

  @override
  String get dbSearchPlayer => 'Cari pemain';

  @override
  String get dbFilters => 'Filter';

  @override
  String get dbSort => 'Urutkan';

  @override
  String get dbSortDate => 'Tanggal';

  @override
  String get dbSortElo => 'Peringkat';

  @override
  String get dbSortPlayer => 'Pemain';

  @override
  String get dbSortEvent => 'Turnamen';

  @override
  String get dbSortOpening => 'Pembukaan';

  @override
  String get dbSortLength => 'Panjang';

  @override
  String get dbSortAdded => 'Ditambahkan';

  @override
  String dbWithPosition(String line) => 'Dengan posisi setelah $line';

  @override
  String get dbNoGames => 'Tidak ada partai yang cocok.';

  @override
  String get dbNoPlayers => 'Tidak ada pemain dengan nama itu.';

  @override
  String dbMoves(int n) => '$n langkah';

  @override
  String get dbNoted => 'dengan catatan';

  @override
  String get dbPlayer => 'Pemain';

  @override
  String get dbAgainst => 'Melawan';

  @override
  String dbSideWins(String side) => '$side menang';

  @override
  String get dbDraw => 'Seri';

  @override
  String get dbFrom => 'Dari tahun';

  @override
  String get dbTo => 'Sampai tahun';

  @override
  String get dbMinElo => 'Peringkat dari';

  @override
  String get dbBothPlayers => 'Kedua pemain';

  @override
  String get dbEvent => 'Turnamen';

  @override
  String get dbOpening => 'Pembukaan';

  @override
  String get dbDate => 'Tanggal';

  @override
  String get dbRulesLabel => 'Aturan';

  @override
  String get dbOnlyNoted => 'Hanya partai dengan catatan';

  @override
  String get dbShowGames => 'Tampilkan partai';

  @override
  String dbToMove(String side) => 'Giliran $side';

  @override
  String get dbFirstPosition => 'Posisi pertama';

  @override
  String get dbLastPosition => 'Posisi terakhir';

  @override
  String get dbBack => 'Mundur satu langkah';

  @override
  String get dbForward => 'Maju satu langkah';

  @override
  String get dbNoneFromHere =>
      'Tidak ada partai yang berlanjut dari sini. Mainkan langkah di papan untuk melanjutkan, atau mundur.';

  @override
  String dbMoreMoves(int n) => 'dan $n langkah lagi';

  @override
  String dbGamesHere(String n) => 'Tampilkan $n partai ini';

  @override
  String get dbKeepLine => 'Simpan sebagai partai';

  @override
  String dbGameAdded(String id) => 'Disimpan sebagai partai $id';

  @override
  String get dbWhichMove => 'Langkah yang mana?';

  @override
  String get dbIndexNote =>
      'Dalam basis data sebesar ini pohon mencakup 30 setengah langkah pertama tiap partai.';

  @override
  String dbMenToPlace(int n) => 'Biji yang harus ditaruh: $n';

  @override
  String dbLengths(int avg, int min, int max) =>
      'Panjang rata-rata $avg langkah, terpendek $min, terpanjang $max.';

  @override
  String get dbOpenings => 'Pembukaan';

  @override
  String get dbYears => 'Tahun';

  @override
  String get dbRatings => 'Peringkat';

  @override
  String get dbEvents => 'Turnamen';

  @override
  String dbPlayerLine(String n, String won, String drew, String lost) =>
      '$n partai: menang $won, seri $drew, kalah $lost';

  @override
  String get dbRenamePlayer => 'Perbaiki nama';

  @override
  String get dbCopyRecord => 'Salin catatan';

  @override
  String get dbEdit => 'Ubah';

  @override
  String get dbInTrash => 'Dipindahkan ke tempat sampah.';

  @override
  String get dbNotes => 'Catatan';

  @override
  String dbSide(String side) => switch (side) {
    'White' => 'Putih',
    'Black' => 'Hitam',
    'Red' => 'Merah',
    'Attackers' => 'Penyerang',
    'Defenders' => 'Bertahan',
    'Geese' => 'Angsa',
    'Fox' => 'Rubah',
    'First' => 'Pemain pertama',
    'Second' => 'Pemain kedua',
    _ => side,
  };
}
