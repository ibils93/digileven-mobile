import '../../core/auth/auth_service.dart';

class FeatureAccess {
  final String route;
  final String label;
  final Set<String> allowedRoles;
  final Set<String> allowedPenugasan;
  final bool requireAnyRole;

  const FeatureAccess({
    required this.route,
    required this.label,
    this.allowedRoles = const {},
    this.allowedPenugasan = const {},
    this.requireAnyRole = false,
  });

  bool canAccess(UserModel user) {
    if (allowedRoles.isEmpty && allowedPenugasan.isEmpty) return true;

    if (allowedRoles.contains(user.role)) return true;
    if (allowedPenugasan.any((p) => user.penugasan.contains(p))) return true;

    return false;
  }
}

class RoleGuard {
  static const Map<String, FeatureAccess> features = {
    'attendance': FeatureAccess(
      route: '/attendance',
      label: 'Presensi Kelas',
      allowedRoles: {'guru'},
      allowedPenugasan: {'guru-piket', 'wali-kelas', 'guru-wali'},
    ),
    'attendance-history': FeatureAccess(
      route: '/attendance-history',
      label: 'Riwayat Absensi',
      allowedRoles: {'guru', 'siswa'},
      allowedPenugasan: {'guru-piket', 'wali-kelas', 'guru-wali', 'guru-bk'},
    ),
    'journal': FeatureAccess(
      route: '/journal',
      label: 'Jurnal Mengajar',
      allowedRoles: {'guru'},
      allowedPenugasan: {'guru-piket', 'wali-kelas', 'guru-wali'},
    ),
    'kinerja': FeatureAccess(
      route: '/kinerja',
      label: 'Jurnal Kinerja',
      allowedRoles: {'guru'},
      allowedPenugasan: {'guru-piket', 'wali-kelas', 'guru-wali'},
    ),
    'assessment': FeatureAccess(
      route: '/assessment',
      label: 'Asesmen',
      allowedRoles: {'guru'},
      allowedPenugasan: {'guru-piket', 'wali-kelas', 'guru-wali'},
    ),
    'piket': FeatureAccess(
      route: '/piket',
      label: 'Piket Harian',
      allowedPenugasan: {'guru-piket'},
    ),
    'kiosk': FeatureAccess(
      route: '/kiosk',
      label: 'Kiosk Presensi',
      allowedPenugasan: {'guru-piket'},
    ),
    'incident': FeatureAccess(
      route: '/incident',
      label: 'Laporan Insiden',
      allowedPenugasan: {'guru-piket', 'guru-bk'},
    ),
    'monitoring': FeatureAccess(
      route: '/monitoring',
      label: 'Monitoring',
      allowedPenugasan: {'wali-kelas', 'guru-wali', 'guru-bk', 'kepala'},
    ),
    'escalation': FeatureAccess(
      route: '/escalation',
      label: 'Eskalasi',
      allowedPenugasan: {'guru-bk', 'guru-wali', 'wali-kelas'},
    ),
    'grades': FeatureAccess(
      route: '/grades',
      label: 'Nilai Saya',
      allowedRoles: {'guru', 'siswa'},
      allowedPenugasan: {'wali-kelas', 'guru-bk'},
    ),
    'schedule': FeatureAccess(
      route: '/schedule',
      label: 'Jadwal',
      allowedRoles: {'guru', 'siswa'},
      allowedPenugasan: {'guru-piket', 'wali-kelas', 'guru-wali'},
    ),
    'rapor': FeatureAccess(
      route: '/rapor',
      label: 'Rapor Digital',
      allowedRoles: {'guru', 'siswa'},
      allowedPenugasan: {'wali-kelas', 'guru-wali'},
    ),
    'sarpras': FeatureAccess(
      route: '/sarpras',
      label: 'Sarana & Prasarana',
      allowedRoles: {'guru', 'tendik'},
      allowedPenugasan: {'kepala', 'wakamad-sarpras', 'staff-sarpras'},
    ),
    'keuangan': FeatureAccess(
      route: '/keuangan',
      label: 'Keuangan',
      allowedRoles: {'guru', 'tendik'},
      allowedPenugasan: {'kepala', 'kepala-tu', 'staff-pmbm'},
    ),
    'perpustakaan': FeatureAccess(
      route: '/perpustakaan',
      label: 'Perpustakaan',
      allowedRoles: {'guru', 'siswa', 'tendik'},
    ),
    'berita': FeatureAccess(
      route: '/berita',
      label: 'Berita & Artikel',
      allowedRoles: {'guru', 'siswa', 'tendik'},
    ),
    'forum': FeatureAccess(
      route: '/forum',
      label: 'Forum',
      allowedRoles: {'guru', 'siswa', 'tendik'},
    ),
    'complaint': FeatureAccess(
      route: '/complaint',
      label: 'Pengaduan',
      allowedRoles: {'guru', 'siswa', 'tendik'},
    ),
    'announcement': FeatureAccess(
      route: '/announcement',
      label: 'Pengumuman',
      allowedRoles: {'guru', 'siswa', 'tendik'},
    ),
    'notifications': FeatureAccess(
      route: '/notifications',
      label: 'Notifikasi',
      allowedRoles: {'guru', 'siswa', 'tendik'},
    ),
    'settings': FeatureAccess(
      route: '/settings',
      label: 'Pengaturan',
      allowedRoles: {'guru', 'siswa', 'tendik'},
    ),
    'profile': FeatureAccess(
      route: '/profile',
      label: 'Profil',
      allowedRoles: {'guru', 'siswa', 'tendik'},
    ),
  };

