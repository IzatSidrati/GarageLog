import 'translations_extra.dart';

enum AppLanguage { id, en, ms, es, ja, th, vi }

enum AppCurrency { idr, usd, myr, sgd, eur, gbp, jpy, aud, thb, php, vnd }

extension AppLanguageMeta on AppLanguage {
  String get shortCode {
    switch (this) {
      case AppLanguage.id:
        return 'ID';
      case AppLanguage.en:
        return 'EN';
      case AppLanguage.ms:
        return 'MS';
      case AppLanguage.es:
        return 'ES';
      case AppLanguage.ja:
        return 'JA';
      case AppLanguage.th:
        return 'TH';
      case AppLanguage.vi:
        return 'VI';
    }
  }

  String get nativeName {
    switch (this) {
      case AppLanguage.id:
        return 'Bahasa Indonesia';
      case AppLanguage.en:
        return 'English';
      case AppLanguage.ms:
        return 'Bahasa Melayu';
      case AppLanguage.es:
        return 'Español';
      case AppLanguage.ja:
        return '日本語';
      case AppLanguage.th:
        return 'ภาษาไทย';
      case AppLanguage.vi:
        return 'Tiếng Việt';
    }
  }

  String get englishName {
    switch (this) {
      case AppLanguage.id:
        return 'Indonesian';
      case AppLanguage.en:
        return 'English';
      case AppLanguage.ms:
        return 'Malay';
      case AppLanguage.es:
        return 'Spanish';
      case AppLanguage.ja:
        return 'Japanese';
      case AppLanguage.th:
        return 'Thai';
      case AppLanguage.vi:
        return 'Vietnamese';
    }
  }

  String get flag {
    switch (this) {
      case AppLanguage.id:
        return '🇮🇩';
      case AppLanguage.en:
        return '🇺🇸';
      case AppLanguage.ms:
        return '🇲🇾';
      case AppLanguage.es:
        return '🇪🇸';
      case AppLanguage.ja:
        return '🇯🇵';
      case AppLanguage.th:
        return '🇹🇭';
      case AppLanguage.vi:
        return '🇻🇳';
    }
  }
}

extension AppCurrencyMeta on AppCurrency {
  String get code => name.toUpperCase();

  String get symbol {
    switch (this) {
      case AppCurrency.idr:
        return 'Rp';
      case AppCurrency.usd:
        return '\$';
      case AppCurrency.myr:
        return 'RM';
      case AppCurrency.sgd:
        return 'S\$';
      case AppCurrency.eur:
        return '€';
      case AppCurrency.gbp:
        return '£';
      case AppCurrency.jpy:
        return '¥';
      case AppCurrency.aud:
        return 'A\$';
      case AppCurrency.thb:
        return '฿';
      case AppCurrency.php:
        return '₱';
      case AppCurrency.vnd:
        return '₫';
    }
  }

  String get displayName {
    switch (this) {
      case AppCurrency.idr:
        return 'Indonesian Rupiah';
      case AppCurrency.usd:
        return 'US Dollar';
      case AppCurrency.myr:
        return 'Malaysian Ringgit';
      case AppCurrency.sgd:
        return 'Singapore Dollar';
      case AppCurrency.eur:
        return 'Euro';
      case AppCurrency.gbp:
        return 'British Pound';
      case AppCurrency.jpy:
        return 'Japanese Yen';
      case AppCurrency.aud:
        return 'Australian Dollar';
      case AppCurrency.thb:
        return 'Thai Baht';
      case AppCurrency.php:
        return 'Philippine Peso';
      case AppCurrency.vnd:
        return 'Vietnamese Dong';
    }
  }

  bool get zeroDecimal {
    switch (this) {
      case AppCurrency.idr:
      case AppCurrency.jpy:
      case AppCurrency.vnd:
        return true;
      case AppCurrency.usd:
      case AppCurrency.myr:
      case AppCurrency.sgd:
      case AppCurrency.eur:
      case AppCurrency.gbp:
      case AppCurrency.aud:
      case AppCurrency.thb:
      case AppCurrency.php:
        return false;
    }
  }

  bool get usesDotThousands {
    switch (this) {
      case AppCurrency.idr:
      case AppCurrency.eur:
      case AppCurrency.vnd:
        return true;
      case AppCurrency.usd:
      case AppCurrency.myr:
      case AppCurrency.sgd:
      case AppCurrency.gbp:
      case AppCurrency.jpy:
      case AppCurrency.aud:
      case AppCurrency.thb:
      case AppCurrency.php:
        return false;
    }
  }

