import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/storage/hive_storage.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../announcement/providers/announcement_provider.dart';

class PublicHomeScreen extends ConsumerStatefulWidget {
  const PublicHomeScreen({super.key});

  @override
  ConsumerState<PublicHomeScreen> createState() => _PublicHomeScreenState();
}

class _PublicHomeScreenState extends ConsumerState<PublicHomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Map<String, dynamic>? _storedTenantInfo;
  Map<String, dynamic>? _storedUserData;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();
    _storedTenantInfo = HiveStorage.getTenantInfo();
    _storedUserData = HiveStorage.getUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authProvider);
      final tenantId = authState.user?.tenantId ?? _storedTenantInfo?['tenantId'];
      if (tenantId != null && tenantId.isNotEmpty) {
        ref.read(announcementProvider.notifier).loadAnnouncements(tenantId);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Hero Header
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1E3A8A),
                      Color(0xFF3B5BDB),
                      Color(0xFF5C7AE8),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    // Top bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white.withOpacity(0.2),
                            ),
                            child: const Icon(
                              Icons.school_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DIGILEVEN',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Text(
                                  'Sistem Manajemen Madrasah',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (user == null)
                            ElevatedButton.icon(
                              onPressed: () => context.push('/login'),
                              icon: const Icon(Icons.login_rounded, size: 18),
                              label: Text(_storedUserData != null ? 'Masuk' : 'Masuk'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          else
                            GestureDetector(
                              onTap: () => context.push('/home'),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.white.withOpacity(0.3),
                                  child: Text(
                                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Welcome text
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user != null ? 'Selamat Datang,' : 'Selamat Datang di',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.name ?? _storedTenantInfo?['tenantName'] ?? 'Digileven',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          if (user != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              user.tenantName,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ] else if (_storedTenantInfo != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Sistem Manajemen Madrasah',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Stats bar
                    Container(
                      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(icon: Icons.school_rounded, label: 'Madrasah', value: '50+'),
                          Container(width: 1, height: 32, color: Colors.white.withOpacity(0.3)),
                          _StatItem(icon: Icons.people_rounded, label: 'Pengguna', value: '10K+'),
                          Container(width: 1, height: 32, color: Colors.white.withOpacity(0.3)),
                          _StatItem(icon: Icons.verified_rounded, label: 'Terpercaya', value: '100%'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // News Ticker
            SliverToBoxAdapter(
              child: Consumer(
                builder: (context, ref, child) {
                  final announcementState = ref.watch(announcementProvider);
                  final announcements = announcementState.announcements;
                  final tickerText = announcements.isEmpty
                      ? '📢 Selamat datang di Digileven - Sistem Manajemen Madrasah Digital  •  📋 Kelola presensi, akademik, dan administrasi dalam satu platform  •  🎓 Mulai gunakan Digileven untuk madrasah Anda  •  '
                      : announcements.take(3).map((a) => '📢 ${a.judul}').join('  •  ') + '  •  ';
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    color: AppColors.warning.withOpacity(0.1),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          margin: const EdgeInsets.only(left: 16),
                          decoration: BoxDecoration(
                            color: AppColors.warning,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.campaign_rounded, size: 14, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'INFO',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 20,
                            child: AnimatedBuilder(
                              animation: _animationController,
                              builder: (context, child) {
                                return SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      Transform.translate(
                                        offset: Offset(-_animationController.value * 500, 0),
                                        child: Text(
                                          tickerText,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      Transform.translate(
                                        offset: Offset(-_animationController.value * 500 + 500, 0),
                                        child: Text(
                                          tickerText,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ===== SECTION: Presensi & Kehadiran =====
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              sliver: SliverToBoxAdapter(
                child: _SectionHeader(title: 'Presensi & Kehadiran', icon: Icons.fingerprint_rounded),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
                delegate: SliverChildListDelegate([
                  _MiniFeatureCard(
                    icon: Icons.qr_code_scanner_rounded,
                    label: 'Kiosk\nPresensi',
                    color: AppColors.primary,
                    onTap: () => _navigateTo(context, ref, '/kiosk'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.assignment_turned_in_rounded,
                    label: 'Presensi\nKelas',
                    color: AppColors.success,
                    onTap: () => _navigateTo(context, ref, '/attendance'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.history_rounded,
                    label: 'Riwayat\nAbsensi',
                    color: AppColors.info,
                    onTap: () => _navigateTo(context, ref, '/attendance-history'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.schedule_rounded,
                    label: 'Jadwal\nPelajaran',
                    color: AppColors.teal,
                    onTap: () => _navigateTo(context, ref, '/schedule'),
                  ),
                ]),
              ),
            ),

            // ===== SECTION: Akademik =====
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverToBoxAdapter(
                child: _SectionHeader(title: 'Akademik', icon: Icons.menu_book_rounded),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
                delegate: SliverChildListDelegate([
                  _MiniFeatureCard(
                    icon: Icons.menu_book_rounded,
                    label: 'Jurnal\nMengajar',
                    color: AppColors.info,
                    onTap: () => _navigateTo(context, ref, '/journal'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.work_history_rounded,
                    label: 'Jurnal\nKinerja',
                    color: AppColors.purple,
                    onTap: () => _navigateTo(context, ref, '/kinerja'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.bar_chart_rounded,
                    label: 'Asesmen &\nCapaian',
                    color: AppColors.warning,
                    onTap: () => _navigateTo(context, ref, '/assessment'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.grade_rounded,
                    label: 'Rapor\nDigital',
                    color: AppColors.orange,
                    onTap: () => _navigateTo(context, ref, '/rapor'),
                  ),
                ]),
              ),
            ),

            // ===== SECTION: Administrasi =====
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverToBoxAdapter(
                child: _SectionHeader(title: 'Administrasi', icon: Icons.admin_panel_settings_rounded),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
                delegate: SliverChildListDelegate([
                  _MiniFeatureCard(
                    icon: Icons.shield_rounded,
                    label: 'Piket\nHarian',
                    color: AppColors.error,
                    onTap: () => _navigateTo(context, ref, '/piket'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.monitor_heart_rounded,
                    label: 'Monitoring\nMurid',
                    color: AppColors.teal,
                    onTap: () => _navigateTo(context, ref, '/monitoring'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.trending_up_rounded,
                    label: 'Eskalasi',
                    color: AppColors.orange,
                    onTap: () => _navigateTo(context, ref, '/escalation'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.report_gmailerrorred_rounded,
                    label: 'Laporan\nInsiden',
                    color: AppColors.error,
                    onTap: () => _navigateTo(context, ref, '/incident'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.inventory_2_rounded,
                    label: 'Sarana &\nPrasarana',
                    color: AppColors.primaryDark,
                    onTap: () => _navigateTo(context, ref, '/sarpras'),
                  ),
                ]),
              ),
            ),

            // ===== SECTION: Informasi =====
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverToBoxAdapter(
                child: _SectionHeader(title: 'Informasi', icon: Icons.info_rounded),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
                delegate: SliverChildListDelegate([
                  _MiniFeatureCard(
                    icon: Icons.notifications_rounded,
                    label: 'Notifikasi',
                    color: AppColors.primaryDark,
                    onTap: () => _navigateTo(context, ref, '/notifications'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.report_problem_rounded,
                    label: 'Pengaduan',
                    color: AppColors.error,
                    onTap: () => context.push('/complaint'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.campaign_rounded,
                    label: 'Pengumuman',
                    color: AppColors.warning,
                    onTap: () => _navigateTo(context, ref, '/announcement'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.newspaper_rounded,
                    label: 'Berita &\nArtikel',
                    color: AppColors.success,
                    onTap: () => _navigateTo(context, ref, '/berita'),
                  ),
                ]),
              ),
            ),

            // ===== SECTION: Lainnya =====
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverToBoxAdapter(
                child: _SectionHeader(title: 'Lainnya', icon: Icons.apps_rounded),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
                delegate: SliverChildListDelegate([
                  _MiniFeatureCard(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Keuangan\nMadrasah',
                    color: AppColors.success,
                    onTap: () => _navigateTo(context, ref, '/keuangan'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.library_books_rounded,
                    label: 'Perpustakaan\nDigital',
                    color: AppColors.info,
                    onTap: () => _navigateTo(context, ref, '/perpustakaan'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.chat_rounded,
                    label: 'Forum\nDiskusi',
                    color: AppColors.purple,
                    onTap: () => _navigateTo(context, ref, '/forum'),
                  ),
                  _MiniFeatureCard(
                    icon: Icons.settings_rounded,
                    label: 'Pengaturan',
                    color: AppColors.textMuted,
                    onTap: () => _navigateTo(context, ref, '/settings'),
                  ),
                ]),
              ),
            ),

            // Announcements Section
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    const Text(
                      'Pengumuman Terbaru',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _navigateTo(context, ref, '/announcement'),
                      child: const Text('Lihat Semua', style: TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),

            // Announcement Cards
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: Consumer(
                builder: (context, ref, child) {
                  final announcementState = ref.watch(announcementProvider);
                  final announcements = announcementState.announcements;

                  if (announcementState.isLoading) {
                    return SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 16),
                        _buildLoadingCard(),
                        const SizedBox(height: 12),
                        _buildLoadingCard(),
                        const SizedBox(height: 32),
                      ]),
                    );
                  }

                  if (announcements.isEmpty) {
                    return SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 16),
                        Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(Icons.campaign_outlined, size: 40, color: Colors.grey.shade400),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada pengumuman',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Pengumuman akan ditampilkan di sini',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ]),
                    );
                  }

                  final displayAnnouncements = announcements.take(5).toList();
                  final cards = <Widget>[];
                  for (int i = 0; i < displayAnnouncements.length; i++) {
                    final a = displayAnnouncements[i];
                    cards.add(_AnnouncementCard(
                      icon: Icons.campaign_rounded,
                      title: a.judul,
                      subtitle: a.ringkasan,
                      date: a.timeAgo,
                      color: i % 3 == 0 ? AppColors.primary : i % 3 == 1 ? AppColors.warning : AppColors.success,
                    ));
                    if (i < displayAnnouncements.length - 1) {
                      cards.add(const SizedBox(height: 12));
                    }
                  }
                  cards.add(const SizedBox(height: 12));
                  cards.add(
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        children: [
                          Text(
                            'DIGILEVEN v1.0.0',
                            style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Sistem Manajemen Madrasah Indonesia',
                            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  );

                  return SliverList(delegate: SliverChildListDelegate(cards));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateTo(BuildContext context, WidgetRef ref, String route) {
    final authState = ref.read(authProvider);
    if (!authState.isAuthenticated) {
      context.push('/login?redirect=$route');
    } else {
      context.push(route);
    }
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 12,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 10,
                    width: 150,
                    color: Colors.grey.shade200,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool showBadge;

  const _SectionHeader({required this.title, required this.icon, this.showBadge = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        if (showBadge) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              children: [
                Icon(Icons.access_time_rounded, size: 12, color: AppColors.purple),
                SizedBox(width: 4),
                Text(
                  'Coming Soon',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.purple),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }
}

class _MiniFeatureCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool comingSoon;

  const _MiniFeatureCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.comingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: comingSoon ? Colors.grey.shade200 : color.withOpacity(0.15)),
      ),
      child: InkWell(
        onTap: comingSoon ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: comingSoon ? Colors.grey.shade100 : color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: comingSoon ? Colors.grey.shade400 : color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: comingSoon ? Colors.grey.shade400 : color,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
              if (comingSoon)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.purple,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.access_time_rounded, size: 8, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String date;
  final Color color;

  const _AnnouncementCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date,
                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
