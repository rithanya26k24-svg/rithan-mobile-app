abstract final class AppConstants {
  static const String appName = 'SeniorSync';
  static const String appTagline = 'Events, Attendance, Reminders & Venues';

  // Responsive layout breakpoints
  static const double tabletBreakpoint = 720;
  static const double desktopBreakpoint = 1100;

  // Storage keys
  static const String keyUsers = 'seniorsync_users_v1';
  static const String keySessionUserId = 'seniorsync_session_user_id_v1';
  static const String keyVenues = 'seniorsync_venues_v1';
  static const String keyEvents = 'seniorsync_events_v1';
  static const String keyAttendance = 'seniorsync_attendance_v1';
  static const String keyReminders = 'seniorsync_reminders_v1';
  static const String keySeeded = 'seniorsync_seeded_v1';
}
