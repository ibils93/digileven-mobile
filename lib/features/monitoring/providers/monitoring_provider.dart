import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class MonitoringStudentModel {
  final String id;
  final String nama;
  final String nisn;
  final String kelas;
  final String rombelId;
  final String jenisKelamin;

  const MonitoringStudentModel({
    required this.id,
    required this.nama,
    required this.nisn,
    required this.kelas,
    required this.rombelId,
    required this.jenisKelamin,
  });

  factory MonitoringStudentModel.fromJson(Map<String, dynamic> json) {
    return MonitoringStudentModel(
      id: json['id'] ?? '',
      nama: json['nama'] ?? '',
      nisn: json['nisn'] ?? '',
      kelas: json['kelas'] ?? '',
      rombelId: json['rombel_id'] ?? '',
      jenisKelamin: json['jenis_kelamin'] ?? '',
    );
  }
}

class MonitoringAttendanceModel {
  final String rombelId;
  final String tanggal;
  final List<dynamic> data;

  const MonitoringAttendanceModel({
    required this.rombelId,
    required this.tanggal,
    required this.data,
  });

  factory MonitoringAttendanceModel.fromJson(Map<String, dynamic> json) {
    return MonitoringAttendanceModel(
      rombelId: json['rombel_id'] ?? '',
      tanggal: json['tanggal'] ?? '',
      data: json['data'] ?? [],
    );
  }
}

class MonitoringIncidentModel {
  final String id;
  final String siswaId;
  final String jenis;
  final String deskripsi;
  final String tanggal;
  final String createdAt;

  const MonitoringIncidentModel({
    required this.id,
    required this.siswaId,
    required this.jenis,
    required this.deskripsi,
    required this.tanggal,
    required this.createdAt,
  });

  factory MonitoringIncidentModel.fromJson(Map<String, dynamic> json) {
    return MonitoringIncidentModel(
      id: json['id'] ?? '',
      siswaId: json['siswa_id'] ?? '',
      jenis: json['jenis'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      tanggal: json['tanggal'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class MonitoringState {
  final bool isLoading;
  final String? error;
  final List<MonitoringStudentModel> students;
  final List<MonitoringAttendanceModel> attendance;
  final List<MonitoringIncidentModel> incidents;
  final String? waliNama;

  const MonitoringState({
    this.isLoading = false,
    this.error,
    this.students = const [],
    this.attendance = const [],
    this.incidents = const [],
    this.waliNama,
  });

  MonitoringState copyWith({
    bool? isLoading,
    String? error,
    List<MonitoringStudentModel>? students,
    List<MonitoringAttendanceModel>? attendance,
    List<MonitoringIncidentModel>? incidents,
    String? waliNama,
  }) {
    return MonitoringState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      students: students ?? this.students,
      attendance: attendance ?? this.attendance,
      incidents: incidents ?? this.incidents,
      waliNama: waliNama ?? this.waliNama,
    );
  }
}

class MonitoringService {
  final _dio = DioClient.instance;

  Future<MonitoringState> getMonitoringData() async {
    try {
      final response = await _dio.get(ApiEndpoints.monitoring);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final monitoringData = data['data'] as Map<String, dynamic>;

        final students = (monitoringData['students'] as List?)
                ?.map((s) => MonitoringStudentModel.fromJson(s))
                .toList() ??
            [];

        final attendance = (monitoringData['attendance'] as List?)
                ?.map((a) => MonitoringAttendanceModel.fromJson(a))
                .toList() ??
            [];

        final incidents = (monitoringData['incidents'] as List?)
                ?.map((i) => MonitoringIncidentModel.fromJson(i))
                .toList() ??
            [];

        return MonitoringState(
          students: students,
          attendance: attendance,
          incidents: incidents,
          waliNama: monitoringData['waliNama'],
        );
      }
      throw Exception('Gagal memuat data monitoring');
    } catch (e) {
      throw Exception('Gagal memuat data monitoring: ${e.toString()}');
    }
  }
}

class MonitoringNotifier extends StateNotifier<MonitoringState> {
  final MonitoringService _service;

  MonitoringNotifier(this._service) : super(const MonitoringState()) {
    loadMonitoring();
  }

  Future<void> loadMonitoring() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _service.getMonitoringData();
      state = state.copyWith(
        isLoading: false,
        students: data.students,
        attendance: data.attendance,
        incidents: data.incidents,
        waliNama: data.waliNama,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

final monitoringServiceProvider = Provider<MonitoringService>((ref) {
  return MonitoringService();
});

final monitoringProvider =
    StateNotifierProvider<MonitoringNotifier, MonitoringState>((ref) {
  return MonitoringNotifier(ref.watch(monitoringServiceProvider));
});
