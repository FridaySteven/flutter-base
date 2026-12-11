// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get mediaImageUnavailable => 'Gambar tidak tersedia';

  @override
  String get mediaRetryImage => 'Coba muat gambar lagi';

  @override
  String get mediaEditAvatar => 'Ubah foto profil';

  @override
  String mediaImagePosition(int current, int total) {
    return 'Gambar $current dari $total';
  }

  @override
  String get mediaPreviousImage => 'Gambar sebelumnya';

  @override
  String get mediaNextImage => 'Gambar berikutnya';

  @override
  String get mediaChooseSource => 'Pilih sumber';

  @override
  String get mediaNothingToRecover =>
      'Tidak ada pilihan yang terhenti untuk dipulihkan.';

  @override
  String get mediaPickerUnavailable =>
      'Pemilihan media tidak tersedia di aplikasi atau platform ini.';

  @override
  String get mediaPermissionDenied =>
      'Akses ditolak. Izinkan akses kamera atau foto di pengaturan perangkat, lalu coba lagi.';

  @override
  String get mediaPickerBusy =>
      'Pemilihan lain masih terbuka. Selesaikan sebelum mencoba lagi.';

  @override
  String get mediaReadFailed =>
      'File tidak dapat dibaca atau detail medianya tidak dapat diperiksa. Pilih file lain.';

  @override
  String get mediaPreviewImage => 'Pratinjau gambar';

  @override
  String get mediaRemoveFile => 'Hapus file';

  @override
  String get mediaChooseFiles => 'Pilih file';

  @override
  String get mediaReplaceSelection => 'Ganti pilihan';

  @override
  String get mediaRecoverSelection => 'Pulihkan pilihan yang terhenti';

  @override
  String mediaTooManyFiles(int count) {
    return 'Pilih maksimal $count file.';
  }

  @override
  String get mediaInvalidType =>
      'Jenis file ini tidak diizinkan. Pilih format yang didukung.';

  @override
  String mediaFileTooLarge(String size) {
    return 'Ukuran setiap file harus $size atau lebih kecil.';
  }

  @override
  String get mediaInvalidDimensions =>
      'Dimensi gambar tidak memenuhi persyaratan kolom ini.';

  @override
  String mediaInvalidAspectRatio(String ratio) {
    return 'Pilih gambar dengan rasio lebar terhadap tinggi $ratio.';
  }

  @override
  String mediaVideoTooLong(int seconds) {
    return 'Pilih video dengan durasi maksimal $seconds detik.';
  }

  @override
  String get mediaTakePhoto => 'Ambil foto';

  @override
  String get mediaRecordVideo => 'Rekam video';

  @override
  String get mediaGalleryImages => 'Pilih gambar dari galeri';

  @override
  String get mediaGalleryVideos => 'Pilih video dari galeri';

  @override
  String get mediaGalleryMixed => 'Pilih gambar dan video';

  @override
  String get mediaBrowseFiles => 'Jelajahi file';

  @override
  String get appSelectionSearch => 'Cari pilihan';

  @override
  String get appSelectionNoResults => 'Tidak ada pilihan yang cocok.';

  @override
  String get appSelectionDone => 'Selesai';

  @override
  String get appDiscardChangesTitle => 'Buang perubahan?';

  @override
  String get appDiscardChangesMessage =>
      'Perubahan yang belum disimpan akan hilang.';

  @override
  String get appDiscardChangesConfirm => 'Buang perubahan';

  @override
  String get appDiscardChangesKeepEditing => 'Lanjutkan mengedit';

  @override
  String get appSkeletonLoading => 'Memuat konten';

  @override
  String appCountBadge(int count) {
    return '$count item';
  }

  @override
  String get galleryForms => 'Formulir';

  @override
  String get galleryMedia => 'Media';

  @override
  String get galleryDisplay => 'Tampilan';

  @override
  String get galleryExamples => 'Contoh alur';

  @override
  String get galleryPreviewControls => 'Kontrol pratinjau';

  @override
  String get galleryPreviewLanguage => 'Bahasa';

  @override
  String get galleryPreviewDevice => 'Default perangkat';

  @override
  String get galleryPreviewTextSize => 'Ukuran teks';

  @override
  String get galleryPreviewWidth => 'Lebar';

  @override
  String get galleryPreviewReduceMotion => 'Kurangi animasi pratinjau';

  @override
  String get galleryFormsDescription =>
      'Coba validasi, aksi keyboard, format, dan status pengeditan. Kolom pilihan ikut dalam formulir yang sama.';

  @override
  String get demoName => 'Nama';

  @override
  String get demoEmail => 'Email';

  @override
  String get demoRequired => 'Kolom ini wajib diisi.';

  @override
  String get demoQuantity => 'Jumlah';

  @override
  String get demoDigitsHint => 'Hanya angka, maksimal 4 karakter.';

  @override
  String get demoAbout => 'Tentang Anda';

  @override
  String get demoReadOnly => 'Hanya baca';

  @override
  String get demoSelection => 'Kolom pilihan & tanggal';

  @override
  String get demoCountry => 'Negara';

  @override
  String get demoInterests => 'Minat';

  @override
  String get demoDate => 'Tanggal';

  @override
  String get demoTime => 'Waktu';

  @override
  String get demoSegmented => 'Pilihan segmen';

  @override
  String get demoCompact => 'Ringkas';

  @override
  String get demoComfortable => 'Nyaman';

  @override
  String get demoValidate => 'Validasi formulir';

  @override
  String get demoReset => 'Atur ulang';

  @override
  String get demoFormValid => 'Formulir sudah valid.';

  @override
  String get demoMalaysia => 'Malaysia';

  @override
  String get demoIndonesia => 'Indonesia';

  @override
  String get demoSingapore => 'Singapura';

  @override
  String get demoDesign => 'Desain';

  @override
  String get demoTechnology => 'Teknologi';

  @override
  String get demoTravel => 'Perjalanan';

  @override
  String get demoDisplayComponents => 'Baris, label & lencana';

  @override
  String get demoAccount => 'Akun';

  @override
  String get demoAccountHint =>
      'Komponen tampilan yang dapat digunakan kembali';

  @override
  String get demoNotifications => 'Notifikasi';

  @override
  String get demoNotificationHint =>
      'Lencana jumlah dengan label aksesibilitas';

  @override
  String get demoDraft => 'Draf';

  @override
  String get demoActive => 'Aktif';

  @override
  String get demoPending => 'Menunggu';

  @override
  String get demoFailed => 'Gagal';

  @override
  String get demoInitialLoading => 'Pemuatan awal';

  @override
  String get demoInitialLoadingHint =>
      'Placeholder statis untuk profil, daftar, dan kartu. Status daftar yang ada menangani kondisi kosong, offline, dan coba lagi.';

  @override
  String get demoConfirmations => 'Dialog konfirmasi';

  @override
  String get demoDelete => 'Hapus';

  @override
  String get demoDeleteTitle => 'Hapus item ini?';

  @override
  String get demoDeleteMessage =>
      'Contoh ini hanya menampilkan konfirmasi. Tidak ada data yang dihapus.';

  @override
  String get demoDeleteConfirmed => 'Aksi hapus dikonfirmasi dalam demo.';

  @override
  String get demoUnsavedChanges => 'Perubahan belum disimpan';

  @override
  String get demoDiscardConfirmed =>
      'Aksi buang perubahan dikonfirmasi dalam demo.';

  @override
  String get demoEditProfile => 'Edit profil';

  @override
  String get demoProfileDescription =>
      'Formulir lengkap dengan pilihan avatar, validasi, status penyimpanan, coba lagi, dan konfirmasi perubahan belum disimpan.';

  @override
  String get demoProfileLocalOnly =>
      'Hanya demo. Perubahan tetap di layar ini; file tidak diunggah dan tidak ada data yang disimpan ke akun.';

  @override
  String get demoOpenProfile => 'Buka demo profil';

  @override
  String get demoChangeAvatar => 'Ubah avatar';

  @override
  String get demoAvatar => 'Avatar';

  @override
  String get demoAvatarHint =>
      'Satu gambar, maksimal 5 MiB. Pratinjau lingkaran tidak memotong file asli.';

  @override
  String get demoEmailInUse => 'Email ini sudah digunakan. Coba email lain.';

  @override
  String get demoNextSave => 'Respons penyimpanan berikutnya';

  @override
  String get demoNextSaveHint =>
      'Pilih respons simulasi. Setelah satu percobaan, respons kembali berhasil agar Anda dapat mencoba lagi.';

  @override
  String get demoSaveSuccess => 'Berhasil';

  @override
  String get demoSaveFailure => 'Kesalahan server';

  @override
  String get demoSaveEmailError => 'Kesalahan kolom email';

  @override
  String get demoNoUnsavedChanges => 'Tidak ada perubahan belum disimpan';

  @override
  String get demoCorrectEmail => 'Perbaiki kolom email lalu simpan lagi.';

  @override
  String get demoSave => 'Simpan perubahan';

  @override
  String get demoRetrySave => 'Coba simpan lagi';

  @override
  String get demoProfileSaved => 'Profil disimpan untuk sesi demo ini.';

  @override
  String get demoAvatarDescription =>
      'Inisial, ikon cadangan, beragam ukuran, dan gambar lokal yang dipilih.';

  @override
  String get demoMediaAttachments => 'Gambar & video';

  @override
  String get demoMediaAttachmentsHint =>
      'Maksimal 3 item, masing-masing 25 MiB. Gambar: hingga 4096 × 4096 piksel. Video: hingga 30 detik. Ketuk pratinjau gambar untuk memperbesar.';

  @override
  String get demoDocuments => 'Dokumen';

  @override
  String get demoDocumentsHint =>
      'File PDF atau teks, maksimal 3 item dan 10 MiB per file.';

  @override
  String get demoNetworkImage => 'Gambar jaringan & penampil';

  @override
  String get demoNetworkImageHint =>
      'Masukkan URL gambar HTTPS untuk mencoba pemuatan dan zoom layar penuh. Gambar yang gagal dimuat akan dicoba ulang secara otomatis dan saat koneksi pulih. Permintaan dimulai saat Anda memilih Muat gambar.';

  @override
  String get demoImageUrl => 'URL gambar';

  @override
  String get demoImageUrlError => 'Masukkan URL HTTPS yang valid.';

  @override
  String get demoLoadImage => 'Muat gambar';

  @override
  String get demoOpenViewer => 'Buka penampil gambar';

  @override
  String get internetCheckingMessage => 'Memeriksa koneksi internet...';

  @override
  String get internetOfflineMessage =>
      'Tidak ada koneksi internet. Periksa Wi-Fi atau data seluler Anda.';

  @override
  String get internetReconnectedMessage => 'Koneksi pulih.';

  @override
  String get forceUpdateTitle => 'Pembaruan diperlukan';

  @override
  String get forceUpdateMessage =>
      'Versi aplikasi ini tidak lagi didukung. Perbarui sekarang untuk melanjutkan.';

  @override
  String get forceUpdateAction => 'Perbarui sekarang';

  @override
  String get forceUpdateOpenStoreFailed =>
      'Kami tidak dapat membuka tautan toko aplikasi. Silakan coba lagi.';

  @override
  String get appUpdateOptionalTitle => 'Pembaruan tersedia';

  @override
  String get appUpdateOptionalMessage =>
      'Versi aplikasi ini yang lebih baru tersedia. Perbarui untuk mendapatkan penyempurnaan terbaru.';

  @override
  String appUpdateVersionSummary(String localVersion, String storeVersion) {
    return 'Terpasang $localVersion · Tersedia $storeVersion';
  }

  @override
  String get appUpdateDontShowAgain => 'Jangan tampilkan pembaruan ini lagi';

  @override
  String get appUpdateMaybeLater => 'Nanti saja';

  @override
  String get relativeTimeNow => 'baru saja';

  @override
  String relativeTimeMinutes(int count) {
    return '$count mnt';
  }

  @override
  String relativeTimeHours(int count) {
    return '$count jam';
  }

  @override
  String relativeTimeDays(int count) {
    return '$count hari';
  }

  @override
  String relativeTimeWeeks(int count) {
    return '$count mgg';
  }

  @override
  String relativeTimeMonths(int count) {
    return '$count bln';
  }

  @override
  String relativeTimeYears(int count) {
    return '$count thn';
  }

  @override
  String get errorUnexpectedMessage => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get errorNetworkConnectionMessage =>
      'Tidak ada koneksi internet. Periksa Wi-Fi atau data seluler Anda dan coba lagi.';

  @override
  String get errorRequestCancelledMessage => 'Permintaan dibatalkan.';

  @override
  String get errorUnexpectedNetworkMessage =>
      'Tidak dapat terhubung. Silakan coba lagi.';

  @override
  String get errorServerMessage =>
      'Server sementara tidak tersedia. Silakan coba lagi.';

  @override
  String get errorUnauthorizedMessage =>
      'Sesi Anda telah berakhir. Silakan masuk lagi.';

  @override
  String get errorValidationMessage =>
      'Periksa kembali informasi Anda dan coba lagi.';

  @override
  String get baseWelcome => 'Selamat datang';

  @override
  String get baseWelcomeMessage =>
      'Sesuaikan aplikasi ini untuk Anda. Pengaturan bahasa, tampilan, dan koneksi siap digunakan.';

  @override
  String get baseSettings => 'Pengaturan';

  @override
  String get baseLanguage => 'Bahasa';

  @override
  String get baseAppearance => 'Tampilan';

  @override
  String get baseThemeSystem => 'Ikuti pengaturan perangkat';

  @override
  String get baseThemeLight => 'Terang';

  @override
  String get baseThemeDark => 'Gelap';

  @override
  String get baseConnectionTitle => 'Koneksi internet';

  @override
  String get baseConnectionOnline => 'Terhubung';

  @override
  String get baseCheckConnection => 'Periksa koneksi';

  @override
  String get baseSaveFailed =>
      'Preferensi tidak dapat disimpan. Silakan coba lagi.';

  @override
  String get baseUpdates => 'Pembaruan aplikasi';

  @override
  String get baseUpdatesEnabled => 'Pemeriksaan pembaruan otomatis aktif.';

  @override
  String get baseUpdatesDisabled => 'Pemeriksaan pembaruan otomatis nonaktif.';

  @override
  String get appTextFieldShowPassword => 'Tampilkan kata sandi';

  @override
  String get appTextFieldHidePassword => 'Sembunyikan kata sandi';

  @override
  String get appExitPromptMessage => 'Tekan kembali sekali lagi untuk keluar.';

  @override
  String get settingsSwipeBackTitle => 'Geser kembali interaktif';

  @override
  String get settingsSwipeBackDescription =>
      'Halaman mengikuti gerakan jari saat Anda menggeser untuk kembali. Nonaktifkan untuk transisi yang lebih sederhana.';

  @override
  String get appPullToRefresh => 'Tarik untuk menyegarkan';

  @override
  String get appReleaseToRefresh => 'Lepaskan untuk menyegarkan';

  @override
  String get galleryTitle => 'Galeri komponen';

  @override
  String get galleryDescription =>
      'Jelajahi komponen bersama dan coba varian yang tersedia. Gunakan tombol tema untuk melihat tampilan terang dan gelap.';

  @override
  String get galleryButtons => 'Tombol';

  @override
  String get galleryInputs => 'Input & pilihan';

  @override
  String get galleryFeedback => 'Umpan balik';

  @override
  String get galleryScrolling => 'Daftar & penyegaran';

  @override
  String get galleryMotion => 'Animasi & navigasi';

  @override
  String get galleryFoundations => 'Token desain';

  @override
  String get galleryActionComplete => 'Tindakan contoh selesai.';

  @override
  String get galleryCompactNote =>
      'Konstruktor compact saat ini menggunakan gaya isi dan tinggi minimum 48 dp yang sama dengan primary.';

  @override
  String get galleryDefault => 'Standar';

  @override
  String get galleryWithIcon => 'Dengan ikon';

  @override
  String get galleryWidgetIcon => 'Ikon widget';

  @override
  String get galleryDisabled => 'Nonaktif';

  @override
  String get galleryLoading => 'Memuat';

  @override
  String get gallerySizing => 'Ukuran & bentuk';

  @override
  String get galleryFullWidth => 'Lebar penuh';

  @override
  String get galleryCustomSize => 'Tinggi · membulat';

  @override
  String get galleryNameHint => 'Masukkan nama';

  @override
  String get galleryDecoratedField => 'Ikon awal, prefiks & ikon akhir';

  @override
  String get galleryEmailField => 'Keyboard email & isi otomatis';

  @override
  String get galleryEmailHint => 'Alamat email';

  @override
  String get galleryValidation => 'Kesalahan validasi';

  @override
  String get galleryValidationMessage => 'Masukkan alamat email yang valid.';

  @override
  String get gallerySearchHint => 'Cari komponen';

  @override
  String get galleryPasswordHint => 'Kata sandi';

  @override
  String get gallerySelected => 'Dipilih / aktif';

  @override
  String get galleryUnselected => 'Tidak dipilih / mati';

  @override
  String get gallerySwitchHint =>
      'Ketuk atau geser sakelar yang aktif. Sakelar nonaktif tetap terlihat sama tetapi tidak merespons.';

  @override
  String get galleryTypographyNote =>
      'Gaya teks yang ditentukan tema dasar, menggunakan Geist dengan Noto Sans SC sebagai cadangan.';

  @override
  String get galleryTypeSample => 'Buat sesuatu yang berguna';

  @override
  String get gallerySizeTokensNote =>
      'Konstanta ukuran yang tersedia. Ini adalah token desain; bukan berarti komponen avatar atau varian tombol kecil sudah tersedia.';

  @override
  String get galleryResponsiveNote =>
      'Simulasikan lebar viewport untuk melihat breakpoint dan skala pada tinggi 900 dp. Lebar tata letak galeri tetap sama.';

  @override
  String get galleryMaxWidthNote =>
      'Konten terpusat dengan batas lebar. Contoh ini memakai 240 dp; komponen bersama menggunakan 720 dp secara default.';

  @override
  String get galleryFeedbackToasts => 'Toast';

  @override
  String get galleryFeedbackToastsDescription =>
      'AppToastContent dalam delapan kombinasi tampilan. Coba AppToast.show melalui messenger halaman atau AppToast.showOverlay di atas halaman. Pesan yang sama tidak diulang selama dua detik.';

  @override
  String get galleryFeedbackSheets => 'Panel bawah';

  @override
  String get galleryFeedbackSheetsDescription =>
      'Buka AppPrimaryBottomSheet asli dengan tepi bawaan, sudut membulat, konten yang dapat digulir, warna dan padding khusus, atau penutupan melalui tombol.';

  @override
  String get galleryFeedbackDialogs => 'Dialog';

  @override
  String get galleryFeedbackDialogsDescription =>
      'Dialog aplikasi khusus dengan gaya netral, berhasil, peringatan, dan tindakan destruktif. Coba konfirmasi, perubahan belum disimpan, dan pemberitahuan dengan satu tombol.';

  @override
  String get galleryFeedbackOpenDialog => 'Buka dialog';

  @override
  String get galleryDialogNeutral => 'Netral · konfirmasi perubahan';

  @override
  String get galleryDialogSuccess => 'Berhasil · tindakan selesai';

  @override
  String get galleryDialogWarning => 'Peringatan · ganti file';

  @override
  String get galleryDialogDestructive => 'Destruktif · hapus item';

  @override
  String get galleryDialogAcknowledgment => 'Satu tombol · ikon khusus';

  @override
  String get galleryDialogNeutralTitle => 'Terapkan perubahan ini?';

  @override
  String get galleryDialogNeutralMessage => 'Preferensi Anda akan diperbarui.';

  @override
  String get galleryDialogApply => 'Terapkan';

  @override
  String get galleryDialogSuccessMessage =>
      'Tindakan simpan telah selesai dalam contoh ini.';

  @override
  String get galleryDialogWarningTitle => 'Ganti file ini?';

  @override
  String get galleryDialogWarningMessage =>
      'File saat ini akan diganti dengan pilihan baru Anda.';

  @override
  String get galleryDialogReplace => 'Ganti';

  @override
  String get galleryDialogContinue => 'Lanjutkan';

  @override
  String get galleryDialogGotIt => 'Mengerti';

  @override
  String get galleryFeedbackOpenSheet => 'Buka pratinjau';

  @override
  String get galleryFeedbackSheetDefault => 'Bawaan · tepi atas persegi';

  @override
  String get galleryFeedbackSheetRounded => 'Sudut atas membulat';

  @override
  String get galleryFeedbackSheetScrolling =>
      'Konten dapat digulir · panel lebih tinggi';

  @override
  String get galleryFeedbackSheetCustom =>
      'Warna permukaan khusus · padding luas';

  @override
  String get galleryFeedbackSheetExplicit => 'Hanya tombol tutup';

  @override
  String get galleryFeedbackSheetExplicitDescription =>
      'Ketukan di luar, usapan, dan navigasi kembali dinonaktifkan dalam contoh ini. Gunakan tombol tutup di bawah.';

  @override
  String get galleryFeedbackSheetDismissDescription =>
      'Tutup dengan mengetuk di luar, mengusap ke bawah, kembali, atau menggunakan tombol tutup.';

  @override
  String get galleryFeedbackSheetItem => 'Item contoh';

  @override
  String get galleryFeedbackClosePreview => 'Tutup pratinjau';

  @override
  String get galleryFeedbackUpdates => 'Permintaan pembaruan aplikasi';

  @override
  String get galleryFeedbackUpdatesDescription =>
      'Pratinjau kedua mode pembaruan dengan versi contoh. Perbarui menampilkan status memuat singkat dan menyimulasikan respons toko. Pembaruan berhasil menutup pratinjau. Toko tidak dibuka dan preferensi tidak disimpan.';

  @override
  String get galleryFeedbackUpdateSimulateError =>
      'Simulasikan kesalahan pada percobaan pertama';

  @override
  String get galleryFeedbackUpdateErrorHint =>
      'Ketukan Perbarui pertama menampilkan toast kesalahan. Ketuk Perbarui lagi untuk berhasil dan menutup pratinjau, termasuk mode wajib.';

  @override
  String get galleryFeedbackUpdateSuccessHint =>
      'Ketuk Perbarui untuk melihat status memuat, lalu menutup pratinjau dengan berhasil. Mode wajib juga ditutup melalui Perbarui.';

  @override
  String get galleryFeedbackUpdateOptional =>
      'Opsional · nanti dan kotak pengingat';

  @override
  String get galleryFeedbackUpdateForced => 'Wajib · hanya tindakan pembaruan';

  @override
  String get galleryFeedbackToastSuccess => 'Berhasil';

  @override
  String get galleryFeedbackToastError => 'Kesalahan';

  @override
  String get galleryFeedbackToastSuccessMessage => 'Perubahan disimpan';

  @override
  String get galleryFeedbackToastErrorMessage =>
      'Perubahan tidak dapat disimpan';

  @override
  String get galleryFeedbackToastDetail => 'Deskripsi pendukung singkat.';

  @override
  String get galleryFeedbackToastDescription => 'Dengan deskripsi';

  @override
  String get galleryFeedbackToastClose => 'Dengan tindakan tutup';

  @override
  String get galleryFeedbackToastPlain => 'Hanya pesan';

  @override
  String get galleryFeedbackRestoreToast => 'Pulihkan pratinjau langsung';

  @override
  String get galleryFeedbackShowToast => 'Tampilkan di halaman';

  @override
  String get galleryFeedbackShowOverlay => 'Tampilkan overlay';

  @override
  String get galleryFeedbackConnectivity => 'Banner koneksi';

  @override
  String get galleryFeedbackConnectivityDescription =>
      'Pilih salah satu dari lima status koneksi. Pratinjau ini memiliki status sendiri dan tidak mengubah atau memeriksa koneksi perangkat.';

  @override
  String get galleryFeedbackChecking => 'Memeriksa';

  @override
  String get galleryFeedbackOnline => 'Online';

  @override
  String get galleryFeedbackOffline => 'Offline';

  @override
  String get galleryFeedbackServerUnavailable => 'Server tidak tersedia';

  @override
  String get galleryFeedbackConnectionFailed => 'Koneksi gagal';

  @override
  String get galleryFeedbackBannerEnabled => 'Aktifkan gate banner';

  @override
  String get galleryFeedbackSampleContent => 'Konten halaman tetap tersedia.';

  @override
  String get galleryFeedbackConnectivityHint =>
      'Status memeriksa dan online tidak menampilkan banner. Koneksi pertama tidak menampilkan toast. Setelah online, pilih status tidak tersedia lalu online lagi untuk melihat toast pemulihan. Menonaktifkan gate menyembunyikan banner.';

  @override
  String get galleryMotionTitle => 'Tampilkan animasi · AppAnimatedReveal';

  @override
  String get galleryMotionDescription =>
      'Bandingkan arah dan animasi awal. Konten tetap terpasang hingga animasi keluar selesai.';

  @override
  String get galleryMotionVisible => 'Tampilkan konten';

  @override
  String get galleryMotionReduced => 'Pratinjau gerakan dikurangi';

  @override
  String get galleryMotionReplay => 'Ulangi tampilan awal';

  @override
  String get galleryMotionTop => 'Rata atas · animasi awal';

  @override
  String get galleryMotionBottom => 'Rata bawah · animasi awal';

  @override
  String get galleryMotionNoInitial => 'Rata atas · tanpa animasi awal';

  @override
  String get galleryMotionContent =>
      'Konten ini mengembang, memudar, dan bergeser ke tempatnya.';

  @override
  String get galleryNavigationTitle => 'Navigasi & perilaku kembali';

  @override
  String get galleryNavigationDescription =>
      'Coba AppTabShell, AppShellTabScope, dan AppShellTabActions dengan status tab dan tumpukan detail yang terpisah.';

  @override
  String get galleryNavigationOpen => 'Buka demo navigasi tab';

  @override
  String get galleryNavigationGestures =>
      'SwipeBackSettings · SwipeBackGestureRegion';

  @override
  String get galleryNavigationGesturesDescription =>
      'Demo mengganti usap-kembali standar dan interaktif secara lokal. Halaman detail menampilkan area gestur aktif, diblokir, dan diprioritaskan. SwipeBackHitTest menentukan kelayakan sentuhan; perilaku gestur memerlukan Android atau iOS.';

  @override
  String get galleryNavigationInteractivePush =>
      'InteractiveSlidePushSession · InteractiveSlidePushRoute';

  @override
  String get galleryNavigationInteractivePushDescription =>
      'Helper ini mendukung navigasi halaman bertipe yang mengikuti tarikan, lalu dilanjutkan atau dibatalkan. Keduanya tidak memiliki tampilan mandiri; demo ini memakai navigasi bertipe biasa.';

  @override
  String get galleryNavigationStatusBar =>
      'AppStatusBarScrollToTop · AppScrollToTopBoundary';

  @override
  String get galleryNavigationStatusBarDescription =>
      'Aplikasi sudah menangani ketukan bilah status secara terpusat. Di iOS, ketuk bilah status saat halaman tergulir untuk kembali ke atas. Batas menonaktifkannya sementara saat transisi tab. Verifikasi memerlukan gestur perangkat.';

  @override
  String get galleryNavigationDoubleBack => 'AppDoubleBackExitScope';

  @override
  String get galleryNavigationDoubleBackDescription =>
      'Tekan Kembali dua kali dalam dua detik. Pratinjau Android terpisah ini memakai penangan keluar simulasi, sehingga permintaan kedua hanya mencatat kejadian dan aplikasi tetap terbuka.';

  @override
  String get galleryNavigationDoubleBackNative =>
      'Cakupan Android ini dinonaktifkan di web. Gunakan aplikasi native untuk mencobanya.';

  @override
  String get galleryNavigationBackReady =>
      'Siap menerima permintaan Kembali pertama.';

  @override
  String get galleryNavigationBackFirst =>
      'Kembali pertama diterima. Tekan lagi dalam dua detik.';

  @override
  String get galleryNavigationBackSecond =>
      'Kembali kedua diterima. Keluar disimulasikan; aplikasi tetap terbuka.';

  @override
  String get galleryNavigationSendBack => 'Kirim Kembali';

  @override
  String get galleryNavigationInteractive => 'Usap kembali interaktif';

  @override
  String get galleryNavigationLocalSetting => 'Hanya mengubah demo ini.';

  @override
  String get galleryNavigationFirstTab => 'Tab beranda';

  @override
  String get galleryNavigationSecondTab => 'Tab tersimpan';

  @override
  String get galleryNavigationTabDescription =>
      'Ubah penghitung, pindah tab, lalu kembali untuk melihat status tersimpan. Pilih ulang tab aktif untuk menjalankan aksi pemilihan ulang. Dari halaman detail, memilih ulang tab akan kembali ke halaman awalnya.';

  @override
  String get galleryNavigationRetainedCount => 'Penghitung tersimpan';

  @override
  String get galleryNavigationIncrement => 'Tambah penghitung';

  @override
  String get galleryNavigationReselectionCount => 'Kejadian pemilihan ulang';

  @override
  String get galleryNavigationOpenDetail => 'Buka halaman detail';

  @override
  String get galleryNavigationDetail => 'Halaman detail';

  @override
  String get galleryNavigationDetailDescription =>
      'Gunakan Kembali atau pilih ulang tab bawah saat ini. Di Android dan iOS, bandingkan area usap saat mode interaktif aktif.';

  @override
  String get galleryNavigationRegionEnabled => 'Area gestur · aktif';

  @override
  String get galleryNavigationSwipeHere => 'Mulai usap kembali di sini.';

  @override
  String get galleryNavigationRegionDisabled => 'Area gestur · nonaktif';

  @override
  String get galleryNavigationRegionDisabledDescription =>
      'Menyeret penggeser tetap dikendalikan oleh kontrol ini.';

  @override
  String get galleryNavigationRegionClaimed =>
      'Area gestur · prioritaskan penutupan';

  @override
  String get galleryNavigationRegionClaimedDescription =>
      'Gestur tutup satu jari dapat diprioritaskan atas pengenal skala ini. Gestur dua jari tetap ditangani anak.';

  @override
  String get galleryNavigationReturn => 'Kembali ke tab';

  @override
  String get galleryScrollStatuses => 'Status daftar';

  @override
  String get galleryScrollStatusesDescription =>
      'Semua status daftar, dengan jarak ringkas, tindakan pemulihan, dan ikon khusus.';

  @override
  String get galleryScrollCompact => 'Jarak ringkas';

  @override
  String get galleryScrollEmpty => 'Belum ada apa pun';

  @override
  String get galleryScrollOffline => 'Anda sedang offline';

  @override
  String get galleryScrollError => 'Tidak dapat memuat daftar';

  @override
  String get galleryScrollLoading => 'Memuat';

  @override
  String get galleryScrollEnd => 'Sudah semua';

  @override
  String get galleryScrollStatusMessage =>
      'Ini pratinjau. Ketuk Coba lagi untuk melihat status pemuatan tombol.';

  @override
  String get galleryScrollRetry => 'Coba lagi';

  @override
  String get galleryScrollCustomStatus =>
      'Ikon khusus · tanpa pesan atau tindakan';

  @override
  String get galleryScrollSavedEmpty => 'Belum ada item tersimpan';

  @override
  String get galleryScrollRefreshStates => 'Indikator penyegaran';

  @override
  String get galleryScrollRefreshStatesDescription =>
      'Bandingkan progres tarikan dan pemuatan tab. Demo interaktif di bawah menunjukkan gestur lengkap.';

  @override
  String get galleryScrollIdle => 'Diam · progres 0';

  @override
  String get galleryScrollDragging => 'Menarik · progres 0,55';

  @override
  String get galleryScrollArmed => 'Siap dilepas · progres 1';

  @override
  String get galleryScrollRefreshing =>
      'Menyegarkan · indikator viewport eksternal';

  @override
  String get galleryScrollAnimateTab => 'Tampilkan pemuatan tab';

  @override
  String get galleryScrollTabLatest => 'Terbaru';

  @override
  String get galleryScrollTabSaved => 'Tersimpan';

  @override
  String get galleryScrollDemos => 'Demo gulir interaktif';

  @override
  String get galleryScrollDemosDescription =>
      'Buka demo layar penuh untuk mencoba penyegaran, paginasi, tab tersimpan, dan gulir ke atas dengan data contoh lokal.';

  @override
  String get galleryScrollNestedDemo => 'Tab bersarang dan pemilihan ulang';

  @override
  String get galleryScrollDemoInstructions =>
      'Tarik ke bawah dari atas untuk menyegarkan. Gulir ke bawah untuk memuat lebih banyak, hingga 36 item. Tombol di toolbar memulai penyegaran eksternal.';

  @override
  String get galleryScrollRefreshCount => 'Penyegaran selesai';

  @override
  String get galleryScrollOptions => 'Opsi demo';

  @override
  String get galleryScrollShowIndicator => 'Tampilkan indikator penyegaran';

  @override
  String get galleryScrollShowExternal =>
      'Tampilkan penyegaran yang dipicu dari luar';

  @override
  String get galleryScrollShowPullOverlay =>
      'Tampilkan lapisan progres tarikan';

  @override
  String get galleryScrollStatusBar =>
      'Izinkan ketuk bilah status iOS untuk ke atas';

  @override
  String get galleryScrollStatusBarHint =>
      'Di perangkat iOS, ketuk bilah status setelah menggulir ke bawah untuk kembali ke atas.';

  @override
  String get galleryScrollItem => 'Item contoh';

  @override
  String get galleryScrollLocalData => 'Data contoh lokal';

  @override
  String get galleryScrollLoadMore => 'Muat lebih banyak';

  @override
  String get galleryScrollRefreshNow => 'Segarkan sekarang';

  @override
  String get galleryScrollNestedInstructions =>
      'Beralih tab untuk mempertahankan posisi setiap daftar. Pilih ulang akan mengembalikan daftar aktif ke atas; ketuk lagi di atas untuk menyegarkan. Penyegaran berulang memakai jeda bersama.';

  @override
  String get galleryScrollSwipeBack => 'Izinkan geser kembali dari tab pertama';

  @override
  String get galleryScrollReselect => 'Pilih ulang tab saat ini';

  @override
  String get galleryScrollHorizontalInstructions =>
      'Geser menuju akhir kartu untuk memuat lebih banyak. Tombol penyegaran di toolbar mengatur ulang daftar lokal. Paginasi mengikuti sumbu horizontal.';

  @override
  String get galleryScrollFloatHeader => 'Buat header bersarang mengambang';
}
