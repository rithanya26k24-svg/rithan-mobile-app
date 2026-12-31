import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'providers/app_state.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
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
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_initError != null || _state == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Failed to initialize SeniorSync: $_initError'),
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: _state!,
      builder: (context, _) {
        if (!_state!.isAuthenticated) {
          return AuthScreen(state: _state!);
        }
        return HomeShell(state: _state!);
      },
    );
  }
}
