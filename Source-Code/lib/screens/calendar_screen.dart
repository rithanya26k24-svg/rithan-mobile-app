import 'package:flutter/material.dart';

import '../models/event_model.dart';
import '../providers/app_state.dart';
import '../utils/date_formatters.dart';

enum CalendarMode { month, week, day }

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.state});

  final AppState state;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarMode _mode = CalendarMode.month;
  DateTime _selectedDate = _dateOnly(DateTime.now());
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<CommunityEvent> _eventsOn(DateTime date) => widget.state.events
      .where((e) => _isSameDay(e.startTime, date))
      .toList(growable: false);

  bool _hasEventsOn(DateTime date) =>
      widget.state.events.any((e) => _isSameDay(e.startTime, date));

  void _stepPeriod(int delta) {
    setState(() {
      if (_mode == CalendarMode.month) {
        _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
      } else if (_mode == CalendarMode.week) {
        _selectedDate = _selectedDate.add(Duration(days: 7 * delta));
        _focusedMonth = DateTime(_selectedDate.year, _selectedDate.month);
      } else {
        _selectedDate = _selectedDate.add(Duration(days: delta));
        _focusedMonth = DateTime(_selectedDate.year, _selectedDate.month);
      }
    });
  }

  String _headerLabel() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    if (_mode == CalendarMode.month) {
      return '${months[_focusedMonth.month - 1]} ${_focusedMonth.year}';
    }
    if (_mode == CalendarMode.week) {
      final startOfWeek =
          _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 6));
      return '${DateFormatters.shortDate(startOfWeek)} – ${DateFormatters.shortDate(endOfWeek)}';
    }
    return DateFormatters.fullDate(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dayEvents = _eventsOn(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Calendar'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.today, size: 18),
            label: const Text('Today'),
            onPressed: () {
              final now = _dateOnly(DateTime.now());
              setState(() {
                _selectedDate = now;
                _focusedMonth = DateTime(now.year, now.month);
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SegmentedButton<CalendarMode>(
              segments: const [
                ButtonSegment(value: CalendarMode.month, label: Text('Monthly')),
                ButtonSegment(value: CalendarMode.week, label: Text('Weekly')),
                ButtonSegment(value: CalendarMode.day, label: Text('Daily')),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Previous',
                  onPressed: () => _stepPeriod(-1),
                ),
                Expanded(
                  child: Text(
                    _headerLabel(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Next',
                  onPressed: () => _stepPeriod(1),
                ),
              ],
            ),
          ),
          if (_mode == CalendarMode.month) _buildMonthGrid(cs),
          if (_mode == CalendarMode.week) _buildWeekStrip(cs),
          const Divider(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Events on ${DateFormatters.fullDate(_selectedDate)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: dayEvents.isEmpty
                ? const Center(
                    child: Text('No events scheduled for this date.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: dayEvents.length,
                    itemBuilder: (context, index) {
                      final event = dayEvents[index];
                      final venue = widget.state.venueById(event.venueId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: CircleAvatar(
                              backgroundColor: cs.secondaryContainer,
                              child: Icon(
                                Icons.event,
                                color: cs.onSecondaryContainer,
                              ),
                            ),
                            title: Text(
                              event.title,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${DateFormatters.time(event.startTime)} – ${DateFormatters.time(event.endTime)}\n'
                              '${venue?.name ?? 'TBD Venue'} • ${event.registeredUserIds.length}/${event.maxCapacity} joined\n'
                              '${event.description}',
                            ),
                            isThreeLine: true,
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

  Widget _buildMonthGrid(ColorScheme cs) {
    final firstOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1;
    final totalCells = leadingBlanks + daysInMonth;
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: weekdays
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          d,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              if (index < leadingBlanks) return const SizedBox.shrink();
              final day = index - leadingBlanks + 1;
              final date = DateTime(_focusedMonth.year, _focusedMonth.month, day);
              final isSelected = _isSameDay(date, _selectedDate);
              final hasEvent = _hasEventsOn(date);

              return _DateCell(
                day: day,
                isSelected: isSelected,
                hasEvent: hasEvent,
                cs: cs,
                onTap: () => setState(() => _selectedDate = date),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWeekStrip(ColorScheme cs) {
    final startOfWeek =
        _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: List.generate(7, (i) {
          final date = startOfWeek.add(Duration(days: i));
          final isSelected = _isSameDay(date, _selectedDate);
          final hasEvent = _hasEventsOn(date);
          return Expanded(
            child: _DateCell(
              day: date.day,
              weekdayLabel: DateFormatters.shortDate(date).split(',').first,
              isSelected: isSelected,
              hasEvent: hasEvent,
              cs: cs,
              onTap: () => setState(() => _selectedDate = date),
            ),
          );
        }),
      ),
    );
  }
}

class _DateCell extends StatelessWidget {
  const _DateCell({
    required this.day,
    this.weekdayLabel,
    required this.isSelected,
    required this.hasEvent,
    required this.cs,
    required this.onTap,
  });

  final int day;
  final String? weekdayLabel;
  final bool isSelected;
  final bool hasEvent;
  final ColorScheme cs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? cs.primary
              : (hasEvent ? cs.primaryContainer.withValues(alpha: 0.45) : null),
          borderRadius: BorderRadius.circular(12),
          border: hasEvent && !isSelected
              ? Border.all(color: cs.primary, width: 1.2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (weekdayLabel != null)
              Text(
                weekdayLabel!,
                style: TextStyle(
                  fontSize: 11,
                  color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                ),
              ),
            Text(
              '$day',
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected || hasEvent
                    ? FontWeight.w800
                    : FontWeight.w500,
                color: isSelected ? cs.onPrimary : cs.onSurface,
              ),
            ),
            if (hasEvent)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? cs.onPrimary : cs.secondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
