import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class EscalationModel {
  final String id;
  final String siswaId;
  final String jenis;
  final String deskripsi;
  final String status;
  final String prioritas;
  final String tanggal;
  final String createdAt;
  final String updatedAt;

  const EscalationModel({
    required this.id,
    required this.siswaId,
    required this.jenis,
    required this.deskripsi,
    required this.status,
    required this.prioritas,
    required this.tanggal,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EscalationModel.fromJson(Map<String, dynamic> json) {
    return EscalationModel(
      id: json['id'] ?? '',
      siswaId: json['siswa_id'] ?? '',
      jenis: json['jenis'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      status: json['status'] ?? 'open',
      prioritas: json['prioritas'] ?? 'medium',
      tanggal: json['tanggal'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class EscalationState {
  final bool isLoading;
  final String? error;
  final List<EscalationModel> escalations;
  final bool showForm;

  // Form fields
  final String selectedSiswaId;
  final String jenis;
  final String deskripsi;
  final String prioritas;
  final bool isSubmitting;
  final String? successMessage;

  const EscalationState({
    this.isLoading = false,
    this.error,
    this.escalations = const [],
    this.showForm = false,
    this.selectedSiswaId = '',
    this.jenis = '',
    this.deskripsi = '',
    this.prioritas = 'medium',
    this.isSubmitting = false,
    this.successMessage,
  });

  EscalationState copyWith({
    bool? isLoading,
    String? error,
    List<EscalationModel>? escalations,
    bool? showForm,
    String? selectedSiswaId,
    String? jenis,
    String? deskripsi,
    String? prioritas,
    bool? isSubmitting,
    String? successMessage,
  }) {
    return EscalationState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      escalations: escalations ?? this.escalations,
      showForm: showForm ?? this.showForm,
      selectedSiswaId: selectedSiswaId ?? this.selectedSiswaId,
      jenis: jenis ?? this.jenis,
      deskripsi: deskripsi ?? this.deskripsi,
      prioritas: prioritas ?? this.prioritas,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      successMessage: successMessage,
    );
  }
}

class EscalationService {
  final _dio = DioClient.instance;

  Future<List<EscalationModel>> getEscalations({String? status}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.eskalasi,
        queryParameters: status != null ? {'status': status} : null,
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final escalations = (data['escalations'] as List?)
                ?.map((e) => EscalationModel.fromJson(e))
                .toList() ??
            [];
        return escalations;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat data eskalasi: ${e.toString()}');
    }
  }

  Future<bool> createEscalation({
    required String siswaId,
    required String jenis,
    required String deskripsi,
    required String prioritas,
    String? tanggal,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.eskalasi,
        data: {
          'siswaId': siswaId,
          'jenis': jenis,
          'deskripsi': deskripsi,
          'prioritas': prioritas,
          'tanggal': tanggal,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal membuat eskalasi: ${e.toString()}');
    }
  }
}

class EscalationNotifier extends StateNotifier<EscalationState> {
  final EscalationService _service;

  EscalationNotifier(this._service) : super(const EscalationState()) {
    loadEscalations();
  }

  Future<void> loadEscalations() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final escalations = await _service.getEscalations();
      state = state.copyWith(
        isLoading: false,
        escalations: escalations,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void showAddForm() {
    state = state.copyWith(
      showForm: true,
      selectedSiswaId: '',
      jenis: '',
      deskripsi: '',
      prioritas: 'medium',
    );
  }

  void hideForm() {
    state = state.copyWith(showForm: false);
  }

  void updateSiswaId(String siswaId) {
    state = state.copyWith(selectedSiswaId: siswaId);
  }

  void updateJenis(String jenis) {
    state = state.copyWith(jenis: jenis);
  }

  void updateDeskripsi(String deskripsi) {
    state = state.copyWith(deskripsi: deskripsi);
  }

  void updatePrioritas(String prioritas) {
    state = state.copyWith(prioritas: prioritas);
  }

  Future<void> submit() async {
    if (state.selectedSiswaId.isEmpty || state.jenis.isEmpty || state.deskripsi.isEmpty) return;

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final success = await _service.createEscalation(
        siswaId: state.selectedSiswaId,
        jenis: state.jenis,
        deskripsi: state.deskripsi,
        prioritas: state.prioritas,
      );

      if (success) {
        state = state.copyWith(
          isSubmitting: false,
          successMessage: 'Eskalasi berhasil dibuat',
          showForm: false,
        );
        await loadEscalations();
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

final escalationServiceProvider = Provider<EscalationService>((ref) {
  return EscalationService();
});

final escalationProvider =
    StateNotifierProvider<EscalationNotifier, EscalationState>((ref) {
  return EscalationNotifier(ref.watch(escalationServiceProvider));
});
