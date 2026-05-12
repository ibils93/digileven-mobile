import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../providers/monitoring_provider.dart';

class MonitoringScreen extends ConsumerWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(monitoringProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(monitoringProvider.notifier).loadMonitoring(),
        child: state.isLoading && state.students.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : state.error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.error!),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            ref.read(monitoringProvider.notifier).loadMonitoring();
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  )
                : _MonitoringContent(state: state),
      ),
    );
  }
}

class _MonitoringContent extends StatelessWidget {
  final MonitoringState state;

  const _MonitoringContent({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.students.isEmpty) {
      return const Center(child: Text('Tidak ada data monitoring'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wali info
          if (state.waliNama != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: const Icon(Icons.person, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Wali Kelas: ${state.waliNama}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Stats
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statistik Kelas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatCard(
                        label: 'Total Siswa',
                        value: state.students.length.toString(),
                        color: AppColors.info,
                        icon: Icons.people,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Insiden',
                        value: state.incidents.length.toString(),
                        color: AppColors.error,
                        icon: Icons.warning,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Students list
          const Text(
            'Daftar Siswa',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...state.students.map((student) {
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: student.jenisKelamin == 'L'
                      ? AppColors.info.withOpacity(0.1)
                      : AppColors.purple.withOpacity(0.1),
                  child: Icon(
                    student.jenisKelamin == 'L'
                        ? Icons.male
                        : Icons.female,
                    color: student.jenisKelamin == 'L'
                        ? AppColors.info
                        : AppColors.purple,
                  ),
                ),
                title: Text(student.nama),
                subtitle: Text('NISN: ${student.nisn} • Kelas ${student.kelas}'),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
