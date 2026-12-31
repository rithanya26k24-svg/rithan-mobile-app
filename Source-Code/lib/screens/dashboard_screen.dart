import 'package:flutter/material.dart';

import '../providers/app_state.dart';
import '../utils/date_formatters.dart';
import '../widgets/responsive_container.dart';
import 'members_screen.dart';
import 'profile_screen.dart';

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
    final now = DateTime.now();
    final upcomingCount =
        state.events.where((e) => !e.endTime.isBefore(now)).length;
    final completedCount =
        state.events.where((e) => e.endTime.isBefore(now)).length;
    final presentTotal = state.attendance
        .where((r) => r.status.name == 'present')
        .length;
    final attendanceRate = state.attendance.isEmpty
        ? 0
        : ((presentTotal / state.attendance.length) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(user.isAdmin ? 'Admin Dashboard' : 'SeniorSync'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Profile & Settings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(state: state),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          return SingleChildScrollView(
            child: ResponsiveContainer(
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
                              ? 'Administrator Console • Track upcoming events, registrations, notifications & announcements.'
                              : 'Stay connected with upcoming events, venue access info & reminders.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: cs.onPrimaryContainer.withValues(alpha: 0.9),
                              ),
                        ),
                        if (user.isAdmin) ...[
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                icon: const Icon(Icons.calendar_month),
                                label: const Text('Calendar'),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(150, 48),
                                ),
                                onPressed: () => onNavigate(1),
                              ),
                              OutlinedButton.icon(
                                icon: const Icon(Icons.fact_check_outlined),
                                label: const Text('Attendance'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(150, 48),
                                  backgroundColor: cs.surface,
                                ),
                                onPressed: () => onNavigate(2),
                              ),
                            ],
                          ),
                        ],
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
                      icon: Icons.groups_outlined,
                      label: user.isAdmin ? 'Total Members' : 'Events',
                      value: user.isAdmin
                          ? '${state.members.length}'
                          : '${state.events.length}',
                      onTap: () => onNavigate(user.isAdmin ? 2 : 1),
                    ),
                    _StatCard(
                      icon: Icons.event_available,
                      label: 'Upcoming Events',
                      value: '$upcomingCount',
                      onTap: () => onNavigate(1),
                    ),
                    _StatCard(
                      icon: Icons.task_alt_outlined,
                      label: user.isAdmin ? 'Completed Events' : 'My Check-ins',
                      value: user.isAdmin
                          ? '$completedCount'
                          : '${myAttendance.length}',
                      onTap: () => onNavigate(user.isAdmin ? 1 : 2),
                    ),
                    _StatCard(
                      icon: Icons.bar_chart_outlined,
                      label: user.isAdmin ? 'Attendance Rate' : 'Notifications',
                      value: user.isAdmin
                          ? '$attendanceRate%'
                          : '${pendingReminders.length}',
                      onTap: () => onNavigate(user.isAdmin ? 2 : 3),
                    ),
                  ],
                ),
                if (user.isAdmin) ...[
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manage Club Activities',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              ActionChip(
                                avatar: const Icon(Icons.event, size: 18),
                                label: const Text('Manage Events'),
                                onPressed: () => onNavigate(1),
                              ),
                              ActionChip(
                                avatar: const Icon(Icons.fact_check_outlined, size: 18),
                                label: const Text('Mark Attendance'),
                                onPressed: () => onNavigate(2),
                              ),
                              ActionChip(
                                avatar: const Icon(Icons.notifications_active_outlined, size: 18),
                                label: const Text('Reminders'),
                                onPressed: () => onNavigate(3),
                              ),
                              ActionChip(
                                avatar: const Icon(Icons.location_on_outlined, size: 18),
                                label: const Text('Manage Venues'),
                                onPressed: () => onNavigate(4),
                              ),
                              ActionChip(
                                avatar: const Icon(Icons.groups_outlined, size: 18),
                                label: const Text('Manage Members'),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => MembersScreen(state: state),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Club Announcements',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (user.isAdmin)
                      TextButton.icon(
                        icon: const Icon(Icons.campaign_outlined, size: 18),
                        label: const Text('Publish'),
                        onPressed: () => _showPublishAnnouncementDialog(context),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  child: state.announcements.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No announcements yet.'),
                        )
                      : Column(
                          children: [
                            for (var i = 0;
                                i < state.announcements.length;
                                i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                leading: Icon(
                                  Icons.campaign_outlined,
                                  color: cs.primary,
                                ),
                                title: Text(
                                  state.announcements[i]['title'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${state.announcements[i]['message'] ?? ''}\n'
                                  'Posted by ${state.announcements[i]['postedBy'] ?? 'Admin'}',
                                ),
                                isThreeLine: true,
                              ),
                            ],
                          ],
                        ),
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
            ),
          );
        },
      ),
    );
  }
  Future<void> _showPublishAnnouncementDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Publish Announcement'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Announcement Title',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: msgCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Message for Members',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty ||
                  msgCtrl.text.trim().isEmpty) {
                return;
              }
              await state.publishAnnouncement(
                title: titleCtrl.text,
                message: msgCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Publish & Notify'),
          ),
        ],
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