  bool get symbolAfter => this == AppCurrency.vnd;

  bool get spaceAfterSymbol =>
      this == AppCurrency.idr || this == AppCurrency.myr;

  String get sampleFuelCostHint {
    switch (this) {
      case AppCurrency.idr:
        return '55000';
      case AppCurrency.vnd:
        return '95000';
      case AppCurrency.jpy:
        return '1200';
      case AppCurrency.thb:
        return '180';
      case AppCurrency.php:
        return '320';
      case AppCurrency.myr:
        return '15.00';
      case AppCurrency.usd:
      case AppCurrency.sgd:
      case AppCurrency.eur:
      case AppCurrency.gbp:
      case AppCurrency.aud:
        return '12.50';
    }
  }

  String get sampleServiceCostHint {
    switch (this) {
      case AppCurrency.idr:
        return '150000';
      case AppCurrency.vnd:
        return '250000';
      case AppCurrency.jpy:
        return '4500';
      case AppCurrency.thb:
        return '650';
      case AppCurrency.php:
        return '1200';
      case AppCurrency.myr:
        return '55.00';
      case AppCurrency.usd:
      case AppCurrency.sgd:
      case AppCurrency.eur:
      case AppCurrency.gbp:
      case AppCurrency.aud:
        return '45.00';
    }
  }

  String get sampleItemPriceHint {
    switch (this) {
      case AppCurrency.idr:
        return '68000';
      case AppCurrency.vnd:
        return '120000';
      case AppCurrency.jpy:
        return '2200';
      case AppCurrency.thb:
        return '250';
      case AppCurrency.php:
        return '450';
      case AppCurrency.myr:
        return '28.00';
      case AppCurrency.usd:
      case AppCurrency.sgd:
      case AppCurrency.eur:
      case AppCurrency.gbp:
      case AppCurrency.aud:
        return '18.00';
    }
  }

  String get proPriceDisplay {
    switch (this) {
      case AppCurrency.idr:
        return 'Rp 49.000';
      case AppCurrency.usd:
        return '\$3.99';
      case AppCurrency.myr:
        return 'RM 14.90';
      case AppCurrency.sgd:
        return 'S\$4.98';
      case AppCurrency.eur:
        return '€3,99';
      case AppCurrency.gbp:
        return '£3.49';
      case AppCurrency.jpy:
        return '¥600';
      case AppCurrency.aud:
        return 'A\$5.99';
      case AppCurrency.thb:
        return '฿129.00';
      case AppCurrency.php:
        return '₱199.00';
      case AppCurrency.vnd:
        return '99.000 ₫';
    }
  }
}

class AppStrings {
  const AppStrings(this.language, this.currency);

  final AppLanguage language;
  final AppCurrency currency;

  String formatEditableAmount(double amount) {
    return currency.zeroDecimal
        ? amount.round().toString()
        : amount.toStringAsFixed(2);
  }

  bool get isId => language == AppLanguage.id;

  String t(String idText, String enText) {
    if (language == AppLanguage.id) return idText;
    if (language == AppLanguage.en) return enText;
    return ExtraTranslations.lookup(language.name, enText) ?? enText;
  }

  // Navigation
  String get navDashboard => t('Dashboard', 'Dashboard');
  String get navFuel => t('Bensin', 'Fuel');
  String get navService => t('Servis', 'Service');
  String get navGarage => t('Garasi', 'Garage');

  // App header & badges
  String get appTitle => 'GarageLog';
  String get appSubtitle => t('Pelacak Servis & Bensin', 'Service & Fuel Tracker');
  String get proActive => 'PRO';
  String get freePlan => t('Gratis (Maks. 2 Unit)', 'Free (Up to 2 Units)');

  // Vehicle types
  String get motorcycle => t('Motor', 'Motorcycle');
  String get car => t('Mobil', 'Car');

  // Health statuses
  String get statusSafe => t('Aman', 'Healthy');
  String get statusSoon => t('Segera', 'Due Soon');
  String get statusOverdue => t('Lewat Jadwal', 'Overdue');
  String get statusNoData => t('Belum Dicatat', 'Not Logged');

  // Health categories
  String get catOil => t('Ganti Oli', 'Oil Change');
  String get catRoutine => t('Servis Rutin / CVT', 'Routine / CVT');
  String get catBrakesTires => t('Rem & Ban', 'Brakes & Tires');
  String get catOther => t('Servis Lainnya', 'Other Service');
  String get catStnk => t('Pajak STNK', 'Vehicle Tax / STNK');

