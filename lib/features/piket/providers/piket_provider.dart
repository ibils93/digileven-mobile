import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class PiketOverviewModel {
  final String date;
  final int totalStudents;
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final List<PatrolLogModel> patrolLogs;
  final List<IzinKeluarModel> izinKeluarList;

  const PiketOverviewModel({
    required this.date,
    this.totalStudents = 0,
    this.presentCount = 0,
    this.lateCount = 0,
    this.absentCount = 0,
    this.patrolLogs = const [],
    this.izinKeluarList = const [],
  });

  factory PiketOverviewModel.fromJson(Map<String, dynamic> json) {
    return PiketOverviewModel(
      date: json['date'] ?? '',
      totalStudents: json['total_students'] ?? 0,
      presentCount: json['present_count'] ?? 0,
      lateCount: json['late_count'] ?? 0,
      absentCount: json['absent_count'] ?? 0,
      patrolLogs: (json['patrol_logs'] as List?)
              ?.map((p) => PatrolLogModel.fromJson(p))
              .toList() ??
          [],
      izinKeluarList: (json['izin_keluar'] as List?)
              ?.map((i) => IzinKeluarModel.fromJson(i))
              .toList() ??
          [],
    );
  }
}

class PatrolLogModel {
  final String id;
  final String rombelId;
  final String rombelName;
  final int period;
  final int presentCount;
  final int absentCount;
  final String? notes;

  const PatrolLogModel({
    required this.id,
    required this.rombelId,
    required this.rombelName,
    required this.period,
    required this.presentCount,
    required this.absentCount,
    this.notes,
  });

  factory PatrolLogModel.fromJson(Map<String, dynamic> json) {
    return PatrolLogModel(
      id: json['id'] ?? '',
      rombelId: json['rombel_id'] ?? '',
      rombelName: json['rombel_name'] ?? '',
      period: json['period'] ?? 0,
      presentCount: json['present_count'] ?? 0,
      absentCount: json['absent_count'] ?? 0,
      notes: json['notes'],
    );
  }
}

class IzinKeluarModel {
  final String id;
  final String siswaId;
  final String siswaName;
  final String rombelName;
  final String jenis;
  final String alasan;
  final String jamMinta;
  final String? jamKeluar;
  final String? dijemputOleh;
  final String? catatan;

  const IzinKeluarModel({
    required this.id,
    required this.siswaId,
    required this.siswaName,
    required this.rombelName,
    required this.jenis,
    required this.alasan,
    required this.jamMinta,
    this.jamKeluar,
    this.dijemputOleh,
    this.catatan,
  });

  factory IzinKeluarModel.fromJson(Map<String, dynamic> json) {
    return IzinKeluarModel(
      id: json['id'] ?? '',
      siswaId: json['siswa_id'] ?? '',
      siswaName: json['siswa_name'] ?? '',
      rombelName: json['rombel_name'] ?? '',
      jenis: json['jenis'] ?? 'sementara',
      alasan: json['alasan'] ?? '',
      jamMinta: json['jam_minta'] ?? '',
      jamKeluar: json['jam_keluar'],
      dijemputOleh: json['dijemput_oleh'],
      catatan: json['catatan'],
    );
  }
}

class PiketState {
  final bool isLoading;
  final String? error;
  final PiketOverviewModel? overview;
  final List<PatrolLogModel> patrolLogs;
  final List<IzinKeluarModel> izinKeluarList;
  final bool showPatrolForm;
  final bool showIzinForm;

  // Patrol form
  final String? selectedRombelId;
  final String? selectedRombelName;
  final int period;
  final int presentCount;
  final int absentCount;
  final String patrolNotes;

  // Izin form
  final String? selectedSiswaId;
  final String? selectedSiswaName;
  final String izinJenis;
  final String izinAlasan;
  final String izinDijemput;
  final String izinCatatan;

  const PiketState({
    this.isLoading = false,
    this.error,
    this.overview,
    this.patrolLogs = const [],
    this.izinKeluarList = const [],
    this.showPatrolForm = false,
    this.showIzinForm = false,
    this.selectedRombelId,
    this.selectedRombelName,
    this.period = 1,
    this.presentCount = 0,
    this.absentCount = 0,
    this.patrolNotes = '',
    this.selectedSiswaId,
    this.selectedSiswaName,
    this.izinJenis = 'sementara',
    this.izinAlasan = '',
    this.izinDijemput = '',
    this.izinCatatan = '',
  });

  PiketState copyWith({
    bool? isLoading,
    String? error,
    PiketOverviewModel? overview,
    List<PatrolLogModel>? patrolLogs,
    List<IzinKeluarModel>? izinKeluarList,
    bool? showPatrolForm,
    bool? showIzinForm,
    String? selectedRombelId,
    String? selectedRombelName,
    int? period,
    int? presentCount,
    int? absentCount,
    String? patrolNotes,
    String? selectedSiswaId,
    String? selectedSiswaName,
    String? izinJenis,
    String? izinAlasan,
    String? izinDijemput,
    String? izinCatatan,
  }) {
    return PiketState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      overview: overview ?? this.overview,
      patrolLogs: patrolLogs ?? this.patrolLogs,
      izinKeluarList: izinKeluarList ?? this.izinKeluarList,
      showPatrolForm: showPatrolForm ?? this.showPatrolForm,
      showIzinForm: showIzinForm ?? this.showIzinForm,
      selectedRombelId: selectedRombelId ?? this.selectedRombelId,
      selectedRombelName: selectedRombelName ?? this.selectedRombelName,
      period: period ?? this.period,
      presentCount: presentCount ?? this.presentCount,
      absentCount: absentCount ?? this.absentCount,
      patrolNotes: patrolNotes ?? this.patrolNotes,
      selectedSiswaId: selectedSiswaId ?? this.selectedSiswaId,
      selectedSiswaName: selectedSiswaName ?? this.selectedSiswaName,
      izinJenis: izinJenis ?? this.izinJenis,
      izinAlasan: izinAlasan ?? this.izinAlasan,
      izinDijemput: izinDijemput ?? this.izinDijemput,
      izinCatatan: izinCatatan ?? this.izinCatatan,
    );
  }
}

