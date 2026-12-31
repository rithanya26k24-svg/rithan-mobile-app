import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:senior_sync/app.dart';
import 'package:senior_sync/core/security.dart';
import 'package:senior_sync/models/attendance_model.dart';
import 'package:senior_sync/models/event_model.dart';
import 'package:senior_sync/models/reminder_model.dart';
import 'package:senior_sync/providers/app_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SecurityUtils hashes and verifies passwords with salt', () {
    final salt = SecurityUtils.generateSalt();
    final hash = SecurityUtils.hashPassword('Senior@123', salt);
    expect(SecurityUtils.verifyPassword('Senior@123', salt, hash), isTrue);
    expect(SecurityUtils.verifyPassword('WrongPass', salt, hash), isFalse);
    expect(SecurityUtils.isValidEmail('member@seniorsync.org'), isTrue);
    expect(SecurityUtils.isValidEmail('invalid-email'), isFalse);
  });

  test('AppState supports auth, events, attendance, reminders, and venues', () async {
    final state = await AppState.create();

    // Seeded accounts exist and admin login works
    final loginErr = await state.login(
      email: 'admin@seniorsync.org',
      password: 'Admin@123',
    );
    expect(loginErr, isNull);
    expect(state.isAuthenticated, isTrue);
    expect(state.isAdmin, isTrue);

    // Add venue
    final initialVenues = state.venues.length;
    await state.addVenue(
      name: 'Lotus Terrace',
      address: '10 Park Road',
      capacity: 60,
      wheelchairAccessible: true,
      hasParking: true,
      hasMedicalSupport: true,
      contactPerson: 'Priya',
      contactPhone: '+91 90000 12345',
    );
    expect(state.venues.length, initialVenues + 1);

    // Add event
    final initialEvents = state.events.length;
    await state.addEvent(
      title: 'Evening Walk',
      description: 'Relaxed walk with refreshments.',
      category: EventCategory.fitness,
      venueId: state.venues.last.id,
      hostName: 'Coach Ravi',
      startTime: DateTime.now().add(const Duration(days: 2)),
      endTime: DateTime.now().add(const Duration(days: 2, hours: 1)),
      maxCapacity: 25,
    );
    expect(state.events.length, initialEvents + 1);

    // Mark attendance
    final member = state.members.first;
    final event = state.events.last;
    await state.markAttendance(
      eventId: event.id,
      userId: member.id,
      status: AttendanceStatus.present,
    );
    expect(
      state.attendanceFor(event.id, member.id)?.status,
      AttendanceStatus.present,
    );

    // Add and toggle reminder
    await state.addReminder(
      title: 'Bring water',
      description: 'Stay hydrated during walk',
      scheduledAt: DateTime.now().add(const Duration(days: 1)),
      priority: ReminderPriority.high,
    );
    final createdReminder = state.myReminders.firstWhere((r) => r.title == 'Bring water');
    expect(createdReminder.isCompleted, isFalse);
    await state.toggleReminder(createdReminder.id);
    expect(
      state.myReminders.firstWhere((r) => r.id == createdReminder.id).isCompleted,
      isTrue,
    );
  });

  testWidgets('SeniorSync renders sign-in screen when logged out', (tester) async {
    final state = await AppState.create();
    await tester.pumpWidget(SeniorSyncApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('SeniorSync'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Quick Demo Accounts'), findsOneWidget);
  });
}