  // Dashboard
  String get vehicleHealthTitle => t('Kesehatan Kendaraan', 'Vehicle Health');
  String get currentOdometer => t('Odometer Saat Ini', 'Current Odometer');
  String get updateOdo => t('Update KM', 'Update KM');
  String get avgEfficiency => t('Efisiensi BBM', 'Avg Economy');
  String get monthlySpend => t('Biaya Bulan Ini', 'This Month Spend');
  String get expenseSummaryTitle => t('Catatan Pengeluaran', 'Expense Summary');
  String get periodThisMonth => t('Bulan Ini', 'This Month');
  String get periodAllTime => t('Semua', 'All Time');
  String get fuelSpendTitle => t('Uang Bensin', 'Fuel Spend');
  String get serviceSpendTitle => t('Uang Servis', 'Service Spend');
  String get totalExpenseTitle => t('Total Pengeluaran', 'Total Spend');
  String get allTimePrefix => t('Semua', 'All-time');
  String get thisMonthPrefix => t('Bln ini', 'This mo');
  String get fuelCountSuffix => t('x isi', ' fills');
  String get serviceCountSuffix => t('x servis', ' logs');
  String get fuelSpendMonthLabel => t('Bensin Bulan Ini', 'Fuel This Month');
  String get fuelSpendTotalLabel => t('Total Uang Bensin', 'Total Fuel Spend');
  String get serviceSpendMonthLabel => t('Servis Bulan Ini', 'Service This Month');
  String get serviceSpendTotalLabel => t('Total Uang Servis', 'Total Service Spend');
  String get quickFuelCta => t('Isi Bensin 3 Detik', '3-Sec Fuel Log');
  String get quickServiceCta => t('Catat Servis', 'Log Service');
  String get fuelSpendLabel => t('Bensin', 'Fuel');
  String get serviceSpendLabel => t('Servis', 'Service');
  String get noFuelDataShort => t('Catat 2x isi BBM', 'Log 2 fills');
  String get tapToLog => t('Ketuk untuk catat', 'Tap to log');
  String get dueInDays => t('hari lagi', 'days left');
  String get overdueByDays => t('telat', 'overdue by');
  String get daysUnit => t('hari', 'days');
  String get kmLeft => t('km lagi', 'km left');
  String get kmOverdue => t('km lewat', 'km overdue');
  String get nextDue => t('Berikutnya', 'Next due');
  String get expiresOn => t('Jatuh tempo', 'Due date');

  // Fuel
  String get fuelTabTitle => t('Catatan & Tren BBM', 'Fuel Log & Trend');
  String get fuelQuickCardTitle => t('Catat Isi Bensin 3 Detik', '3-Second Fuel Log');
  String get fuelTrendTitle => t('Grafik Tren Irit / Boros', 'Fuel Economy Trend');
  String get trendEfficient => t('Lebih Irit', 'More Efficient');
  String get trendHeavy => t('Lebih Boros', 'Higher Burn');
  String get trendSteady => t('Stabil', 'Steady');
  String get costPerKm => t('Biaya / km', 'Cost / km');
  String get totalFills => t('Total Isi', 'Total Fills');
  String get odometerLabel => t('Odometer (km)', 'Odometer (km)');
  String get litersLabel => t('Jumlah Liter', 'Liters');
  String get totalCostLabel => t('Total Biaya', 'Total Cost');
  String get fuelTypeLabel => t('Jenis BBM', 'Fuel Type');
  String get saveFuel => t('Simpan Isi Bensin', 'Save Fuel Log');
  String get fuelSaved => t('Catatan bensin tersimpan!', 'Fuel entry saved!');
  String get needMoreFuelPoints => t(
        'Catat minimal 2 pengisian bensin untuk melihat grafik tren km/L.',
        'Log at least 2 fuel fills to unlock the km/L trend chart.',
      );
  String get fuelHistory => t('Riwayat Pengisian', 'Fill-up History');
  String get liveEstimate => t('Estimasi Otomatis', 'Live Estimate');
  String get firstFillHint => t(
        'Isi pertama jadi acuan odometer. Isi berikutnya otomatis menghitung km/L.',
        'First fill sets baseline odometer. Next fill auto-calculates km/L.',
      );

