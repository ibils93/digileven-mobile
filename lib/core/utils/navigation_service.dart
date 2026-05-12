import 'package:flutter/material.dart';

BuildContext? _appContext;

BuildContext? get appContext => _appContext;

class NavigationObserver extends RouteObserver<ModalRoute<void>> {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _appContext = route.navigator?.context;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      _appContext = previousRoute.navigator?.context;
    }
  }
}

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  static NavigationService get instance => _instance;

  final ValueNotifier<String?> forceRedirect = ValueNotifier<String?>(null);

  NavigationService._internal();

  void goToLogin() {
    forceRedirect.value = '/login';
  }

  void clearRedirect() {
    forceRedirect.value = null;
  }

  void navigateTo(String route) {
    if (_appContext != null) {
      Navigator.of(_appContext!).pushNamed(route);
    }
  }

  void goBack() {
    if (_appContext != null) {
      Navigator.of(_appContext!).pop();
    }
  }
}
