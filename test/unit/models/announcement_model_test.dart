import 'package:flutter_test/flutter_test.dart';
import 'package:digileven_mobile/features/announcement/providers/announcement_provider.dart';

void main() {
  group('AnnouncementModel', () {
    test('should create AnnouncementModel from JSON', () {
      final json = {
        'id': 'ann1',
        'judul': 'Pengumuman Libur',
        'ringkasan': 'Libur Nasional',
        'konten': 'Konten lengkap',
        'kategori': 'Pengumuman',
        'author': 'Admin',
        'publishedAt': '2026-05-10T10:00:00Z',
      };

      final announcement = AnnouncementModel.fromJson(json);

      expect(announcement.id, 'ann1');
      expect(announcement.judul, 'Pengumuman Libur');
      expect(announcement.ringkasan, 'Libur Nasional');
      expect(announcement.konten, 'Konten lengkap');
      expect(announcement.kategori, 'Pengumuman');
      expect(announcement.author, 'Admin');
    });

    test('should handle alternative JSON keys', () {
      final json = {
        'uuid': 'ann2',
        'judul': 'Test',
        'ringkasan': 'Test',
        'published_at': '2026-05-10T10:00:00Z',
        'penulis': 'Penulis',
      };

      final announcement = AnnouncementModel.fromJson(json);

      expect(announcement.id, 'ann2');
      expect(announcement.author, 'Penulis');
    });

    test('timeAgo should return relative time', () {
      final now = DateTime.now();
      final recent = now.subtract(const Duration(minutes: 30));

      final announcement = AnnouncementModel(
        id: '1',
        judul: 'Test',
        ringkasan: 'Test',
        publishedAt: recent.toIso8601String(),
      );

      expect(announcement.timeAgo, contains('menit lalu'));
    });

    test('timeAgo should return "Baru saja" for very recent', () {
      final announcement = AnnouncementModel(
        id: '1',
        judul: 'Test',
        ringkasan: 'Test',
        publishedAt: DateTime.now().toIso8601String(),
      );

      expect(announcement.timeAgo, 'Baru saja');
    });

    test('timeAgo should return empty string for null publishedAt', () {
      const announcement = AnnouncementModel(
        id: '1',
        judul: 'Test',
        ringkasan: 'Test',
      );

      expect(announcement.timeAgo, '');
    });
  });

  group('AnnouncementState', () {
    test('copyWith should update specified fields', () {
      const state = AnnouncementState();

      final newState = state.copyWith(
        isLoading: true,
        announcements: [],
        page: 2,
        hasMore: false,
      );

      expect(newState.isLoading, isTrue);
      expect(newState.announcements, isEmpty);
      expect(newState.page, 2);
      expect(newState.hasMore, isFalse);
      expect(newState.showDetail, isFalse); // unchanged
    });

    test('initial state should have default values', () {
      const state = AnnouncementState();

      expect(state.isLoading, isFalse);
      expect(state.isLoadingMore, isFalse);
      expect(state.error, isNull);
      expect(state.announcements, isEmpty);
      expect(state.page, 1);
      expect(state.hasMore, isTrue);
      expect(state.total, 0);
    });
  });
}