  // Service
  String get serviceTabTitle => t('Buku Servis & Pengingat', 'Service Book & Reminders');
  String get exportServiceBook => t('Salin / Ekspor Buku Servis', 'Copy / Export Service Book');
  String get exportSubtitle => t(
        'Ringkasan rapi siap tempel untuk jual kendaraan bekas',
        'Clean resale-ready maintenance summary',
      );
  String get upcomingReminders => t('Pengingat Otomatis', 'Auto Reminders');
  String get serviceHistory => t('Riwayat Servis', 'Service History');
  String get addServiceTitle => t('Catat Servis Baru', 'Log New Service');
  String get serviceTitleLabel => t('Pekerjaan / Item Servis', 'Service Title / Work Done');
  String get workshopLabel => t('Bengkel (Opsional)', 'Workshop (Optional)');
  String get nextReminderKm => t('Pengingat +KM', 'Remind +KM');
  String get nextReminderMonths => t('Pengingat +Bulan', 'Remind +Months');
  String get notesLabel => t('Catatan (Opsional)', 'Notes (Optional)');
  String get saveService => t('Simpan Riwayat Servis', 'Save Service Log');
  String get serviceSaved => t('Riwayat servis & pengingat diperbarui!', 'Service & reminder updated!');
  String get noServiceYet => t(
        'Belum ada riwayat servis untuk kendaraan ini.',
        'No service records logged for this vehicle yet.',
      );
  String get copyToClipboard => t('Salin Ringkasan', 'Copy Summary');
  String get copiedSuccess => t(
        'Ringkasan Buku Servis berhasil disalin ke clipboard!',
        'Service Book summary copied to clipboard!',
      );
  String get exportModalTitle => t('Ringkasan Buku Servis', 'Service Book Summary');

  // Garage & Pro Pass
  String get garageTabTitle => t('Garasi Kendaraan', 'Vehicle Garage');
  String get addVehicle => t('Tambah Kendaraan', 'Add Vehicle');
  String get editVehicle => t('Edit Kendaraan', 'Edit Vehicle');
  String get vehicleNameLabel => t('Nama Kendaraan', 'Vehicle Name');
  String get plateNumberLabel => t('Plat Nomor', 'License Plate');
  String get taxDueDateLabel => t('Jatuh Tempo Pajak STNK', 'Tax / STNK Due Date');
  String get vehicleTypeLabel => t('Jenis Kendaraan', 'Vehicle Type');
  String get activeBadge => t('Aktif', 'Active');
  String get setActive => t('Pilih', 'Select');
  String get saveVehicle => t('Simpan Kendaraan', 'Save Vehicle');
  String get vehicleTypeChangeWarning => t(
        'Mengubah jenis kendaraan akan mereset riwayat bensin & servis unit ini, lalu membuat ulang acuan awal sesuai standar jenis baru.',
        'Changing vehicle type will reset this unit\'s fuel & service history and recreate initial baselines for the new type.',
      );
  String get vehicleTypeChangeDialogTitle => t(
        'Ubah Jenis Kendaraan & Reset Data?',
        'Change Vehicle Type & Reset Data?',
      );
  String get vehicleTypeChangeDialogBody => t(
        'Semua catatan bensin dan riwayat servis sebelumnya untuk kendaraan ini akan direset dan dibuat ulang seperti pengisian data master awal.',
        'All previous fuel logs and service records for this vehicle will be reset and recreated like initial master setup.',
      );
  String get confirmResetAndSave => t('Reset & Simpan', 'Reset & Save');
  String get deleteConfirmTitle => t('Hapus Kendaraan?', 'Delete Vehicle?');
  String get deleteConfirmBody => t(
        'Semua catatan bensin dan servis untuk kendaraan ini juga akan dihapus.',
        'All fuel and service logs for this vehicle will also be removed.',
      );
  String get cancel => t('Batal', 'Cancel');
  String get delete => t('Hapus', 'Delete');
  String get close => t('Tutup', 'Close');
  String get settingsSection => t('Preferensi & Offline Data', 'Preferences & Offline Data');
  String get languageLabel => t('Bahasa Aplikasi', 'App Language');
  String get currencyLabel => t('Mata Uang', 'Currency');
  String get chooseLanguageTitle => t('Pilih Bahasa', 'Choose Language');
  String get chooseCurrencyTitle => t('Pilih Mata Uang', 'Choose Currency');

