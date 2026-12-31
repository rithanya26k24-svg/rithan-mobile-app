enum ReminderPriority { low, medium, high }

class ReminderItem {
  const ReminderItem({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledAt,
    required this.priority,
    required this.userId,
    this.eventId,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final DateTime scheduledAt;
  final ReminderPriority priority;
  final String userId;
  final String? eventId;
  final bool isCompleted;

  ReminderItem copyWith({
    String? title,
    String? description,
    DateTime? scheduledAt,
    ReminderPriority? priority,
    String? eventId,
    bool? isCompleted,
  }) {
    return ReminderItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      priority: priority ?? this.priority,
      userId: userId,
      eventId: eventId ?? this.eventId,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'scheduledAt': scheduledAt.toIso8601String(),
        'priority': priority.name,
        'userId': userId,
        'eventId': eventId,
        'isCompleted': isCompleted,
      };

  factory ReminderItem.fromJson(Map<String, dynamic> json) => ReminderItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        priority: ReminderPriority.values.firstWhere(
          (p) => p.name == json['priority'],
          orElse: () => ReminderPriority.medium,
        ),
        userId: (json['userId'] as String?) ?? '',
        eventId: json['eventId'] as String?,
        isCompleted: (json['isCompleted'] as bool?) ?? false,
      );
}
