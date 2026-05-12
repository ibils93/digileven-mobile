import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/role_guard.dart';
import '../../../../shared/widgets/running_text.dart';
import '../../../../shared/widgets/service_card.dart';
import '../../../../shared/widgets/quick_action_button.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../../../../shared/widgets/announcement_carousel.dart';
import '../../../../shared/widgets/hero_header.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../announcement/providers/announcement_provider.dart';

class SiswaHomeScreen extends ConsumerStatefulWidget {
  const SiswaHomeScreen({super.key});

  @override
  ConsumerState<SiswaHomeScreen> createState() => _SiswaHomeScreenState();
}

class _SiswaHomeScreenState extends ConsumerState<SiswaHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authProvider);
      final tenantId = authState.user?.tenantId;
      if (tenantId != null && tenantId.isNotEmpty) {
        ref.read(announcementProvider.notifier).loadAnnouncements(tenantId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final announcementState = ref.watch(announcementProvider);

    if (user == null) return const Scaffold();

    final canAccess = (String key) => RoleGuard.canAccessFeature(user, key);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const HeroHeader(
              icon: Icons.school_rounded,
              roleLabel: 'Siswa',
            ),

            ResponsiveStats(
              children: const [
                Expanded(
                  child: StatCard(
                    icon: Icons.check_circle,
                    label: 'Kehadiran',
                    value: '95%',
                    color: AppColors.success,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    icon: LucideIcons.barChart3,
                    label: 'Rata-rata Nilai',
                    value: '87.5',
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    icon: LucideIcons.calendar,
                    label: 'Pelajaran Hari Ini',
                    value: '6',
                    color: AppColors.info,
                  ),
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: RunningText(
                  items: announcementState.announcements.isEmpty
                      ? ['Selamat datang di Digileven - Sistem Manajemen Madrasah Digital']
                      : announcementState.announcements.take(3).map((a) => a.judul).toList(),
                ),
              ),
            ),

            ResponsiveQuickActions(
              children: [
                if (canAccess('grades'))
                  QuickActionButton(
                    icon: LucideIcons.barChart3,
                    label: 'Nilai Saya',
                    color: AppColors.primary,
                    onTap: () => context.push('/grades'),
                  ),
                if (canAccess('schedule'))
                  QuickActionButton(
                    icon: LucideIcons.calendar,
                    label: 'Jadwal',
                    color: AppColors.teal,
                    onTap: () => context.push('/schedule'),
                  ),
                if (canAccess('attendance-history'))
                  QuickActionButton(
                    icon: LucideIcons.clipboardCheck,
                    label: 'Kehadiran',
                    color: AppColors.success,
                    onTap: () => context.push('/attendance-history'),
                  ),
                if (canAccess('notifications'))
                  QuickActionButton(
                    icon: LucideIcons.bell,
                    label: 'Notifikasi',
                    color: AppColors.warning,
                    onTap: () => context.push('/notifications'),
                  ),
              ],
            ),

            if (canAccess('grades') || canAccess('schedule') || canAccess('attendance-history') || canAccess('rapor'))
              ResponsiveSectionHeader(title: 'Akademik', icon: LucideIcons.bookOpen),
            if (canAccess('grades') || canAccess('schedule') || canAccess('attendance-history') || canAccess('rapor'))
              ResponsiveGrid(
                children: [
                  if (canAccess('grades'))
                    ServiceCard(
                      icon: LucideIcons.barChart3,
                      title: 'Nilai Saya',
                      description: 'Lihat nilai semua mata pelajaran',
                      color: AppColors.primary,
                      onTap: () => context.push('/grades'),
                    ),
                  if (canAccess('schedule'))
                    ServiceCard(
                      icon: LucideIcons.calendar,
                      title: 'Jadwal Pelajaran',
                      description: 'Jadwal kelas hari ini',
                      color: AppColors.teal,
                      onTap: () => context.push('/schedule'),
                    ),
                  if (canAccess('attendance-history'))
                    ServiceCard(
                      icon: LucideIcons.clipboardCheck,
                      title: 'Kehadiran',
                      description: 'Riwayat kehadiran saya',
                      color: AppColors.success,
                      onTap: () => context.push('/attendance-history'),
                    ),
                  if (canAccess('rapor'))
                    ServiceCard(
                      icon: LucideIcons.fileText,
                      title: 'Rapor Digital',
                      description: 'Rapor semester ini',
                      color: AppColors.orange,
                      onTap: () => context.push('/rapor'),
                    ),
                ],
              ),

            if (canAccess('notifications') || canAccess('announcement') || canAccess('berita') || canAccess('settings'))
              ResponsiveSectionHeader(title: 'Informasi', icon: LucideIcons.bell),
            if (canAccess('notifications') || canAccess('announcement') || canAccess('berita') || canAccess('settings'))
              ResponsiveGrid(
                children: [
                  if (canAccess('notifications'))
                    ServiceCard(
                      icon: LucideIcons.bell,
                      title: 'Notifikasi',
                      description: 'Pemberitahuan terbaru',
                      color: AppColors.primaryDark,
                      onTap: () => context.push('/notifications'),
                    ),
                  if (canAccess('announcement'))
                    ServiceCard(
                      icon: Icons.campaign_rounded,
                      title: 'Pengumuman',
                      description: 'Pengumuman madrasah',
                      color: AppColors.warning,
                      onTap: () => context.push('/announcement'),
                    ),
                  if (canAccess('berita'))
                    ServiceCard(
                      icon: LucideIcons.newspaper,
                      title: 'Berita & Artikel',
                      description: 'Berita terkini',
                      color: AppColors.success,
                      onTap: () => context.push('/berita'),
                    ),
                  if (canAccess('settings'))
                    ServiceCard(
                      icon: LucideIcons.settings,
                      title: 'Pengaturan',
                      description: 'Konfigurasi aplikasi',
                      color: AppColors.textMuted,
                      onTap: () => context.push('/settings'),
                    ),
                ],
              ),

            ResponsiveAnnouncementSection(
              child: Consumer(
                builder: (context, ref, child) {
                  final announcementState = ref.watch(announcementProvider);
                  final items = announcementState.announcements
                      .take(5)
                      .map((a) => AnnouncementItem(
                            title: a.judul,
                            description: a.ringkasan,
                            timeAgo: a.timeAgo,
                            color: AppColors.primary,
                          ))
                      .toList();

                  return AnnouncementCarousel(
                    items: items,
                    onViewAll: () => context.push('/announcement'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
