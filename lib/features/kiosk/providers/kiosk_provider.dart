import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class StudentModel {
  final String id;
  final String nama;
  final String nisn;
  final String kelas;

  const StudentModel({
    required this.id,
    required this.nama,
    required this.nisn,
    required this.kelas,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] ?? '',
      nama: json['nama'] ?? '',
      nisn: json['nisn'] ?? '',
      kelas: json['kelas'] ?? '',
    );
  }
}

class ScanResult {
  final bool success;
  final bool alreadyScanned;
  final StudentModel? siswa;
  final String? waktu;
  final String? statusTelat;
  final int telatMenit;
  final String? error;

  const ScanResult({
    this.success = false,
    this.alreadyScanned = false,
    this.siswa,
    this.waktu,
    this.statusTelat,
    this.telatMenit = 0,
    this.error,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      success: json['success'] ?? false,
      alreadyScanned: json['alreadyScanned'] ?? false,
      siswa: json['siswa'] != null ? StudentModel.fromJson(json['siswa']) : null,
      waktu: json['waktu'],
      statusTelat: json['statusTelat'],
      telatMenit: json['telatMenit'] ?? 0,
      error: json['error'],
    );
  }
}

class KioskStats {
  final int tepatWaktu;
  final int terlambat;
  final int total;

  const KioskStats({
    this.tepatWaktu = 0,
    this.terlambat = 0,
    this.total = 0,
  });

  KioskStats copyWith({
    int? tepatWaktu,
    int? terlambat,
    int? total,
  }) {
    return KioskStats(
      tepatWaktu: tepatWaktu ?? this.tepatWaktu,
      terlambat: terlambat ?? this.terlambat,
      total: total ?? this.total,
    );
  }
}

class ScanHistoryItem {
  final String nama;
  final String kelas;
  final String waktu;
  final String status;

  const ScanHistoryItem({
    required this.nama,
    required this.kelas,
    required this.waktu,
    required this.status,
  });
}

class KioskState {
  final bool isLoading;
  final String? error;
  final KioskStats stats;
  final List<ScanHistoryItem> scanHistory;
  final ScanResult? lastScanResult;
  final bool showOverlay;
  final String scanMethod; // 'qr' or 'manual'

  const KioskState({
    this.isLoading = false,
    this.error,
    this.stats = const KioskStats(),
    this.scanHistory = const [],
    this.lastScanResult,
    this.showOverlay = false,
    this.scanMethod = 'qr',
  });

  KioskState copyWith({
    bool? isLoading,
    String? error,
    KioskStats? stats,
    List<ScanHistoryItem>? scanHistory,
    ScanResult? lastScanResult,
    bool? showOverlay,
    String? scanMethod,
  }) {
    return KioskState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      stats: stats ?? this.stats,
      scanHistory: scanHistory ?? this.scanHistory,
      lastScanResult: lastScanResult,
      showOverlay: showOverlay ?? this.showOverlay,
      scanMethod: scanMethod ?? this.scanMethod,
    );
  }
}

class KioskService {
  final _dio = DioClient.instance;

  Future<ScanResult> resolveAndScan({
    required String tenantId,
    String? cardId,
    String? code,
    String? siswaId,
    String method = 'qr',
  }) async {
    try {
      // Step 1: Resolve student
      StudentModel? siswa;
      if (siswaId != null) {
        siswa = StudentModel(id: siswaId, nama: '', nisn: '', kelas: '');
      } else {
        final resolveParams = <String, String>{'tenantId': tenantId};
        if (cardId != null) resolveParams['cardId'] = cardId;
        if (code != null) resolveParams['code'] = code;

        final resolveResponse = await _dio.get(
          ApiEndpoints.kioskResolve,
          queryParameters: resolveParams,
        );

        if (resolveResponse.statusCode == 200) {
          final data = resolveResponse.data as Map<String, dynamic>;
          if (data['siswa'] != null) {
            siswa = StudentModel.fromJson(data['siswa']);
          }
        }
      }

      if (siswa == null || siswa.id.isEmpty) {
        return const ScanResult(
          success: false,
          error: 'Siswa tidak ditemukan',
        );
      }

      // Step 2: Record attendance
      final scanResponse = await _dio.post(
        ApiEndpoints.kioskScan,
        data: {
          'siswaId': siswa.id,
          'method': method,
          'tenantId': tenantId,
        },
      );

      if (scanResponse.statusCode == 200) {
        final data = scanResponse.data as Map<String, dynamic>;
        return ScanResult.fromJson(data);
      }

      return const ScanResult(
        success: false,
        error: 'Gagal mencatat presensi',
      );
    } catch (e) {
      return ScanResult(
        success: false,
        error: e.toString(),
      );
    }
  }
}

class KioskNotifier extends StateNotifier<KioskState> {
  final KioskService _service;
  String _tenantId = '';

  KioskNotifier(this._service) : super(const KioskState());

  void setTenantId(String tenantId) {
    _tenantId = tenantId;
  }

  void setScanMethod(String method) {
    state = state.copyWith(scanMethod: method);
  }

  Future<void> scanStudent({
    String? cardId,
    String? code,
    String? siswaId,
  }) async {
    if (_tenantId.isEmpty) return;

    state = state.copyWith(isLoading: true, showOverlay: false);

    final result = await _service.resolveAndScan(
      tenantId: _tenantId,
      cardId: cardId,
      code: code,
      siswaId: siswaId,
      method: state.scanMethod,
    );

    // Update stats
    final newStats = state.stats.copyWith(
      total: state.stats.total + 1,
    );

    if (result.success && !result.alreadyScanned) {
      if (result.statusTelat == 'tepat') {
        state = state.copyWith(
          stats: newStats.copyWith(tepatWaktu: state.stats.tepatWaktu + 1),
        );
      } else {
        state = state.copyWith(
          stats: newStats.copyWith(terlambat: state.stats.terlambat + 1),
        );
      }
    } else {
      state = state.copyWith(stats: newStats);
    }

    // Update scan history
    final newHistory = [
      ScanHistoryItem(
        nama: result.siswa?.nama ?? 'Unknown',
        kelas: result.siswa?.kelas ?? '',
        waktu: result.waktu ?? '',
        status: result.alreadyScanned
            ? 'Sudah Absen'
            : result.statusTelat == 'tepat'
                ? 'Tepat Waktu'
                : 'Terlambat',
      ),
      ...state.scanHistory,
    ].take(20).toList();

    state = state.copyWith(
      isLoading: false,
      stats: newStats,
      scanHistory: newHistory,
      lastScanResult: result,
      showOverlay: true,
    );

    // Auto-hide overlay after 2.5 seconds
    await Future.delayed(const Duration(seconds: 2, milliseconds: 500));
    state = state.copyWith(showOverlay: false);
  }

  void hideOverlay() {
    state = state.copyWith(showOverlay: false);
  }

  void reset() {
    state = const KioskState();
  }
}

final kioskServiceProvider = Provider<KioskService>((ref) {
  return KioskService();
});

final kioskProvider = StateNotifierProvider<KioskNotifier, KioskState>((ref) {
  return KioskNotifier(ref.watch(kioskServiceProvider));
});