  // Pro Pass Modal
  String get proModalTitle => t('Upgrade ke GarageLog Pro Pass', 'Upgrade to GarageLog Pro Pass');
  String get proModalSubtitle => t(
        'Bayar sekali seumur hidup. Tanpa langganan bulanan, 100% offline.',
        'One-time purchase for life. No subscriptions, 100% offline.',
      );
  String get proLimitNote => t(
        'Paket Gratis mendukung hingga 2 kendaraan. Buka Pro Pass untuk kendaraan ke-3 dan seterusnya.',
        'Free plan includes up to 2 vehicles. Unlock Pro Pass for 3rd+ vehicles.',
      );
  String get proFeature1 => t('Garasi Motor & Mobil Tanpa Batas', 'Unlimited Motorcycles & Cars');
  String get proFeature2 => t('Stok Sparepart & Peralatan Tanpa Batas', 'Unlimited Garage Stock & Tools');
  String get proFeature3 => t('Bebas Iklan (Ad-Free) & Ekspor Buku Servis', 'Ad-Free Experience & Resale Service Book');
  String get proPrice => currency.proPriceDisplay;
  String get proBuyCta => t(
        'Beli Pro Pass Sekali Bayar',
        'Buy One-Time Pro Pass',
      );
  String get proStoreHint => t(
        'Pembelian Pro Pass diproses melalui Google Play Billing / App Store. Coba lagi saat koneksi tersedia.',
        'Pro Pass purchases are processed via Google Play Billing / App Store. Please try again when connected.',
      );
  String get proProductPending => t(
        'Produk Pro Pass (garagelog_pro_pass) belum aktif di Play Console. Aktifkan di Play Console terlebih dahulu.',
        'Pro Pass product (garagelog_pro_pass) is not live on Play Console yet. Activate it in Play Console first.',
      );
  String get proStoreUnavailable => t(
        'Pembelian Google Play / App Store hanya tersedia saat dijalankan sebagai aplikasi native di HP.',
        'Google Play / App Store billing is only available when installed natively on a mobile device.',
      );
  String get restorePurchaseCta => t('Pulihkan Pembelian', 'Restore Purchase');
  String get restorePurchaseChecked => t(
        'Memeriksa riwayat pembelian Google Play / App Store Anda...',
        'Checking your Google Play / App Store purchase history...',
      );

  // About & Privacy Policy
  String get aboutPrivacyTitle => t('Tentang & Kebijakan Privasi', 'About & Privacy Policy');
  String get appVersionLabel => t('Versi', 'Version');
  String get privacyLocalTitle => t('100% Penyimpanan Lokal', '100% Local Storage');
  String get privacyLocalBody => t(
        'Data kendaraan, catatan bensin, riwayat servis, stok garasi, dan foto nota tersimpan lokal di perangkat Anda — tidak dikirim ke server kami.',
        'Vehicles, fuel logs, service history, garage stock, and receipt photos stay locally on your device — never uploaded to our servers.',
      );
  String get privacyCameraTitle => t('Kamera & Scan Nota On-Device', 'Camera & On-Device OCR');
  String get privacyCameraBody => t(
        'Akses kamera/galeri hanya dipakai saat Anda melampirkan atau memindai nota servis menggunakan Google ML Kit langsung di perangkat.',
        'Camera/photo access is only used when attaching or scanning workshop receipts via on-device Google ML Kit.',
      );
  String get privacyAdsTitle => t('Iklan Google AdMob', 'Google AdMob Advertising');
  String get privacyAdsBody => t(
        'Versi gratis menampilkan iklan Banner, Native & Interstitial dari Google AdMob (dapat menggunakan Advertising ID). Pemilik Pro Pass bebas iklan.',
        'The free version shows Banner, Native & Interstitial ads via Google AdMob (which may use Advertising ID). Pro Pass removes all ads.',
      );
  String get privacyBillingTitle => t('Pembelian Pro Pass', 'Pro Pass Purchases');
  String get privacyBillingBody => t(
        'Pembayaran Pro Pass diproses aman melalui Google Play Billing / Apple App Store. Kami tidak menyimpan data kartu pembayaran Anda.',
        'Pro Pass purchases are processed securely by Google Play Billing / Apple App Store. We never store payment credentials.',
      );
  String get proUnlockedBanner => t(
        'Pro Pass Aktif — Kendaraan & Stok Tanpa Batas',
        'Pro Pass Active — Unlimited Vehicles & Stock',
      );
  String get proUpgradeBanner => t(
        'Buka Pro Pass (Bayar Sekali)',
        'Unlock Pro Pass (One-Time)',
      );

