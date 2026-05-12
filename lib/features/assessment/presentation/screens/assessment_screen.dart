import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../providers/assessment_provider.dart';

class AssessmentScreen extends ConsumerStatefulWidget {
  const AssessmentScreen({super.key});

  @override
  ConsumerState<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends ConsumerState<AssessmentScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen<AssessmentState>(assessmentProvider, (previous, next) {
        if (next.successMessage != null && next.successMessage!.isNotEmpty) {
          AppSnackbar.showSuccess(context, next.successMessage!);
          ref.read(assessmentProvider.notifier).clearSuccessMessage();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assessmentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.assessmentTitle),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.selectedAssessmentId == null
              ? _AssessmentList(state: state)
              : _ScoreInput(state: state),
    );
  }
}

class _AssessmentList extends ConsumerWidget {
  final AssessmentState state;

  const _AssessmentList({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.assessments.isEmpty) {
      return const Center(child: Text('Belum ada asesmen'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.assessments.length,
      itemBuilder: (context, index) {
        final assessment = state.assessments[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getJenisColor(assessment.jenis)
                  .withOpacity(0.1),
              child: Icon(
                _getJenisIcon(assessment.jenis),
                color: _getJenisColor(assessment.jenis),
              ),
            ),
            title: Text(
              assessment.judul,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Kelas ${assessment.kelas} • ${assessment.jenis} • ${assessment.tanggal}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ref
                  .read(assessmentProvider.notifier)
                  .selectAssessment(assessment.id);
            },
          ),
        );
      },
    );
  }

  Color _getJenisColor(String jenis) {
    switch (jenis) {
      case 'UH':
        return AppColors.info;
      case 'UTS':
        return AppColors.warning;
      case 'UAS':
        return AppColors.error;
      case 'Tugas':
        return AppColors.success;
      case 'Praktik':
        return AppColors.primary;
      default:
        return AppColors.textMuted;
    }
  }

  IconData _getJenisIcon(String jenis) {
    switch (jenis) {
      case 'UH':
        return Icons.quiz;
      case 'UTS':
        return Icons.description;
      case 'UAS':
        return Icons.assessment;
      case 'Tugas':
        return Icons.assignment;
      case 'Praktik':
        return Icons.science;
      default:
        return Icons.file_copy;
    }
  }
}

class _ScoreInput extends ConsumerWidget {
  final AssessmentState state;

  const _ScoreInput({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assessment = state.assessments.firstWhere(
      (a) => a.id == state.selectedAssessmentId,
    );

    return Column(
      children: [
        // Assessment Info
        Container(
          padding: const EdgeInsets.all(16),
          color: _getJenisColor(assessment.jenis).withOpacity(0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                assessment.judul,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Kelas ${assessment.kelas} • ${assessment.jenis} • Bobot: ${assessment.bobot}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),

        // Scores List
        Expanded(
          child: ListView.builder(
            itemCount: state.scores.length,
            itemBuilder: (context, index) {
              final score = state.scores[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getGradeColor(score.grade)
                      .withOpacity(0.1),
                  child: Text(
                    score.grade,
                    style: TextStyle(
                      color: _getGradeColor(score.grade),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(score.studentName),
                subtitle: Text('Nilai: ${score.score.toStringAsFixed(1)}'),
                trailing: SizedBox(
                  width: 80,
                  child: TextField(
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      hintText: '0-100',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                    onChanged: (value) {
                      final newScore = double.tryParse(value);
                      if (newScore != null &&
                          newScore >= 0 &&
                          newScore <= 100) {
                        ref
                            .read(assessmentProvider.notifier)
                            .updateScore(index, newScore);
                      }
                    },
                  ),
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
                    ref.read(assessmentProvider.notifier).submit();
                  },
            child: state.isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('SIMPAN NILAI'),
          ),
        ),
      ],
    );
  }

  Color _getJenisColor(String jenis) {
    switch (jenis) {
      case 'UH':
        return AppColors.info;
      case 'UTS':
        return AppColors.warning;
      case 'UAS':
        return AppColors.error;
      case 'Tugas':
        return AppColors.success;
      case 'Praktik':
        return AppColors.primary;
      default:
        return AppColors.textMuted;
    }
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A':
        return AppColors.success;
      case 'B':
        return AppColors.info;
      case 'C':
        return AppColors.warning;
      case 'D':
        return AppColors.error;
      default:
        return AppColors.textMuted;
    }
  }
}
