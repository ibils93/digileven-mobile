import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/role_guard.dart';
import '../../features/auth/providers/auth_provider.dart';

class RoleGuardedWidget extends ConsumerWidget {
  final String featureKey;
  final Widget child;
  final Widget? fallback;

  const RoleGuardedWidget({
    super.key,
    required this.featureKey,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) return const SizedBox.shrink();
    if (!RoleGuard.canAccessFeature(user, featureKey)) {
      return fallback ?? const SizedBox.shrink();
    }

    return child;
  }
}
