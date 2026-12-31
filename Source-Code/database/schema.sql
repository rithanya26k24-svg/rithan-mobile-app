-- =============================================================================
-- SeniorSync Relational Database Schema (PostgreSQL / Supabase Compatible)
-- Tables: users, admins, venues, events, attendance, notifications
-- Features: UUID PKs, Foreign Keys, Timestamps, Triggers, Row-Level Security
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Auto-update updated_at timestamp trigger function
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- -----------------------------------------------------------------------------
-- 1. USERS (Senior Members)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name TEXT NOT NULL CHECK (char_length(trim(full_name)) >= 2),
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  password_salt TEXT NOT NULL,
  phone TEXT DEFAULT '',
  emergency_contact TEXT DEFAULT '',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- -----------------------------------------------------------------------------
-- 2. ADMINS (Community Administrators)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS admins (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  role_title TEXT NOT NULL DEFAULT 'Community Admin',
  can_manage_events BOOLEAN NOT NULL DEFAULT TRUE,
  can_manage_venues BOOLEAN NOT NULL DEFAULT TRUE,
  can_mark_attendance BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_admins_updated_at
  BEFORE UPDATE ON admins
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- -----------------------------------------------------------------------------
-- 3. VENUES (Accessible Community Venues)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS venues (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  capacity INT NOT NULL CHECK (capacity > 0),
  wheelchair_accessible BOOLEAN NOT NULL DEFAULT TRUE,
  has_parking BOOLEAN NOT NULL DEFAULT TRUE,
  has_medical_support BOOLEAN NOT NULL DEFAULT FALSE,
  contact_person TEXT DEFAULT '',
  contact_phone TEXT DEFAULT '',
  notes TEXT DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_venues_updated_at
  BEFORE UPDATE ON venues
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- -----------------------------------------------------------------------------
-- 4. EVENTS (Community Events)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('health', 'social', 'fitness', 'workshop', 'cultural')),
  venue_id UUID NOT NULL REFERENCES venues(id) ON DELETE RESTRICT,
  host_name TEXT NOT NULL,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL CHECK (end_time > start_time),
  max_capacity INT NOT NULL CHECK (max_capacity > 0),
  created_by_admin_id UUID REFERENCES admins(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_events_start_time ON events(start_time);
CREATE INDEX IF NOT EXISTS idx_events_venue_id ON events(venue_id);

CREATE TRIGGER trg_events_updated_at
  BEFORE UPDATE ON events
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- -----------------------------------------------------------------------------
-- 5. ATTENDANCE (Event Attendance Tracking)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS attendance (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status TEXT NOT NULL CHECK (status IN ('registered', 'present', 'absent', 'excused')),
  notes TEXT DEFAULT '',
  marked_by_admin_id UUID REFERENCES admins(id) ON DELETE SET NULL,
  marked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (event_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_attendance_event_id ON attendance(event_id);
CREATE INDEX IF NOT EXISTS idx_attendance_user_id ON attendance(user_id);

CREATE TRIGGER trg_attendance_updated_at
  BEFORE UPDATE ON attendance
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- -----------------------------------------------------------------------------
-- 6. NOTIFICATIONS (Reminders & Alerts)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  event_id UUID REFERENCES events(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  description TEXT DEFAULT '',
  priority TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high')),
  scheduled_at TIMESTAMPTZ NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_scheduled_at ON notifications(scheduled_at);

CREATE TRIGGER trg_notifications_updated_at
  BEFORE UPDATE ON notifications
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =============================================================================
-- ROW-LEVEL SECURITY (RLS) & ACCESS PERMISSIONS
-- Assumes auth.uid() returns the authenticated user's UUID (e.g. Supabase Auth).
-- =============================================================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE venues ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Helper function to check if current user is an admin
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
  SELECT EXISTS (
    SELECT 1 FROM admins WHERE user_id = auth.uid()
  );
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- USERS: Users read/update own profile; Admins can view all users
CREATE POLICY users_select_own_or_admin ON users
  FOR SELECT USING (id = auth.uid() OR is_admin());
CREATE POLICY users_update_own ON users
  FOR UPDATE USING (id = auth.uid());

-- ADMINS: Only Admins can view/manage admin records
CREATE POLICY admins_only_select ON admins
  FOR SELECT USING (is_admin());
CREATE POLICY admins_only_modify ON admins
  FOR ALL USING (is_admin());

-- VENUES: All authenticated users can read; only Admins can write
CREATE POLICY venues_read_all ON venues
  FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY venues_admin_write ON venues
  FOR ALL USING (is_admin());

-- EVENTS: All authenticated users can read; only Admins can create/update/delete
CREATE POLICY events_read_all ON events
  FOR SELECT USING (auth.uid() IS NOT NULL);
CREATE POLICY events_admin_write ON events
  FOR ALL USING (is_admin());

-- ATTENDANCE: Users view their own; Admins view & manage all
CREATE POLICY attendance_select_own_or_admin ON attendance
  FOR SELECT USING (user_id = auth.uid() OR is_admin());
CREATE POLICY attendance_user_rsvp ON attendance
  FOR INSERT WITH CHECK (user_id = auth.uid() AND status = 'registered');
CREATE POLICY attendance_admin_manage ON attendance
  FOR ALL USING (is_admin());

-- NOTIFICATIONS: Users manage only their own; Admins can send notifications
CREATE POLICY notifications_select_own_or_admin ON notifications
  FOR SELECT USING (user_id = auth.uid() OR is_admin());
CREATE POLICY notifications_insert_own_or_admin ON notifications
  FOR INSERT WITH CHECK (user_id = auth.uid() OR is_admin());
CREATE POLICY notifications_update_own ON notifications
  FOR UPDATE USING (user_id = auth.uid());
CREATE POLICY notifications_delete_own_or_admin ON notifications
  FOR DELETE USING (user_id = auth.uid() OR is_admin());
