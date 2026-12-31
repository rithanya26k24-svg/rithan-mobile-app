import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../core/security.dart';
import '../models/attendance_model.dart';
import '../models/event_model.dart';
import '../models/reminder_model.dart';
import '../models/user_model.dart';
import '../models/venue_model.dart';

/// Reliable persistent local database backed by SharedPreferences (works on
/// both Android and Web). Structured as a repository so a cloud backend
/// (Firebase / Supabase / REST API) can be plugged in without changing UI.
class LocalDatabase {
  LocalDatabase._(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalDatabase> open() async {
    final prefs = await SharedPreferences.getInstance();
    final db = LocalDatabase._(prefs);
    await db._seedIfNeeded();
    return db;
  }

  Future<void> _seedIfNeeded() async {
    if (_prefs.getBool(AppConstants.keySeeded) == true) return;

    final now = DateTime.now();

    final adminSalt = SecurityUtils.generateSalt();
    final memberSalt = SecurityUtils.generateSalt();
    final member2Salt = SecurityUtils.generateSalt();

    final users = <AppUser>[
      AppUser(
        id: 'u_admin',
        fullName: 'Dr. Kavitha Nair',
        email: 'admin@seniorsync.org',
        passwordHash: SecurityUtils.hashPassword('Admin@123', adminSalt),
        salt: adminSalt,
        role: UserRole.admin,
        phone: '+91 98400 10001',
        emergencyContact: 'Office Desk: +91 422 250 1100',
        createdAt: now.subtract(const Duration(days: 60)),
      ),
      AppUser(
        id: 'u_member1',
        fullName: 'Rajesh Sharma',
        email: 'rajesh@seniorsync.org',
        passwordHash: SecurityUtils.hashPassword('Senior@123', memberSalt),
        salt: memberSalt,
        role: UserRole.member,
        phone: '+91 98400 20002',
        emergencyContact: 'Priya Sharma: +91 98400 20099',
        createdAt: now.subtract(const Duration(days: 45)),
      ),
      AppUser(
        id: 'u_member2',
        fullName: 'Meera Krishnan',
        email: 'meera@seniorsync.org',
        passwordHash: SecurityUtils.hashPassword('Senior@123', member2Salt),
        salt: member2Salt,
        role: UserRole.member,
        phone: '+91 98400 30003',
        emergencyContact: 'Arjun Krishnan: +91 98400 30088',
        createdAt: now.subtract(const Duration(days: 30)),
      ),
    ];

    final venues = <Venue>[
      const Venue(
        id: 'v_hall',
        name: 'Harmony Community Hall',
        address: '14 Lotus Avenue, Green Park, Coimbatore',
        capacity: 80,
        wheelchairAccessible: true,
        hasParking: true,
        hasMedicalSupport: true,
        contactPerson: 'Suresh Babu',
        contactPhone: '+91 98400 41001',
        notes: 'Ground-floor hall with ramps, elevator access, and AC.',
      ),
      const Venue(
        id: 'v_garden',
        name: 'Sunrise Wellness Garden',
        address: '82 Lakeview Road, Race Course, Coimbatore',
        capacity: 40,
        wheelchairAccessible: true,
        hasParking: true,
        hasMedicalSupport: false,
        contactPerson: 'Lakshmi Devi',
        contactPhone: '+91 98400 41002',
        notes: 'Shaded pavilion with paved walking paths and benches.',
      ),
      const Venue(
        id: 'v_clinic',
        name: 'SilverCare Activity Center',
        address: '7 Gandhi Nagar Main St, Peelamedu, Coimbatore',
        capacity: 50,
        wheelchairAccessible: true,
        hasParking: true,
        hasMedicalSupport: true,
        contactPerson: 'Dr. Ramesh Rao',
        contactPhone: '+91 98400 41003',
        notes: 'On-site nurse station, blood pressure kiosk, and tea lounge.',
      ),
    ];

    final events = <CommunityEvent>[
      CommunityEvent(
        id: 'e_yoga',
        title: 'Morning Chair Yoga & Breathing',
        description:
            'Gentle guided stretching, balance exercises, and pranayama tailored for seniors of all mobility levels.',
        category: EventCategory.fitness,
        venueId: 'v_garden',
        hostName: 'Anita Sundaram',
        startTime: DateTime(now.year, now.month, now.day + 1, 7, 30),
        endTime: DateTime(now.year, now.month, now.day + 1, 8, 45),
        maxCapacity: 30,
        registeredUserIds: const ['u_member1', 'u_member2'],
        createdByUserId: 'u_admin',
      ),
      CommunityEvent(
        id: 'e_health',
        title: 'Free Health & BP Checkup Camp',
        description:
            'Complimentary blood pressure, blood sugar, and eye screening with one-on-one consultations.',
        category: EventCategory.health,
        venueId: 'v_clinic',
        hostName: 'Dr. Kavitha Nair',
        startTime: DateTime(now.year, now.month, now.day + 2, 9, 30),
        endTime: DateTime(now.year, now.month, now.day + 2, 12, 30),
        maxCapacity: 45,
        registeredUserIds: const ['u_member1'],
        createdByUserId: 'u_admin',
      ),
      CommunityEvent(
        id: 'e_tech',
        title: 'Smartphone & Scam Safety Workshop',
        description:
            'Hands-on session covering WhatsApp video calls, UPI safety tips, and spotting online scams.',
        category: EventCategory.workshop,
        venueId: 'v_hall',
        hostName: 'Karthik Menon',
        startTime: DateTime(now.year, now.month, now.day + 4, 10, 30),
        endTime: DateTime(now.year, now.month, now.day + 4, 12, 0),
        maxCapacity: 35,
        registeredUserIds: const ['u_member2'],
        createdByUserId: 'u_admin',
      ),
      CommunityEvent(
        id: 'e_music',
        title: 'Evening Tea & Classic Music Social',
        description:
            'Relaxed gathering with filter coffee, healthy snacks, and timeless melodies from the 70s and 80s.',
        category: EventCategory.cultural,
        venueId: 'v_hall',
        hostName: 'Community Choir',
        startTime: DateTime(now.year, now.month, now.day + 6, 16, 30),
        endTime: DateTime(now.year, now.month, now.day + 6, 18, 30),
        maxCapacity: 60,
        registeredUserIds: const ['u_member1', 'u_member2'],
        createdByUserId: 'u_admin',
      ),
    ];

    final attendance = <AttendanceRecord>[
      AttendanceRecord(
        id: 'a_1',
        eventId: 'e_yoga',
        userId: 'u_member1',
        status: AttendanceStatus.present,
        markedAt: now.subtract(const Duration(hours: 3)),
        markedByUserId: 'u_admin',
        notes: 'Arrived on time.',
      ),
      AttendanceRecord(
        id: 'a_2',
        eventId: 'e_yoga',
        userId: 'u_member2',
        status: AttendanceStatus.present,
        markedAt: now.subtract(const Duration(hours: 3)),
        markedByUserId: 'u_admin',
      ),
    ];

    final reminders = <ReminderItem>[
      ReminderItem(
        id: 'r_1',
        title: 'Bring yoga mat & water bottle',
        description: 'For Morning Chair Yoga at Sunrise Wellness Garden.',
        scheduledAt: DateTime(now.year, now.month, now.day + 1, 6, 45),
        priority: ReminderPriority.high,
        userId: 'u_member1',
        eventId: 'e_yoga',
      ),
      ReminderItem(
        id: 'r_2',
        title: 'Carry previous prescription',
        description: 'Useful for the Free Health & BP Checkup Camp.',
        scheduledAt: DateTime(now.year, now.month, now.day + 2, 8, 30),
        priority: ReminderPriority.medium,
        userId: 'u_member1',
        eventId: 'e_health',
      ),
      ReminderItem(
        id: 'r_3',
        title: 'Confirm doctor volunteer roster',
        description: 'Verify two nurses and one ophthalmologist are confirmed.',
        scheduledAt: DateTime(now.year, now.month, now.day + 1, 17, 0),
        priority: ReminderPriority.high,
        userId: 'u_admin',
        eventId: 'e_health',
      ),
    ];

    await saveUsers(users);
    await saveVenues(venues);
    await saveEvents(events);
    await saveAttendance(attendance);
    await saveReminders(reminders);
    await _prefs.setBool(AppConstants.keySeeded, true);
  }

  List<AppUser> loadUsers() => _loadList(
        AppConstants.keyUsers,
        AppUser.fromJson,
      );

  Future<void> saveUsers(List<AppUser> users) => _saveList(
        AppConstants.keyUsers,
        users.map((u) => u.toJson()).toList(),
      );

  String? getSessionUserId() => _prefs.getString(AppConstants.keySessionUserId);

  Future<void> setSessionUserId(String? userId) async {
    if (userId == null) {
      await _prefs.remove(AppConstants.keySessionUserId);
    } else {
      await _prefs.setString(AppConstants.keySessionUserId, userId);
    }
  }

  List<Venue> loadVenues() => _loadList(
        AppConstants.keyVenues,
        Venue.fromJson,
      );

  Future<void> saveVenues(List<Venue> venues) => _saveList(
        AppConstants.keyVenues,
        venues.map((v) => v.toJson()).toList(),
      );

  List<CommunityEvent> loadEvents() => _loadList(
        AppConstants.keyEvents,
        CommunityEvent.fromJson,
      );

  Future<void> saveEvents(List<CommunityEvent> events) => _saveList(
        AppConstants.keyEvents,
        events.map((e) => e.toJson()).toList(),
      );

  List<AttendanceRecord> loadAttendance() => _loadList(
        AppConstants.keyAttendance,
        AttendanceRecord.fromJson,
      );

  Future<void> saveAttendance(List<AttendanceRecord> records) => _saveList(
        AppConstants.keyAttendance,
        records.map((r) => r.toJson()).toList(),
      );

  List<ReminderItem> loadReminders() => _loadList(
        AppConstants.keyReminders,
        ReminderItem.fromJson,
      );

  Future<void> saveReminders(List<ReminderItem> reminders) => _saveList(
        AppConstants.keyReminders,
        reminders.map((r) => r.toJson()).toList(),
      );

  List<T> _loadList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> data) async {
    await _prefs.setString(key, jsonEncode(data));
  }
}
