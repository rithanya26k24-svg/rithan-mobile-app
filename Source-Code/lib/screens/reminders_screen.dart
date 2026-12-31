import 'package:flutter/material.dart';

import '../models/reminder_model.dart';
import '../providers/app_state.dart';
import '../utils/date_formatters.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key, required this.state});

  final AppState state;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  bool _eventAlerts = true;
  bool _updateAlerts = true;
  bool _autoReminders = true;
  int _reminderLeadHours = 1;

  Future<void> _showPreferencesDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Notification Preferences'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: const Text('New Event Alerts'),
                  subtitle: const Text('Notify when admins publish new events'),
                  value: _eventAlerts,
                  onChanged: (v) => setDialogState(() {
                    _eventAlerts = v;
                    setState(() => _eventAlerts = v);
                  }),
                ),
                SwitchListTile(
                  title: const Text('Event Update & Cancel Alerts'),
                  subtitle: const Text('Notify when registered events change'),
                  value: _updateAlerts,
                  onChanged: (v) => setDialogState(() {
                    _updateAlerts = v;
                    setState(() => _updateAlerts = v);
                  }),
                ),
                SwitchListTile(
                  title: const Text('Automatic Event Reminders'),
                  subtitle: const Text('Remind me before events I am attending'),
                  value: _autoReminders,
                  onChanged: (v) => setDialogState(() {
                    _autoReminders = v;
                    setState(() => _autoReminders = v);
                  }),
                ),
                if (_autoReminders)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: DropdownButtonFormField<int>(
                      initialValue: _reminderLeadHours,
                      decoration: const InputDecoration(
                        labelText: 'Remind Me Before Event',
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1 hour before')),
                        DropdownMenuItem(value: 3, child: Text('3 hours before')),
                        DropdownMenuItem(value: 24, child: Text('1 day before')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setDialogState(() {
                            _reminderLeadHours = v;
                            setState(() => _reminderLeadHours = v);
                          });
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddReminderDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    ReminderPriority priority = ReminderPriority.medium;
    DateTime date = DateTime.now().add(const Duration(days: 1));
    TimeOfDay time = const TimeOfDay(hour: 9, minute: 0);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Reminder'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Reminder Title'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Notes (Optional)'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ReminderPriority>(
                    initialValue: priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: ReminderPriority.values
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.name.toUpperCase()),
                          ),
                        )
                        .toList(),
                    onChanged: (p) {
                      if (p != null) setDialogState(() => priority = p);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today, size: 18),
                          label: Text(DateFormatters.shortDate(date)),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: date,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) {
                              setDialogState(() => date = picked);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.access_time, size: 18),
                          label: Text(time.format(ctx)),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: time,
                            );
                            if (picked != null) {
                              setDialogState(() => time = picked);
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
                if (titleCtrl.text.trim().isEmpty) return;
                final scheduledAt = DateTime(
                  date.year,
                  date.month,
                  date.day,
                  time.hour,
                  time.minute,
                );
                await widget.state.addReminder(
                  title: titleCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  scheduledAt: scheduledAt,
                  priority: priority,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Color _priorityColor(ColorScheme cs, ReminderPriority priority) {
    return switch (priority) {
      ReminderPriority.high => cs.errorContainer,
      ReminderPriority.medium => cs.secondaryContainer,
      ReminderPriority.low => cs.surfaceContainerHighest,
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final reminders = widget.state.myReminders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Notification Preferences',
            onPressed: _showPreferencesDialog,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddReminderDialog,
        icon: const Icon(Icons.add_alarm),
        label: const Text('Add Reminder'),
      ),
      body: reminders.isEmpty
          ? const Center(
              child: Text('No reminders yet. Tap "Add Reminder" to create one.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reminders.length,
              itemBuilder: (context, index) {
                final rem = reminders[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: CheckboxListTile(
                      value: rem.isCompleted,
                      onChanged: (_) => widget.state.toggleReminder(rem.id),
                      title: Text(
                        rem.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: rem.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (rem.description.isNotEmpty) Text(rem.description),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(DateFormatters.dateTime(rem.scheduledAt)),
                              Chip(
                                label: Text(
                                  rem.priority.name.toUpperCase(),
                                  style: const TextStyle(fontSize: 11),
                                ),
                                backgroundColor: _priorityColor(cs, rem.priority),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ],
                      ),
                      secondary: IconButton(
                        icon: Icon(Icons.delete_outline, color: cs.error),
                        tooltip: 'Delete reminder',
                        onPressed: () => widget.state.deleteReminder(rem.id),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
