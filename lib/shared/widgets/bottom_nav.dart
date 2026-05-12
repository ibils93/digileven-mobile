import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/role_guard.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/notification/providers/notification_provider.dart';

class BottomNav extends ConsumerWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final notificationState = ref.watch(notificationProvider);
    final unreadCount = notificationState.unreadCount;

    if (user == null) {
      return BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: AppStrings.navHome),
          BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: AppStrings.navProfil),
        ],
      );
    }

    final navRoutes = RoleGuard.getBottomNavRoutes(user);
    final navItems = navRoutes.map((route) => _buildNavItem(route, unreadCount)).toList();
    final currentPath = GoRouterState.of(context).matchedLocation;
    final currentIndex = navRoutes.indexOf(currentPath);

    return BottomNavigationBar(
      items: navItems,
      currentIndex: currentIndex >= 0 ? currentIndex : 0,
      onTap: (index) {
        if (index < navRoutes.length) {
          context.go(navRoutes[index]);
        }
      },
    );
  }

  BottomNavigationBarItem _buildNavItem(String route, int unreadCount) {
    switch (route) {
      case '/home-guru':
      case '/home-guru-piket':
      case '/home-siswa':
      case '/home':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.home),
          label: AppStrings.navHome,
        );
      case '/kiosk':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.qrCode),
          label: AppStrings.navKioskPresensi,
        );
      case '/piket':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.shieldCheck),
          label: AppStrings.navPiketHarian,
        );
      case '/attendance':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.clipboardCheck),
          label: AppStrings.navPresensiKelas,
        );
      case '/journal':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.bookOpen),
          label: AppStrings.navJurnalMengajar,
        );
      case '/kinerja':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.activity),
          label: AppStrings.navJurnalKinerja,
        );
      case '/monitoring':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.trendingUp),
          label: AppStrings.navMonitoring,
        );
      case '/escalation':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.alertTriangle),
          label: AppStrings.navEskalasi,
        );
      case '/grades':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.barChart3),
          label: AppStrings.navNilaiSaya,
        );
      case '/schedule':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.calendar),
          label: AppStrings.navJadwal,
        );
      case '/attendance-history':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.clipboardCheck),
          label: AppStrings.navKehadiran,
        );
      case '/profile':
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.user),
          label: AppStrings.navProfil,
        );
      default:
        return BottomNavigationBarItem(
          icon: const Icon(LucideIcons.home),
          label: AppStrings.navHome,
        );
    }
  }
}
