import 'package:flutter/material.dart';

import '../providers/app_state.dart';
import '../utils/date_formatters.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.state,
    required this.onNavigate,
  });

  final AppState state;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final user = state.currentUser!;
    final cs = Theme.of(context).colorScheme;
    final upcomingEvents = state.events.take(3).toList();
    final pendingReminders =
        state.myReminders.where((r) => !r.isCompleted).toList();
    final myAttendance = state.attendanceForUser(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SeniorSync'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: cs.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${user.fullName}',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: cs.onPrimaryContainer,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          user.isAdmin
                              ? 'Administrator Console • Manage events, attendance, reminders & venues.'
                              : 'Stay connected with upcoming events, venue access info & reminders.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: cs.onPrimaryContainer.withValues(alpha: 0.9),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: isWide ? 1.7 : 1.45,
                  children: [
                    _StatCard(
                      icon: Icons.event_available,
                      label: 'Events',
                      value: '${state.events.length}',
                      onTap: () => onNavigate(1),
                    ),
                    _StatCard(
                      icon: Icons.fact_check_outlined,
                      label: user.isAdmin ? 'Attendance' : 'My Check-ins',
                      value: user.isAdmin
                          ? '${state.attendance.length}'
                          : '${myAttendance.length}',
                      onTap: () => onNavigate(2),
                    ),
                    _StatCard(
                      icon: Icons.notifications_active_outlined,
                      label: 'Pending',
                      value: '${pendingReminders.length}',
                      onTap: () => onNavigate(3),
                    ),
                    _StatCard(
                      icon: Icons.location_on_outlined,
                      label: 'Venues',
                      value: '${state.venues.length}',
                      onTap: () => onNavigate(4),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Upcoming Events',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () => onNavigate(1),
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (upcomingEvents.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No events scheduled yet.'),
                    ),
                  )
                else
                  ...upcomingEvents.map((event) {
                    final venue = state.venueById(event.venueId);
                    final registered = event.isUserRegistered(user.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: cs.secondaryContainer,
                            child: Icon(
                              Icons.event,
                              color: cs.onSecondaryContainer,
                            ),
                          ),
                          title: Text(
                            event.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${DateFormatters.dateTime(event.startTime)}\n${venue?.name ?? 'TBD Venue'}',
                          ),
                          isThreeLine: true,
                          trailing: registered
                              ? Chip(
                                  label: const Text('Joined'),
                                  backgroundColor: cs.primaryContainer,
                                )
                              : OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(84, 38),
                                  ),
                                  onPressed: () => onNavigate(1),
                                  child: const Text('View'),
                                ),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Next Reminders',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () => onNavigate(3),
                      child: const Text('Manage'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (pendingReminders.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('All caught up! No pending reminders.'),
                    ),
                  )
                else
                  ...pendingReminders.take(3).map(
                        (rem) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: CheckboxListTile(
                              value: rem.isCompleted,
                              onChanged: (_) => state.toggleReminder(rem.id),
                              title: Text(rem.title),
                              subtitle: Text(DateFormatters.dateTime(rem.scheduledAt)),
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: cs.primary, size: 26),
              const Spacer(),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
