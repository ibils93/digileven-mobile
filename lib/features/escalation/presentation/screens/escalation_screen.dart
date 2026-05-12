import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../providers/escalation_provider.dart';

class EscalationScreen extends ConsumerStatefulWidget {
  const EscalationScreen({super.key});

  @override
  ConsumerState<EscalationScreen> createState() => _EscalationScreenState();
}

class _EscalationScreenState extends ConsumerState<EscalationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen<EscalationState>(escalationProvider, (previous, next) {
        if (next.successMessage != null && next.successMessage!.isNotEmpty) {
          AppSnackbar.showSuccess(context, next.successMessage!);
          ref.read(escalationProvider.notifier).clearSuccessMessage();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(escalationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eskalasi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ref.read(escalationProvider.notifier).showAddForm();
            },
          ),
        ],
      ),
      body: state.showForm
          ? _EscalationForm(state: state)
          : _EscalationList(state: state),
    );
  }
}

class _EscalationList extends ConsumerWidget {
  final EscalationState state;

  const _EscalationList({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoading && state.escalations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.escalations.isEmpty) {
      return const Center(child: Text('Belum ada eskalasi'));
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(escalationProvider.notifier).loadEscalations(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.escalations.length,
        itemBuilder: (context, index) {
          final escalation = state.escalations[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getStatusColor(escalation.status).withOpacity(0.1),
                child: Icon(
                  _getStatusIcon(escalation.status),
                  color: _getStatusColor(escalation.status),
                ),
              ),
              title: Text(
                escalation.jenis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(escalation.deskripsi),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _PriorityBadge(escalation.prioritas),
                      const SizedBox(width: 8),
                      Text(escalation.tanggal),
                    ],
                  ),
                ],
              ),
              trailing: _StatusChip(escalation.status),
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'open':
        return AppColors.warning;
      case 'resolved':
        return AppColors.success;
      case 'closed':
        return AppColors.textMuted;
      default:
        return AppColors.textMuted;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'open':
        return Icons.warning;
      case 'resolved':
        return Icons.check_circle;
      case 'closed':
        return Icons.archive;
      default:
        return Icons.info;
    }
  }
}

class _EscalationForm extends ConsumerWidget {
  final EscalationState state;

  const _EscalationForm({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Buat Eskalasi Baru',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Siswa ID
          const Text('ID Siswa', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Masukkan ID siswa...',
            ),
            onChanged: (value) {
              ref.read(escalationProvider.notifier).updateSiswaId(value);
            },
          ),
          const SizedBox(height: 16),

          // Jenis
          const Text('Jenis', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Jenis eskalasi (bolos, pelanggaran, dll)...',
            ),
            onChanged: (value) {
              ref.read(escalationProvider.notifier).updateJenis(value);
            },
          ),
          const SizedBox(height: 16),

          // Prioritas
          const Text('Prioritas', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              _PriorityChip(
                label: 'Rendah',
                value: 'low',
                selected: state.prioritas == 'low',
                color: AppColors.success,
                onTap: () {
                  ref.read(escalationProvider.notifier).updatePrioritas('low');
                },
              ),
              const SizedBox(width: 8),
              _PriorityChip(
                label: 'Sedang',
                value: 'medium',
                selected: state.prioritas == 'medium',
                color: AppColors.warning,
                onTap: () {
                  ref.read(escalationProvider.notifier).updatePrioritas('medium');
                },
              ),
              const SizedBox(width: 8),
              _PriorityChip(
                label: 'Tinggi',
                value: 'high',
                selected: state.prioritas == 'high',
                color: AppColors.error,
                onTap: () {
                  ref.read(escalationProvider.notifier).updatePrioritas('high');
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Deskripsi
          const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Deskripsi lengkap eskalasi...',
            ),
            onChanged: (value) {
              ref.read(escalationProvider.notifier).updateDeskripsi(value);
            },
          ),
          const SizedBox(height: 24),

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(escalationProvider.notifier).hideForm();
                  },
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () {
                          ref.read(escalationProvider.notifier).submit();
                        },
                  child: state.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Kirim'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _PriorityChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: color.withOpacity(0.2),
      onSelected: (_) => onTap(),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final String prioritas;

  const _PriorityBadge(this.prioritas);

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (prioritas) {
      case 'high':
        color = AppColors.error;
        label = 'Tinggi';
        break;
      case 'medium':
        color = AppColors.warning;
        label = 'Sedang';
        break;
      case 'low':
        color = AppColors.success;
        label = 'Rendah';
        break;
      default:
        color = AppColors.textMuted;
        label = prioritas;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case 'open':
        color = AppColors.warning;
        label = 'Open';
        break;
      case 'resolved':
        color = AppColors.success;
        label = 'Resolved';
        break;
      case 'closed':
        color = AppColors.textMuted;
        label = 'Closed';
        break;
      default:
        color = AppColors.textMuted;
        label = status;
    }

    return Chip(
      label: Text(
        label,
        style: TextStyle(fontSize: 10, color: color),
      ),
      backgroundColor: color.withOpacity(0.1),
    );
  }
}
