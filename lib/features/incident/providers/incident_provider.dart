import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class IncidentModel {
  final String id;
  final String siswaId;
  final String siswaName;
  final String rombelName;
  final String jenisPelanggaran;
  final String keterangan;
  final String? fotoBukti;
  final String tanggal;
  final String createdAt;
  final String status;
  final String? tindakLanjut;

  const IncidentModel({
    required this.id,
    required this.siswaId,
    required this.siswaName,
    required this.rombelName,
    required this.jenisPelanggaran,
    required this.keterangan,
    this.fotoBukti,
    required this.tanggal,
    required this.createdAt,
    required this.status,
    this.tindakLanjut,
  });

  factory IncidentModel.fromJson(Map<String, dynamic> json) {
    return IncidentModel(
      id: json['id'] ?? '',
      siswaId: json['siswa_id'] ?? '',
      siswaName: json['siswa_name'] ?? '',
      rombelName: json['rombel_name'] ?? '',
      jenisPelanggaran: json['jenis_pelanggaran'] ?? '',
      keterangan: json['keterangan'] ?? '',
      fotoBukti: json['foto_bukti'],
      tanggal: json['tanggal'] ?? '',
      createdAt: json['created_at'] ?? '',
      status: json['status'] ?? 'pending',
      tindakLanjut: json['tindak_lanjut'],
    );
  }
}

class IncidentState {
  final bool isLoading;
  final String? error;
  final List<IncidentModel> incidents;
  final bool showForm;
  final bool isSubmitting;
  final String? successMessage;

  final String selectedSiswaId;
  final String selectedSiswaName;
  final String selectedRombelName;
  final String jenisPelanggaran;
  final String keterangan;
  final String tanggal;

  const IncidentState({
    this.isLoading = false,
    this.error,
    this.incidents = const [],
    this.showForm = false,
    this.isSubmitting = false,
    this.successMessage,
    this.selectedSiswaId = '',
    this.selectedSiswaName = '',
    this.selectedRombelName = '',
    this.jenisPelanggaran = '',
    this.keterangan = '',
    this.tanggal = '',
  });

  IncidentState copyWith({
    bool? isLoading,
    String? error,
    List<IncidentModel>? incidents,
    bool? showForm,
    bool? isSubmitting,
    String? successMessage,
    String? selectedSiswaId,
    String? selectedSiswaName,
    String? selectedRombelName,
    String? jenisPelanggaran,
    String? keterangan,
    String? tanggal,
  }) {
    return IncidentState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      incidents: incidents ?? this.incidents,
      showForm: showForm ?? this.showForm,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      successMessage: successMessage,
      selectedSiswaId: selectedSiswaId ?? this.selectedSiswaId,
      selectedSiswaName: selectedSiswaName ?? this.selectedSiswaName,
      selectedRombelName: selectedRombelName ?? this.selectedRombelName,
      jenisPelanggaran: jenisPelanggaran ?? this.jenisPelanggaran,
      keterangan: keterangan ?? this.keterangan,
      tanggal: tanggal ?? this.tanggal,
    );
  }
}

class IncidentService {
  final _dio = DioClient.instance;

  Future<List<IncidentModel>> getIncidents() async {
    try {
      final response = await _dio.get(ApiEndpoints.piketIncident);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final incidents = (data['incidents'] as List?)
                ?.map((i) => IncidentModel.fromJson(i))
                .toList() ??
            [];
        return incidents;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat data insiden: ${e.toString()}');
    }
  }

  Future<bool> createIncident({
    required String siswaId,
    required String siswaName,
    required String rombelName,
    required String jenisPelanggaran,
    required String keterangan,
    String? tanggal,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.piketIncident,
        data: {
          'siswa_id': siswaId,
          'siswa_name': siswaName,
          'rombel_name': rombelName,
          'jenis_pelanggaran': jenisPelanggaran,
          'keterangan': keterangan,
          'tanggal': tanggal,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal membuat laporan insiden: ${e.toString()}');
    }
  }
}

class IncidentNotifier extends StateNotifier<IncidentState> {
  final IncidentService _service;

  IncidentNotifier(this._service) : super(const IncidentState()) {
    loadIncidents();
  }

  Future<void> loadIncidents() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final incidents = await _service.getIncidents();
      state = state.copyWith(
        isLoading: false,
        incidents: incidents,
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
      selectedSiswaName: '',
      selectedRombelName: '',
      jenisPelanggaran: '',
      keterangan: '',
      tanggal: DateTime.now().toIso8601String().split('T').first,
    );
  }

  void hideForm() {
    state = state.copyWith(showForm: false);
  }

  void updateSiswa(String siswaId, String siswaName) {
    state = state.copyWith(
      selectedSiswaId: siswaId,
      selectedSiswaName: siswaName,
    );
  }

  void updateRombel(String rombelName) {
    state = state.copyWith(selectedRombelName: rombelName);
  }

  void updateJenisPelanggaran(String jenis) {
    state = state.copyWith(jenisPelanggaran: jenis);
  }

  void updateKeterangan(String keterangan) {
    state = state.copyWith(keterangan: keterangan);
  }

  void updateTanggal(String tanggal) {
    state = state.copyWith(tanggal: tanggal);
  }

  Future<void> submit() async {
    if (state.selectedSiswaId.isEmpty ||
        state.jenisPelanggaran.isEmpty ||
        state.keterangan.isEmpty) return;

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final success = await _service.createIncident(
        siswaId: state.selectedSiswaId,
        siswaName: state.selectedSiswaName,
        rombelName: state.selectedRombelName,
        jenisPelanggaran: state.jenisPelanggaran,
        keterangan: state.keterangan,
        tanggal: state.tanggal.isEmpty ? null : state.tanggal,
      );

      if (success) {
        state = state.copyWith(
          isSubmitting: false,
          successMessage: 'Laporan insiden berhasil dibuat',
          showForm: false,
        );
        await loadIncidents();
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

final incidentServiceProvider = Provider<IncidentService>((ref) {
  return IncidentService();
});

final incidentProvider =
    StateNotifierProvider<IncidentNotifier, IncidentState>((ref) {
  return IncidentNotifier(ref.watch(incidentServiceProvider));
});
