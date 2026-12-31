import 'package:flutter/material.dart';

import '../models/attendance_model.dart';
import '../providers/app_state.dart';
import '../utils/date_formatters.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key, required this.state});

  final AppState state;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String? _selectedEventId;

  @override
  Widget build(BuildContext context) {
    final user = widget.state.currentUser!;
    if (widget.state.isAdmin) {
      return _buildAdminView(context);
    }
    return _buildMemberView(context, user.id);
  }

  Widget _buildAdminView(BuildContext context) {
    final events = widget.state.events;
    if (events.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Attendance')),
        body: const Center(child: Text('Create an event first to take attendance.')),
      );
    }

    final activeEventId = _selectedEventId != null &&
            events.any((e) => e.id == _selectedEventId)
        ? _selectedEventId!
        : events.first.id;
    final activeEvent = events.firstWhere((e) => e.id == activeEventId);
    final members = widget.state.members;
    final records = widget.state.attendanceForEvent(activeEventId);
    final presentCount =
        records.where((r) => r.status == AttendanceStatus.present).length;
    final absentCount =
        records.where((r) => r.status == AttendanceStatus.absent).length;
    final excusedCount =
        records.where((r) => r.status == AttendanceStatus.excused).length;
    final rate = records.isEmpty
        ? 0
        : ((presentCount / records.length) * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: activeEventId,
              decoration: const InputDecoration(
                labelText: 'Select Event',
                prefixIcon: Icon(Icons.event),
              ),
              items: events
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.id,
                      child: Text(e.title, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (id) => setState(() => _selectedEventId = id),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            '$presentCount',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const Text('Present'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            '$absentCount',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const Text('Absent'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            '$excusedCount',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const Text('Maybe/Exc.'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            '$rate%',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const Text('Rate'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Registered: ${activeEvent.registeredUserIds.length}/${activeEvent.maxCapacity} members',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Expanded(
              child: members.isEmpty
                  ? const Center(child: Text('No registered senior members yet.'))
                  : ListView.builder(
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member = members[index];
                        final record = widget.state.attendanceFor(
                          activeEventId,
                          member.id,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    member.fullName,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    member.email,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  SegmentedButton<AttendanceStatus>(
                                    emptySelectionAllowed: true,
                                    segments: const [
                                      ButtonSegment(
                                        value: AttendanceStatus.present,
                                        label: Text('Present'),
                                      ),
                                      ButtonSegment(
                                        value: AttendanceStatus.absent,
                                        label: Text('Absent'),
                                      ),
                                      ButtonSegment(
                                        value: AttendanceStatus.excused,
                                        label: Text('Excused'),
                                      ),
                                    ],
                                    selected: record != null
                                        ? {record.status}
                                        : <AttendanceStatus>{},
                                    onSelectionChanged: (sel) {
                                      if (sel.isNotEmpty) {
                                        widget.state.markAttendance(
                                          eventId: activeEventId,
                                          userId: member.id,
                                          status: sel.first,
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberView(BuildContext context, String userId) {
    final now = DateTime.now();
    final records = widget.state.attendanceForUser(userId);
    final upcomingEvents = widget.state.events
        .where(
          (e) =>
              !e.endTime.isBefore(now) &&
              (e.isUserRegistered(userId) ||
                  widget.state.attendanceFor(e.id, userId) != null),
        )
        .toList();
    final previousEvents = widget.state.events
        .where(
          (e) =>
              e.endTime.isBefore(now) &&
              (e.isUserRegistered(userId) ||
                  widget.state.attendanceFor(e.id, userId) != null),
        )
        .toList();

    Widget buildList(List events, String emptyText) {
      if (events.isEmpty) return Center(child: Text(emptyText));
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          final rec = widget.state.attendanceFor(event.id, userId);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: Icon(
                  rec?.status == AttendanceStatus.present
                      ? Icons.check_circle
                      : Icons.event_note_outlined,
                  color: rec?.status == AttendanceStatus.present
                      ? Colors.green
                      : Theme.of(context).colorScheme.secondary,
                ),
                title: Text(event.title),
                subtitle: Text(DateFormatters.dateTime(event.startTime)),
                trailing: Chip(
                  label: Text(
                    rec?.status.name.toUpperCase() ?? 'REGISTERED',
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Registrations'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Upcoming (${upcomingEvents.length})'),
              Tab(text: 'Previous (${previousEvents.length})'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            '${records.length}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const Text('Total Records'),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            '${records.where((r) => r.status == AttendanceStatus.present).length}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const Text('Going / Present'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  buildList(
                    upcomingEvents,
                    'No upcoming event registrations yet.',
                  ),
                  buildList(
                    previousEvents,
                    'No previous event registrations yet.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
