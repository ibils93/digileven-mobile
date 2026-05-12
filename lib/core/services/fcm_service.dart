import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../utils/navigation_service.dart';

class FCMService {
  static final FCMService _instance = FCMService._internal();
  static FCMService get instance => _instance;

  final _messaging = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  FCMService._internal();

  Future<void> init() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotifications.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _fcmToken = await _messaging.getToken();

    _messaging.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
    });

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessageTap);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleBackgroundMessageTap(initialMessage);
    }
  }

  Future<String?> getToken() async {
    if (_fcmToken == null) {
      _fcmToken = await _messaging.getToken();
    }
    return _fcmToken;
  }

  Future<void> subscribeToTenant(String tenantId) async {
    await _messaging.subscribeToTopic('tenant_$tenantId');
  }

  Future<void> subscribeToRole(String role) async {
    await _messaging.subscribeToTopic('role_$role');
  }

  Future<void> subscribeToPenugasan(String penugasan) async {
    await _messaging.subscribeToTopic('penugasan_$penugasan');
  }

  Future<void> subscribeToUser(String userId) async {
    await _messaging.subscribeToTopic('user_$userId');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
  }

  Future<void> subscribeToUserTopics({
    required String tenantId,
    required String userId,
    required String role,
    List<String>? penugasan,
  }) async {
    await subscribeToTenant(tenantId);
    await subscribeToUser(userId);
    await subscribeToRole(role);
    if (penugasan != null) {
      for (final p in penugasan) {
        await subscribeToPenugasan(p);
      }
    }
  }

  Future<void> unsubscribeFromAllTopics({
    required String tenantId,
    required String userId,
    required String role,
    List<String>? penugasan,
  }) async {
    await unsubscribeFromTopic('tenant_$tenantId');
    await unsubscribeFromTopic('user_$userId');
    await unsubscribeFromTopic('role_$role');
    if (penugasan != null) {
      for (final p in penugasan) {
        await unsubscribeFromTopic('penugasan_$p');
      }
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification != null) {
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'digileven_channel',
            'Digileven Notifications',
            channelDescription: 'Notifications from Digileven app',
            importance: Importance.max,
            priority: Priority.high,
            icon: android?.smallIcon,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: message.data.toString(),
      );
    }
  }

  void _handleBackgroundMessageTap(RemoteMessage message) {
    final data = message.data;
    final type = data['type'] as String?;
    if (type == null) return;

    switch (type) {
      case 'attendance':
        NavigationService.instance.navigateTo('/attendance');
        break;
      case 'journal':
        NavigationService.instance.navigateTo('/journal');
        break;
      case 'assessment':
        NavigationService.instance.navigateTo('/assessment');
        break;
      case 'piket':
        NavigationService.instance.navigateTo('/piket');
        break;
      case 'incident':
        NavigationService.instance.navigateTo('/incident');
        break;
      case 'escalation':
        NavigationService.instance.navigateTo('/escalation');
        break;
      case 'announcement':
        NavigationService.instance.navigateTo('/announcement');
        break;
      case 'notification':
        NavigationService.instance.navigateTo('/notifications');
        break;
      default:
        NavigationService.instance.navigateTo('/home');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null) return;

    final typeMatch = RegExp(r"'type':\s*'(\w+)'").firstMatch(payload);
    if (typeMatch == null) return;

    final type = typeMatch.group(1);
    switch (type) {
      case 'attendance':
        NavigationService.instance.navigateTo('/attendance');
        break;
      case 'journal':
        NavigationService.instance.navigateTo('/journal');
        break;
      case 'assessment':
        NavigationService.instance.navigateTo('/assessment');
        break;
      case 'piket':
        NavigationService.instance.navigateTo('/piket');
        break;
      case 'incident':
        NavigationService.instance.navigateTo('/incident');
        break;
      case 'escalation':
        NavigationService.instance.navigateTo('/escalation');
        break;
      case 'announcement':
        NavigationService.instance.navigateTo('/announcement');
        break;
      case 'notification':
        NavigationService.instance.navigateTo('/notifications');
        break;
      default:
        NavigationService.instance.navigateTo('/home');
    }
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'digileven_channel',
          'Digileven Notifications',
          channelDescription: 'Notifications from Digileven app',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload?.toString(),
    );
  }
}
