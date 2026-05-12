import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../features/tenant/providers/tenant_branding_provider.dart';
import '../../features/auth/providers/auth_provider.dart';

class HeroHeader extends ConsumerWidget {
  final IconData icon;
  final String? roleLabel;

  const HeroHeader({
    super.key,
    this.icon = Icons.school_rounded,
    this.roleLabel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final branding = ref.watch(tenantBrandingProvider);
    final padding = AppResponsive.getHorizontalPadding(context);
    final titleSize = AppResponsive.getHeroFontSizeTitle(context);
    final subtitleSize = AppResponsive.getHeroFontSizeSubtitle(context);

    final primaryColor = branding.primaryColor ?? AppColors.primary;
    final darkPrimary = Color.lerp(primaryColor, Colors.black, 0.3) ?? primaryColor;
    final lightPrimary = Color.lerp(primaryColor, Colors.white, 0.2) ?? primaryColor;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            darkPrimary,
            primaryColor,
            lightPrimary,
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(padding, 16, padding, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white.withOpacity(0.2),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        branding.tenantName.toUpperCase(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Sistem Manajemen Madrasah',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (branding.tenantLogo != null && branding.tenantLogo!.isNotEmpty)
                  Container(
                    width: 48,
                    height: 48,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        branding.tenantLogo!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.white,
                          child: const Icon(Icons.school, color: AppColors.primary),
                        ),
                      ),
                    ),
                  ),
                GestureDetector(
                  onTap: () => context.push('/home'),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      child: Text(
                        user?.name.isNotEmpty == true
                            ? user!.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Selamat Datang,',
              style: TextStyle(
                fontSize: subtitleSize - 2,
                color: Colors.white.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user?.name ?? roleLabel ?? 'Pengguna',
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            if (user?.tenantName != null) ...[
              const SizedBox(height: 4),
              Text(
                user!.tenantName,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