class PiketService {
  final _dio = DioClient.instance;

  Future<PiketOverviewModel> getOverview() async {
    try {
      final response = await _dio.get(ApiEndpoints.piketOverview);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return PiketOverviewModel.fromJson(data);
      }
      throw Exception('Gagal memuat data piket');
    } catch (e) {
      throw Exception('Gagal memuat data piket: ${e.toString()}');
    }
  }

  Future<bool> submitPatrolLog({
    required String rombelId,
    required int period,
    required int presentCount,
    required int absentCount,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.piketPatrol,
        data: {
          'rombel_id': rombelId,
          'period': period,
          'present_count': presentCount,
          'absent_count': absentCount,
          'notes': notes,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal menyimpan patrol log: ${e.toString()}');
    }
  }

  Future<bool> submitIzinKeluar({
    required String siswaId,
    required String jenis,
    required String alasan,
    String? dijemputOleh,
    String? catatan,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.piketLeavePermits,
        data: {
          'siswaId': siswaId,
          'jenis': jenis,
          'alasan': alasan,
          'dijemputOleh': dijemputOleh,
          'catatan': catatan,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal menyimpan izin keluar: ${e.toString()}');
    }
  }
}

class PiketNotifier extends StateNotifier<PiketState> {
  final PiketService _service;

  PiketNotifier(this._service) : super(const PiketState()) {
    loadOverview();
  }

  Future<void> loadOverview() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final overview = await _service.getOverview();
      state = state.copyWith(
        isLoading: false,
        overview: overview,
        patrolLogs: overview.patrolLogs,
        izinKeluarList: overview.izinKeluarList,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void showPatrolForm() {
    state = state.copyWith(
      showPatrolForm: true,
      selectedRombelId: null,
      period: 1,
      presentCount: 0,
      absentCount: 0,
      patrolNotes: '',
    );
  }

  void hidePatrolForm() {
    state = state.copyWith(showPatrolForm: false);
  }

  void showIzinForm() {
    state = state.copyWith(
      showIzinForm: true,
      selectedSiswaId: null,
      selectedSiswaName: null,
      izinJenis: 'sementara',
      izinAlasan: '',
      izinDijemput: '',
      izinCatatan: '',
    );
  }

  void hideIzinForm() {
    state = state.copyWith(showIzinForm: false);
  }

  void updatePatrolRombel(String rombelId, String rombelName) {
    state = state.copyWith(
      selectedRombelId: rombelId,
      selectedRombelName: rombelName,
    );
  }

  void updatePatrolPeriod(int period) {
    state = state.copyWith(period: period);
  }

  void updatePatrolCounts(int present, int absent) {
    state = state.copyWith(
      presentCount: present,
      absentCount: absent,
    );
  }

  void updatePatrolNotes(String notes) {
    state = state.copyWith(patrolNotes: notes);
  }

  void updateIzinSiswa(String siswaId, String siswaName) {
    state = state.copyWith(
      selectedSiswaId: siswaId,
      selectedSiswaName: siswaName,
    );
  }

  void updateIzinJenis(String jenis) {
    state = state.copyWith(izinJenis: jenis);
  }

  void updateIzinAlasan(String alasan) {
    state = state.copyWith(izinAlasan: alasan);
  }

  void updateIzinDijemput(String dijemput) {
    state = state.copyWith(izinDijemput: dijemput);
  }

  void updateIzinCatatan(String catatan) {
    state = state.copyWith(izinCatatan: catatan);
  }

  Future<void> submitPatrol() async {
    if (state.selectedRombelId == null) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final success = await _service.submitPatrolLog(
        rombelId: state.selectedRombelId!,
        period: state.period,
        presentCount: state.presentCount,
        absentCount: state.absentCount,
        notes: state.patrolNotes.isEmpty ? null : state.patrolNotes,
      );

      if (success) {
        state = state.copyWith(
          isLoading: false,
          showPatrolForm: false,
        );
        await loadOverview();
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> submitIzin() async {
    if (state.selectedSiswaId == null || state.izinAlasan.isEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final success = await _service.submitIzinKeluar(
        siswaId: state.selectedSiswaId!,
        jenis: state.izinJenis,
        alasan: state.izinAlasan,
        dijemputOleh:
            state.izinDijemput.isEmpty ? null : state.izinDijemput,
        catatan: state.izinCatatan.isEmpty ? null : state.izinCatatan,
      );

      if (success) {
        state = state.copyWith(
          isLoading: false,
          showIzinForm: false,
        );
        await loadOverview();
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

final piketServiceProvider = Provider<PiketService>((ref) {
  return PiketService();
});

final piketProvider = StateNotifierProvider<PiketNotifier, PiketState>((ref) {
  return PiketNotifier(ref.watch(piketServiceProvider));
});
