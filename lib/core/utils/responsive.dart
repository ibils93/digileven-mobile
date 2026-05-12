import 'package:flutter/material.dart';

enum ScreenSize { phone, tablet, largeTablet }

class AppResponsive {
  static const double phoneBreakpoint = 600;
  static const double tabletBreakpoint = 900;

  static ScreenSize getScreenSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= tabletBreakpoint) return ScreenSize.largeTablet;
    if (width >= phoneBreakpoint) return ScreenSize.tablet;
    return ScreenSize.phone;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= phoneBreakpoint;
  }

  static bool isLargeTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= tabletBreakpoint;
  }

  static double getHorizontalPadding(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.phone:
        return 20;
      case ScreenSize.tablet:
        return 40;
      case ScreenSize.largeTablet:
        return 80;
    }
  }

  static double getMaxContentWidth(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.phone:
        return double.infinity;
      case ScreenSize.tablet:
        return 720;
      case ScreenSize.largeTablet:
        return 1024;
    }
  }

  static int getGridColumns(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.phone:
        return 2;
      case ScreenSize.tablet:
        return 3;
      case ScreenSize.largeTablet:
        return 4;
    }
  }

  static double getQuickActionCount(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.phone:
        return 4;
      case ScreenSize.tablet:
        return 5;
      case ScreenSize.largeTablet:
        return 6;
    }
  }

  static double getHeroFontSizeTitle(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.phone:
        return 22;
      case ScreenSize.tablet:
        return 28;
      case ScreenSize.largeTablet:
        return 34;
    }
  }

  static double getHeroFontSizeSubtitle(BuildContext context) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.phone:
        return 14;
      case ScreenSize.tablet:
        return 16;
      case ScreenSize.largeTablet:
        return 18;
    }
  }

  static Widget constrainedContent({
    required BuildContext context,
    required Widget child,
  }) {
    final maxWidth = getMaxContentWidth(context);
    if (maxWidth == double.infinity) return child;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