  // Garage Stock & Tools
  String get subTabVehicles => t('Unit Kendaraan', 'Vehicles');
  String get subTabStock => t('Stok & Alat', 'Stock & Tools');
  String get inventoryTitle => t('Stok & Peralatan Garasi', 'Garage Stock & Tools');
  String get addInventoryItem => t('Tambah Stok / Alat', 'Add Stock / Tool');
  String get editInventoryItem => t('Edit Item Garasi', 'Edit Garage Item');
  String get typeConsumable => t('Sparepart / Oli', 'Parts / Fluids');
  String get typeTool => t('Peralatan (Tools)', 'Tools');
  String get itemNameLabel => t('Nama Barang / Alat', 'Item / Tool Name');
  String get quantityLabel => t('Jumlah Stok', 'Quantity');
  String get minStockLabel => t('Batas Hampir Habis', 'Low Stock Alert');
  String get unitLabel => t('Satuan (botol/pcs/set)', 'Unit (bottle/pcs/set)');
  String get unitPriceLabel => t('Harga Satuan (Opsional)', 'Unit Price (Optional)');
  String get locationLabel => t('Lokasi Simpan (Rak/Box)', 'Storage Location');
  String get saveItem => t('Simpan Item', 'Save Item');
  String get stockSafe => t('Stok Aman', 'In Stock');
  String get stockLow => t('Hampir Habis', 'Low Stock');
  String get stockEmpty => t('Habis', 'Out of Stock');
  String get toolAvailable => t('Tersedia', 'Available');
  String get toolBorrowed => t('Dipinjam', 'Loaned Out');
  String get loanTool => t('Catat Pinjam', 'Loan Tool');
  String get returnTool => t('Kembalikan', 'Mark Returned');
  String get borrowerNameLabel => t('Nama Peminjam', 'Borrower Name');
  String get borrowedByPrefix => t('Dipinjam', 'Loaned to');
  String get noInventoryYet => t(
        'Belum ada stok sparepart atau peralatan tercatat.',
        'No garage parts or tools tracked yet.',
      );
  String get proStockLimitNote => t(
        'Paket Gratis mendukung hingga 10 item stok/alat. Buka Pro Pass untuk inventaris garasi tanpa batas.',
        'Free plan includes up to 10 stock/tool items. Unlock Pro Pass for unlimited garage inventory.',
      );
  String get useFromStockTitle => t(
        'Pakai dari Stok Garasi (Opsional)',
        'Use from Garage Stock (Optional)',
      );
  String get useFromStockHint => t(
        'Pilih item untuk otomatis kurangi stok (-1) & isi biaya',
        'Select items to auto-deduct stock (-1) & estimate cost',
      );
  String get stockSummaryConsumables => t('Stok Part', 'Parts');
  String get stockSummaryLow => t('Menipis', 'Low');
  String get stockSummaryLoaned => t('Dipinjam', 'Loaned');

  // Backup & Restore Offline JSON
  String get backupRestoreTitle => t('Backup & Restore Offline (.json)', 'Offline Backup & Restore (.json)');
  String get backupRestoreSubtitle => t(
        'Amankan atau pindahkan data antar HP 100% offline',
        'Back up or migrate data across devices 100% offline',
      );
  String get backupTabLabel => t('Ekspor Backup', 'Export Backup');
  String get restoreTabLabel => t('Pulihkan Data', 'Restore Data');
  String get copyBackupJson => t('Salin Backup JSON', 'Copy Backup JSON');
  String get backupCopied => t(
        'Backup JSON berhasil disalin! Simpan di catatan/Drive Anda.',
        'Backup JSON copied! Save it safely in your notes or Drive.',
      );
  String get pasteBackupHint => t(
        'Tempel (paste) teks Backup JSON GarageLog di sini...',
        'Paste GarageLog Backup JSON text here...',
      );
  String get pasteFromClipboard => t('Tempel dari Clipboard', 'Paste from Clipboard');
  String get restoreNow => t('Pulihkan Sekarang', 'Restore Now');
  String get restoreSuccess => t(
        'Data garasi berhasil dipulihkan dari backup!',
        'Garage data restored successfully from backup!',
      );
  String get restoreInvalid => t(
        'Format JSON backup tidak valid. Pastikan salin secara utuh.',
        'Invalid backup JSON format. Please paste the complete backup.',
      );
  String get restoreWarning => t(
        'Memulihkan backup akan mengganti data lokal saat ini dengan isi file backup.',
        'Restoring a backup will replace your current local data with the backup contents.',
      );

