import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class StudentAttendanceModel {
  final String id;
  final String nama;
  final String nisn;
  final String status; // H, S, I, A
  final String? catatan;

  const StudentAttendanceModel({
    required this.id,
    required this.nama,
    required this.nisn,
    this.status = 'H',
    this.catatan,
  });

  factory StudentAttendanceModel.fromJson(Map<String, dynamic> json) {
    return StudentAttendanceModel(
      id: json['siswa_id'] ?? json['id'] ?? '',
      nama: json['nama'] ?? '',
      nisn: json['nisn'] ?? '',
      status: json['status'] ?? 'H',
      catatan: json['catatan'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'siswa_id': id,
      'nama': nama,
      'nisn': nisn,
      'status': status,
      'catatan': catatan,
    };
  }
}

class AttendanceScheduleModel {
  final String id;
  final String rombelId;
  final String rombelName;
  final String mapel;
  final String startTime;
  final String endTime;
  final String room;
  final int jamKe;
  final bool sudahAbsen;
  final String status; // pending, submitted

  const AttendanceScheduleModel({
    required this.id,
    required this.rombelId,
    required this.rombelName,
    required this.mapel,
    required this.startTime,
    required this.endTime,
    required this.room,
    this.jamKe = 1,
    this.sudahAbsen = false,
    this.status = 'pending',
  });

  factory AttendanceScheduleModel.fromJson(Map<String, dynamic> json) {
    return AttendanceScheduleModel(
      id: json['id'] ?? '',
      rombelId: json['rombelId'] ?? '',
      rombelName: json['rombelName'] ?? '',
      mapel: json['mapelCode'] ?? json['mapel'] ?? '',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      room: json['room'] ?? '',
      jamKe: json['jamKe'] ?? 1,
      sudahAbsen: json['sudahAbsen'] ?? false,
      status: (json['sudahAbsen'] ?? false) ? 'submitted' : 'pending',
    );
  }
}

class AttendanceState {
  final bool isLoading;
  final String? error;
  final List<AttendanceScheduleModel> schedules;
  final List<StudentAttendanceModel> students;
  final String? selectedScheduleId;
  final int? selectedJamKe;
  final String? selectedRombelId;
  final bool isSubmitting;
  final String? successMessage;

  const AttendanceState({
    this.isLoading = false,
    this.error,
    this.schedules = const [],
    this.students = const [],
    this.selectedScheduleId,
    this.selectedJamKe,
    this.selectedRombelId,
    this.isSubmitting = false,
    this.successMessage,
  });

  AttendanceState copyWith({
    bool? isLoading,
    String? error,
    List<AttendanceScheduleModel>? schedules,
    List<StudentAttendanceModel>? students,
    String? selectedScheduleId,
    int? selectedJamKe,
    String? selectedRombelId,
    bool? isSubmitting,
    String? successMessage,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      schedules: schedules ?? this.schedules,
      students: students ?? this.students,
      selectedScheduleId: selectedScheduleId ?? this.selectedScheduleId,
      selectedJamKe: selectedJamKe ?? this.selectedJamKe,
      selectedRombelId: selectedRombelId ?? this.selectedRombelId,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      successMessage: successMessage,
    );
  }

  int get presentCount => students.where((s) => s.status == 'H').length;
  int get sickCount => students.where((s) => s.status == 'S').length;
  int get permissionCount => students.where((s) => s.status == 'I').length;
  int get absentCount => students.where((s) => s.status == 'A').length;
}

class AttendanceService {
  final _dio = DioClient.instance;

  Future<List<AttendanceScheduleModel>> getTodaySchedules() async {
    try {
      final response = await _dio.get(ApiEndpoints.absensiKelas);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final scheduleCards = (data['data']?['scheduleCards'] as List?)
                ?.map((s) => AttendanceScheduleModel.fromJson(s))
                .toList() ??
            [];
        return scheduleCards;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat jadwal: ${e.toString()}');
    }
  }

  Future<List<StudentAttendanceModel>> getStudents(String rombelId, int jamKe) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.absensiKelas,
        queryParameters: {'rombelId': rombelId, 'jamKe': jamKe.toString()},
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final studentsData = data['data']?['students'] as List?;
        if (studentsData == null) return [];

        final students = studentsData
            .map((s) => StudentAttendanceModel.fromJson(s))
            .toList();
        return students;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat data siswa: ${e.toString()}');
    }
  }

  Future<bool> submitAttendance({
    required String rombelId,
    required int jamKe,
    required String tanggal,
    required List<Map<String, dynamic>> absensiData,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.absensiKelas,
        data: {
          'rombelId': rombelId,
          'tanggal': tanggal,
          'jamKe': jamKe,
          'absensiData': absensiData,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal menyimpan presensi: ${e.toString()}');
    }
  }
}

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  final AttendanceService _service;

  AttendanceNotifier(this._service) : super(const AttendanceState()) {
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

  Future<void> selectSchedule(String scheduleId, String rombelId, int jamKe) async {
    state = state.copyWith(
      isLoading: true,
      selectedScheduleId: scheduleId,
      selectedJamKe: jamKe,
      selectedRombelId: rombelId,
      error: null,
    );
    try {
      final students = await _service.getStudents(rombelId, jamKe);
      state = state.copyWith(
        isLoading: false,
        students: students,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void updateStudentStatus(int index, String status) {
    final updatedStudents = List<StudentAttendanceModel>.from(state.students);
    updatedStudents[index] = StudentAttendanceModel(
      id: updatedStudents[index].id,
      nama: updatedStudents[index].nama,
      nisn: updatedStudents[index].nisn,
      status: status,
      catatan: updatedStudents[index].catatan,
    );
    state = state.copyWith(students: updatedStudents);
  }

  void setAllPresent() {
    final updatedStudents = state.students
        .map((s) => StudentAttendanceModel(
              id: s.id,
              nama: s.nama,
              nisn: s.nisn,
              status: 'H',
              catatan: s.catatan,
            ))
        .toList();
    state = state.copyWith(students: updatedStudents);
  }

  Future<void> submit() async {
    if (state.selectedScheduleId == null || state.selectedRombelId == null || state.selectedJamKe == null) return;

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final records = state.students
          .map((s) => {
                'siswaId': s.id,
                'status': s.status,
              })
          .toList();

      final today = DateTime.now().toIso8601String().split('T')[0];

      final success = await _service.submitAttendance(
        rombelId: state.selectedRombelId!,
        jamKe: state.selectedJamKe!,
        tanggal: today,
        absensiData: records,
      );

      if (success) {
        state = state.copyWith(
          isSubmitting: false,
          successMessage: 'Presensi berhasil disimpan',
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

final attendanceServiceProvider = Provider<AttendanceService>((ref) {
  return AttendanceService();
});

final attendanceProvider =
    StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
  return AttendanceNotifier(ref.watch(attendanceServiceProvider));
});
