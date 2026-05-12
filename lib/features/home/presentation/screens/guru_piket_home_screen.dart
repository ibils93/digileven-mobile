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

class GuruPiketHomeScreen extends ConsumerStatefulWidget {
  const GuruPiketHomeScreen({super.key});

  @override
  ConsumerState<GuruPiketHomeScreen> createState() => _GuruPiketHomeScreenState();
}

class _GuruPiketHomeScreenState extends ConsumerState<GuruPiketHomeScreen> {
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
              icon: Icons.shield_rounded,
              roleLabel: 'Guru Piket',
            ),

            ResponsiveStats(
              children: const [
                Expanded(
                  child: StatCard(
                    icon: Icons.check_circle,
                    label: 'Tepat Waktu',
                    value: '156',
                    color: AppColors.success,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    icon: Icons.warning,
                    label: 'Terlambat',
                    value: '12',
                    color: AppColors.warning,
                  ),
                ),
                Expanded(
                  child: StatCard(
                    icon: Icons.exit_to_app,
                    label: 'Izin Keluar',
                    value: '3',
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
                if (canAccess('kiosk'))
                  QuickActionButton(
                    icon: LucideIcons.qrCode,
                    label: 'Kiosk',
                    color: AppColors.primary,
                    onTap: () => context.push('/kiosk'),
                  ),
                if (canAccess('piket'))
                  QuickActionButton(
                    icon: LucideIcons.shieldCheck,
                    label: 'Piket',
                    color: AppColors.error,
                    onTap: () => context.push('/piket'),
                  ),
                if (canAccess('attendance'))
                  QuickActionButton(
                    icon: LucideIcons.clipboardCheck,
                    label: 'Presensi',
                    color: AppColors.success,
                    onTap: () => context.push('/attendance'),
                  ),
                if (canAccess('journal'))
                  QuickActionButton(
                    icon: LucideIcons.bookOpen,
                    label: 'Jurnal',
                    color: AppColors.info,
                    onTap: () => context.push('/journal'),
                  ),
              ],
            ),

            if (canAccess('kiosk') || canAccess('piket') || canAccess('attendance') || canAccess('incident'))
              ResponsiveSectionHeader(title: 'Piket Harian', icon: LucideIcons.shieldCheck),
            if (canAccess('kiosk') || canAccess('piket') || canAccess('attendance') || canAccess('incident'))
              ResponsiveGrid(
                children: [
                  if (canAccess('kiosk'))
                    ServiceCard(
                      icon: LucideIcons.qrCode,
                      title: 'Kiosk Presensi',
                      description: 'Scan QR/RFID siswa di gerbang',
                      color: AppColors.primary,
                      onTap: () => context.push('/kiosk'),
                    ),
                  if (canAccess('piket'))
                    ServiceCard(
                      icon: LucideIcons.shieldCheck,
                      title: 'Piket Harian',
                      description: 'Patrol, izin keluar, insiden',
                      color: AppColors.error,
                      onTap: () => context.push('/piket'),
                    ),
                  if (canAccess('attendance'))
                    ServiceCard(
                      icon: LucideIcons.clipboardCheck,
                      title: 'Presensi Murid',
                      description: 'Absensi siswa per kelas',
                      color: AppColors.success,
                      onTap: () => context.push('/attendance'),
                    ),
                  if (canAccess('incident'))
                    ServiceCard(
                      icon: LucideIcons.alertTriangle,
                      title: 'Laporan Insiden',
                      description: 'Catat pelanggaran siswa',
                      color: AppColors.warning,
                      onTap: () => context.push('/incident'),
                    ),
                ],
              ),

            if (canAccess('journal'))
              ResponsiveSectionHeader(title: 'Akademik', icon: LucideIcons.bookOpen),
            if (canAccess('journal'))
              ResponsiveGrid(
                children: [
                  ServiceCard(
                    icon: LucideIcons.bookOpen,
                    title: 'Jurnal Mengajar',
                    description: 'Catatan kegiatan pembelajaran',
                    color: AppColors.info,
                    onTap: () => context.push('/journal'),
                  ),
                ],
              ),

            if (canAccess('notifications') || canAccess('announcement') || canAccess('settings'))
              ResponsiveSectionHeader(title: 'Informasi', icon: LucideIcons.bell),
            if (canAccess('notifications') || canAccess('announcement') || canAccess('settings'))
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
