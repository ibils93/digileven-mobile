import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/auth/auth_service.dart';
import '../core/utils/role_guard.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/home/presentation/screens/public_home_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/home/presentation/screens/guru_home_screen.dart';
import '../features/home/presentation/screens/guru_piket_home_screen.dart';
import '../features/home/presentation/screens/siswa_home_screen.dart';
import '../features/kiosk/presentation/screens/kiosk_screen.dart';
import '../features/attendance/presentation/screens/attendance_screen.dart';
import '../features/journal/presentation/screens/journal_screen.dart';
import '../features/kinerja/presentation/screens/kinerja_screen.dart';
import '../features/assessment/presentation/screens/assessment_screen.dart';
import '../features/piket/presentation/screens/piket_screen.dart';
import '../features/monitoring/presentation/screens/monitoring_screen.dart';
import '../features/escalation/presentation/screens/escalation_screen.dart';
import '../features/notification/presentation/screens/notification_screen.dart';
import '../features/complaint/presentation/screens/complaint_screen.dart';
import '../features/incident/presentation/screens/incident_screen.dart';
import '../features/announcement/presentation/screens/announcement_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/attendance_history/presentation/screens/attendance_history_screen.dart';
import '../features/schedule/presentation/screens/schedule_screen.dart';
import '../features/rapor/presentation/screens/rapor_screen.dart';
import '../features/sarpras/presentation/screens/sarpras_screen.dart';
import '../features/berita/presentation/screens/berita_screen.dart';
import '../features/keuangan/presentation/screens/keuangan_screen.dart';
import '../features/perpustakaan/presentation/screens/perpustakaan_screen.dart';
import '../features/forum/presentation/screens/forum_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../shared/widgets/app_scaffold.dart';
import '../shared/providers/sync_provider.dart';
import '../shared/screens/access_denied_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String dashboard = '/home';
  static const String kiosk = '/kiosk';
  static const String attendance = '/attendance';
  static const String journal = '/journal';
  static const String kinerja = '/kinerja';
  static const String assessment = '/assessment';
  static const String piket = '/piket';
  static const String monitoring = '/monitoring';
  static const String escalation = '/escalation';
  static const String notifications = '/notifications';
  static const String complaint = '/complaint';
  static const String incident = '/incident';
  static const String announcement = '/announcement';
  static const String settings = '/settings';
  static const String attendanceHistory = '/attendance-history';
  static const String schedule = '/schedule';
  static const String rapor = '/rapor';
  static const String sarpras = '/sarpras';
  static const String berita = '/berita';
  static const String keuangan = '/keuangan';
  static const String perpustakaan = '/perpustakaan';
  static const String forum = '/forum';

  static GoRouter createRouter({
    required bool isLoggedIn,
    UserModel? user,
  }) {
    return GoRouter(
      initialLocation: home,
      redirect: (context, state) {
        final path = state.matchedLocation;
        final uri = state.uri;

        if (path == home || path == login) {
          if (isLoggedIn && path == login) {
            final redirect = uri.queryParameters['redirect'];
            if (user != null) {
              return redirect ?? RoleGuard.getHomeRoute(user);
            }
            return redirect ?? dashboard;
          }
          return null;
        }

        if (!isLoggedIn) {
          return '$login?redirect=${Uri.encodeComponent(path)}';
        }

        if (user != null && !_isPublicRoute(path)) {
          if (!RoleGuard.canAccessRoute(user, path)) {
            return '/access-denied';
          }
        }

        return null;
      },
      routes: [
        GoRoute(
          path: home,
          builder: (context, state) => const PublicHomeScreen(),
        ),
        GoRoute(
          path: login,
          builder: (context, state) {
            final redirect = state.uri.queryParameters['redirect'];
            return LoginScreen(redirectRoute: redirect);
          },
        ),
        GoRoute(
          path: '/access-denied',
          builder: (context, state) {
            final message = state.uri.queryParameters['message'];
            return AccessDeniedScreen(message: message);
          },
        ),
        ShellRoute(
          builder: (context, state, child) {
            return AppScaffold(child: child);
          },
          routes: [
            GoRoute(
              path: '/home-guru',
              builder: (context, state) => const GuruHomeScreen(),
            ),
            GoRoute(
              path: '/home-guru-piket',
              builder: (context, state) => const GuruPiketHomeScreen(),
            ),
            GoRoute(
              path: '/home-siswa',
              builder: (context, state) => const SiswaHomeScreen(),
            ),
            GoRoute(path: dashboard, builder: (context, state) => const HomeScreen()),
            GoRoute(path: kiosk, builder: (context, state) => const KioskScreen()),
            GoRoute(path: attendance, builder: (context, state) => const AttendanceScreen()),
            GoRoute(path: journal, builder: (context, state) => const JournalScreen()),
            GoRoute(path: kinerja, builder: (context, state) => const KinerjaScreen()),
            GoRoute(path: assessment, builder: (context, state) => const AssessmentScreen()),
            GoRoute(path: piket, builder: (context, state) => const PiketScreen()),
            GoRoute(path: monitoring, builder: (context, state) => const MonitoringScreen()),
            GoRoute(path: escalation, builder: (context, state) => const EscalationScreen()),
            GoRoute(path: notifications, builder: (context, state) => const NotificationScreen()),
            GoRoute(path: complaint, builder: (context, state) => const ComplaintScreen()),
            GoRoute(path: incident, builder: (context, state) => const IncidentScreen()),
            GoRoute(path: announcement, builder: (context, state) => const AnnouncementScreen()),
            GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
            GoRoute(path: '/grades', builder: (context, state) => const PlaceholderScreen(title: 'Nilai Saya', icon: Icons.bar_chart_rounded)),
            GoRoute(path: settings, builder: (context, state) => const SettingsScreen()),
            GoRoute(path: attendanceHistory, builder: (context, state) => const AttendanceHistoryScreen()),
            GoRoute(path: schedule, builder: (context, state) => const ScheduleScreen()),
            GoRoute(path: rapor, builder: (context, state) => const RaporScreen()),
            GoRoute(path: sarpras, builder: (context, state) => const SarprasScreen()),
            GoRoute(path: berita, builder: (context, state) => const BeritaScreen()),
            GoRoute(path: keuangan, builder: (context, state) => const KeuanganScreen()),
            GoRoute(path: perpustakaan, builder: (context, state) => const PerpustakaanScreen()),
            GoRoute(path: forum, builder: (context, state) => const ForumScreen()),
          ],
        ),
      ],
    );
  }

  static bool _isPublicRoute(String path) {
    return path == home || path == login || path == '/access-denied';
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderScreen({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Fitur sedang dalam pengembangan', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
