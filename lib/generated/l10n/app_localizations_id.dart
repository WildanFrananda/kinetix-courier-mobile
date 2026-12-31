// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Kinetix Courier';

  @override
  String get commonBack => 'Kembali';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonClear => 'Hapus';

  @override
  String get commonContinue => 'Lanjutkan';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonTryAgain => 'Coba lagi';

  @override
  String get commonShowPassword => 'Tampilkan kata sandi';

  @override
  String get commonHidePassword => 'Sembunyikan kata sandi';

  @override
  String get commonPullToRefresh => 'Tarik untuk memuat ulang';

  @override
  String get commonReleaseToRefresh => 'Lepas untuk memuat ulang';

  @override
  String get commonRefreshing => 'Memuat ulang…';

  @override
  String get configErrorTitle => 'Aplikasi ini tidak dapat dijalankan';

  @override
  String get configErrorBody =>
      'Aplikasi dibangun tanpa konfigurasi yang dibutuhkan untuk menghubungi Kinetix edge dan membuktikan keasliannya, sehingga tidak dijalankan.';

  @override
  String get splashLoadingSemantics => 'Memulai Kinetix Courier';

  @override
  String get updateRequiredTitle => 'Perlu Pembaruan';

  @override
  String get updateRequiredHeading => 'Perbarui aplikasi';

  @override
  String updateRequiredBodyVersion(String minimumVersion) {
    return 'Kinetix Courier versi $minimumVersion atau lebih baru diperlukan. Pasang versi terbaru dari Google Play atau App Store, lalu buka kembali.';
  }

  @override
  String get updateRequiredBodyGeneric =>
      'Kinetix tidak lagi menerima versi Kinetix Courier ini. Pasang versi terbaru dari Google Play atau App Store, lalu buka kembali.';

  @override
  String get updateRequiredOpenStore => 'Buka toko aplikasi';

  @override
  String get loginTitle => 'Masuk Kurir';

  @override
  String get loginSubtitle =>
      'Masuk untuk terhubung ke pengiriman dan menerima tugas.';

  @override
  String get loginTwoFactorPrompt =>
      'Masukkan kode enam digit dari aplikasi autentikator Anda.';

  @override
  String get loginAuthCodeLabel => 'Kode autentikasi';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Kata sandi';

  @override
  String get loginSubmitVerify => 'Verifikasi';

  @override
  String get loginSubmitLogIn => 'Masuk';

  @override
  String get loginLoadingVerify => 'Memverifikasi kode';

  @override
  String get loginLoadingSignIn => 'Sedang masuk';

  @override
  String get loginSignInAgain => 'Masuk ulang';

  @override
  String get loginGoToRegister => 'Belum punya akun? Daftar';

  @override
  String get loginSwitchLanguageTooltip => 'Ganti bahasa';

  @override
  String loginCodeExpiresIn(String time) {
    return 'Kode berlaku $time';
  }

  @override
  String get registerTitle => 'Daftar Kurir';

  @override
  String get registerHeading => 'Pendaftaran Akun Kurir';

  @override
  String get registerSectionAccount => 'Detail akun';

  @override
  String get registerSectionVehicle => 'Detail kendaraan';

  @override
  String get registerVehiclePresetsLabel => 'Preset cepat kendaraan';

  @override
  String get registerPresetMotorcycle => 'Motor · 20 kg';

  @override
  String get registerPresetCar => 'Mobil · 150 kg';

  @override
  String get registerPresetVan => 'Van · 800 kg';

  @override
  String get registerPasswordRuleMin => 'Minimal 12 karakter';

  @override
  String get registerPasswordRuleMax => 'Maksimal 72 byte';

  @override
  String get registerPasswordRuleMet => 'terpenuhi';

  @override
  String get registerPasswordRuleUnmet => 'belum terpenuhi';

  @override
  String get registerFullNameLabel => 'Nama Lengkap';

  @override
  String get registerPhoneLabel => 'Nomor Telepon';

  @override
  String get registerPhoneHelper => '8 hingga 15 digit, opsional diawali +';

  @override
  String get registerPasswordHelper => 'Minimal 12 karakter, maksimal 72 byte';

  @override
  String get registerVehiclePlateLabel => 'Nomor Polisi (mis. B 1234 XYZ)';

  @override
  String get registerCapacityLabel => 'Kapasitas Kendaraan (kg)';

  @override
  String get registerCapacityHelper => '1 hingga 5000';

  @override
  String get registerSubmitButton => 'Kirim Pendaftaran';

  @override
  String get registerSubmittingSemantics => 'Mengirim pendaftaran';

  @override
  String get registerBackToLogin => 'Kembali ke Halaman Masuk';

  @override
  String get registerSubmittedSuccess =>
      'Pendaftaran diterima. Administrator akan menyetujui akun Anda.';

  @override
  String get pendingApprovalTitle => 'Menunggu Persetujuan';

  @override
  String get pendingApprovalHeading => 'Akun Anda menunggu persetujuan admin';

  @override
  String get pendingApprovalBody =>
      'Akun kurir ini belum disetujui untuk bertugas, atau persetujuannya dicabut. Anda dapat mulai bertugas setelah administrator menyetujuinya.';

  @override
  String get pendingApprovalStillWaiting => 'Masih menunggu persetujuan.';

  @override
  String get pendingApprovalCheckingSemantics => 'Memeriksa status persetujuan';

  @override
  String get pendingApprovalCheckAgain => 'Periksa lagi';

  @override
  String get turnstileDialogTitle => 'Verifikasi Keamanan';

  @override
  String get turnstileChallengeSemantics => 'Tantangan verifikasi keamanan';

  @override
  String get trackingTitle => 'Pelacakan';

  @override
  String get trackingMyCredentialTooltip => 'Kredensial saya';

  @override
  String get trackingSignOutTooltip => 'Keluar';

  @override
  String get trackingConnectingSemantics => 'Menghubungkan ke pengiriman';

  @override
  String get trackingOfflineBanner => 'Offline — menghubungkan ulang…';

  @override
  String trackingAvailabilityLabel(String availability) {
    return 'Ketersediaan: $availability';
  }

  @override
  String get trackingOnDutyTitle => 'Sedang bertugas';

  @override
  String get trackingOnDutySubtitleActive =>
      'Berbagi lokasi langsung untuk penugasan sekitar';

  @override
  String get trackingOnDutySubtitleInactive =>
      'Aktifkan untuk menerima tugas pengantaran';

  @override
  String get trackingLastPingEmpty => 'Lokasi terakhir: —';

  @override
  String trackingLastPingValue(String latitude, String longitude) {
    return 'Lokasi terakhir: $latitude, $longitude';
  }

  @override
  String get trackingOpenLocationSettings =>
      'Buka pengaturan untuk izin lokasi';

  @override
  String get trackingActiveDeliveriesHeading => 'Pengantaran aktif';

  @override
  String get trackingRecentDeliveriesHeading => 'Riwayat pengantaran';

  @override
  String get trackingRefreshDeliveriesTooltip => 'Muat ulang pengantaran';

  @override
  String get trackingLoadingDeliveriesSemantics => 'Memuat daftar pengantaran';

  @override
  String get trackingNoDeliveries => 'Belum ada pengantaran tercatat.';

  @override
  String get navDuty => 'Tugas';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navAccount => 'Akun';

  @override
  String trackingOfflineQueueBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titik GPS tersimpan offline · menyinkronkan otomatis',
    );
    return '$_temp0';
  }

  @override
  String get trackingShiftDeliveredLabel => 'Selesai';

  @override
  String get trackingShiftActiveLabel => 'Aktif';

  @override
  String get trackingShiftEarningsLabel => 'Total ongkir';

  @override
  String get trackingViewAllHistory => 'Lihat semua';

  @override
  String trackingDeliveredToast(String orderTitle) {
    return 'Pengantaran $orderTitle selesai!';
  }

  @override
  String get confirmSignOutTitle => 'Keluar dari akun?';

  @override
  String get confirmSignOutBody =>
      'Status bertugas Anda akan dinonaktifkan dan Anda tidak menerima tugas baru sampai masuk kembali.';

  @override
  String get confirmSignOutActiveWarning =>
      'Anda masih memiliki pengantaran aktif. Keluar hanya jika ingin berpindah perangkat.';

  @override
  String get confirmOffDutyTitle => 'Nonaktifkan status bertugas?';

  @override
  String get confirmOffDutyActiveBody =>
      'Anda masih membawa tugas pengantaran aktif. Menonaktifkan tugas akan menghentikan pembagian lokasi untuk penugasan baru.';

  @override
  String get confirmOffDutyAction => 'Nonaktifkan';

  @override
  String get confirmAbortProofTitle => 'Batalkan pembuatan bukti?';

  @override
  String get confirmAbortProofBody =>
      'Bukti zero-knowledge masih sedang dihitung. Keluar sekarang akan membatalkan proses ini.';

  @override
  String get confirmAbortProofAction => 'Keluar';

  @override
  String get historyFilterAll => 'Semua';

  @override
  String get historyFilterDelivered => 'Terkirim';

  @override
  String get historyFilterCancelled => 'Dibatalkan';

  @override
  String get historyLoadMore => 'Muat pengantaran lainnya';

  @override
  String get historyEmptyFiltered => 'Tidak ada pengantaran untuk filter ini.';

  @override
  String get accountTitle => 'Akun';

  @override
  String get accountSectionProfile => 'Profil kurir';

  @override
  String get accountSectionVehicle => 'Kendaraan armada';

  @override
  String get accountSectionPreferences => 'Preferensi aplikasi';

  @override
  String get accountSectionSystem => 'Sistem & keamanan';

  @override
  String get accountFieldEmail => 'Email';

  @override
  String get accountFieldTwoFactor => 'Autentikasi 2 faktor';

  @override
  String get accountTwoFactorEnabled => 'Aktif';

  @override
  String get accountTwoFactorDisabled => 'Belum aktif';

  @override
  String get accountFieldVehiclePlate => 'Nomor polisi';

  @override
  String get accountFieldCapacity => 'Kapasitas';

  @override
  String get accountFieldStanding => 'Status armada';

  @override
  String get accountStandingApproved => 'Terverifikasi';

  @override
  String get accountPreferenceTheme => 'Tampilan';

  @override
  String get accountThemeSystem => 'Sistem';

  @override
  String get accountThemeLight => 'Terang';

  @override
  String get accountThemeDark => 'Gelap';

  @override
  String get accountPreferenceLanguage => 'Bahasa';

  @override
  String get accountLanguageSystem => 'Otomatis';

  @override
  String get accountLanguageEn => 'EN';

  @override
  String get accountLanguageId => 'ID';

  @override
  String get accountCredentialTileTitle => 'Kredensial armada terverifikasi';

  @override
  String get accountCredentialTileSubtitle =>
      'Bagikan riwayat pengantaran secara privat dengan bukti zero-knowledge';

  @override
  String get accountPermissionsTileTitle => 'Pengaturan lokasi & aplikasi';

  @override
  String get accountPermissionsTileSubtitle =>
      'Atur izin lokasi latar belakang dan notifikasi';

  @override
  String get accountAppVersionLabel => 'Versi aplikasi';

  @override
  String get accountSignOutButton => 'Keluar';

  @override
  String get orderSlideToPickup => 'Geser untuk tandai diambil';

  @override
  String get orderSlideToDeliver => 'Geser untuk tandai terkirim';

  @override
  String get orderCopyTooltip => 'Salin';

  @override
  String get orderCopiedToast => 'Disalin ke papan klip';

  @override
  String get orderPodViewPhoto => 'Lihat foto';

  @override
  String get orderPodRetakePhoto => 'Ambil ulang';

  @override
  String get orderPodPreviewPhotoTitle => 'Foto paket';

  @override
  String get orderPodPhotoPreviewUnavailable =>
      'Foto tersimpan aman di server. Pratinjau belum tersedia.';

  @override
  String get orderFieldAssignedAt => 'Ditugaskan';

  @override
  String get orderFieldDeliveredAt => 'Terkirim';

  @override
  String get orderDeliveredReadOnlyBanner =>
      'Pengantaran selesai. Bukti pengantaran tersimpan di bawah.';

  @override
  String get orderSignatureArchivedSemantics =>
      'Tanda tangan penerima tersimpan';

  @override
  String get accountLanguageEnglishFull => 'Bahasa Inggris';

  @override
  String get accountLanguageIndonesianFull => 'Bahasa Indonesia';

  @override
  String get presentTorchOnTooltip => 'Nyalakan senter';

  @override
  String get presentTorchOffTooltip => 'Matikan senter';

  @override
  String orderJobTitleFallback(int orderId) {
    return 'Tugas #$orderId';
  }

  @override
  String get orderStatusPending => 'Menunggu';

  @override
  String get orderStatusAssigned => 'Ditugaskan';

  @override
  String get orderStatusPickedUp => 'Diambil';

  @override
  String get orderStatusDelivered => 'Terkirim';

  @override
  String get orderStatusCancelled => 'Dibatalkan';

  @override
  String get connectionStatusConnected => 'Terhubung';

  @override
  String get connectionStatusConnecting => 'Menghubungkan…';

  @override
  String get connectionStatusReconnecting => 'Menghubungkan ulang…';

  @override
  String get connectionStatusDisconnected => 'Terputus';

  @override
  String get availabilityOnline => 'Online';

  @override
  String get availabilityBusy => 'Sibuk';

  @override
  String get availabilityOffline => 'Offline';

  @override
  String get serviceTierInstant => 'Instan';

  @override
  String get serviceTierSameDay => 'Hari Sama';

  @override
  String get serviceTierRegular => 'Reguler';

  @override
  String get serviceTierCargo => 'Kargo';

  @override
  String get orderCancelledTitle => 'Pesanan dibatalkan';

  @override
  String get orderUnassignedTitle => 'Tugas ini telah dialihkan dari Anda';

  @override
  String get orderNoLongerActiveTitle =>
      'Tugas ini tidak lagi aktif untuk Anda';

  @override
  String get orderDetailsHeading => 'Detail pengantaran';

  @override
  String get orderStageDispatch => 'Penugasan';

  @override
  String get orderStageTransit => 'Perjalanan';

  @override
  String get orderStageComplete => 'Selesai';

  @override
  String orderStageCompletedSemantics(String stage) {
    return '$stage, selesai';
  }

  @override
  String orderStageCurrentSemantics(String stage) {
    return '$stage, tahap saat ini';
  }

  @override
  String orderStageUpcomingSemantics(String stage) {
    return '$stage, berikutnya';
  }

  @override
  String get orderPodDoneBadge => 'Siap';

  @override
  String get orderPodRequiredBadge => 'Wajib';

  @override
  String orderPodProgressCount(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String get orderPodTapToRetake => 'Ketuk untuk ambil ulang foto paket';

  @override
  String get orderPodTapToCapture => 'Ambil foto paket yang jelas';

  @override
  String get orderPodTapToResign => 'Ketuk untuk ubah tanda tangan penerima';

  @override
  String get orderPodTapToSign => 'Minta konfirmasi penerima';

  @override
  String get orderFieldStatus => 'Status';

  @override
  String get orderFieldWaybill => 'Resi';

  @override
  String get orderFieldWeight => 'Berat';

  @override
  String orderWeightValue(num weightKg) {
    return '$weightKg kg';
  }

  @override
  String get orderFieldService => 'Layanan';

  @override
  String get orderFieldShippingFee => 'Ongkos kirim';

  @override
  String get orderPickupLabel => 'Penjemputan';

  @override
  String orderPickupStoreLabel(String storeName) {
    return 'Penjemputan · $storeName';
  }

  @override
  String get orderDropoffLabel => 'Pengantaran';

  @override
  String orderDropoffRecipientLabel(String recipientName) {
    return 'Pengantaran · $recipientName';
  }

  @override
  String get orderNavigateToPickupTooltip => 'Arahkan ke lokasi jemput';

  @override
  String get orderNavigateToDropoffTooltip => 'Arahkan ke lokasi antar';

  @override
  String get orderPodHeading => 'Bukti Pengantaran (POD)';

  @override
  String get orderPhotoUploading => 'Mengunggah Foto';

  @override
  String get orderPhotoAttached => 'Foto Terlampir';

  @override
  String get orderPhotoCapture => 'Ambil Foto';

  @override
  String get orderSignatureSigned => 'Ditandatangani';

  @override
  String get orderSignatureAdd => 'Tambah Tanda Tangan';

  @override
  String get orderPodRequirementHint =>
      'Foto paket dan tanda tangan penerima keduanya wajib diisi.';

  @override
  String orderErrorPrefix(String message) {
    return 'Kesalahan: $message';
  }

  @override
  String get orderMarkingPickedUpSemantics => 'Menandai sebagai diambil';

  @override
  String get orderMarkPickedUpButton => 'Tandai Sudah Diambil';

  @override
  String get orderSubmittingDeliverySemantics => 'Mengirim bukti pengantaran';

  @override
  String get orderMarkDeliveredButton => 'Tandai Sudah Terkirim';

  @override
  String get signatureDialogTitle => 'Tanda Tangan Penerima';

  @override
  String get signatureTypedNameLabel => 'Nama lengkap penerima';

  @override
  String get signatureTypedNameHelper =>
      'Membuat gambar tanda terima bertanda tangan untuk bukti pengantaran';

  @override
  String get signatureDrawingSemanticsLabel =>
      'Area gambar tanda tangan penerima';

  @override
  String get signatureDrawingSemanticsHint =>
      'Gambar tanda tangan penerima di dalam kotak, atau pilih Ketik nama di atas.';

  @override
  String get signatureSwitchToDraw => 'Gambar tanda tangan saja';

  @override
  String get signatureSwitchToTyped => 'Ketik nama penerima saja';

  @override
  String get signatureValidationTypedMin =>
      'Masukkan nama penerima (minimal 2 karakter).';

  @override
  String get signatureValidationEmptyPad =>
      'Gambar tanda tangan atau beralih ke konfirmasi ketik.';

  @override
  String get signatureValidationCaptureFailed =>
      'Gagal menyimpan tanda tangan. Coba lagi.';

  @override
  String get signatureSavingSemantics => 'Menyimpan tanda tangan';

  @override
  String get credentialTitle => 'Kredensial saya';

  @override
  String get credentialLoadingSemantics => 'Memuat kredensial kurir';

  @override
  String get credentialAbsentIntro =>
      'Kredensial memungkinkan Anda membuktikan jumlah pengantaran dan penilaian kepada pemberi pinjaman atau perusahaan tanpa membagikan akun Anda.';

  @override
  String get credentialAskingButton => 'Meminta…';

  @override
  String get credentialGetButton => 'Dapatkan kredensial saya';

  @override
  String get credentialFieldDeliveries => 'Pengantaran';

  @override
  String get credentialFieldRating => 'Penilaian';

  @override
  String get credentialFieldDaysActive => 'Hari aktif';

  @override
  String get credentialFieldAsOf => 'Per tanggal';

  @override
  String get credentialFieldStatus => 'Status';

  @override
  String get credentialStandingReady => 'Siap';

  @override
  String get credentialStandingPending => 'Sedang diterbitkan';

  @override
  String get credentialStandingSuperseded => 'Digantikan oleh yang lebih baru';

  @override
  String get credentialShowToVerifierButton => 'Tunjukkan ke verifikator';

  @override
  String get credentialUpdateTodayButton => 'Perbarui dengan data hari ini';

  @override
  String get credentialPrivacyBadge =>
      'Diverifikasi secara privat dengan bukti zero-knowledge.';

  @override
  String get presentStepPrivacyBadge => 'Verifikasi zero-knowledge';

  @override
  String get presentTitle => 'Tunjukkan ke verifikator';

  @override
  String get presentProvingSemantics => 'Membuat bukti zero-knowledge';

  @override
  String get presentProvingBody =>
      'Menyiapkan jawaban Anda. Proses ini memakan waktu sekitar satu menit; biarkan aplikasi tetap terbuka.';

  @override
  String get presentScanPrompt =>
      'Pindai kode yang ditunjukkan oleh verifikator.';

  @override
  String get presentManualLinkLabel => 'Tautan permintaan verifikator';

  @override
  String get presentManualLinkHint => 'kinetix-seal:present?v=1&…';

  @override
  String get presentCameraSemanticsLabel => 'Pemindai kamera kode QR';

  @override
  String get presentCameraSemanticsHint =>
      'Arahkan kamera ke kode QR verifikator, atau masukkan tautan permintaan secara manual di bawah.';

  @override
  String presentCameraUnavailable(String errorCode) {
    return 'Kamera tidak tersedia ($errorCode). Gunakan input tautan manual di bawah.';
  }

  @override
  String get presentSwitchToScan => 'Pindai kode QR saja';

  @override
  String get presentSwitchToManual => 'Tempel tautan verifikator saja';

  @override
  String get presentAskingIntro =>
      'Verifikator hanya akan mengetahui bahwa semua pernyataan berikut benar tentang Anda:';

  @override
  String presentAskingAtLeast(String value) {
    return 'minimal $value';
  }

  @override
  String get presentAskingNumbersAsOfLabel => 'Data per tanggal';

  @override
  String presentAskingOrLater(String date) {
    return '$date atau setelahnya';
  }

  @override
  String get presentAskingPrivacyNote =>
      'Mereka tidak akan melihat nama, angka pasti, maupun akun Anda.';

  @override
  String get presentAskingConfirmButton => 'Tunjukkan';

  @override
  String get presentAskingDeclineButton => 'Nanti saja';

  @override
  String get presentAnsweringIntro =>
      'Minta verifikator memindai kode ini, atau kirimkan tautannya. Berlaku selama satu jam.';

  @override
  String get presentAnsweringSendLink => 'Kirim tautan saja';

  @override
  String get presentQrSemanticsSingle => 'Kode QR verifikasi';

  @override
  String presentQrSemanticsFrame(int current, int total) {
    return 'Kode QR verifikasi, bingkai $current dari $total';
  }

  @override
  String presentQrFrameCounter(int current, int total) {
    return 'Bingkai $current dari $total';
  }

  @override
  String get presentQrPreviousFrameTooltip => 'Bingkai sebelumnya';

  @override
  String get presentQrNextFrameTooltip => 'Bingkai berikutnya';

  @override
  String get presentQrResumeButton => 'Lanjutkan';

  @override
  String get presentQrPauseButton => 'Jeda';

  @override
  String get errorNetworkUnavailable =>
      'Jaringan tidak tersedia. Periksa koneksi Anda lalu coba lagi.';

  @override
  String get errorRequestTimedOut =>
      'Waktu permintaan habis. Coba lagi sebentar lagi.';

  @override
  String get errorAuthSessionExpired => 'Sesi berakhir. Silakan masuk lagi.';

  @override
  String get errorAuthInvalidCredentials =>
      'Email atau kata sandi tidak benar.';

  @override
  String get errorAuthFleetRefused =>
      'Sistem armada menolak sesi ini. Silakan masuk lagi.';

  @override
  String get errorAuthOtherClient =>
      'Sesi ini dimulai dari aplikasi lain sehingga tidak dapat diperbarui di sini. Silakan masuk lagi.';

  @override
  String get errorAuthRenewalLost =>
      'Koneksi terputus saat sesi diperbarui sehingga tidak dapat dilanjutkan dengan aman. Silakan masuk lagi.';

  @override
  String get errorUntrustedClient =>
      'Salinan aplikasi ini tidak dapat membuktikan keasliannya sebagai Kinetix Courier. Pasang dari Google Play atau App Store.';

  @override
  String get errorPendingApproval => 'Akun Anda sedang menunggu persetujuan.';

  @override
  String get errorRegistrationIncomplete =>
      'Akun Anda belum memiliki data kendaraan. Selesaikan pendaftaran untuk melanjutkan.';

  @override
  String get errorAdminAccount =>
      'Ini adalah akun administrator, sedangkan aplikasi ini khusus kurir. Masuklah dengan akun kurir.';

  @override
  String errorAppUpdateRequiredVersion(String minimumVersion) {
    return 'Versi $minimumVersion atau lebih baru diperlukan untuk melanjutkan.';
  }

  @override
  String get errorAppUpdateRequiredGeneric =>
      'Layanan identitas tidak menerima versi aplikasi ini.';

  @override
  String get errorBotChallengeRequired =>
      'Harap selesaikan pemeriksaan keamanan untuk melanjutkan.';

  @override
  String get errorBotChallengeFailed =>
      'Verifikasi keamanan gagal. Silakan coba lagi.';

  @override
  String get errorBotChallengeUnavailable =>
      'Verifikasi keamanan tidak tersedia pada build ini.';

  @override
  String errorSignInDelayed(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Terlalu banyak percobaan masuk. Coba lagi dalam $seconds detik.',
    );
    return '$_temp0';
  }

  @override
  String get errorChallengeSpent =>
      'Proses masuk ini tidak lagi dapat diselesaikan. Masukkan kata sandi Anda kembali.';

  @override
  String get errorChallengeExhausted =>
      'Terlalu banyak kode salah untuk sesi masuk ini. Masukkan kata sandi kembali, lalu masukkan kode terbaru.';

  @override
  String get errorPermissionDenied => 'Izin lokasi ditolak.';

  @override
  String get errorPermissionDeniedForever =>
      'Izin lokasi ditolak secara permanen.';

  @override
  String get errorPermissionServiceDisabled => 'Layanan lokasi dinonaktifkan.';

  @override
  String get errorPermissionUnavailable => 'Lokasi tidak tersedia.';

  @override
  String get errorPodPhotoUploadFailed => 'Foto tidak dapat diunggah.';

  @override
  String get errorPodCameraUnavailable =>
      'Kamera tidak dapat dibuka; periksa izin aplikasi.';

  @override
  String get errorPodPhotoNotJpeg =>
      'Kamera tidak menghasilkan foto JPEG; silakan ambil ulang.';

  @override
  String get errorPodSignatureInvalid =>
      'Tanda tangan tidak dapat disiapkan; silakan tanda tangan ulang.';

  @override
  String get errorRefusedCheckCredentials =>
      'Periksa email dan kata sandi Anda.';

  @override
  String get errorRefusedWrongTwoFactorCode => 'Kode tersebut tidak valid.';

  @override
  String get errorRefusedInvalidTwoFactorFormat =>
      'Masukkan kode enam digit dari aplikasi autentikator Anda.';

  @override
  String get errorRefusedCheckRegistration =>
      'Periksa kembali data Anda lalu kirim ulang.';

  @override
  String get errorRefusedEmailExists =>
      'Akun dengan email ini sudah terdaftar.';

  @override
  String get errorRefusedInvalidDispatchFilter =>
      'Filter pengantaran tidak diterima.';

  @override
  String get errorRefusedTooManyAttempts =>
      'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';

  @override
  String get errorRefusedGeneric =>
      'Permintaan ditolak. Periksa masukan Anda lalu coba lagi.';

  @override
  String get errorServiceUnavailableGeneric =>
      'Layanan sedang tidak tersedia. Coba lagi sebentar lagi.';

  @override
  String get errorServiceUnavailableFleet =>
      'Layanan armada tidak dapat dijangkau. Coba lagi sebentar lagi.';

  @override
  String get errorServiceUnavailableSignIn =>
      'Layanan masuk sedang tidak tersedia. Coba lagi sebentar lagi.';

  @override
  String get errorServiceUnavailableSecondFactor =>
      'Kode tidak dapat diperiksa saat ini. Coba lagi sebentar lagi.';

  @override
  String get errorServiceUnavailableRegistration =>
      'Pendaftaran belum selesai. Kirim ulang data yang sama; data tidak akan terduplikasi.';

  @override
  String get errorServiceUnavailableDispatches =>
      'Riwayat pengantaran belum dapat dimuat saat ini. Coba lagi sebentar lagi.';

  @override
  String get errorServiceUnavailableWallet =>
      'Saldo dompet belum dapat dijangkau saat ini. Coba lagi sebentar lagi.';

  @override
  String get errorServiceUnavailableNoProof =>
      'Perangkat ini belum dapat membuktikan keaslian aplikasi saat ini. Periksa koneksi lalu coba lagi.';

  @override
  String get errorServiceUnavailableProofUnverifiable =>
      'Layanan identitas belum dapat memverifikasi aplikasi ini saat ini. Coba lagi sebentar lagi.';

  @override
  String get errorUnreadableGeneric =>
      'Server mengirim jawaban dalam format yang tidak dapat dibaca aplikasi ini. Coba lagi sebentar lagi.';

  @override
  String get errorUnreadableIdentity =>
      'Layanan identitas mengirim jawaban yang tidak dapat dibaca aplikasi ini. Coba lagi sebentar lagi.';

  @override
  String get errorUnreadableIdentitySession =>
      'Layanan identitas menerima proses masuk, tetapi jawabannya tidak dapat dibaca. Silakan masuk lagi.';

  @override
  String get errorUnreadableIdentityRegistration =>
      'Pendaftaran selesai, tetapi jawabannya tidak dapat dibaca. Kembali dan masuk dengan email serta kata sandi yang sama.';

  @override
  String get errorUnreadableFleet =>
      'Layanan armada mengirim jawaban yang tidak dapat dibaca aplikasi ini. Coba lagi sebentar lagi.';

  @override
  String get errorUnreadableDispatches =>
      'Layanan armada mengirim daftar pengantaran yang tidak dapat dibaca aplikasi ini.';

  @override
  String get errorUnreadableWallet =>
      'Layanan pembayaran mengirim data saldo yang tidak dapat dibaca aplikasi ini.';

  @override
  String get errorUnreadableSeal =>
      'Layanan seal mengirim jawaban dalam format yang tidak dapat dibaca aplikasi ini.';

  @override
  String get errorValidationEmailAndPasswordRequired =>
      'Email dan kata sandi wajib diisi.';

  @override
  String get errorValidationPasswordRequired =>
      'Masukkan kata sandi akun Anda saat ini.';

  @override
  String get errorRefusedWrongPassword => 'Kata sandi saat ini tidak benar.';

  @override
  String get errorRefusedTwoFactorCodeReused =>
      'Kode tersebut sudah pernah digunakan. Tunggu kode 6 digit berikutnya lalu coba lagi.';

  @override
  String get errorRefusedTwoFactorAlreadyEnabled =>
      'Autentikasi dua faktor sudah aktif pada akun ini.';

  @override
  String get errorRefusedTwoFactorNotEnabled =>
      'Autentikasi dua faktor tidak aktif pada akun ini.';

  @override
  String get errorRefusedTwoFactorSetupRequired =>
      'Buat kunci autentikator baru sebelum mengaktifkan autentikasi dua faktor.';

  @override
  String get walletSectionLabel => 'Dompet kurir';

  @override
  String get walletAvailableLabel => 'Saldo tersedia';

  @override
  String get walletPendingLabel => 'Menunggu pencairan';

  @override
  String get walletHiddenMask => '••••••••';

  @override
  String get walletHideBalanceTooltip => 'Sembunyikan saldo';

  @override
  String get walletShowBalanceTooltip => 'Tampilkan saldo';

  @override
  String get walletBalanceHiddenSemantics => 'Saldo dompet disembunyikan';

  @override
  String get walletRetryAction => 'Coba lagi';

  @override
  String get walletLoadingSemantics => 'Memuat saldo dompet';

  @override
  String get accountManageTwoFactorButton => 'Kelola 2FA';

  @override
  String get accountLoadingSemantics => 'Memuat detail akun kurir';

  @override
  String copyFieldTooltip(String field) {
    return 'Salin $field';
  }

  @override
  String get twoFactorSettingsTitle => 'Keamanan dua faktor';

  @override
  String get twoFactorStatusHeading => 'Aplikasi autentikator';

  @override
  String get twoFactorStartHeading => 'Verifikasi kata sandi untuk mulai';

  @override
  String get twoFactorStartHint =>
      'Konfirmasi kata sandi Anda saat ini untuk membuat kunci pengaturan autentikator baru.';

  @override
  String get twoFactorKeyReadyAnnouncement =>
      'Kunci autentikator siap. Pindai kode QR atau salin kunci manual, lalu masukkan kode 6 digit di bawah.';

  @override
  String get twoFactorEnabledSummary =>
      'Akun kurir Anda memerlukan kode autentikator 6 digit setiap kali masuk.';

  @override
  String get twoFactorDisabledSummary =>
      'Lindungi akun dan dompet Anda dengan kode 6 digit dari aplikasi autentikator.';

  @override
  String get twoFactorOtherSessionsNotice =>
      'Mengubah autentikasi dua faktor akan mengeluarkan semua perangkat lain, sementara ponsel ini tetap masuk.';

  @override
  String get twoFactorCurrentPasswordLabel => 'Kata sandi saat ini';

  @override
  String get twoFactorCodeInputLabel => 'Kode autentikator 6 digit';

  @override
  String get twoFactorGenerateKeyButton => 'Buat kunci autentikator';

  @override
  String get twoFactorGeneratingSemantics => 'Membuat kunci autentikator';

  @override
  String get twoFactorScanHeading => '1. Pindai dengan aplikasi autentikator';

  @override
  String get twoFactorScanInstruction =>
      'Pindai kode QR ini atau salin kunci pengaturan di bawah ke aplikasi autentikator Anda.';

  @override
  String get twoFactorManualKeyLabel => 'Kunci pengaturan manual';

  @override
  String get twoFactorQrSemanticsLabel => 'Kode QR autentikasi dua faktor';

  @override
  String get twoFactorVerifyHeading => '2. Masukkan kode untuk mengaktifkan';

  @override
  String get twoFactorEnableButton => 'Aktifkan dua faktor';

  @override
  String get twoFactorEnablingSemantics =>
      'Mengaktifkan autentikasi dua faktor';

  @override
  String get twoFactorDisableHeading => 'Nonaktifkan autentikasi dua faktor';

  @override
  String get twoFactorDisableHint =>
      'Konfirmasi kata sandi dan kode 6 digit saat ini untuk menonaktifkan perlindungan dua faktor.';

  @override
  String get twoFactorDisableButton => 'Nonaktifkan dua faktor';

  @override
  String get twoFactorDisablingSemantics =>
      'Menonaktifkan autentikasi dua faktor';

  @override
  String get twoFactorStartOverButton => 'Ulangi';

  @override
  String get twoFactorEnabledFeedback =>
      'Autentikasi dua faktor kini aktif. Perangkat lain yang sedang masuk telah dikeluarkan.';

  @override
  String get twoFactorDisabledFeedback =>
      'Autentikasi dua faktor telah dinonaktifkan. Perangkat lain yang sedang masuk telah dikeluarkan.';

  @override
  String get signatureModeDrawLabel => 'Tanda tangan';

  @override
  String get signatureModeTypeLabel => 'Ketik nama';

  @override
  String get signatureDrawPrompt => 'Tanda tangan di atas garis ini';

  @override
  String get signatureRotateHint =>
      'Putar ponsel mendatar untuk ruang tanda tangan lebih lega';

  @override
  String get signatureSaveButton => 'Simpan tanda tangan';

  @override
  String get errorValidationTwoFactorSixDigits =>
      'Masukkan kode enam digit dari aplikasi autentikator Anda.';

  @override
  String get errorValidationTwoFactorExpired =>
      'Permintaan masuk telah kedaluwarsa. Silakan masuk lagi.';

  @override
  String get errorValidationAllFieldsRequired => 'Semua kolom wajib diisi.';

  @override
  String get errorValidationInvalidEmail => 'Masukkan alamat email yang valid.';

  @override
  String get errorValidationFullNameLength =>
      'Masukkan nama lengkap Anda, antara 2 hingga 120 karakter.';

  @override
  String get errorValidationInvalidPhone =>
      'Nomor telepon harus terdiri dari 8 hingga 15 digit, opsional diawali tanda +.';

  @override
  String get errorValidationVehiclePlateTooLong =>
      'Nomor polisi maksimal 20 karakter.';

  @override
  String get errorValidationCapacityOutOfRange =>
      'Kapasitas harus berupa bilangan bulat dalam kilogram dari 1 hingga 5000.';

  @override
  String get errorValidationPasswordTooShort =>
      'Kata sandi minimal 12 karakter.';

  @override
  String get errorValidationPasswordTooLongBytes =>
      'Kata sandi maksimal 72 byte; huruf beraksen dan emoji memakan lebih dari satu byte.';

  @override
  String get errorChannelAheadOfServerClock =>
      'Posisi yang disimpan saat offline ditolak karena jam perangkat terlalu maju. Atur tanggal dan waktu secara otomatis.';

  @override
  String get errorChannelForbidden => 'Tugas tersebut milik kurir lain.';

  @override
  String get errorChannelInvalidOrderId => 'Nomor tugas tidak diterima.';

  @override
  String get errorChannelInvalidPhotoHash =>
      'Foto tidak dapat disiapkan; silakan ambil ulang.';

  @override
  String get errorChannelInvalidProof =>
      'Foto tidak dapat diverifikasi; silakan ambil ulang.';

  @override
  String get errorChannelInvalidStatus =>
      'Status ketersediaan tersebut tidak diterima.';

  @override
  String get errorChannelInvalidTelemetry =>
      'Posisi Anda ditolak. Pastikan tanggal dan waktu perangkat diatur secara otomatis.';

  @override
  String get errorChannelInvalidTransition =>
      'Tugas ini tidak dapat berpindah ke tahap tersebut sekarang.';

  @override
  String get errorChannelNoActiveJob =>
      'Anda hanya dapat berstatus sibuk saat sedang membawa tugas.';

  @override
  String get errorChannelNotFound => 'Tugas tersebut sudah tidak ada.';

  @override
  String get errorChannelProofUnverifiable =>
      'Foto belum dapat diperiksa saat ini. Coba lagi sebentar lagi.';

  @override
  String get errorChannelRateLimited =>
      'Terlalu banyak pembaruan dikirim; memperlambat pengiriman.';

  @override
  String get errorChannelSignatureRequired =>
      'Tanda tangan penerima wajib diisi.';

  @override
  String get errorChannelUnlinked =>
      'Akun ini belum terhubung ke profil kurir di armada.';

  @override
  String errorChannelUnknown(String reason) {
    return 'Pengiriman tidak dapat menyelesaikan tindakan tersebut ($reason).';
  }

  @override
  String get errorCredentialNoDeliveries =>
      'Kredensial membutuhkan minimal satu pengantaran selesai.';

  @override
  String get errorCredentialIssuedToday =>
      'Kredensial sudah diterbitkan hari ini di perangkat lain. Coba lagi besok.';

  @override
  String get errorCredentialFactsUnavailable =>
      'Data pengantaran dan penilaian Anda sedang diperbarui. Coba lagi dalam satu menit.';

  @override
  String get errorCredentialCourierRequired =>
      'Hanya akun kurir yang dapat memiliki kredensial kurir.';

  @override
  String get errorCredentialRegistryUnavailable =>
      'Kredensial belum dapat diperiksa saat ini. Coba lagi nanti.';

  @override
  String get errorCredentialNotIssuedYet =>
      'Kredensial Anda masih sedang diterbitkan. Biasanya siap dalam satu menit.';

  @override
  String get errorCredentialNoCredential =>
      'Minta kredensial Anda terlebih dahulu.';

  @override
  String get errorCredentialNotARequest =>
      'Kode tersebut bukan permintaan untuk menampilkan kredensial.';

  @override
  String get errorCredentialOtherRegistry =>
      'Permintaan tersebut untuk kredensial yang tidak dimiliki aplikasi ini. Minta kode baru dari verifikator.';

  @override
  String get errorCredentialUnknownPredicate =>
      'Permintaan tersebut menanyakan hal yang belum diketahui perangkat ini. Buka layar kredensial untuk memperbarui, lalu pindai lagi.';

  @override
  String get errorCredentialInsecureAnswer =>
      'Permintaan tersebut tidak mencantumkan tujuan pengiriman jawaban yang aman.';

  @override
  String get errorCredentialHolderFailed =>
      'Kredensial tidak dapat ditampilkan. Coba lagi.';

  @override
  String get errorCredentialStorageFailed =>
      'Perangkat ini tidak dapat menyimpan data dari seal. Buka kembali layar kredensial.';

  @override
  String errorCredentialUnknown(String reason) {
    return 'Kesalahan kredensial ($reason).';
  }

  @override
  String get errorRefusedNotificationDeviceRejected =>
      'Perangkat ini belum dapat ditautkan untuk notifikasi push. Coba sinkronkan lagi nanti.';

  @override
  String get errorRefusedNotificationVerificationFailed =>
      'Verifikasi kepemilikan perangkat tidak cocok. Sinkronkan ulang untuk meminta pemeriksaan baru.';

  @override
  String get errorRefusedNotificationRateLimited =>
      'Verifikasi push baru saja diminta. Tunggu sebentar sebelum menyinkronkan lagi.';

  @override
  String get errorServiceUnavailableNotifications =>
      'Layanan notifikasi sedang tidak dapat dijangkau. Coba lagi sebentar lagi.';

  @override
  String get errorUnreadableNotifications =>
      'Respons tidak terduga dari layanan notifikasi. Coba lagi.';

  @override
  String get accountNotificationsTileTitle => 'Notifikasi push';

  @override
  String get accountNotificationsTileSubtitle =>
      'Peringatan tugas, panggilan masuk, dan status perangkat';

  @override
  String get accountNotificationsBadgeOn => 'Aktif';

  @override
  String get accountNotificationsBadgeVerifying => 'Verifikasi';

  @override
  String get accountNotificationsBadgeNeedsSync => 'Perlu sinkron';

  @override
  String get accountNotificationsBadgeOff => 'Nonaktif';

  @override
  String get notificationPromptTitle => 'Aktifkan peringatan tugas & panggilan';

  @override
  String get notificationPromptBody =>
      'Izinkan notifikasi agar penugasan pengantaran baru dan panggilan suara tetap masuk saat aplikasi di latar belakang.';

  @override
  String get notificationPromptEnableAction => 'Aktifkan';

  @override
  String get notificationPromptSettingsAction => 'Buka pengaturan';

  @override
  String get notificationPromptDismissTooltip => 'Tutup pengingat notifikasi';

  @override
  String get notificationSettingsTitle => 'Notifikasi push';

  @override
  String get notificationPermissionCardTitle => 'Izin notifikasi';

  @override
  String get notificationPermissionBadgeOn => 'Diizinkan';

  @override
  String get notificationPermissionBadgeOff => 'Nonaktif';

  @override
  String get notificationPermissionBadgeBlocked => 'Diblokir';

  @override
  String get notificationPermissionGrantedBody =>
      'Perangkat ini dapat menerima penugasan pengantaran dan panggilan suara masuk saat Kinetix Courier berjalan di latar belakang.';

  @override
  String get notificationPermissionPromptBody =>
      'Aktifkan notifikasi untuk menerima penugasan pengantaran mendesak dan panggilan suara dari pembeli atau toko.';

  @override
  String get notificationPermissionDeniedBody =>
      'Notifikasi saat ini dinonaktifkan. Aktifkan agar Anda tidak melewatkan pengantaran yang ditugaskan.';

  @override
  String get notificationPermissionBlockedBody =>
      'Izin notifikasi diblokir di pengaturan sistem. Buka pengaturan sistem untuk mengizinkan notifikasi Kinetix Courier.';

  @override
  String get notificationAllowAction => 'Aktifkan notifikasi';

  @override
  String get notificationRequestingPermissionSemantics =>
      'Meminta izin notifikasi';

  @override
  String get notificationOpenSystemSettingsAction => 'Buka pengaturan sistem';

  @override
  String get notificationDeviceCardTitle => 'Registrasi perangkat';

  @override
  String get notificationDeviceBadgeRegistered => 'Terverifikasi';

  @override
  String get notificationDeviceBadgeVerifying => 'Verifikasi';

  @override
  String get notificationDeviceBadgeRateLimited => 'Menunggu';

  @override
  String get notificationDeviceBadgeRejected => 'Ditolak';

  @override
  String get notificationDeviceBadgeUnavailable => 'Tidak tersedia';

  @override
  String get notificationDeviceBadgeUnregistered => 'Belum terdaftar';

  @override
  String get notificationMetaPlatform => 'Platform';

  @override
  String get notificationMetaToken => 'Token perangkat';

  @override
  String get notificationMetaOwnership => 'Kepemilikan';

  @override
  String get notificationTokenUnavailable => 'Belum diterbitkan';

  @override
  String get notificationOwnershipVerified => 'Terverifikasi untuk kurir ini';

  @override
  String get notificationOwnershipPending => 'Menunggu verifikasi senyap';

  @override
  String get notificationOwnershipRateLimited => 'Menunggu jeda coba ulang';

  @override
  String get notificationOwnershipRejected => 'Ditolak layanan push';

  @override
  String get notificationOwnershipUnregistered => 'Belum ditautkan';

  @override
  String get notificationSyncDeviceAction => 'Sinkronkan perangkat push';

  @override
  String get notificationSyncingSemantics =>
      'Menyinkronkan registrasi perangkat push';

  @override
  String get notificationSyncSucceededNotice =>
      'Registrasi perangkat push tersinkron.';

  @override
  String get notificationChannelsCardTitle => 'Saluran peringatan';

  @override
  String get notificationChannelDispatchName => 'Tugas & pembaruan pesanan';

  @override
  String get notificationChannelDispatchDesc =>
      'Peringatan prioritas tinggi untuk penugasan pengantaran baru dan perubahan rute.';

  @override
  String get notificationChannelCallsName => 'Panggilan suara masuk';

  @override
  String get notificationChannelCallsDesc =>
      'Peringatan mendesak saat pembeli atau toko menelepon pada pesanan aktif.';

  @override
  String get notificationChannelGeneralName => 'Pembaruan umum';

  @override
  String get notificationChannelGeneralDesc =>
      'Pemberitahuan akun, verifikasi, dan status operasional.';

  @override
  String get notificationSignOutFooter =>
      'Keluar akun otomatis melepas tautan perangkat ini agar kurir lain tidak menerima notifikasi Anda.';

  @override
  String get navChats => 'Pesan';

  @override
  String get chatInboxTitle => 'Pesan';

  @override
  String get chatInboxConversationsHeading => 'Percakapan aktif';

  @override
  String get chatInboxRefreshTooltip => 'Muat ulang percakapan';

  @override
  String get chatInboxEmptyTitle => 'Belum ada percakapan';

  @override
  String get chatInboxEmptyBody =>
      'Mulai obrolan dengan toko atau pembeli dari pesanan aktif untuk koordinasi penjemputan dan pengantaran.';

  @override
  String get chatInboxRetryAction => 'Coba lagi';

  @override
  String get chatInboxLoadingSemantics => 'Memuat daftar percakapan';

  @override
  String chatInboxConversationSemantics(
    String counterpart,
    String status,
    String unreadSummary,
    String preview,
  ) {
    return '$counterpart, $status, $unreadSummary, $preview';
  }

  @override
  String chatConnectionStatusSemantics(String status) {
    return 'Koneksi pesan: $status';
  }

  @override
  String get chatSenderYou => 'Anda';

  @override
  String get chatMessageRetryTapHint => 'coba kirim ulang pesan';

  @override
  String chatNewMessageAnnouncement(String sender, String body) {
    return 'Pesan baru dari $sender: $body';
  }

  @override
  String chatUnreadCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesan belum dibaca',
      one: '1 pesan belum dibaca',
      zero: 'Tidak ada pesan belum dibaca',
    );
    return '$_temp0';
  }

  @override
  String get chatNoMessagesYetPreview =>
      'Buka percakapan untuk mulai mengobrol';

  @override
  String chatOrderTag(String orderNumber) {
    return 'Pesanan $orderNumber';
  }

  @override
  String get chatCounterpartDefaultMerchant => 'Toko';

  @override
  String get chatCounterpartDefaultBuyer => 'Pembeli';

  @override
  String chatCounterpartFallback(String shortId) {
    return 'Kontak $shortId';
  }

  @override
  String get chatStatusLive => 'Aktif';

  @override
  String get chatStatusConnecting => 'Menghubungkan';

  @override
  String get chatStatusReconnecting => 'Menghubungkan ulang';

  @override
  String get chatStatusOffline => 'Luring';

  @override
  String get chatPresenceOnline => 'Daring';

  @override
  String get chatPresenceOffline => 'Luring';

  @override
  String get chatThreadEmptyTitle => 'Belum ada pesan di percakapan ini';

  @override
  String get chatThreadEmptyBody =>
      'Kirim catatan singkat mengenai estimasi tiba, akses gerbang, atau instruksi pengantaran.';

  @override
  String get chatThreadLoadingSemantics => 'Memuat pesan';

  @override
  String get chatLoadEarlierAction => 'Muat pesan sebelumnya';

  @override
  String get chatLoadingEarlierSemantics => 'Memuat pesan sebelumnya';

  @override
  String get chatComposerHint => 'Tulis pesan…';

  @override
  String get chatComposerSemantics => 'Kolom tulis pesan';

  @override
  String get chatSendTooltip => 'Kirim pesan';

  @override
  String get chatMessageStatusSending => 'Mengirim';

  @override
  String get chatMessageStatusSent => 'Terkirim';

  @override
  String get chatMessageStatusRead => 'Dibaca';

  @override
  String get chatMessageStatusFailed => 'Gagal kirim · Ketuk untuk ulangi';

  @override
  String get chatMessageRetrySemantics =>
      'Pesan gagal dikirim. Ketuk untuk mencoba lagi.';

  @override
  String get chatConnectionNoticeReconnecting =>
      'Menghubungkan ulang ke server pesan. Pesan akan dilanjutkan otomatis.';

  @override
  String get chatConnectionNoticeOffline =>
      'Koneksi pesan sedang luring. Pesan tidak dapat dikirim saat ini.';

  @override
  String get orderContactHeading => 'Pesan pesanan';

  @override
  String get orderChatMerchantButton => 'Chat toko';

  @override
  String get orderChatBuyerButton => 'Chat pembeli';

  @override
  String get orderOpeningChatSemantics => 'Membuka percakapan';

  @override
  String get errorRefusedChatConversationNotFound =>
      'Percakapan tidak ditemukan atau tidak lagi dapat diakses.';

  @override
  String get errorRefusedChatUnknownPrincipal =>
      'Akun penerima tidak ditemukan.';

  @override
  String get errorRefusedChatConversationWithSelf =>
      'Anda tidak dapat memulai percakapan dengan akun sendiri.';

  @override
  String get errorRefusedChatRateLimited =>
      'Pengiriman pesan terlalu cepat. Tunggu sebentar lalu coba lagi.';

  @override
  String get errorRefusedChatCommandRefused =>
      'Server pesan tidak dapat memproses tindakan ini. Coba lagi.';

  @override
  String get errorServiceUnavailableChat =>
      'Layanan pesan sedang tidak tersedia. Coba lagi beberapa saat lagi.';

  @override
  String get errorUnreadableChat =>
      'Menerima respons yang tidak dikenal dari layanan pesan.';

  @override
  String get errorValidationChatMessageEmpty => 'Tulis pesan sebelum mengirim.';

  @override
  String get errorValidationChatMessageTooLong =>
      'Pesan melebihi batas 4.000 byte.';

  @override
  String get errorValidationChatMessageInvalidChars =>
      'Pesan mengandung karakter kontrol yang tidak didukung.';

  @override
  String get errorValidationChatConversationInvalid =>
      'Detail percakapan tidak valid. Muat ulang lalu coba lagi.';
}
