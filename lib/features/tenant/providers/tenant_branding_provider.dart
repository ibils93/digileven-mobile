import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/hive_storage.dart';
import '../../../core/theme/app_theme.dart';

class TenantBranding {
  final String tenantId;
  final String tenantName;
  final String? tenantLogo;
  final Color? primaryColor;
  final Color? secondaryColor;

  const TenantBranding({
    required this.tenantId,
    required this.tenantName,
    this.tenantLogo,
    this.primaryColor,
    this.secondaryColor,
  });

  factory TenantBranding.defaultBranding({String? tenantId}) {
    return TenantBranding(
      tenantId: tenantId ?? '',
      tenantName: 'DIGILEVEN',
      primaryColor: AppColors.primary,
      secondaryColor: AppColors.primaryLight,
    );
  }

  TenantBranding copyWith({
    String? tenantId,
    String? tenantName,
    String? tenantLogo,
    Color? primaryColor,
    Color? secondaryColor,
  }) {
    return TenantBranding(
      tenantId: tenantId ?? this.tenantId,
      tenantName: tenantName ?? this.tenantName,
      tenantLogo: tenantLogo ?? this.tenantLogo,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
    );
  }
}

final tenantBrandingProvider = StateNotifierProvider<TenantBrandingNotifier, TenantBranding>((ref) {
  return TenantBrandingNotifier();
});

class TenantBrandingNotifier extends StateNotifier<TenantBranding> {
  TenantBrandingNotifier() : super(TenantBranding.defaultBranding()) {
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final tenantInfo = HiveStorage.getTenantInfo();
    if (tenantInfo != null) {
      state = TenantBranding(
        tenantId: tenantInfo['tenantId'] as String? ?? '',
        tenantName: tenantInfo['tenantName'] as String? ?? 'DIGILEVEN',
        tenantLogo: tenantInfo['tenantLogo'] as String?,
      );
    }
  }

  void updateBranding({
    String? tenantId,
    String? tenantName,
    String? tenantLogo,
    Color? primaryColor,
    Color? secondaryColor,
  }) {
    state = state.copyWith(
      tenantId: tenantId,
      tenantName: tenantName,
      tenantLogo: tenantLogo,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
    );
  }

  Future<void> loadFromApi(String tenantId) async {
    // TODO: Fetch tenant branding from API
    // For now, load from local storage
    _loadFromStorage();
  }

  void reset() {
    state = TenantBranding.defaultBranding();
  }
}
