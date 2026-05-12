class ApiEndpoints {
  // Base URL - change this to your production/staging URL
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://apps.digileven.id',
  );

  // Auth
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String me = '/api/auth/me';

  // Kiosk Presensi
  static const String kioskConfig = '/api/v1/kiosk/config';
  static const String kioskResolve = '/api/v1/kiosk/scan/resolve';
  static const String kioskScan = '/api/v1/kiosk/scan';

  // Presensi Kelas
  static const String absensiKelas = '/api/v1/guru/absensi-kelas';

  // Jurnal Mengajar
  static const String jurnal = '/api/v1/guru/jurnal';

  // Jurnal Kinerja
  static const String kinerja = '/api/v1/guru/kinerja';

  // Asesmen & Capaian
  static const String assessments = '/api/v1/guru/assessments';
  static const String scores = '/api/v1/guru/scores';

  // Piket
  static const String piketOverview = '/api/v1/piket/overview';
  static const String piketPatrol = '/api/v1/piket/patrol-logs';
  static const String piketLeavePermits = '/api/v1/piket/leave-permits';
  static const String piketIncident = '/api/v1/piket/incidents';

  // Monitoring
  static const String monitoring = '/api/v1/guru-wali/monitoring';

  // Eskalasi
  static const String eskalasi = '/api/v1/guru-wali/eskalasi';

  // Notifikasi
  static const String notifications = '/api/v1/mobile/notifications';
  static const String notificationsRead = '/api/v1/mobile/notifications/read';

  // Device (FCM)
  static const String deviceRegister = '/api/v1/mobile/devices/register';

  // Public Announcements
  static const String announcementFeed = '/api/public/humas/announcement-feed';

  // Public Complaints
  static const String complaintSubmit = '/api/public/humas/complaints';
}
