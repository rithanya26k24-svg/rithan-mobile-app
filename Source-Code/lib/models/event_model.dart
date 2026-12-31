enum EventCategory { health, social, fitness, workshop, cultural }

class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.venueId,
    required this.hostName,
    required this.startTime,
    required this.endTime,
    required this.maxCapacity,
    required this.registeredUserIds,
    required this.createdByUserId,
  });

  final String id;
  final String title;
  final String description;
  final EventCategory category;
  final String venueId;
  final String hostName;
  final DateTime startTime;
  final DateTime endTime;
  final int maxCapacity;
  final List<String> registeredUserIds;
  final String createdByUserId;

  bool get isFull => registeredUserIds.length >= maxCapacity;
  int get spotsLeft => (maxCapacity - registeredUserIds.length).clamp(0, maxCapacity);
  bool isUserRegistered(String userId) => registeredUserIds.contains(userId);

  CommunityEvent copyWith({
    String? title,
    String? description,
    EventCategory? category,
    String? venueId,
    String? hostName,
    DateTime? startTime,
    DateTime? endTime,
    int? maxCapacity,
    List<String>? registeredUserIds,
  }) {
    return CommunityEvent(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      venueId: venueId ?? this.venueId,
      hostName: hostName ?? this.hostName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      registeredUserIds: registeredUserIds ?? this.registeredUserIds,
      createdByUserId: createdByUserId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'venueId': venueId,
        'hostName': hostName,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'maxCapacity': maxCapacity,
        'registeredUserIds': registeredUserIds,
        'createdByUserId': createdByUserId,
      };

  factory CommunityEvent.fromJson(Map<String, dynamic> json) => CommunityEvent(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        category: EventCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => EventCategory.social,
        ),
        venueId: json['venueId'] as String,
        hostName: json['hostName'] as String,
        startTime: DateTime.parse(json['startTime'] as String),
        endTime: DateTime.parse(json['endTime'] as String),
        maxCapacity: json['maxCapacity'] as int,
        registeredUserIds: List<String>.from(
          (json['registeredUserIds'] as List?) ?? const [],
        ),
        createdByUserId: (json['createdByUserId'] as String?) ?? '',
      );
}
