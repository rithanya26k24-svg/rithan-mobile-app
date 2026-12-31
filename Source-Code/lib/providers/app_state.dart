import 'package:flutter/foundation.dart';

import '../core/security.dart';
import '../models/attendance_model.dart';
import '../models/event_model.dart';
import '../models/reminder_model.dart';
import '../models/user_model.dart';
import '../models/venue_model.dart';
import '../services/local_database.dart';

class AppState extends ChangeNotifier {
  AppState(this._db) {
    _loadFromDb();
  }

  final LocalDatabase _db;

  List<AppUser> _users = [];
  List<Venue> _venues = [];
  List<CommunityEvent> _events = [];
  List<AttendanceRecord> _attendance = [];
  List<ReminderItem> _reminders = [];
  final List<Map<String, String>> _announcements = [
    {
      'title': 'Volunteer Roster Check',
      'message':
          'Please confirm two nurses for the upcoming Health & BP Checkup Camp.',
      'postedBy': 'Community Admin',
    },
    {
      'title': 'Accessibility Audit Completed',
      'message':
          'Harmony Community Hall ramp and elevator inspection passed.',
      'postedBy': 'Community Admin',
    },
  ];
  AppUser? _currentUser;

  static Future<AppState> create() async {
    final db = await LocalDatabase.open();
    return AppState(db);
  }

  void _loadFromDb() {
    _users = _db.loadUsers();
    _venues = _db.loadVenues();
    _events = _db.loadEvents()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    _attendance = _db.loadAttendance();
    _reminders = _db.loadReminders()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    final sessionId = _db.getSessionUserId();
    if (sessionId != null) {
      _currentUser = _users.where((u) => u.id == sessionId).firstOrNull;
    }
  }

  // Getters
  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  List<AppUser> get users => isAdmin
      ? List.unmodifiable(_users)
      : (_currentUser != null ? [_currentUser!] : const []);
  List<AppUser> get members => isAdmin
      ? _users.where((u) => u.role == UserRole.member).toList(growable: false)
      : const [];
  List<Venue> get venues => List.unmodifiable(_venues);
  List<CommunityEvent> get events => List.unmodifiable(_events);
  List<AttendanceRecord> get attendance => List.unmodifiable(_attendance);
  List<Map<String, String>> get announcements =>
      List.unmodifiable(_announcements);

  Future<void> publishAnnouncement({
    required String title,
    required String message,
  }) async {
    if (!isAdmin) return;
    final cleanTitle = title.trim();
    final cleanMessage = message.trim();
    if (cleanTitle.isEmpty || cleanMessage.isEmpty) return;

    _announcements.insert(0, {
      'title': cleanTitle,
      'message': cleanMessage,
      'postedBy': _currentUser?.fullName ?? 'Community Admin',
    });

    for (final member in members) {
      await _pushNotification(
        userId: member.id,
        title: 'Announcement: $cleanTitle',
        description: cleanMessage,
        priority: ReminderPriority.high,
      );
    }

    notifyListeners();
  }

  List<ReminderItem> get myReminders {
    final user = _currentUser;
    if (user == null) return const [];
    return _reminders
        .where((r) => r.userId == user.id)
        .toList(growable: false);
  }

  Venue? venueById(String id) =>
      _venues.where((v) => v.id == id).firstOrNull;

  CommunityEvent? eventById(String id) =>
      _events.where((e) => e.id == id).firstOrNull;

  AppUser? userById(String id) =>
      _users.where((u) => u.id == id).firstOrNull;

  // ---------------- Auth ----------------

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      if (normalizedEmail.isEmpty || password.isEmpty) {
        return 'Please enter both email and password.';
      }
      final user = _users
          .where((u) => u.email.toLowerCase() == normalizedEmail)
          .firstOrNull;

      if (user == null ||
          !SecurityUtils.verifyPassword(password, user.salt, user.passwordHash)) {
        return 'Invalid email or password.';
      }