  // First-Install Master Data Setup
  String get setupWelcomeTitle => t('Selamat Datang di GarageLog', 'Welcome to GarageLog');
  String get setupWelcomeSubtitle => t(
        'Atur data master garasi & kendaraan pertama Anda sekali saja. 100% tersimpan offline di perangkat.',
        'Set up your garage master data & first vehicle once. 100% stored offline on your device.',
      );
  String get setupSectionProfile => t('1. Data Master Garasi', '1. Garage Master Profile');
  String get setupSectionVehicle => t('2. Kendaraan Pertama Anda', '2. Your First Vehicle');
  String get setupSectionIntervals => t('3. Standar Interval Pengingat', '3. Default Reminder Intervals');
  String get garageNameLabel => t('Nama Garasi / Pemilik', 'Garage / Owner Name');
  String get defaultWorkshopLabel => t('Bengkel Langganan Default (Opsional)', 'Default Workshop (Optional)');
  String get defaultFuelLabel => t('Jenis BBM Utama', 'Default Fuel Type');
  String get baselineToggleTitle => t(
        'Mulai status servis dari odometer sekarang',
        'Start service tracking from current odometer',
      );
  String get baselineToggleSubtitle => t(
        'Otomatis buat acuan awal Ganti Oli, Servis Rutin & Rem/Ban di KM saat ini.',
        'Creates initial Oil, Routine & Brakes baseline at your current odometer.',
      );
  String get startUsingApp => t('Simpan & Masuk ke Dashboard', 'Save & Open Dashboard');
  String get editMasterData => t('Edit Data Master Garasi', 'Edit Garage Master Data');
  String get masterDataSaved => t('Data master garasi diperbarui!', 'Garage master data updated!');
  String get intervalKmHint => t('+KM', '+KM');
  String get intervalMonthHint => t('+Bln', '+Mo');
  String get initialBaselineTitle => t('Acuan Awal', 'Initial Baseline');

  // Offline Photo Receipt & OCR Auto-Fill
  String get scanReceiptTitle => t('Scan Foto Nota Otomatis', 'Auto-Scan Receipt Photo');
  String get scanReceiptSubtitle => t(
        'Foto nota bengkel -> otomatis isi item, biaya, bengkel & KM (100% offline)',
        'Snap workshop receipt -> auto-fills service, cost, shop & KM (100% offline)',
      );
  String get pickFromCamera => t('Kamera', 'Camera');
  String get pickFromGallery => t('Galeri', 'Gallery');
  String get smartPasteReceipt => t('Tempel Teks Nota', 'Paste Receipt Text');
  String get scanningReceipt => t('Membaca teks nota secara offline...', 'Scanning receipt offline...');
  String get scanAutoFilled => t(
        'Data servis berhasil diekstrak otomatis dari nota! Silakan cek sebelum simpan.',
        'Service details auto-filled from receipt! Please review before saving.',
      );
  String get scanNoTextFound => t(
        'Foto nota terlampir, tapi teks kurang terbaca. Silakan lengkapi manual.',
        'Receipt photo attached, but text was unclear. Please fill in manually.',
      );
  String get scanWebHint => t(
        'Foto nota terlampir. Silakan cek atau lengkapi detail servis secara manual.',
        'Receipt photo attached. Please review or complete service details manually.',
      );
  String get pasteReceiptDialogTitle => t('Tempel Teks Nota Bengkel', 'Paste Workshop Receipt Text');
  String get pasteReceiptHint => t(
        'Tempel teks nota/struk bengkel di sini...',
        'Paste workshop receipt text here...',
      );
  String get parseReceiptNow => t('Ekstrak Otomatis', 'Auto-Fill Form');
  String get receiptAttachedBadge => t('Foto Nota', 'Receipt');
  String get viewReceiptPhoto => t('Lihat Foto Nota', 'View Receipt Photo');
  String get removePhoto => t('Hapus Foto', 'Remove Photo');

  // Top Sparepart Brands Dashboard
  String get topBrandsTitle => t('Merek Sparepart Favorit', 'Top Sparepart Brands');
  String get topBrandsSubtitle => t(
        'Merek oli & sparepart yang paling sering dipakai',
        'Most frequently used oil & sparepart brands',
      );
  String get partBrandLabel => t('Merek Sparepart / Oli (Opsional)', 'Sparepart / Oil Brand (Optional)');
  String get partBrandHint => t('Contoh: Motul, AHM Oil, Nissin, Michelin', 'e.g. Motul, Shell, Brembo, Michelin');
  String get brandUsedSuffix => t('x dipakai', 'x used');
  String get topBrandBadge => t('Favorit #1', '#1 Favorite');
  String get scopeActiveVehicle => t('Unit Ini', 'This Unit');
  String get scopeAllGarage => t('Semua Garasi', 'All Garage');
  String get noBrandDataYet => t(
        'Isi merek sparepart saat mencatat servis untuk melihat peringkat merek andalan Anda.',
        'Add a sparepart brand when logging services to see your top brands ranking.',
      );

