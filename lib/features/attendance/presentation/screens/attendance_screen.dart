import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../providers/attendance_provider.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen<AttendanceState>(attendanceProvider, (previous, next) {
        if (next.successMessage != null && next.successMessage!.isNotEmpty) {
          AppSnackbar.showSuccess(context, next.successMessage!);
          ref.read(attendanceProvider.notifier).clearSuccessMessage();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(attendanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.presensiTitle),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.selectedScheduleId == null
              ? _ScheduleList(state: state)
              : _AttendanceInput(state: state),
    );
  }
}

class _ScheduleList extends ConsumerWidget {
  final AttendanceState state;

  const _ScheduleList({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.schedules.isEmpty) {
      return const Center(child: Text('Tidak ada jadwal hari ini'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.schedules.length,
      itemBuilder: (context, index) {
        final schedule = state.schedules[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: schedule.status == 'submitted'
                  ? AppColors.success.withOpacity(0.1)
                  : AppColors.primary.withOpacity(0.1),
              child: Icon(
                schedule.status == 'submitted'
                    ? Icons.check_circle
                    : Icons.schedule,
                color: schedule.status == 'submitted'
                    ? AppColors.success
                    : AppColors.primary,
              ),
            ),
            title: Text(
              '${schedule.rombelName} • ${schedule.mapel}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${schedule.startTime} - ${schedule.endTime} • ${schedule.room}',
            ),
            trailing: schedule.status == 'submitted'
                ? const Icon(Icons.check_circle, color: AppColors.success)
                : const Icon(Icons.chevron_right),
            onTap: schedule.status == 'submitted'
                ? null
                : () {
                    ref
                        .read(attendanceProvider.notifier)
                        .selectSchedule(schedule.id, schedule.rombelId, schedule.jamKe);
                  },
          ),
        );
      },
    );
  }
}

class _AttendanceInput extends ConsumerWidget {
  final AttendanceState state;

  const _AttendanceInput({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = state.schedules.firstWhere(
      (s) => s.id == state.selectedScheduleId,
    );

    return Column(
      children: [
        // Schedule Info
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.primary.withOpacity(0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${schedule.rombelName} • ${schedule.mapel}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${schedule.startTime} - ${schedule.endTime} • ${schedule.room}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _StatusBadge(
                    label: 'H: ${state.presentCount}',
                    color: AppColors.hadir,
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(
                    label: 'S: ${state.sickCount}',
                    color: AppColors.sakit,
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(
                    label: 'I: ${state.permissionCount}',
                    color: AppColors.izin,
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(
                    label: 'A: ${state.absentCount}',
                    color: AppColors.alpha,
                  ),
                ],
              ),
            ],
          ),
        ),

        // All Present Button
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: () {
              ref.read(attendanceProvider.notifier).setAllPresent();
            },
            icon: const Icon(Icons.check_circle_outline),
            label: const Text(AppStrings.presensiAllPresent),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ),

        // Student List
        Expanded(
          child: ListView.builder(
            itemCount: state.students.length,
            itemBuilder: (context, index) {
              final student = state.students[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getStatusColor(student.status)
                      .withOpacity(0.1),
                  child: Text(
                    student.status,
                    style: TextStyle(
                      color: _getStatusColor(student.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(student.nama),
                subtitle: Text(student.nisn),
                trailing: _StatusSelector(
                  currentStatus: student.status,
                  onStatusChanged: (status) {
                    ref
                        .read(attendanceProvider.notifier)
                        .updateStudentStatus(index, status);
                  },
                ),
              );
            },
          ),
        ),

        // Submit Button
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: state.isSubmitting
                ? null
                : () {
                    ref.read(attendanceProvider.notifier).submit();
                  },
            child: state.isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(AppStrings.presensiSave),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'H':
        return AppColors.hadir;
      case 'S':
        return AppColors.sakit;
      case 'I':
        return AppColors.izin;
      case 'A':
        return AppColors.alpha;
      default:
        return AppColors.textMuted;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusSelector extends StatelessWidget {
  final String currentStatus;
  final Function(String) onStatusChanged;

  const _StatusSelector({
    required this.currentStatus,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: currentStatus,
      onSelected: onStatusChanged,
      itemBuilder: (context) => [
        _buildStatusOption('H', 'Hadir', AppColors.hadir),
        _buildStatusOption('S', 'Sakit', AppColors.sakit),
        _buildStatusOption('I', 'Izin', AppColors.izin),
        _buildStatusOption('A', 'Alpha', AppColors.alpha),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _getStatusColor(currentStatus).withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          currentStatus,
          style: TextStyle(
            color: _getStatusColor(currentStatus),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  PopupMenuEntry<String> _buildStatusOption(
      String value, String label, Color color) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'H':
        return AppColors.hadir;
      case 'S':
        return AppColors.sakit;
      case 'I':
        return AppColors.izin;
      case 'A':
        return AppColors.alpha;
      default:
        return AppColors.textMuted;
    }
  }
}
