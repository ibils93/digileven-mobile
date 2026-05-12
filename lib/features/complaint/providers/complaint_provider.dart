import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class ComplaintResult {
  final String kode;
  final String prioritas;

  const ComplaintResult({required this.kode, required this.prioritas});

  factory ComplaintResult.fromJson(Map<String, dynamic> json) {
    return ComplaintResult(
      kode: json['kode'] ?? '',
      prioritas: json['prioritas'] ?? 'Sedang',
    );
  }
}

class ComplaintSubmission {
  final String? pelapor;
  final String? kontak;
  final String? kategori;
  final String isi;

  const ComplaintSubmission({
    this.pelapor,
    this.kontak,
    this.kategori,
    required this.isi,
  });

  Map<String, dynamic> toJson() {
    return {
      if (pelapor != null && pelapor!.isNotEmpty) 'pelapor': pelapor,
      if (kontak != null && kontak!.isNotEmpty) 'kontak': kontak,
      if (kategori != null && kategori!.isNotEmpty) 'kategori': kategori,
      'isi': isi,
    };
  }
}

class ComplaintState {
  final bool isSubmitting;
  final String? error;
  final ComplaintResult? result;
  final bool isSuccess;

  const ComplaintState({
    this.isSubmitting = false,
    this.error,
    this.result,
    this.isSuccess = false,
  });

  ComplaintState copyWith({
    bool? isSubmitting,
    String? error,
    ComplaintResult? result,
    bool? isSuccess,
  }) {
    return ComplaintState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
      result: result ?? this.result,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class ComplaintService {
  final _dio = DioClient.instance;

  Future<ComplaintResult> submitComplaint({
    required String tenantId,
    required ComplaintSubmission submission,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiEndpoints.complaintSubmit}/$tenantId',
        data: submission.toJson(),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return ComplaintResult.fromJson(data['complaint']);
      }
      throw Exception('Gagal mengirim pengaduan');
    } catch (e) {
      if (e.toString().contains('Gagal mengirim pengaduan')) rethrow;
      throw Exception('Gagal mengirim pengaduan: ${e.toString()}');
    }
  }
}

class ComplaintNotifier extends StateNotifier<ComplaintState> {
  final ComplaintService _service;

  ComplaintNotifier(this._service) : super(const ComplaintState());

  Future<void> submitComplaint({
    required String tenantId,
    required ComplaintSubmission submission,
  }) async {
    state = state.copyWith(isSubmitting: true, error: null, isSuccess: false);
    try {
      final result = await _service.submitComplaint(
        tenantId: tenantId,
        submission: submission,
      );
      state = state.copyWith(
        isSubmitting: false,
        isSuccess: true,
        result: result,
      );
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: e.toString(),
      );
    }
  }

  void reset() {
    state = const ComplaintState();
  }
}

final complaintServiceProvider = Provider<ComplaintService>((ref) {
  return ComplaintService();
});

final complaintProvider =
    StateNotifierProvider<ComplaintNotifier, ComplaintState>((ref) {
  return ComplaintNotifier(ref.watch(complaintServiceProvider));
});
