import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../providers/journal_provider.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen<JournalState>(journalProvider, (previous, next) {
        if (next.successMessage != null && next.successMessage!.isNotEmpty) {
          AppSnackbar.showSuccess(context, next.successMessage!);
          ref.read(journalProvider.notifier).clearSuccessMessage();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(journalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.jurnalTitle),
        leading: state.selectedScheduleId != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  ref.read(journalProvider.notifier).loadSchedules();
                },
              )
            : null,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.selectedScheduleId == null
              ? _ScheduleList(state: state)
              : _JournalForm(state: state),
    );
  }
}

class _ScheduleList extends ConsumerWidget {
  final JournalState state;

  const _ScheduleList({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.schedules.isEmpty) {
      return const Center(child: Text('Tidak ada jadwal mengajar hari ini'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.schedules.length,
      itemBuilder: (context, index) {
        final schedule = state.schedules[index];
        final hasJournal = schedule.materi != null;
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: hasJournal
                  ? AppColors.success.withOpacity(0.1)
                  : AppColors.primary.withOpacity(0.1),
              child: Icon(
                hasJournal
                    ? Icons.check_circle
                    : Icons.edit_note,
                color: hasJournal
                    ? AppColors.success
                    : AppColors.primary,
              ),
            ),
            title: Text(
              'Kelas ${schedule.kelas} • ${schedule.mapelCode}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${schedule.startTime} - ${schedule.endTime} • ${schedule.room}',
            ),
            trailing: hasJournal
                ? const Icon(Icons.check_circle, color: AppColors.success)
                : const Icon(Icons.chevron_right),
            onTap: hasJournal
                ? null
                : () {
                    ref
                        .read(journalProvider.notifier)
                        .selectSchedule(schedule.id);
                  },
          ),
        );
      },
    );
  }
}

class _JournalForm extends ConsumerWidget {
  final JournalState state;

  const _JournalForm({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = state.schedules.firstWhere(
      (s) => s.id == state.selectedScheduleId,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Schedule Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kelas ${schedule.kelas} • ${schedule.mapelCode}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${schedule.startTime} - ${schedule.endTime} • ${schedule.room}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // TP yang dicapai
          const Text(
            AppStrings.jurnalTP,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (state.availableTPs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Tidak ada TP tersedia',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          else
            ...state.availableTPs.map((tp) {
              final isSelected = state.selectedTPs.contains(tp.id);
              return CheckboxListTile(
                title: Text(tp.description),
                subtitle: Text(tp.code),
                value: isSelected,
                onChanged: (value) {
                  if (value != null) {
                    ref.read(journalProvider.notifier).toggleTP(tp.id);
                  }
                },
                controlAffinity: ListTileControlAffinity.leading,
              );
            }),
          const SizedBox(height: 16),

          // Materi
          const Text(
            AppStrings.jurnalMateri,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Masukkan materi yang diajarkan...',
            ),
            onChanged: (value) {
              ref.read(journalProvider.notifier).updateMateri(value);
            },
          ),
          const SizedBox(height: 16),

          // Metode
          const Text(
            AppStrings.jurnalPemahaman,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'Metode pembelajaran (ceramah, diskusi, praktik...)',
            ),
            onChanged: (value) {
              ref.read(journalProvider.notifier).updateMetode(value);
            },
          ),
          const SizedBox(height: 16),

          // Evaluasi
          const Text(
            AppStrings.jurnalCatatan,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Evaluasi atau catatan (opsional)...',
            ),
            onChanged: (value) {
              ref.read(journalProvider.notifier).updateEvaluasi(value);
            },
          ),
          const SizedBox(height: 24),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.isSubmitting
                  ? null
                  : () {
                      ref.read(journalProvider.notifier).submit();
                    },
              child: state.isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(AppStrings.jurnalSave),
            ),
          ),
        ],
      ),
    );
  }
}
