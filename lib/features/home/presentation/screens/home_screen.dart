import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: const Icon(
                      Icons.person,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat pagi, ${user?.name ?? "User"}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          user?.tenantName ?? '',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Actions
              Text(
                'Aksi Cepat',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _QuickActionCard(
                    icon: Icons.qr_code_scanner,
                    label: 'Kiosk Presensi',
                    color: AppColors.primary,
                    onTap: () => context.push('/kiosk'),
                  ),
                  _QuickActionCard(
                    icon: Icons.assignment_turned_in,
                    label: 'Presensi Kelas',
                    color: AppColors.success,
                    onTap: () => context.push('/attendance'),
                  ),
                  _QuickActionCard(
                    icon: Icons.menu_book,
                    label: 'Jurnal Mengajar',
                    color: AppColors.info,
                    onTap: () => context.push('/journal'),
                  ),
                  _QuickActionCard(
                    icon: Icons.bar_chart,
                    label: 'Asesmen & Capaian',
                    color: AppColors.warning,
                    onTap: () => context.push('/assessment'),
                  ),
                  _QuickActionCard(
                    icon: Icons.work_history,
                    label: 'Jurnal Kinerja',
                    color: AppColors.purple,
                    onTap: () => context.push('/kinerja'),
                  ),
                  _QuickActionCard(
                    icon: Icons.shield,
                    label: 'Piket Harian',
                    color: AppColors.error,
                    onTap: () => context.push('/piket'),
                  ),
                  _QuickActionCard(
                    icon: Icons.monitor_heart,
                    label: 'Monitoring',
                    color: AppColors.teal,
                    onTap: () => context.push('/monitoring'),
                  ),
                  _QuickActionCard(
                    icon: Icons.trending_up,
                    label: 'Eskalasi',
                    color: AppColors.orange,
                    onTap: () => context.push('/escalation'),
                  ),
                  _QuickActionCard(
                    icon: Icons.report_problem,
                    label: 'Laporan Insiden',
                    color: AppColors.error,
                    onTap: () => context.push('/incident'),
                  ),
                  _QuickActionCard(
                    icon: Icons.campaign,
                    label: 'Pengumuman',
                    color: AppColors.teal,
                    onTap: () => context.push('/announcement'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
