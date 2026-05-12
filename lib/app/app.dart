import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../core/services/fcm_service.dart';
import '../core/storage/hive_storage.dart';
import '../core/utils/navigation_service.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/notification/providers/notification_provider.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../app/routes.dart';

class DigilevenApp extends ConsumerStatefulWidget {
  const DigilevenApp({super.key});

  @override
  ConsumerState<DigilevenApp> createState() => _DigilevenAppState();
}

class _DigilevenAppState extends ConsumerState<DigilevenApp> {
  late final VoidCallback _redirectListener;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _redirectListener = () {
      final redirect = NavigationService.instance.forceRedirect.value;
      if (redirect != null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.go(redirect);
            NavigationService.instance.clearRedirect();
          }
        });
      }
    };
    NavigationService.instance.forceRedirect.addListener(_redirectListener);
  }

  @override
  void dispose() {
    NavigationService.instance.forceRedirect.removeListener(_redirectListener);
    super.dispose();
  }

  void _onSplashComplete() {
    setState(() => _showSplash = false);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final fcmToken = await FCMService.instance.getToken();
          if (fcmToken == null) return;

          if (authState.isAuthenticated && authState.user != null) {
            final user = authState.user!;
            ref.read(notificationProvider.notifier).registerDevice(fcmToken);

            await FCMService.instance.subscribeToUserTopics(
              tenantId: user.tenantId,
              userId: user.id,
              role: user.role,
              penugasan: user.penugasan,
            );
          } else {
            final tenantInfo = HiveStorage.getTenantInfo();
            if (tenantInfo != null) {
              final tenantId = tenantInfo['tenantId'] as String?;
              if (tenantId != null && tenantId.isNotEmpty) {
                await FCMService.instance.subscribeToTenant(tenantId);
              }
            }
          }
        } catch (_) {
          // Ignore FCM errors in tests or when Firebase isn't initialized
        }
      });
    }

    final router = AppRoutes.createRouter(
      isLoggedIn: authState.isAuthenticated,
      user: authState.user,
    );

    if (_showSplash) {
      return MaterialApp(
        title: 'Digileven',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: SplashScreen(onInitComplete: _onSplashComplete),
      );
    }

    return MaterialApp.router(
      title: 'Digileven',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
    );
  }
}
