import 'package:flutter/material.dart';

import '../providers/app_state.dart';
import '../screens/auth_screen.dart';
import '../screens/home_shell.dart';
import '../screens/welcome_screen.dart';

abstract final class AppRoutes {
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String memberHome = '/member';
  static const String adminHome = '/admin';
}

abstract final class AppRouter {
  /// Generates routes with role-based protection:
  /// - Unauthenticated users can view [AppRoutes.welcome], [AppRoutes.login], or [AppRoutes.register].
  /// - Unauthenticated users accessing protected routes are redirected to [AppRoutes.welcome].
  /// - Members attempting to access [AppRoutes.adminHome] are redirected to [AppRoutes.memberHome].
  /// - Admins attempting to access [AppRoutes.memberHome] are redirected to [AppRoutes.adminHome].
  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
    AppState state,
  ) {
    final isAuthenticated = state.isAuthenticated;
    final isAdmin = state.isAdmin;

    Widget target;
    switch (settings.name) {
      case AppRoutes.adminHome:
        if (!isAuthenticated) {
          target = const WelcomeScreen();
        } else if (!isAdmin) {
          target = HomeShell(state: state, isAdminPortal: false);
        } else {
          target = HomeShell(state: state, isAdminPortal: true);
        }
        break;
      case AppRoutes.memberHome:
        if (!isAuthenticated) {
          target = const WelcomeScreen();
        } else if (isAdmin) {
          target = HomeShell(state: state, isAdminPortal: true);
        } else {
          target = HomeShell(state: state, isAdminPortal: false);
        }
        break;
      case AppRoutes.login:
        target = isAuthenticated
            ? HomeShell(state: state, isAdminPortal: isAdmin)
            : AuthScreen(state: state, initialIsLogin: true);
        break;
      case AppRoutes.register:
        target = isAuthenticated
            ? HomeShell(state: state, isAdminPortal: isAdmin)
            : AuthScreen(state: state, initialIsLogin: false);
        break;
      case AppRoutes.welcome:
      default:
        target = isAuthenticated
            ? HomeShell(state: state, isAdminPortal: isAdmin)
            : const WelcomeScreen();
        break;
    }

    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => target,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }
}
