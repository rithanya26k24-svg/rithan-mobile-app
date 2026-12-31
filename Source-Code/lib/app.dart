import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'providers/app_state.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

class SeniorSyncApp extends StatefulWidget {
  const SeniorSyncApp({super.key, this.state});

  final AppState? state;

  @override
  State<SeniorSyncApp> createState() => _SeniorSyncAppState();
}

class _SeniorSyncAppState extends State<SeniorSyncApp> {
  AppState? _state;
  bool _loading = true;
  String? _initError;

  @override
  void initState() {
    super.initState();
    if (widget.state != null) {
      _state = widget.state;
      _loading = false;
    } else {
      _bootstrap();
    }
  }

  Future<void> _bootstrap() async {
    try {
      final state = await AppState.create();
      if (!mounted) return;
      setState(() {
        _state = state;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initError = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_initError != null || _state == null) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Failed to initialize SeniorSync: $_initError'),
            ),
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: _state!,
      builder: (context, _) {
        final initialRoute = !_state!.isAuthenticated
            ? AppRoutes.welcome
            : (_state!.isAdmin ? AppRoutes.adminHome : AppRoutes.memberHome);

        return MaterialApp(
          key: ValueKey(initialRoute),
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          initialRoute: initialRoute,
          onGenerateRoute: (settings) =>
              AppRouter.onGenerateRoute(settings, _state!),
        );
      },
    );
  }
}
