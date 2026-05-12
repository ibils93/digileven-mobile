import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class KinerjaCategory {
  final String value;
  final String label;
  final String icon;
  final String color;

  const KinerjaCategory({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  static const List<KinerjaCategory> all = [
    KinerjaCategory(value: 'rapat', label: 'Rapat Madrasah', icon: '🏫', color: 'purple'),
    KinerjaCategory(value: 'kepanitiaan', label: 'Kepanitiaan', icon: '🎯', color: 'fuchsia'),
    KinerjaCategory(value: 'pelatihan', label: 'Pelatihan/Workshop', icon: '🎓', color: 'indigo'),
    KinerjaCategory(value: 'konsultasi-ortu', label: 'Konsultasi Orang Tua', icon: '👨‍👩‍👧', color: 'green'),
    KinerjaCategory(value: 'ekskul', label: 'Pembinaan Ekskul', icon: '🏆', color: 'yellow'),
    KinerjaCategory(value: 'administrasi', label: 'Administrasi', icon: '📝', color: 'gray'),
    KinerjaCategory(value: 'inovasi', label: 'Inovasi/Pengembangan', icon: '💡', color: 'amber'),
    KinerjaCategory(value: 'tugas-kepala', label: 'Tugas Kepala Madrasah', icon: '📋', color: 'red'),
    KinerjaCategory(value: 'kedinasan', label: 'Tugas Kedinasan', icon: '🚗', color: 'cyan'),
    KinerjaCategory(value: 'piket', label: 'Piket/Guru Jaga', icon: '🛡️', color: 'orange'),
    KinerjaCategory(value: 'pengembangan', label: 'Pengembangan Diri', icon: '📖', color: 'teal'),
    KinerjaCategory(value: 'lainnya', label: 'Lainnya', icon: '✏️', color: 'slate'),
  ];
}

class KinerjaModel {
  final String id;
  final String tanggal;
  final String kategori;
  final String judul;
  final String deskripsi;
  final int? durasiMenit;
  final String? refleksi;
  final bool isAutoSync;
  final String? mapelCode;
  final int? kelas;
  final String createdAt;

  const KinerjaModel({
    required this.id,
    required this.tanggal,
    required this.kategori,
    required this.judul,
    required this.deskripsi,
    this.durasiMenit,
    this.refleksi,
    this.isAutoSync = false,
    this.mapelCode,
    this.kelas,
    required this.createdAt,
  });

  factory KinerjaModel.fromJson(Map<String, dynamic> json) {
    return KinerjaModel(
      id: json['id'] ?? '',
      tanggal: json['tanggal'] ?? '',
      kategori: json['kategori'] ?? '',
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      durasiMenit: json['durasi_menit'],
      refleksi: json['refleksi'],
      isAutoSync: json['is_auto_sync'] ?? false,
      mapelCode: json['mapel_code'],
      kelas: json['kelas'],
      createdAt: json['created_at'] ?? '',
    );
  }
}

class KinerjaState {
  final bool isLoading;
  final String? error;
  final List<KinerjaModel> journals;
  final String viewMode; // harian, mingguan, bulanan
  final DateTime? selectedDate;
  final bool showForm;

  // Form fields
  final String selectedKategori;
  final String judul;
  final String deskripsi;
  final int durasiMenit;
  final String refleksi;
  final bool isSubmitting;
  final String? successMessage;

  const KinerjaState({
    this.isLoading = false,
    this.error,
    this.journals = const [],
    this.viewMode = 'harian',
    this.selectedDate,
    this.showForm = false,
    this.selectedKategori = 'rapat',
    this.judul = '',
    this.deskripsi = '',
    this.durasiMenit = 60,
    this.refleksi = '',
    this.isSubmitting = false,
    this.successMessage,
  });

  KinerjaState copyWith({
    bool? isLoading,
    String? error,
    List<KinerjaModel>? journals,
    String? viewMode,
    DateTime? selectedDate,
    bool? showForm,
    String? selectedKategori,
    String? judul,
    String? deskripsi,
    int? durasiMenit,
    String? refleksi,
    bool? isSubmitting,
    String? successMessage,
  }) {
    return KinerjaState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      journals: journals ?? this.journals,
      viewMode: viewMode ?? this.viewMode,
      selectedDate: selectedDate ?? this.selectedDate,
      showForm: showForm ?? this.showForm,
      selectedKategori: selectedKategori ?? this.selectedKategori,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      durasiMenit: durasiMenit ?? this.durasiMenit,
      refleksi: refleksi ?? this.refleksi,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      successMessage: successMessage,
    );
  }
}

class KinerjaService {
  final _dio = DioClient.instance;

  Future<List<KinerjaModel>> getJournals({
    String? taId,
    String? kategori,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.kinerja,
        queryParameters: {
          if (taId != null) 'taId': taId,
          if (kategori != null) 'kategori': kategori,
        },
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final journals = (data['journals'] as List?)
                ?.map((j) => KinerjaModel.fromJson(j))
                .toList() ??
            [];
        return journals;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat jurnal kinerja: ${e.toString()}');
    }
  }

  Future<bool> submitJournal({
    required String taId,
    required String tanggal,
    required String kategori,
    required String judul,
    required String deskripsi,
    int? durasiMenit,
    String? refleksi,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.kinerja,
        data: {
          'taId': taId,
          'tanggal': tanggal,
          'kategori': kategori,
          'judul': judul,
          'deskripsi': deskripsi,
          'durasiMenit': durasiMenit,
          'refleksi': refleksi,
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal menyimpan jurnal kinerja: ${e.toString()}');
    }
  }

  Future<bool> deleteJournal(String id) async {
    try {
      final response = await _dio.delete(
        ApiEndpoints.kinerja,
        queryParameters: {'id': id},
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Gagal menghapus jurnal kinerja: ${e.toString()}');
    }
  }
}

class KinerjaNotifier extends StateNotifier<KinerjaState> {
  final KinerjaService _service;
  String _taId = 'active';

  KinerjaNotifier(this._service) : super(const KinerjaState()) {
    loadJournals();
  }

  void setTaId(String taId) {
    _taId = taId;
  }

  Future<void> loadJournals() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final journals = await _service.getJournals(taId: _taId);
      state = state.copyWith(
        isLoading: false,
        journals: journals,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void setViewMode(String mode) {
    state = state.copyWith(viewMode: mode);
  }

  void setSelectedDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void showAddForm() {
    state = state.copyWith(
      showForm: true,
      selectedKategori: 'rapat',
      judul: '',
      deskripsi: '',
      durasiMenit: 60,
      refleksi: '',
    );
  }

  void hideForm() {
    state = state.copyWith(showForm: false);
  }

  void updateKategori(String kategori) {
    state = state.copyWith(selectedKategori: kategori);
  }

  void updateJudul(String judul) {
    state = state.copyWith(judul: judul);
  }

  void updateDeskripsi(String deskripsi) {
    state = state.copyWith(deskripsi: deskripsi);
  }

  void updateDurasi(int durasi) {
    state = state.copyWith(durasiMenit: durasi);
  }

  void updateRefleksi(String refleksi) {
    state = state.copyWith(refleksi: refleksi);
  }

  Future<void> submit() async {
    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final success = await _service.submitJournal(
        taId: _taId,
        tanggal: (state.selectedDate ?? DateTime.now()).toIso8601String().split('T').first,
        kategori: state.selectedKategori,
        judul: state.judul,
        deskripsi: state.deskripsi,
        durasiMenit: state.durasiMenit,
        refleksi: state.refleksi.isEmpty ? null : state.refleksi,
      );

      if (success) {
        state = state.copyWith(
          isSubmitting: false,
          successMessage: 'Jurnal kinerja berhasil disimpan',
          showForm: false,
        );
        await loadJournals();
      }
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: e.toString(),
      );
    }
  }

  Future<void> deleteJournal(String id) async {
    try {
      await _service.deleteJournal(id);
      await loadJournals();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }
}

final kinerjaServiceProvider = Provider<KinerjaService>((ref) {
  return KinerjaService();
});

final kinerjaProvider =
    StateNotifierProvider<KinerjaNotifier, KinerjaState>((ref) {
  return KinerjaNotifier(ref.watch(kinerjaServiceProvider));
});
