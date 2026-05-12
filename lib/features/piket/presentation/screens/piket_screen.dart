import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../providers/piket_provider.dart';

class PiketScreen extends ConsumerWidget {
  const PiketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(piketProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.piketTitle),
      ),
      body: state.showPatrolForm
          ? _PatrolForm(state: state)
          : state.showIzinForm
              ? _IzinForm(state: state)
              : _PiketDashboard(state: state),
    );
  }
}

class _PiketDashboard extends ConsumerWidget {
  final PiketState state;

  const _PiketDashboard({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoading && state.overview == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final overview = state.overview;
    if (overview == null) {
      return const Center(child: Text('Tidak ada data piket'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rekap Presensi Pagi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatItem(
                        label: 'Total',
                        value: overview.totalStudents.toString(),
                        color: AppColors.info,
                        icon: Icons.people,
                      ),
                      const SizedBox(width: 16),
                      _StatItem(
                        label: 'Hadir',
                        value: overview.presentCount.toString(),
                        color: AppColors.success,
                        icon: Icons.check_circle,
                      ),
                      const SizedBox(width: 16),
                      _StatItem(
                        label: 'Telat',
                        value: overview.lateCount.toString(),
                        color: AppColors.warning,
                        icon: Icons.warning,
                      ),
                      const SizedBox(width: 16),
                      _StatItem(
                        label: 'Tidak Hadir',
                        value: overview.absentCount.toString(),
                        color: AppColors.error,
                        icon: Icons.cancel,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quick Actions
          const Text(
            'Aksi Cepat',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.shield,
                  label: 'Patrol Log',
                  color: AppColors.primary,
                  onTap: () {
                    ref.read(piketProvider.notifier).showPatrolForm();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.exit_to_app,
                  label: 'Izin Keluar',
                  color: AppColors.warning,
                  onTap: () {
                    ref.read(piketProvider.notifier).showIzinForm();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Patrol Logs
          const Text(
            'Patrol Log Hari Ini',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...state.patrolLogs.map((log) {
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: log.absentCount == 0
                      ? AppColors.success.withOpacity(0.1)
                      : AppColors.warning.withOpacity(0.1),
                  child: Icon(
                    log.absentCount == 0
                        ? Icons.check_circle
                        : Icons.warning,
                    color: log.absentCount == 0
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ),
                title: Text('Jam ${log.period} • ${log.rombelName}'),
                subtitle: Text(
                    'Hadir: ${log.presentCount}, Tidak Hadir: ${log.absentCount}'),
              ),
            );
          }),
          const SizedBox(height: 16),

          // Izin Keluar
          const Text(
            'Izin Keluar Hari Ini',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...state.izinKeluarList.map((izin) {
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.info.withOpacity(0.1),
                  child: const Icon(
                    Icons.exit_to_app,
                    color: AppColors.info,
                  ),
                ),
                title: Text('${izin.siswaName} • ${izin.rombelName}'),
                subtitle: Text(
                    '${izin.alasan} • ${izin.jamMinta} • ${izin.jenis == 'keluar' ? 'Pulang' : 'Sementara'}'),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PatrolForm extends ConsumerWidget {
  final PiketState state;

  const _PatrolForm({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tambah Patrol Log',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Rombel
          const Text('Rombel', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Nama rombel (VII-A, VIII-B, dll)',
            ),
            onChanged: (value) {
              ref
                  .read(piketProvider.notifier)
                  .updatePatrolRombel(value, value);
            },
          ),
          const SizedBox(height: 16),

          // Jam Pelajaran
          const Text('Jam Pelajaran',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: state.period,
            decoration: const InputDecoration(),
            items: List.generate(
              8,
              (i) => DropdownMenuItem(
                value: i + 1,
                child: Text('Jam ${i + 1}'),
              ),
            ),
            onChanged: (value) {
              if (value != null) {
                ref.read(piketProvider.notifier).updatePatrolPeriod(value);
              }
            },
          ),
          const SizedBox(height: 16),

          // Present Count
          const Text('Jumlah Hadir',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(),
            onChanged: (value) {
              final present = int.tryParse(value) ?? 0;
              ref
                  .read(piketProvider.notifier)
                  .updatePatrolCounts(present, state.absentCount);
            },
          ),
          const SizedBox(height: 16),

          // Absent Count
          const Text('Jumlah Tidak Hadir',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(),
            onChanged: (value) {
              final absent = int.tryParse(value) ?? 0;
              ref
                  .read(piketProvider.notifier)
                  .updatePatrolCounts(state.presentCount, absent);
            },
          ),
          const SizedBox(height: 16),

          // Notes
          const Text('Catatan', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Catatan patrol (opsional)',
            ),
            onChanged: (value) {
              ref.read(piketProvider.notifier).updatePatrolNotes(value);
            },
          ),
          const SizedBox(height: 24),

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(piketProvider.notifier).hidePatrolForm();
                  },
                  child: const Text(AppStrings.cancel),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: state.isLoading
                      ? null
                      : () {
                          ref.read(piketProvider.notifier).submitPatrol();
                        },
                  child: state.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('SIMPAN'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IzinForm extends ConsumerWidget {
  final PiketState state;

  const _IzinForm({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.izinKeluarTitle,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Siswa
          const Text('Siswa', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              hintText: AppStrings.searchHint,
            ),
            onChanged: (value) {
              ref
                  .read(piketProvider.notifier)
                  .updateIzinSiswa(value, value);
            },
          ),
          const SizedBox(height: 16),

          // Jenis
          const Text('Jenis', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text(AppStrings.izinKeluarKeluar),
                  selected: state.izinJenis == 'keluar',
                  onSelected: (selected) {
                    if (selected) {
                      ref
                          .read(piketProvider.notifier)
                          .updateIzinJenis('keluar');
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text(AppStrings.izinKeluarSementara),
                  selected: state.izinJenis == 'sementara',
                  onSelected: (selected) {
                    if (selected) {
                      ref
                          .read(piketProvider.notifier)
                          .updateIzinJenis('sementara');
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Alasan
          const Text('Alasan', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'Alasan izin keluar',
            ),
            onChanged: (value) {
              ref.read(piketProvider.notifier).updateIzinAlasan(value);
            },
          ),
          const SizedBox(height: 16),

          // Dijemput Oleh
          const Text('Dijemput oleh',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              hintText: AppStrings.izinKeluarDijemput,
            ),
            onChanged: (value) {
              ref.read(piketProvider.notifier).updateIzinDijemput(value);
            },
          ),
          const SizedBox(height: 16),

          // Catatan
          const Text('Catatan', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: AppStrings.izinKeluarCatatan,
            ),
            onChanged: (value) {
              ref.read(piketProvider.notifier).updateIzinCatatan(value);
            },
          ),
          const SizedBox(height: 24),

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(piketProvider.notifier).hideIzinForm();
                  },
                  child: const Text(AppStrings.cancel),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: state.isLoading
                      ? null
                      : () {
                          ref.read(piketProvider.notifier).submitIzin();
                        },
                  child: state.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(AppStrings.izinKeluarSave),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
        ),
      ],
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
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                label,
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
