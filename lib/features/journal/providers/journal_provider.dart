import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class JournalModel {
  final String id;
  final String kelas;
  final String mapelCode;
  final String date;
  final String startTime;
  final String endTime;
  final String room;
  final String? materi;
  final List<String>? tpIds;
  final String? metode;
  final String? evaluasi;

  const JournalModel({
    required this.id,
    required this.kelas,
    required this.mapelCode,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.room,
    this.materi,
    this.tpIds,
    this.metode,
    this.evaluasi,
  });

  factory JournalModel.fromJson(Map<String, dynamic> json) {
    return JournalModel(
      id: json['id'] ?? '',
      kelas: json['kelas']?.toString() ?? '',
      mapelCode: json['mapelCode'] ?? json['mapel_code'] ?? '',
      date: json['tanggal'] ?? json['date'] ?? '',
      startTime: json['mulai'] ?? json['start_time'] ?? '',
      endTime: json['selesai'] ?? json['end_time'] ?? '',
      room: json['ruang'] ?? json['room'] ?? '',
      materi: json['materi'],
      tpIds: (json['tpIds'] as List?)?.map((e) => e.toString()).toList(),
      metode: json['metode'],
      evaluasi: json['evaluasi'],
    );
  }
}

class TPModel {
  final String id;
  final String code;
  final String description;
  final int kelas;

  const TPModel({
    required this.id,
    required this.code,
    required this.description,
    this.kelas = 7,
  });

  factory TPModel.fromJson(Map<String, dynamic> json) {
    return TPModel(
      id: json['id'] ?? '',
      code: json['kode'] ?? json['code'] ?? '',
      description: json['deskripsi'] ?? json['description'] ?? '',
      kelas: json['kelas'] ?? 7,
    );
  }
}

class JournalState {
  final bool isLoading;
  final String? error;
  final List<JournalModel> schedules;
  final List<TPModel> availableTPs;
  final String? selectedScheduleId;
  final bool isSubmitting;
  final String? successMessage;

  // Form fields
  final String materi;
  final List<String> selectedTPs;
  final String metode;
  final String evaluasi;
  final String catatan;

  const JournalState({
    this.isLoading = false,
    this.error,
    this.schedules = const [],
    this.availableTPs = const [],
    this.selectedScheduleId,
    this.isSubmitting = false,
    this.successMessage,
    this.materi = '',
    this.selectedTPs = const [],
    this.metode = '',
    this.evaluasi = '',
    this.catatan = '',
  });

  JournalState copyWith({
    bool? isLoading,
    String? error,
    List<JournalModel>? schedules,
    List<TPModel>? availableTPs,
    String? selectedScheduleId,
    bool? isSubmitting,
    String? successMessage,
    String? materi,
    List<String>? selectedTPs,
    String? metode,
    String? evaluasi,
    String? catatan,
  }) {
    return JournalState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      schedules: schedules ?? this.schedules,
      availableTPs: availableTPs ?? this.availableTPs,
      selectedScheduleId: selectedScheduleId ?? this.selectedScheduleId,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      successMessage: successMessage,
      materi: materi ?? this.materi,
      selectedTPs: selectedTPs ?? this.selectedTPs,
      metode: metode ?? this.metode,
      evaluasi: evaluasi ?? this.evaluasi,
      catatan: catatan ?? this.catatan,
    );
  }
}

class JournalService {
  final _dio = DioClient.instance;

  Future<List<JournalModel>> getTodaySchedules() async {
    try {
      final response = await _dio.get(ApiEndpoints.jurnal);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final scheduleToday = (data['data']?['scheduleToday'] as List?)
                ?.map((s) => JournalModel.fromJson(s))
                .toList() ??
            [];
        return scheduleToday;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat jadwal: ${e.toString()}');
    }
  }

  Future<List<TPModel>> getAvailableTPs(String mapelCode, int kelas) async {
    try {
      final response = await _dio.get(
        '/api/v1/tp',
        queryParameters: {
          'mapelCode': mapelCode,
          'kelas': kelas,
        },
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final tps = (data['data']?['tps'] as List?)
                ?.map((t) => TPModel.fromJson(t))
                .toList() ??
            [];
        return tps;
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> submitJournal({
    required String mapelCode,
    required int kelas,
    required List<String> tpIds,
    required String materi,
    required String metode,
    required String tanggal,
    String? evaluasi,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.jurnal,
        data: {
          'mapelCode': mapelCode,
          'kelas': kelas,
          'tpIds': tpIds,
          'materi': materi,
          'metode': metode,
          'tanggal': tanggal,
          'evaluasi': evaluasi,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal menyimpan jurnal: ${e.toString()}');
    }
  }
}

class JournalNotifier extends StateNotifier<JournalState> {
  final JournalService _service;

  JournalNotifier(this._service) : super(const JournalState()) {
    loadSchedules();
  }

  Future<void> loadSchedules() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final schedules = await _service.getTodaySchedules();
      state = state.copyWith(
        isLoading: false,
        schedules: schedules,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> selectSchedule(String scheduleId) async {
    state = state.copyWith(
      isLoading: true,
      selectedScheduleId: scheduleId,
      error: null,
      materi: '',
      selectedTPs: [],
      metode: '',
      evaluasi: '',
      catatan: '',
    );

    final schedule =
        state.schedules.firstWhere((s) => s.id == scheduleId);
    final kelas = int.tryParse(schedule.kelas) ?? 7;
    final tps = await _service.getAvailableTPs(schedule.mapelCode, kelas);
    state = state.copyWith(
      isLoading: false,
      availableTPs: tps,
    );
  }

  void updateMateri(String materi) {
    state = state.copyWith(materi: materi);
  }

  void toggleTP(String tpId) {
    final selectedTPs = List<String>.from(state.selectedTPs);
    if (selectedTPs.contains(tpId)) {
      selectedTPs.remove(tpId);
    } else {
      selectedTPs.add(tpId);
    }
    state = state.copyWith(selectedTPs: selectedTPs);
  }

  void updateMetode(String metode) {
    state = state.copyWith(metode: metode);
  }

  void updateEvaluasi(String evaluasi) {
    state = state.copyWith(evaluasi: evaluasi);
  }

  void updateCatatan(String catatan) {
    state = state.copyWith(catatan: catatan);
  }

  Future<void> submit() async {
    if (state.selectedScheduleId == null) return;

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final schedule =
          state.schedules.firstWhere((s) => s.id == state.selectedScheduleId);
      final kelas = int.tryParse(schedule.kelas) ?? 7;
      final today = DateTime.now().toIso8601String().split('T')[0];

      final success = await _service.submitJournal(
        mapelCode: schedule.mapelCode,
        kelas: kelas,
        tpIds: state.selectedTPs,
        materi: state.materi,
        metode: state.metode,
        tanggal: today,
        evaluasi: state.evaluasi.isEmpty ? null : state.evaluasi,
      );

      if (success) {
        state = state.copyWith(
          isSubmitting: false,
          successMessage: 'Jurnal berhasil disimpan',
        );
        // Reset form
        state = state.copyWith(
          selectedScheduleId: null,
          materi: '',
          selectedTPs: [],
          metode: '',
          evaluasi: '',
          catatan: '',
        );
        // Reload schedules
        await loadSchedules();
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

final journalServiceProvider = Provider<JournalService>((ref) {
  return JournalService();
});

final journalProvider =
    StateNotifierProvider<JournalNotifier, JournalState>((ref) {
  return JournalNotifier(ref.watch(journalServiceProvider));
});
