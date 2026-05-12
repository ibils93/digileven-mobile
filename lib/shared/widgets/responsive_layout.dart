import 'package:flutter/material.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/theme/app_theme.dart';

class ResponsiveSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const ResponsiveSectionHeader({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final padding = AppResponsive.getHorizontalPadding(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(padding, 24, padding, 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;

  const ResponsiveGrid({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final padding = AppResponsive.getHorizontalPadding(context);
    final columns = AppResponsive.getGridColumns(context);

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
        ),
        delegate: SliverChildListDelegate(children),
      ),
    );
  }
}

class ResponsiveQuickActions extends StatelessWidget {
  final List<Widget> children;

  const ResponsiveQuickActions({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final padding = AppResponsive.getHorizontalPadding(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(padding, 0, padding, 8),
        child: Wrap(
          alignment: WrapAlignment.spaceEvenly,
          runSpacing: 8,
          children: children,
        ),
      ),
    );
  }
}

class ResponsiveStats extends StatelessWidget {
  final List<Widget> children;

  const ResponsiveStats({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final padding = AppResponsive.getHorizontalPadding(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(padding, 16, padding, 0),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: children,
        ),
      ),
    );
  }
}

class ResponsiveAnnouncementSection extends StatelessWidget {
  final Widget child;

  const ResponsiveAnnouncementSection({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final padding = AppResponsive.getHorizontalPadding(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(padding, 24, padding, 32),
        child: child,
      ),
    );
  }
}
