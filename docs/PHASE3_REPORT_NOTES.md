# Phase 3 Implementation & Report Notes — دليل أطباء أسوان

This document summarizes the Phase 3 backend integration and architecture for inclusion in the Final Report (`Group[No]_Final_Report.pdf`) and Presentation (`Group[No]_Final_Presentation.pptx`).

## 1. Backend Choice & Architecture
- **Backend Platform**: **Supabase** (PostgreSQL + Row Level Security + Supabase Auth + Storage + RPC).
- **Why Supabase**: Provides relational SQL integrity (foreign keys between `doctors`, `specialties`, `admin_requests`, and `auth.users`), built-in JWT authentication, role-based RLS policies, and real-time readiness with clean Flutter SDK support (`supabase_flutter`).
- **Layered Architecture**:
  - **UI Layer** (`lib/screens/`): Preserves Phase 1 & 2 Arabic RTL (`ar_EG`) UI, `AppColors`, and `AppTheme`.
  - **State Management** (`Provider`): `AuthService` (session & role state) and `DirectoryRepository` (loading, filtering, CRUD mutations, and error/loading flags).
  - **Data Layer** (`lib/services/supabase_data_service.dart`): Encapsulates all Supabase queries, Auth calls, and RPC calls.
  - **Configuration** (`lib/config/supabase_config.dart`): Safe initialization via `--dart-define-from-file=.env` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) with zero hardcoded secrets.

## 2. Database Schema & RLS Summary (`supabase/schema.sql`)
- `public.profiles`: Maps `auth.users(id)` to `role` (`'doctor'` | `'admin'`) via `handle_new_user()` trigger.
- `public.specialties`: Medical specialties (`id`, `name`, `icon_emoji`, `sort_order`).
- `public.areas`: Aswan areas and centers (`id`, `name`, `sort_order`).
- `public.doctors`: Doctor profiles, clinic info, working hours, `status` (`pending`/`approved`/`rejected`), `is_vacation`, `sensitive_update_pending`, and engagement counters.
- `public.admin_requests`: New registration and sensitive profile update requests linked to `doctors(id)`.
- `increment_doctor_metric(p_doctor_id, p_metric)`: `SECURITY DEFINER` RPC allowing public visitors to increment `profile_views`, `direct_calls`, or `whatsapp_chats` safely.
- **Storage**: `doctor-photos` (public read) and `syndicate-cards` (private to owner & admin).

## 3. UI & Flow Changes from Phase 2 (Documented for Section 1.1)
- `SplashScreen` & `HomeScreen`: Added `RefreshIndicator`, loading spinner, and error/retry state; `HomeScreen` AppBar profile button routes to `AdminDashboardScreen` when logged in as `admin`, `DoctorDashboardScreen` when `doctor`, or `DoctorLoginScreen` otherwise.
- `DoctorLoginScreen`: Removed hardcoded demo credentials; wired to real `SupabaseAuth` with role-based routing.
- `DoctorRegisterScreen`: Wired to `auth.signUp` + pending `doctors` and `admin_requests` creation.
- `DoctorDashboardScreen` & `EditProfileScreen`: Connected analytics cards to live `profileViews`, `directCalls`, and `whatsappChats`; wired profile updates, vacation toggle, and sensitive update requests to PostgreSQL.
- `AdminDashboardScreen`: Loads all doctors and `admin_requests` from Supabase; wires Approve, Reject, Add Specialty, and Admin Logout.

## 4. Testing & Challenges
- **Windows Symlinks (`flutter pub get`)**: Resolved by enabling Windows Developer Mode so `supabase_flutter` / `app_links` plugin symlinks build cleanly.
- **Supabase Auth Email Rate Limits**: During rapid testing of new doctor sign-ups, disabling **Confirm email** in Supabase Auth settings prevents hitting SMTP rate limits.
- **Verification**: `flutter analyze` (0 errors, 0 warnings) and `flutter test` (`All tests passed!`) verified after all changes.
