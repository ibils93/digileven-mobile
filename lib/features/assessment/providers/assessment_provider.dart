import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class AssessmentModel {
  final String id;
  final String mapelCode;
  final int kelas;
  final String jenis; // UH, UTS, UAS, Tugas, Praktik
  final String judul;
  final String? deskripsi;
  final String tanggal;
  final int bobot;

  const AssessmentModel({
    required this.id,
    required this.mapelCode,
    required this.kelas,
    required this.jenis,
    required this.judul,
    this.deskripsi,
    required this.tanggal,
    this.bobot = 1,
  });

  factory AssessmentModel.fromJson(Map<String, dynamic> json) {
    return AssessmentModel(
      id: json['id'] ?? '',
      mapelCode: json['mapel_code'] ?? '',
      kelas: json['kelas'] ?? 0,
      jenis: json['jenis'] ?? '',
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'],
      tanggal: json['tanggal'] ?? '',
      bobot: json['bobot'] ?? 1,
    );
  }
}

class ScoreModel {
  final String id;
  final String assessmentId;
  final String studentId;
  final String studentName;
  final double score;
  final String grade;
  final String? catatan;

  const ScoreModel({
    required this.id,
    required this.assessmentId,
    required this.studentId,
    required this.studentName,
    required this.score,
    required this.grade,
    this.catatan,
  });

  factory ScoreModel.fromJson(Map<String, dynamic> json) {
    return ScoreModel(
      id: json['id'] ?? '',
      assessmentId: json['assessment_id'] ?? '',
      studentId: json['student_id'] ?? '',
      studentName: json['student_name'] ?? '',
      score: (json['score'] ?? 0).toDouble(),
      grade: json['grade'] ?? '',
      catatan: json['catatan'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'score': score,
      'grade': grade,
      'catatan': catatan,
    };
  }
}

class AssessmentState {
  final bool isLoading;
  final String? error;
  final List<AssessmentModel> assessments;
  final List<ScoreModel> scores;
  final String? selectedAssessmentId;
  final bool isSubmitting;
  final String? successMessage;

  const AssessmentState({
    this.isLoading = false,
    this.error,
    this.assessments = const [],
    this.scores = const [],
    this.selectedAssessmentId,
    this.isSubmitting = false,
    this.successMessage,
  });

  AssessmentState copyWith({
    bool? isLoading,
    String? error,
    List<AssessmentModel>? assessments,
    List<ScoreModel>? scores,
    String? selectedAssessmentId,
    bool? isSubmitting,
    String? successMessage,
  }) {
    return AssessmentState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      assessments: assessments ?? this.assessments,
      scores: scores ?? this.scores,
      selectedAssessmentId: selectedAssessmentId ?? this.selectedAssessmentId,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      successMessage: successMessage,
    );
  }
}

class AssessmentService {
  final _dio = DioClient.instance;

  Future<List<AssessmentModel>> getAssessments() async {
    try {
      final response = await _dio.get(ApiEndpoints.assessments);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final assessments = (data['assessments'] as List?)
                ?.map((a) => AssessmentModel.fromJson(a))
                .toList() ??
            [];
        return assessments;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat asesmen: ${e.toString()}');
    }
  }

  Future<List<ScoreModel>> getScores(String assessmentId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.scores,
        queryParameters: {'assessmentId': assessmentId},
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final scores = (data['scores'] as List?)
                ?.map((s) => ScoreModel.fromJson(s))
                .toList() ??
            [];
        return scores;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat nilai: ${e.toString()}');
    }
  }

  Future<bool> submitScores({
    required String assessmentId,
    required List<Map<String, dynamic>> scores,
  }) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.assessments,
        data: {
          'assessmentId': assessmentId,
          'scores': scores,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Gagal menyimpan nilai: ${e.toString()}');
    }
  }
}

class AssessmentNotifier extends StateNotifier<AssessmentState> {
  final AssessmentService _service;

  AssessmentNotifier(this._service) : super(const AssessmentState()) {
    loadAssessments();
  }

  Future<void> loadAssessments() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final assessments = await _service.getAssessments();
      state = state.copyWith(
        isLoading: false,
        assessments: assessments,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> selectAssessment(String assessmentId) async {
    state = state.copyWith(
      isLoading: true,
      selectedAssessmentId: assessmentId,
      error: null,
    );
    try {
      final scores = await _service.getScores(assessmentId);
      state = state.copyWith(
        isLoading: false,
        scores: scores,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void updateScore(int index, double score) {
    final updatedScores = List<ScoreModel>.from(state.scores);
    final grade = _calculateGrade(score);
    updatedScores[index] = ScoreModel(
      id: updatedScores[index].id,
      assessmentId: updatedScores[index].assessmentId,
      studentId: updatedScores[index].studentId,
      studentName: updatedScores[index].studentName,
      score: score,
      grade: grade,
      catatan: updatedScores[index].catatan,
    );
    state = state.copyWith(scores: updatedScores);
  }

  String _calculateGrade(double score) {
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'E';
  }

  Future<void> submit() async {
    if (state.selectedAssessmentId == null) return;

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final scores = state.scores
          .map((s) => {
                'studentId': s.studentId,
                'score': s.score,
                'grade': s.grade,
                'catatan': s.catatan,
              })
          .toList();

      final success = await _service.submitScores(
        assessmentId: state.selectedAssessmentId!,
        scores: scores,
      );

      if (success) {
        state = state.copyWith(
          isSubmitting: false,
          successMessage: 'Nilai berhasil disimpan',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: e.toString(),
      );
    }
  }

  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }
}

final assessmentServiceProvider = Provider<AssessmentService>((ref) {
  return AssessmentService();
});

final assessmentProvider =
    StateNotifierProvider<AssessmentNotifier, AssessmentState>((ref) {
  return AssessmentNotifier(ref.watch(assessmentServiceProvider));
});