  static bool canAccessFeature(UserModel user, String featureKey) {
    final feature = features[featureKey];
    if (feature == null) return true;
    return feature.canAccess(user);
  }

  static bool canAccessRoute(UserModel user, String route) {
    final entry = features.entries.firstWhere(
      (e) => e.value.route == route,
      orElse: () => MapEntry('', FeatureAccess(route: route, label: '')),
    );
    if (entry.key.isEmpty) return true;
    return entry.value.canAccess(user);
  }

  static Map<String, FeatureAccess> getAccessibleFeatures(UserModel user) {
    final result = <String, FeatureAccess>{};
    for (final entry in features.entries) {
      if (entry.value.canAccess(user)) {
        result[entry.key] = entry.value;
      }
    }
    return result;
  }

  static String getHomeRoute(UserModel user) {
    if (user.penugasan.contains('guru-piket')) return '/home-guru-piket';
    if (user.penugasan.contains('wali-kelas')) return '/home';
    if (user.penugasan.contains('guru-bk')) return '/home';
    if (user.penugasan.contains('guru-wali')) return '/home';
    if (user.role == 'siswa') return '/home-siswa';
    if (user.role == 'guru') return '/home-guru';
    return '/home';
  }

  static List<String> getBottomNavRoutes(UserModel user) {
    final routes = <String>[];

    routes.add(getHomeRoute(user));

    if (user.penugasan.contains('guru-piket')) {
      routes.addAll(['/kiosk', '/piket']);
    }

    if (user.role == 'guru' || user.penugasan.contains('guru-piket') || user.penugasan.contains('wali-kelas')) {
      routes.addAll(['/attendance', '/journal', '/kinerja']);
    }

    if (user.penugasan.contains('wali-kelas') || user.penugasan.contains('guru-wali')) {
      if (!routes.contains('/monitoring')) routes.add('/monitoring');
    }

    if (user.penugasan.contains('guru-bk')) {
      routes.addAll(['/monitoring', '/escalation']);
    }

    if (user.role == 'siswa') {
      routes.addAll(['/grades', '/schedule', '/attendance-history']);
    }

    if (!routes.contains('/profile')) routes.add('/profile');

    return routes.toSet().toList();
  }
}
