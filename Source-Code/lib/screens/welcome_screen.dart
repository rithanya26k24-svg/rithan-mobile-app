import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDesign.spaceLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [cs.primary, cs.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: cs.primary.withValues(alpha: 0.28),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.elderly,
                        size: 52,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDesign.spaceLg),
                  Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 34,
                      color: cs.primary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: AppDesign.spaceXs),
                  Text(
                    AppConstants.appTagline,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      color: cs.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppDesign.spaceMd),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppDesign.spaceMd),
                      child: Column(
                        children: [
                          Text(
                            'Your simple, caring companion for staying active and connected. '
                            'Browse community events, confirm attendance, set helpful reminders, '
                            'and check accessible venue details — all in one place.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyLarge?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppDesign.spaceMd),
                          const Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _HighlightChip(icon: Icons.event, label: 'Events'),
                              _HighlightChip(icon: Icons.fact_check_outlined, label: 'Attendance'),
                              _HighlightChip(icon: Icons.notifications_active_outlined, label: 'Reminders'),
                              _HighlightChip(icon: Icons.accessible, label: 'Venues'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDesign.spaceLg),
                  FilledButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text('Login'),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.login),
                  ),
                  const SizedBox(height: AppDesign.spaceSm),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.person_add_outlined),
                    label: const Text('Register'),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.register),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HighlightChip extends StatelessWidget {
  const _HighlightChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, size: 18, color: cs.primary),
      label: Text(label),
      backgroundColor: cs.primaryContainer.withValues(alpha: 0.45),
      side: BorderSide.none,
    );
  }
}
