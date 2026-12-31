import 'package:flutter/material.dart';

import '../models/event_model.dart';
import '../providers/app_state.dart';
import '../utils/date_formatters.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _searchQuery = '';
  EventCategory? _filterCategory;

  List<CommunityEvent> get _filteredEvents {
    return widget.state.events.where((e) {
      final matchesCategory =
          _filterCategory == null || e.category == _filterCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q) ||
          e.hostName.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> _showCreateEventDialog() async {
    if (widget.state.venues.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a venue first.')),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final hostCtrl = TextEditingController(text: widget.state.currentUser?.fullName ?? '');
    final capacityCtrl = TextEditingController(text: '30');
    EventCategory category = EventCategory.social;
    String venueId = widget.state.venues.first.id;
    DateTime startDate = DateTime.now().add(const Duration(days: 3));
    TimeOfDay startTime = const TimeOfDay(hour: 10, minute: 0);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Event'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Event Title'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<EventCategory>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: EventCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.name.toUpperCase()),
                          ),
                        )
                        .toList(),
                    onChanged: (c) {
                      if (c != null) setDialogState(() => category = c);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: venueId,
                    decoration: const InputDecoration(labelText: 'Venue'),
                    items: widget.state.venues
                        .map(
                          (v) => DropdownMenuItem(
                            value: v.id,
                            child: Text(v.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => venueId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: hostCtrl,
                    decoration: const InputDecoration(labelText: 'Host Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: capacityCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Max Capacity'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today, size: 18),
                          label: Text(DateFormatters.shortDate(startDate)),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: startDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) {
                              setDialogState(() => startDate = picked);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.access_time, size: 18),
                          label: Text(startTime.format(ctx)),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: startTime,
                            );
                            if (picked != null) {
                              setDialogState(() => startTime = picked);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                final start = DateTime(
                  startDate.year,
                  startDate.month,
                  startDate.day,
                  startTime.hour,
                  startTime.minute,
                );
                await widget.state.addEvent(
                  title: title,
                  description: descCtrl.text.trim().isEmpty
                      ? 'Community gathering.'
                      : descCtrl.text.trim(),
                  category: category,
                  venueId: venueId,
                  hostName: hostCtrl.text.trim(),
                  startTime: start,
                  endTime: start.add(const Duration(hours: 2)),
                  maxCapacity: int.tryParse(capacityCtrl.text) ?? 30,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.state.currentUser!;
    final cs = Theme.of(context).colorScheme;
    final events = _filteredEvents;

    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      floatingActionButton: widget.state.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _showCreateEventDialog,
              icon: const Icon(Icons.add),
              label: const Text('New Event'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search events or hosts...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _filterCategory == null,
                  onSelected: (_) => setState(() => _filterCategory = null),
                ),
                const SizedBox(width: 8),
                ...EventCategory.values.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        c.name[0].toUpperCase() + c.name.substring(1),
                      ),
                      selected: _filterCategory == c,
                      onSelected: (selected) => setState(
                        () => _filterCategory = selected ? c : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: events.isEmpty
                ? const Center(child: Text('No matching events found.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      final venue = widget.state.venueById(event.venueId);
                      final isJoined = event.isUserRegistered(user.id);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(
                                        event.category.name.toUpperCase(),
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      backgroundColor: cs.secondaryContainer,
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${event.registeredUserIds.length}/${event.maxCapacity} joined',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            color: cs.onSurfaceVariant,
                                          ),
                                    ),
                                    if (widget.state.isAdmin)
                                      IconButton(
                                        icon: Icon(Icons.delete_outline, color: cs.error),
                                        tooltip: 'Delete event',
                                        onPressed: () =>
                                            widget.state.deleteEvent(event.id),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  event.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(event.description),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(Icons.schedule, size: 18),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        DateFormatters.dateTime(event.startTime),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 18),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(venue?.name ?? 'TBD Venue'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 18),
                                    const SizedBox(width: 6),
                                    Text('Host: ${event.hostName}'),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  child: isJoined
                                      ? OutlinedButton.icon(
                                          icon: const Icon(Icons.check_circle_outline),
                                          label: const Text('Registered — Tap to Cancel'),
                                          onPressed: () =>
                                              widget.state.toggleEventRsvp(event.id),
                                        )
                                      : FilledButton.icon(
                                          icon: const Icon(Icons.event_available),
                                          label: Text(
                                            event.isFull ? 'Event Full' : 'Join Event',
                                          ),
                                          onPressed: event.isFull
                                              ? null
                                              : () => widget.state.toggleEventRsvp(event.id),
                                        ),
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
    );
  }
}