      _currentUser = user;
      await _db.setSessionUserId(user.id);
      notifyListeners();
      return null;
    } catch (_) {
      return 'Unable to sign in right now. Please try again.';
    }
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String emergencyContact = '',
    UserRole role = UserRole.member,
  }) async {
    try {
      final cleanName = fullName.trim();
      final cleanEmail = email.trim().toLowerCase();

      if (cleanName.length < 2) return 'Please enter your full name.';
      if (!SecurityUtils.isValidEmail(cleanEmail)) {
        return 'Please enter a valid email address.';
      }
      if (phone.trim().isNotEmpty && !SecurityUtils.isValidPhone(phone)) {
        return 'Please enter a valid phone number (10–15 digits).';
      }
      final pwdError = SecurityUtils.validatePassword(password);
      if (pwdError != null) return pwdError;

      if (_users.any((u) => u.email.toLowerCase() == cleanEmail)) {
        return 'An account with this email already exists.';
      }

      final salt = SecurityUtils.generateSalt();
      final newUser = AppUser(
        id: SecurityUtils.generateId('u'),
        fullName: cleanName,
        email: cleanEmail,
        passwordHash: SecurityUtils.hashPassword(password, salt),
        salt: salt,
        role: role,
        phone: phone.trim(),
        emergencyContact: emergencyContact.trim(),
        createdAt: DateTime.now(),
      );

      _users = [..._users, newUser];
      _currentUser = newUser;
      await _db.saveUsers(_users);
      await _db.setSessionUserId(newUser.id);
      notifyListeners();
      return null;
    } catch (_) {
      return 'Unable to create account right now. Please try again.';
    }
  }

  Future<String?> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final cleanEmail = email.trim().toLowerCase();
      if (!SecurityUtils.isValidEmail(cleanEmail)) {
        return 'Please enter a valid email address.';
      }
      final pwdError = SecurityUtils.validatePassword(newPassword);
      if (pwdError != null) return pwdError;

      final idx = _users.indexWhere((u) => u.email.toLowerCase() == cleanEmail);
      if (idx == -1) {
        return 'No account found with that email address.';
      }

      final newSalt = SecurityUtils.generateSalt();
      final updatedUser = _users[idx].copyWith(
        passwordHash: SecurityUtils.hashPassword(newPassword, newSalt),
        salt: newSalt,
      );

      _users = List<AppUser>.from(_users)..[idx] = updatedUser;
      if (_currentUser?.id == updatedUser.id) {
        _currentUser = updatedUser;
      }
      await _db.saveUsers(_users);
      notifyListeners();
      return null;
    } catch (_) {
      return 'Unable to reset password right now. Please try again.';
    }
  }

  Future<String?> updateProfile({
    required String fullName,
    required String phone,
    required String emergencyContact,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Not signed in.';
    final cleanName = fullName.trim();
    if (cleanName.length < 2) return 'Please enter your full name.';
    if (phone.trim().isNotEmpty && !SecurityUtils.isValidPhone(phone)) {
      return 'Please enter a valid phone number (10–15 digits).';
    }

    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx == -1) return 'Account not found.';

    final updated = _users[idx].copyWith(
      fullName: cleanName,
      phone: phone.trim(),
      emergencyContact: emergencyContact.trim(),
    );
    _users = List<AppUser>.from(_users)..[idx] = updated;
    _currentUser = updated;
    await _db.saveUsers(_users);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    await _db.setSessionUserId(null);
    notifyListeners();
  }

  // ---------------- Events ----------------

  Future<void> _pushNotification({
    required String userId,
    required String title,
    required String description,
    String? eventId,
    ReminderPriority priority = ReminderPriority.medium,
  }) async {
    _reminders = [
      ReminderItem(
        id: SecurityUtils.generateId('n'),
        title: title,
        description: description,
        scheduledAt: DateTime.now(),
        priority: priority,
        userId: userId,
        eventId: eventId,
      ),
      ..._reminders,
    ];
    await _db.saveReminders(_reminders);
  }

  Future<void> addEvent({
    required String title,
    required String description,
    required EventCategory category,
    required String venueId,
    required String hostName,
    required DateTime startTime,
    required DateTime endTime,
    required int maxCapacity,
  }) async {
    if (!isAdmin) return;
    final event = CommunityEvent(
      id: SecurityUtils.generateId('e'),
      title: title.trim(),
      description: description.trim(),
      category: category,
      venueId: venueId,
      hostName: hostName.trim(),
      startTime: startTime,
      endTime: endTime,
      maxCapacity: maxCapacity,
      registeredUserIds: const [],
      createdByUserId: _currentUser?.id ?? '',
    );
    _events = [..._events, event]
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    await _db.saveEvents(_events);

    // Notify all senior members about the newly published event
    for (final member in members) {
      await _pushNotification(
        userId: member.id,
        eventId: event.id,
        title: 'New Event: ${event.title}',
        description: 'Hosted by ${event.hostName}. Open Events to RSVP.',
        priority: ReminderPriority.medium,
      );
    }

    notifyListeners();
  }

  Future<void> updateEvent({
    required String eventId,
    required String title,
    required String description,
    required EventCategory category,
    required String venueId,
    required String hostName,
    required DateTime startTime,
    required DateTime endTime,
    required int maxCapacity,
  }) async {
    if (!isAdmin) return;
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return;

    _events = List<CommunityEvent>.from(_events)
      ..[idx] = _events[idx].copyWith(
        title: title.trim(),
        description: description.trim(),
        category: category,
        venueId: venueId,
        hostName: hostName.trim(),
        startTime: startTime,
        endTime: endTime,
        maxCapacity: maxCapacity,
      );
    _events.sort((a, b) => a.startTime.compareTo(b.startTime));
    await _db.saveEvents(_events);

    // Notify registered members about the event update
    for (final uid in _events[idx].registeredUserIds) {
      await _pushNotification(
        userId: uid,
        eventId: eventId,
        title: 'Event Updated: ${title.trim()}',
        description: 'Details for this event have been updated. Please review.',
        priority: ReminderPriority.high,
      );
    }

    notifyListeners();
  }

  Future<void> deleteEvent(String eventId) async {
    if (!isAdmin) return;
    final removed = eventById(eventId);
    _events = _events.where((e) => e.id != eventId).toList();
    _attendance = _attendance.where((a) => a.eventId != eventId).toList();
    await _db.saveEvents(_events);
    await _db.saveAttendance(_attendance);

    // Notify registered members about event cancellation
    if (removed != null) {
      for (final uid in removed.registeredUserIds) {
        await _pushNotification(
          userId: uid,
          title: 'Event Cancelled: ${removed.title}',
          description: 'This event has been cancelled by the administrator.',
          priority: ReminderPriority.high,
        );
      }
    }

    notifyListeners();
  }

  Future<void> toggleEventRsvp(String eventId) async {
    final user = _currentUser;
    if (user == null) return;
    final event = eventById(eventId);
    if (event == null) return;
    await setEventRsvp(
      eventId,
      event.isUserRegistered(user.id) ? 'cancel' : 'going',
    );
  }

  /// Sets a member's RSVP response (`going`, `maybe`, `not_going`, or `cancel`).
  /// Prevents duplicate registrations and synchronizes the response with
  /// [AttendanceRecord] in the persistent database.
  Future<void> setEventRsvp(String eventId, String response) async {
    final user = _currentUser;
    if (user == null) return;

    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return;

    final event = _events[idx];
    final ids = List<String>.from(event.registeredUserIds);

    if (response == 'going') {
      if (!ids.contains(user.id) && ids.length < event.maxCapacity) {
        ids.add(user.id);
      }
      await _upsertAttendanceRecord(
        eventId: eventId,
        userId: user.id,
        status: AttendanceStatus.present,
        notes: 'RSVP: Going',
      );
    } else if (response == 'maybe') {
      ids.remove(user.id);
      await _upsertAttendanceRecord(
        eventId: eventId,
        userId: user.id,
        status: AttendanceStatus.excused,
        notes: 'RSVP: Maybe',
      );
    } else if (response == 'not_going') {
      ids.remove(user.id);
      await _upsertAttendanceRecord(
        eventId: eventId,
        userId: user.id,
        status: AttendanceStatus.absent,
        notes: 'RSVP: Not Going',
      );
    } else {
      // cancel
      ids.remove(user.id);
      _attendance = _attendance
          .where((a) => !(a.eventId == eventId && a.userId == user.id))
          .toList();
    }

    // Deduplicate to strictly prevent duplicate registrations
    final uniqueIds = ids.toSet().toList();
    _events = List<CommunityEvent>.from(_events)
      ..[idx] = event.copyWith(registeredUserIds: uniqueIds);
    await _db.saveEvents(_events);
    await _db.saveAttendance(_attendance);

    // Send registration confirmation notification to the responding user
    final statusLabel = switch (response) {
      'going' => 'Confirmed (Going)',
      'maybe' => 'Saved as Maybe',
      'not_going' => 'Marked as Not Going',
      _ => 'Cancelled',
    };
    await _pushNotification(
      userId: user.id,
      eventId: eventId,
      title: 'RSVP $statusLabel: ${event.title}',
      description: 'Your registration status has been updated.',
      priority: response == 'going'
          ? ReminderPriority.medium
          : ReminderPriority.low,
    );

    // Automatically schedule a reminder 1 hour before the event when Going
    if (response == 'going') {
      final remindAt = event.startTime.subtract(const Duration(hours: 1));
      final alreadyExists = _reminders.any(
        (r) =>
            r.userId == user.id &&
            r.eventId == eventId &&
            r.title.startsWith('Reminder:'),
      );
      if (!alreadyExists && remindAt.isAfter(DateTime.now())) {
        _reminders = [
          ..._reminders,
          ReminderItem(
            id: SecurityUtils.generateId('ar'),
            title: 'Reminder: ${event.title}',
            description: 'Event starts in 1 hour. Check venue details.',
            scheduledAt: remindAt,
            priority: ReminderPriority.high,
            userId: user.id,
            eventId: eventId,
          ),
        ]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
        await _db.saveReminders(_reminders);
      }
    }

    notifyListeners();
  }

  Future<void> _upsertAttendanceRecord({
    required String eventId,
    required String userId,
    required AttendanceStatus status,
    String notes = '',
  }) async {
    final idx = _attendance.indexWhere(
      (a) => a.eventId == eventId && a.userId == userId,
    );
    if (idx != -1) {
      _attendance = List<AttendanceRecord>.from(_attendance)
        ..[idx] = _attendance[idx].copyWith(
          status: status,
          markedAt: DateTime.now(),
          markedByUserId: _currentUser?.id ?? '',
          notes: notes,
        );
    } else {
      _attendance = [
        ..._attendance,
        AttendanceRecord(
          id: SecurityUtils.generateId('a'),
          eventId: eventId,
          userId: userId,
          status: status,
          markedAt: DateTime.now(),
          markedByUserId: _currentUser?.id ?? '',
          notes: notes,
        ),
      ];
    }
  }

  // ---------------- Attendance ----------------

  AttendanceRecord? attendanceFor(String eventId, String userId) => _attendance
      .where((a) => a.eventId == eventId && a.userId == userId)
      .firstOrNull;

  List<AttendanceRecord> attendanceForEvent(String eventId) =>
      _attendance.where((a) => a.eventId == eventId).toList(growable: false);

  List<AttendanceRecord> attendanceForUser(String userId) =>
      _attendance.where((a) => a.userId == userId).toList(growable: false);

  Future<void> markAttendance({
    required String eventId,
    required String userId,
    required AttendanceStatus status,
    String notes = '',
  }) async {
    if (!isAdmin) return;
    final adminId = _currentUser?.id ?? '';
    final idx = _attendance.indexWhere(
      (a) => a.eventId == eventId && a.userId == userId,
    );

    if (idx != -1) {
      _attendance = List<AttendanceRecord>.from(_attendance)
        ..[idx] = _attendance[idx].copyWith(
          status: status,
          markedAt: DateTime.now(),
          markedByUserId: adminId,
          notes: notes,
        );
    } else {
      _attendance = [
        ..._attendance,
        AttendanceRecord(
          id: SecurityUtils.generateId('a'),
          eventId: eventId,
          userId: userId,
          status: status,
          markedAt: DateTime.now(),
          markedByUserId: adminId,
          notes: notes,
        ),
      ];
    }

    await _db.saveAttendance(_attendance);
    notifyListeners();
  }

  // ---------------- Reminders ----------------

  Future<void> addReminder({
    required String title,
    required String description,
    required DateTime scheduledAt,
    required ReminderPriority priority,
    String? eventId,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    final reminder = ReminderItem(
      id: SecurityUtils.generateId('r'),
      title: title.trim(),
      description: description.trim(),
      scheduledAt: scheduledAt,
      priority: priority,
      userId: user.id,
      eventId: eventId,
    );

    _reminders = [..._reminders, reminder]
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    await _db.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> toggleReminder(String reminderId) async {
    final idx = _reminders.indexWhere((r) => r.id == reminderId);
    if (idx == -1) return;

    _reminders = List<ReminderItem>.from(_reminders)
      ..[idx] = _reminders[idx].copyWith(
        isCompleted: !_reminders[idx].isCompleted,
      );
    await _db.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> deleteReminder(String reminderId) async {
    _reminders = _reminders.where((r) => r.id != reminderId).toList();
    await _db.saveReminders(_reminders);
    notifyListeners();
  }

  // ---------------- Admin Member Management ----------------

  Future<void> setUserRole(String userId, UserRole role) async {
    if (!isAdmin) return;
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    _users = List<AppUser>.from(_users)
      ..[idx] = _users[idx].copyWith(role: role);
    await _db.saveUsers(_users);
    notifyListeners();
  }

  Future<void> removeMember(String userId) async {
    if (!isAdmin || _currentUser?.id == userId) return;
    _users = _users.where((u) => u.id != userId).toList();
    _attendance = _attendance.where((a) => a.userId != userId).toList();
    _reminders = _reminders.where((r) => r.userId != userId).toList();
    _events = _events
        .map(
          (e) => e.copyWith(
            registeredUserIds:
                e.registeredUserIds.where((id) => id != userId).toList(),
          ),
        )
        .toList();
    await _db.saveUsers(_users);
    await _db.saveAttendance(_attendance);
    await _db.saveReminders(_reminders);
    await _db.saveEvents(_events);
    notifyListeners();
  }

  // ---------------- Venues ----------------

  Future<void> addVenue({
    required String name,
    required String address,
    required int capacity,
    required bool wheelchairAccessible,
    required bool hasParking,
    required bool hasMedicalSupport,
    required String contactPerson,
    required String contactPhone,
    String notes = '',
  }) async {
    final venue = Venue(
      id: SecurityUtils.generateId('v'),
      name: name.trim(),
      address: address.trim(),
      capacity: capacity,
      wheelchairAccessible: wheelchairAccessible,
      hasParking: hasParking,
      hasMedicalSupport: hasMedicalSupport,
      contactPerson: contactPerson.trim(),
      contactPhone: contactPhone.trim(),
      notes: notes.trim(),
    );
    _venues = [..._venues, venue];
    await _db.saveVenues(_venues);
    notifyListeners();
  }

  Future<void> deleteVenue(String venueId) async {
    _venues = _venues.where((v) => v.id != venueId).toList();
    await _db.saveVenues(_venues);
    notifyListeners();
  }
}
