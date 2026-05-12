import 'package:flutter_test/flutter_test.dart';
import 'package:digileven_mobile/features/notification/providers/notification_provider.dart';

void main() {
  group('NotificationModel', () {
    test('should create NotificationModel from JSON', () {
      final json = {
        'id': 'notif1',
        'title': 'Notifikasi Baru',
        'message': 'Ini adalah pesan notifikasi',
        'type': 'info',
        'data': {'key': 'value'},
        'is_read': false,
        'created_at': '2026-05-10T10:00:00Z',
      };

      final notification = NotificationModel.fromJson(json);

      expect(notification.id, 'notif1');
      expect(notification.title, 'Notifikasi Baru');
      expect(notification.message, 'Ini adalah pesan notifikasi');
      expect(notification.type, 'info');
      expect(notification.isRead, isFalse);
      expect(notification.data['key'], 'value');
    });

    test('should handle missing fields with defaults', () {
      final json = {
        'id': 'notif1',
        'title': 'Test',
        'message': 'Test',
      };

      final notification = NotificationModel.fromJson(json);

      expect(notification.type, 'info');
      expect(notification.isRead, isFalse);
      expect(notification.data, isEmpty);
    });
  });

  group('NotificationState', () {
    test('copyWith should update specified fields', () {
      const state = NotificationState();

      final newState = state.copyWith(
        isLoading: true,
        notifications: [],
        unreadCount: 5,
        total: 100,
        page: 2,
        hasMore: true,
      );

      expect(newState.isLoading, isTrue);
      expect(newState.notifications, isEmpty);
      expect(newState.unreadCount, 5);
      expect(newState.total, 100);
      expect(newState.page, 2);
      expect(newState.hasMore, isTrue);
    });

    test('initial state should have default values', () {
      const state = NotificationState();

      expect(state.isLoading, isFalse);
      expect(state.isLoadingMore, isFalse);
      expect(state.error, isNull);
      expect(state.notifications, isEmpty);
      expect(state.unreadCount, 0);
      expect(state.total, 0);
      expect(state.page, 1);
      expect(state.hasMore, isTrue);
    });

    test('pageSize should be 20', () {
      expect(NotificationState.pageSize, 20);
    });
  });
}
