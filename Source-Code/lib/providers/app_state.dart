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
  List<AppUser> get users => List.unmodifiable(_users);
  List<AppUser> get members =>
      _users.where((u) => u.role == UserRole.member).toList(growable: false);
  List<Venue> get venues => List.unmodifiable(_venues);
  List<CommunityEvent> get events => List.unmodifiable(_events);
  List<AttendanceRecord> get attendance => List.unmodifiable(_attendance);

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
    final normalizedEmail = email.trim().toLowerCase();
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
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String emergencyContact = '',
    UserRole role = UserRole.member,
  }) async {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.length < 2) return 'Please enter your full name.';
    if (!SecurityUtils.isValidEmail(cleanEmail)) {
      return 'Please enter a valid email address.';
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
  }

  Future<void> logout() async {
    _currentUser = null;
    await _db.setSessionUserId(null);
    notifyListeners();
  }

  // ---------------- Events ----------------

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
    notifyListeners();
  }

  Future<void> deleteEvent(String eventId) async {
    _events = _events.where((e) => e.id != eventId).toList();
    _attendance = _attendance.where((a) => a.eventId != eventId).toList();
    await _db.saveEvents(_events);
    await _db.saveAttendance(_attendance);
    notifyListeners();
  }

  Future<void> toggleEventRsvp(String eventId) async {
    final user = _currentUser;
    if (user == null) return;

    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) return;

    final event = _events[idx];
    final ids = List<String>.from(event.registeredUserIds);
    if (ids.contains(user.id)) {
      ids.remove(user.id);
    } else if (ids.length < event.maxCapacity) {
      ids.add(user.id);
    } else {
      return;
    }

    _events = List<CommunityEvent>.from(_events)
      ..[idx] = event.copyWith(registeredUserIds: ids);
    await _db.saveEvents(_events);
    notifyListeners();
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
