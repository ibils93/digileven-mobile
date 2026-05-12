import 'package:flutter_test/flutter_test.dart';
import 'package:digileven_mobile/features/kiosk/providers/kiosk_provider.dart';

void main() {
  group('KioskStats', () {
    test('copyWith should update specified fields', () {
      const stats = KioskStats();

      final newStats = stats.copyWith(
        tepatWaktu: 5,
        terlambat: 2,
        total: 7,
      );

      expect(newStats.tepatWaktu, 5);
      expect(newStats.terlambat, 2);
      expect(newStats.total, 7);
    });

    test('copyWith should preserve unspecified fields', () {
      const stats = KioskStats(tepatWaktu: 10, terlambat: 3, total: 13);

      final newStats = stats.copyWith(tepatWaktu: 15);

      expect(newStats.tepatWaktu, 15);
      expect(newStats.terlambat, 3);
      expect(newStats.total, 13);
    });
  });

  group('KioskState', () {
    test('copyWith should update specified fields', () {
      const state = KioskState();

      final newState = state.copyWith(
        isLoading: true,
        scanMethod: 'manual',
        showOverlay: true,
      );

      expect(newState.isLoading, isTrue);
      expect(newState.scanMethod, 'manual');
      expect(newState.showOverlay, isTrue);
    });

    test('initial state should have default values', () {
      const state = KioskState();

      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
      expect(state.stats, const KioskStats());
      expect(state.scanHistory, isEmpty);
      expect(state.showOverlay, isFalse);
      expect(state.scanMethod, 'qr');
    });
  });

  group('ScanResult', () {
    test('should create ScanResult from JSON', () {
      final json = {
        'success': true,
        'alreadyScanned': false,
        'siswa': {
          'id': 'siswa1',
          'nama': 'Ahmad',
          'nisn': '12345',
          'kelas': 'X-A',
        },
        'waktu': '07:30',
        'statusTelat': 'tepat',
        'telatMenit': 0,
      };

      final result = ScanResult.fromJson(json);

      expect(result.success, isTrue);
      expect(result.alreadyScanned, isFalse);
      expect(result.siswa?.nama, 'Ahmad');
      expect(result.waktu, '07:30');
      expect(result.statusTelat, 'tepat');
      expect(result.telatMenit, 0);
    });

    test('should handle error result', () {
      final json = {
        'success': false,
        'error': 'Siswa tidak ditemukan',
      };

      final result = ScanResult.fromJson(json);

      expect(result.success, isFalse);
      expect(result.error, 'Siswa tidak ditemukan');
    });
  });

  group('StudentModel', () {
    test('should create StudentModel from JSON', () {
      final json = {
        'id': 'siswa1',
        'nama': 'Budi',
        'nisn': '67890',
        'kelas': 'XI-B',
      };

      final student = StudentModel.fromJson(json);

      expect(student.id, 'siswa1');
      expect(student.nama, 'Budi');
      expect(student.nisn, '67890');
      expect(student.kelas, 'XI-B');
    });
  });
}
