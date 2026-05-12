import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../providers/incident_provider.dart';

class IncidentScreen extends ConsumerStatefulWidget {
  const IncidentScreen({super.key});

  @override
  ConsumerState<IncidentScreen> createState() => _IncidentScreenState();
}

class _IncidentScreenState extends ConsumerState<IncidentScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen<IncidentState>(incidentProvider, (previous, next) {
        if (next.successMessage != null && next.successMessage!.isNotEmpty) {
          AppSnackbar.showSuccess(context, next.successMessage!);
          ref.read(incidentProvider.notifier).clearSuccessMessage();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(incidentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.incidentTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ref.read(incidentProvider.notifier).showAddForm();
            },
            tooltip: 'Tambah Laporan',
          ),
        ],
      ),
      body: state.showForm
          ? _IncidentForm(state: state)
          : _IncidentList(state: state),
    );
  }
}

class _IncidentList extends ConsumerWidget {
  final IncidentState state;

  const _IncidentList({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoading && state.incidents.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.incidents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_outlined, size: 64, color: AppColors.textMuted),
            const SizedBox(height: 16),
            const Text(
              'Belum ada laporan insiden',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tekan tombol + untuk membuat laporan',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(incidentProvider.notifier).loadIncidents(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.incidents.length,
        itemBuilder: (context, index) {
          final incident = state.incidents[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getStatusColor(incident.status).withOpacity(0.1),
                child: Icon(
                  _getStatusIcon(incident.status),
                  color: _getStatusColor(incident.status),
                ),
              ),
              title: Text(
                incident.siswaName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(incident.jenisPelanggaran),
                  const SizedBox(height: 2),
                  Text(
                    incident.keterangan,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _StatusBadge(status: incident.status),
                      const SizedBox(width: 8),
                      Text(
                        incident.tanggal,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'resolved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.textMuted;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'resolved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }
}

class _IncidentForm extends ConsumerStatefulWidget {
  final IncidentState state;

  const _IncidentForm({required this.state});

  @override
  ConsumerState<_IncidentForm> createState() => _IncidentFormState();
}

class _IncidentFormState extends ConsumerState<_IncidentForm> {
  final _formKey = GlobalKey<FormState>();
  final _siswaIdController = TextEditingController();
  final _siswaNameController = TextEditingController();
  final _rombelController = TextEditingController();
  final _jenisController = TextEditingController();
  final _keteranganController = TextEditingController();

  @override
  void dispose() {
    _siswaIdController.dispose();
    _siswaNameController.dispose();
    _rombelController.dispose();
    _jenisController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(incidentProvider.notifier).updateSiswa(
      _siswaIdController.text.trim(),
      _siswaNameController.text.trim(),
    );
    ref.read(incidentProvider.notifier).updateRombel(_rombelController.text.trim());
    ref.read(incidentProvider.notifier).updateJenisPelanggaran(_jenisController.text.trim());
    ref.read(incidentProvider.notifier).updateKeterangan(_keteranganController.text.trim());
    ref.read(incidentProvider.notifier).submit();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(incidentProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.incidentTitle,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.warning.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Pastikan data insiden diisi dengan benar dan objektif',
                      style: TextStyle(fontSize: 12, color: AppColors.warning),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              AppStrings.incidentSiswa,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _siswaNameController,
              decoration: const InputDecoration(
                hintText: 'Nama siswa',
                prefixIcon: Icon(Icons.person_outline, size: 20),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama siswa wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _siswaIdController,
              decoration: const InputDecoration(
                hintText: 'ID Siswa (opsional)',
                prefixIcon: Icon(Icons.badge_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _rombelController,
              decoration: const InputDecoration(
                hintText: 'Rombel (opsional)',
                prefixIcon: Icon(Icons.class_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              AppStrings.incidentJenis,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _jenisController,
              decoration: const InputDecoration(
                hintText: 'Contoh: Terlambat, Bolos, Merokok',
                prefixIcon: Icon(Icons.category_outlined, size: 20),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Jenis pelanggaran wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            const Text(
              AppStrings.incidentKeterangan,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _keteranganController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Jelaskan detail insiden yang terjadi...',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Keterangan wajib diisi';
                }
                if (value.trim().length < 10) {
                  return 'Minimal 10 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            if (state.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.error!,
                        style: const TextStyle(color: AppColors.error, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            if (state.error != null) const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(incidentProvider.notifier).hideForm();
                    },
                    child: const Text(AppStrings.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: state.isSubmitting ? null : _handleSubmit,
                    child: state.isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(AppStrings.incidentSubmit),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    String label;

    switch (status) {
      case 'pending':
        bg = AppColors.warning.withOpacity(0.1);
        text = AppColors.warning;
        label = 'Pending';
        break;
      case 'resolved':
        bg = AppColors.success.withOpacity(0.1);
        text = AppColors.success;
        label = 'Selesai';
        break;
      case 'rejected':
        bg = AppColors.error.withOpacity(0.1);
        text = AppColors.error;
        label = 'Ditolak';
        break;
      default:
        bg = AppColors.textMuted.withOpacity(0.1);
        text = AppColors.textMuted;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: text,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
