import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';
import '../../../../../core/services/fcm_service.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final Map<String, dynamic> data;
  final bool isRead;
  final String createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.data,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'info',
      data: json['data'] ?? {},
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] ?? '',
    );
  }
}

class NotificationState {
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final List<NotificationModel> notifications;
  final int unreadCount;
  final int total;
  final int page;
  final bool hasMore;

  static const int pageSize = 20;

  const NotificationState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.notifications = const [],
    this.unreadCount = 0,
    this.total = 0,
    this.page = 1,
    this.hasMore = true,
  });

  NotificationState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    List<NotificationModel>? notifications,
    int? unreadCount,
    int? total,
    int? page,
    bool? hasMore,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      total: total ?? this.total,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class NotificationService {
  final _dio = DioClient.instance;

  Future<Map<String, dynamic>> getNotifications({int page = 1, int limit = NotificationState.pageSize}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.notifications,
        queryParameters: {
          'limit': limit,
          'page': page,
        },
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final notifications = (data['notifications'] as List?)
                ?.map((n) => NotificationModel.fromJson(n))
                .toList() ??
            [];
        return {
          'notifications': notifications,
          'total': data['total'] ?? notifications.length,
          'hasMore': notifications.length == limit,
        };
      }
      return {'notifications': [], 'total': 0, 'hasMore': false};
    } catch (e) {
      throw Exception('Gagal memuat notifikasi: ${e.toString()}');
    }
  }

  Future<bool> markAsRead(List<String> notificationIds) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.notificationsRead,
        data: {
          'notificationIds': notificationIds,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Gagal menandai notifikasi: ${e.toString()}');
    }
  }

  Future<bool> registerDevice({
    required String fcmToken,
    String? deviceType,
    String? deviceName,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.deviceRegister,
        data: {
          'fcmToken': fcmToken,
          'deviceType': deviceType ?? 'android',
          'deviceName': deviceName ?? 'Android Device',
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal mendaftarkan device: ${e.toString()}');
    }
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationService _service;

  NotificationNotifier(this._service) : super(const NotificationState()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _service.getNotifications(page: 1);
      final notifications = result['notifications'] as List<NotificationModel>;
      final total = result['total'] as int;
      final hasMore = result['hasMore'] as bool;
      final unreadCount = notifications.where((n) => !n.isRead).length;
      state = state.copyWith(
        isLoading: false,
        notifications: notifications,
        unreadCount: unreadCount,
        total: total,
        page: 1,
        hasMore: hasMore,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.page + 1;
      final result = await _service.getNotifications(page: nextPage);
      final newNotifications = result['notifications'] as List<NotificationModel>;
      final hasMore = result['hasMore'] as bool;

      state = state.copyWith(
        isLoadingMore: false,
        notifications: [...state.notifications, ...newNotifications],
        page: nextPage,
        hasMore: hasMore,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _service.markAsRead([notificationId]);
      final updatedNotifications = state.notifications.map((n) {
        if (n.id == notificationId) {
          return NotificationModel(
            id: n.id,
            title: n.title,
            message: n.message,
            type: n.type,
            data: n.data,
            isRead: true,
            createdAt: n.createdAt,
          );
        }
        return n;
      }).toList();
      state = state.copyWith(
        notifications: updatedNotifications,
        unreadCount: state.unreadCount > 0 ? state.unreadCount - 1 : 0,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final unreadIds = state.notifications
          .where((n) => !n.isRead)
          .map((n) => n.id)
          .toList();
      if (unreadIds.isNotEmpty) {
        await _service.markAsRead(unreadIds);
        final updatedNotifications = state.notifications.map((n) {
          return NotificationModel(
            id: n.id,
            title: n.title,
            message: n.message,
            type: n.type,
            data: n.data,
            isRead: true,
            createdAt: n.createdAt,
          );
        }).toList();
        state = state.copyWith(
          notifications: updatedNotifications,
          unreadCount: 0,
        );
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> registerDevice(String fcmToken) async {
    try {
      await _service.registerDevice(fcmToken: fcmToken);
    } catch (e) {
      // Ignore registration error
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(ref.watch(notificationServiceProvider));
});
