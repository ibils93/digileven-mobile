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

class GuruHomeScreen extends ConsumerStatefulWidget {
  const GuruHomeScreen({super.key});

  @override
  ConsumerState<GuruHomeScreen> createState() => _GuruHomeScreenState();
}

class _GuruHomeScreenState extends ConsumerState<GuruHomeScreen> {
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
              roleLabel: 'Guru',
            ),

            ResponsiveStats(
              children: const [
                Expanded(
                  child: StatCard(
                    icon: Icons.calendar_today,
                    label: 'Jadwal Hari Ini',
                    value: '4',
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    icon: Icons.pending,
                    label: 'Belum Absen',
                    value: '2',
                    color: AppColors.warning,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    icon: Icons.assignment,
                    label: 'Jurnal Pending',
                    value: '1',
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
                if (canAccess('attendance'))
                  QuickActionButton(
                    icon: LucideIcons.clipboardCheck,
                    label: 'Presensi',
                    color: AppColors.primary,
                    onTap: () => context.push('/attendance'),
                  ),
                if (canAccess('journal'))
                  QuickActionButton(
                    icon: LucideIcons.bookOpen,
                    label: 'Jurnal',
                    color: AppColors.info,
                    onTap: () => context.push('/journal'),
                  ),
                if (canAccess('kinerja'))
                  QuickActionButton(
                    icon: LucideIcons.activity,
                    label: 'Kinerja',
                    color: AppColors.purple,
                    onTap: () => context.push('/kinerja'),
                  ),
                if (canAccess('assessment'))
                  QuickActionButton(
                    icon: LucideIcons.barChart3,
                    label: 'Asesmen',
                    color: AppColors.warning,
                    onTap: () => context.push('/assessment'),
                  ),
              ],
            ),

            if (canAccess('attendance') || canAccess('attendance-history') || canAccess('schedule') || canAccess('rapor'))
              ResponsiveSectionHeader(title: 'Presensi & Kehadiran', icon: LucideIcons.fingerprint),
            if (canAccess('attendance') || canAccess('attendance-history') || canAccess('schedule') || canAccess('rapor'))
              ResponsiveGrid(
                children: [
                  if (canAccess('attendance'))
                    ServiceCard(
                      icon: LucideIcons.clipboardCheck,
                      title: 'Presensi Kelas',
                      description: 'Absen siswa sesuai jadwal mengajar',
                      color: AppColors.success,
                      onTap: () => context.push('/attendance'),
                    ),
                  if (canAccess('attendance-history'))
                    ServiceCard(
                      icon: LucideIcons.history,
                      title: 'Riwayat Absensi',
                      description: 'Lihat riwayat kehadiran siswa',
                      color: AppColors.info,
                      onTap: () => context.push('/attendance-history'),
                    ),
                  if (canAccess('schedule'))
                    ServiceCard(
                      icon: LucideIcons.calendar,
                      title: 'Jadwal Pelajaran',
                      description: 'Jadwal mengajar hari ini',
                      color: AppColors.teal,
                      onTap: () => context.push('/schedule'),
                    ),
                  if (canAccess('rapor'))
                    ServiceCard(
                      icon: LucideIcons.barChart3,
                      title: 'Rapor Digital',
                      description: 'Nilai dan rapor siswa',
                      color: AppColors.orange,
                      onTap: () => context.push('/rapor'),
                    ),
                ],
              ),

            if (canAccess('journal') || canAccess('kinerja') || canAccess('assessment'))
              ResponsiveSectionHeader(title: 'Akademik', icon: LucideIcons.bookOpen),
            if (canAccess('journal') || canAccess('kinerja') || canAccess('assessment'))
              ResponsiveGrid(
                children: [
                  if (canAccess('journal'))
                    ServiceCard(
                      icon: LucideIcons.bookOpen,
                      title: 'Jurnal Mengajar',
                      description: 'Catatan kegiatan pembelajaran',
                      color: AppColors.info,
                      onTap: () => context.push('/journal'),
                    ),
                  if (canAccess('kinerja'))
                    ServiceCard(
                      icon: LucideIcons.activity,
                      title: 'Jurnal Kinerja',
                      description: 'Laporan kinerja guru',
                      color: AppColors.purple,
                      onTap: () => context.push('/kinerja'),
                    ),
                  if (canAccess('assessment'))
                    ServiceCard(
                      icon: LucideIcons.barChart3,
                      title: 'Asesmen & Capaian',
                      description: 'Input nilai dan capaian siswa',
                      color: AppColors.warning,
                      onTap: () => context.push('/assessment'),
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