  // Local Push Notifications (Offline)
  String get notifSectionTitle => t('Push Notification Pengingat', 'Reminder Push Notifications');
  String get notifToggleLabel => t('Aktifkan Notifikasi Pengingat', 'Enable Reminder Notifications');
  String get notifToggleSubtitle => t(
        'Otomatis ingatkan H-14 & H-3 Pajak STNK serta H-3 jadwal servis (100% offline)',
        'Auto-alerts 14d & 3d before STNK tax and 3d before scheduled service (100% offline)',
      );
  String get notifScheduledSuffix => t('pengingat terjadwal', 'reminders scheduled');

  // Validation
  String get requiredField => t('Wajib diisi', 'Required');
  String get invalidNumber => t('Masukkan angka yang valid', 'Enter a valid number');
  String get mustBeGreaterZero => t('Harus lebih dari 0', 'Must be greater than 0');

  // Formatting helpers
  String formatKm(int km) {
    final sep = currency.usesDotThousands ? '.' : ',';
    return '${_groupInt(km, sep)} km';
  }

  String formatNumber(num value, {int decimals = 1}) {
    final fixed = value.toStringAsFixed(decimals);
    if (currency.usesDotThousands) {
      return fixed.replaceAll('.', ',');
    }
    return fixed;
  }

  String formatCurrency(double amount, {bool allowDecimalsForUsd = true}) {
    final neg = amount < 0;
    final absVal = amount.abs();
    final thouSep = currency.usesDotThousands ? '.' : ',';
    final decSep = currency.usesDotThousands ? ',' : '.';

    String formattedNumber;
    if (currency.zeroDecimal) {
      formattedNumber = _groupInt(absVal.round(), thouSep);
    } else if ((!allowDecimalsForUsd && absVal >= 100) || absVal >= 1000) {
      formattedNumber = _groupInt(absVal.round(), thouSep);
    } else {
      final parts = absVal.toStringAsFixed(2).split('.');
      final intPart = _groupInt(int.parse(parts[0]), thouSep);
      formattedNumber = '$intPart$decSep${parts[1]}';
    }

    final sign = neg ? '-' : '';
    if (currency.symbolAfter) {
      return '$sign$formattedNumber ${currency.symbol}';
    }
    final spacer = currency.spaceAfterSymbol ? ' ' : '';
    return '$sign${currency.symbol}$spacer$formattedNumber';
  }

  List<String> get _monthNames {
    switch (language) {
      case AppLanguage.id:
      case AppLanguage.ms:
        return const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'Mei',
          'Jun',
          'Jul',
          'Agu',
          'Sep',
          'Okt',
          'Nov',
          'Des',
        ];
      case AppLanguage.es:
        return const [
          'Ene',
          'Feb',
          'Mar',
          'Abr',
          'May',
          'Jun',
          'Jul',
          'Ago',
          'Sep',
          'Oct',
          'Nov',
          'Dic',
        ];
      case AppLanguage.ja:
        return const [
          '1月',
          '2月',
          '3月',
          '4月',
          '5月',
          '6月',
          '7月',
          '8月',
          '9月',
          '10月',
          '11月',
          '12月',
        ];
      case AppLanguage.th:
        return const [
          'ม.ค.',
          'ก.พ.',
          'มี.ค.',
          'เม.ย.',
          'พ.ค.',
          'มิ.ย.',
          'ก.ค.',
          'ส.ค.',
          'ก.ย.',
          'ต.ค.',
          'พ.ย.',
          'ธ.ค.',
        ];
      case AppLanguage.vi:
        return const [
          'Th1',
          'Th2',
          'Th3',
          'Th4',
          'Th5',
          'Th6',
          'Th7',
          'Th8',
          'Th9',
          'Th10',
          'Th11',
          'Th12',
        ];
      case AppLanguage.en:
        return const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
    }
  }

  String formatDate(DateTime date) {
    final m = _monthNames[date.month - 1];
    if (language == AppLanguage.ja) {
      return '${date.year}年$m${date.day}日';
    }
    return '${date.day} $m ${date.year}';
  }

  String formatShortDate(DateTime date) {
    final m = _monthNames[date.month - 1];
    if (language == AppLanguage.ja) {
      return '$m${date.day}日';
    }
    return '${date.day} $m';
  }

  static String _groupInt(int value, String sep) {
    final s = value.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final remaining = s.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buf.write(sep);
      }
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
