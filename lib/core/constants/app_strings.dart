class AppStrings {
  // App
  static const String appName = 'Digileven';
  static const String appVersion = '1.0.0';

  // Auth
  static const String loginTitle = 'Masuk ke Digileven';
  static const String emailHint = 'Email';
  static const String passwordHint = 'Password';
  static const String loginButton = 'Masuk';
  static const String logoutButton = 'Keluar';
  static const String loginError = 'Email atau password salah';
  static const String loginValidationError = 'Email dan password wajib diisi';

  // Navigation (sesuai sidebar sistem)
  static const String navHome = 'Home';
  static const String navPresensiKelas = 'Presensi Kelas';
  static const String navKioskPresensi = 'Kiosk Presensi';
  static const String navJurnalMengajar = 'Jurnal Mengajar';
  static const String navJurnalKinerja = 'Jurnal Kinerja';
  static const String navAsesmenCapaian = 'Asesmen & Capaian';
  static const String navPiketHarian = 'Piket Harian';
  static const String navPresensiMurid = 'Presensi Murid';
  static const String navMonitoringMurid = 'Monitoring Murid';
  static const String navMonitoring = 'Monitoring';
  static const String navJurnalKelas = 'Jurnal Kelas';
  static const String navEskalasi = 'Eskalasi';
  static const String navNilaiSaya = 'Nilai Saya';
  static const String navJadwal = 'Jadwal';
  static const String navKehadiran = 'Kehadiran';
  static const String navProfil = 'Profil';

  // Kiosk Presensi
  static const String kioskTitle = 'Kiosk Presensi';
  static const String kioskScanQR = 'Arahkan ke QR siswa';
  static const String kioskManualHint = 'Atau ketik NISN';
  static const String kioskQRCode = 'QR Code';
  static const String kioskManual = 'Manual';
  static const String kioskStatsTepat = 'Tepat Waktu';
  static const String kioskStatsTelat = 'Terlambat';
  static const String kioskStatsTotal = 'Total';
  static const String kioskScanHistory = 'Scan Terakhir';
  static const String kioskSuccess = 'BERHASIL';
  static const String kioskDuplicate = 'SUDAH ABSEN';
  static const String kioskError = 'GAGAL';
  static const String kioskTepatWaktu = 'Tepat Waktu';
  static const String kioskTerlambat = 'Terlambat';

  // Presensi Kelas
  static const String presensiTitle = 'Presensi Kelas';
  static const String presensiAllPresent = 'Semua Hadir';
  static const String presensiSave = 'SIMPAN';
  static const String presensiHadir = 'Hadir';
  static const String presensiSakit = 'Sakit';
  static const String presensiIzin = 'Izin';
  static const String presensiAlpha = 'Alpha';
  static const String presensiNote = 'Catatan';

  // Jurnal Mengajar
  static const String jurnalTitle = 'Jurnal Mengajar';
  static const String jurnalMateri = 'Materi yang diajarkan';
  static const String jurnalTP = 'TP yang dicapai';
  static const String jurnalPemahaman = 'Pemahaman siswa';
  static const String jurnalCatatan = 'Catatan';
  static const String jurnalFoto = 'Foto kegiatan';
  static const String jurnalSave = 'SIMPAN';

  // Jurnal Kinerja
  static const String kinerjaTitle = 'Jurnal Kinerja';
  static const String kinerjaAdd = 'Tambah Kegiatan';
  static const String kinerjaKategori = 'Kategori';
  static const String kinerjaJudul = 'Judul';
  static const String kinerjaDeskripsi = 'Deskripsi';
  static const String kinerjaDurasi = 'Durasi (menit)';
  static const String kinerjaRefleksi = 'Refleksi';
  static const String kinerjaSave = 'SIMPAN';
  static const String kinerjaAutoSync = 'Auto-sync';
  static const String kinerjaHarian = 'Harian';
  static const String kinerjaMingguan = 'Mingguan';
  static const String kinerjaBulanan = 'Bulanan';

  // Asesmen & Capaian
  static const String assessmentTitle = 'Asesmen & Capaian';
  static const String assessmentInput = 'Input Nilai';
  static const String assessmentSave = 'SIMPAN';
  static const String assessmentUH = 'UH';
  static const String assessmentUTS = 'UTS';
  static const String assessmentUAS = 'UAS';
  static const String assessmentTugas = 'Tugas';
  static const String assessmentPraktik = 'Praktik';

  // Piket
  static const String piketTitle = 'Piket Harian';
  static const String piketPatrolLog = 'Patrol Log';
  static const String piketIzinKeluar = 'Izin Keluar';
  static const String piketLaporanInsiden = 'Laporan Insiden';
  static const String piketAddPatrol = 'Tambah Patrol';

  // Izin Keluar
  static const String izinKeluarTitle = 'Input Izin Keluar';
  static const String izinKeluarJenis = 'Jenis';
  static const String izinKeluarKeluar = 'Keluar (pulang)';
  static const String izinKeluarSementara = 'Sementara';
  static const String izinKeluarAlasan = 'Alasan';
  static const String izinKeluarDijemput = 'Dijemput oleh';
  static const String izinKeluarCatatan = 'Catatan';
  static const String izinKeluarSave = 'SIMPAN';

  // Laporan Insiden
  static const String incidentTitle = 'Laporan Insiden';
  static const String incidentSiswa = 'Siswa';
  static const String incidentJenis = 'Jenis pelanggaran';
  static const String incidentKeterangan = 'Keterangan';
  static const String incidentFoto = 'Foto bukti';
  static const String incidentSubmit = 'KIRIM';

  // Common
  static const String loading = 'Memuat...';
  static const String error = 'Terjadi kesalahan';
  static const String retry = 'Coba Lagi';
  static const String save = 'Simpan';
  static const String cancel = 'Batal';
  static const String delete = 'Hapus';
  static const String edit = 'Edit';
  static const String search = 'Cari';
  static const String searchHint = 'Cari siswa...';
  static const String noData = 'Tidak ada data';
  static const String offline = 'Tidak ada koneksi internet';
  static const String syncPending = 'Menunggu sinkronisasi';
  static const String syncSuccess = 'Sinkronisasi berhasil';
  static const String syncError = 'Sinkronisasi gagal';

  // Voice Announcements (sama seperti web kiosk)
  static const String voiceSuccess = 'Absensi berhasil';
  static const String voiceDuplicate = 'sudah absen hari ini';
  static const String voiceNotFound = 'Siswa tidak dikenali';
  static const String voiceError = 'Terjadi kesalahan';
  static const String voiceTepatWaktu = 'Tepat waktu';
  static const String voiceTerlambat = 'Terlambat';
  static const String voiceKelas = 'Kelas';
}
