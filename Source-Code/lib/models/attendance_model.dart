enum AttendanceStatus { present, absent, excused }

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.status,
    required this.markedAt,
    required this.markedByUserId,
    this.notes = '',
  });

  final String id;
  final String eventId;
  final String userId;
  final AttendanceStatus status;
  final DateTime markedAt;
  final String markedByUserId;
  final String notes;

  AttendanceRecord copyWith({
    AttendanceStatus? status,
    DateTime? markedAt,
    String? markedByUserId,
    String? notes,
  }) {
    return AttendanceRecord(
      id: id,
      eventId: eventId,
      userId: userId,
      status: status ?? this.status,
      markedAt: markedAt ?? this.markedAt,
      markedByUserId: markedByUserId ?? this.markedByUserId,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'userId': userId,
        'status': status.name,
        'markedAt': markedAt.toIso8601String(),
        'markedByUserId': markedByUserId,
        'notes': notes,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        id: json['id'] as String,
        eventId: json['eventId'] as String,
        userId: json['userId'] as String,
        status: AttendanceStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => AttendanceStatus.present,
        ),
        markedAt: DateTime.parse(json['markedAt'] as String),
        markedByUserId: (json['markedByUserId'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
      );
}
