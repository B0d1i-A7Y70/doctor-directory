-- ============================================================================
-- Doctor Directory (دليل أطباء أسوان) - Supabase PostgreSQL Schema & RLS
-- Safe to run in Supabase SQL Editor (idempotent where possible).
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. PROFILES (maps Supabase auth.users -> app role: 'doctor' | 'admin')
-- ----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  role text not null default 'doctor' check (role in ('doctor', 'admin')),
  created_at timestamptz not null default now()
);

-- Automatically create a profile row when a new user signs up via Supabase Auth.
-- Always assign 'doctor' role; admin promotion must happen server-side only.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, role)
  values (
    new.id,
    coalesce(new.email, ''),
    'doctor'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Backfill profiles for any auth.users created before schema.sql was applied
-- (defaults to 'doctor' unless explicitly promoted in public.profiles).
insert into public.profiles (id, email, role)
select id, coalesce(email, ''), 'doctor'
from auth.users
on conflict (id) do nothing;

-- Helper function for RLS: check if current user is an admin
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

-- ----------------------------------------------------------------------------
-- 2. SPECIALTIES
-- ----------------------------------------------------------------------------
create table if not exists public.specialties (
  id text primary key,
  name text not null unique,
  icon_emoji text not null default '🩺',
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 3. AREAS (Aswan neighborhoods / centers)
-- ----------------------------------------------------------------------------
create table if not exists public.areas (
  id text primary key,
  name text not null unique,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 4. DOCTORS
-- ----------------------------------------------------------------------------
create table if not exists public.doctors (
  id text primary key default gen_random_uuid()::text,
  user_id uuid unique references auth.users(id) on delete set null,
  name text not null,
  title text not null default '',
  specialty_id text references public.specialties(id) on update cascade on delete set null,
  specialty text not null,
  clinic_name text not null,
  address text not null,
  area text not null default 'أسوان',
  phone text not null,
  whatsapp text not null,
  landline text,
  photo_url text not null default '',
  rating numeric(3,2) not null default 4.80,
  reviews_count int not null default 0,
  is_open_now boolean not null default true,
  working_hours_morning text not null default 'من 10:00 ص حتى 02:00 م',
  working_hours_evening text not null default 'من 05:00 م حتى 10:00 م',
  working_days text not null default 'السبت - الخميس',
  syndicate_license_number text not null default '',
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  is_verified boolean not null default false,
  is_vacation boolean not null default false,
  sensitive_update_pending boolean not null default false,
  profile_views int not null default 0,
  direct_calls int not null default 0,
  whatsapp_chats int not null default 0,
  bio text not null default 'استشاري متخصص ومعتمد من نقابة أطباء مصر وأسوان، يقدم خدمات الرعاية الشاملة بأعلى معايير الجودة الطبية.',
  syndicate_card_image text,
  email text not null,
  pending_address_update text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_doctors_status on public.doctors(status);
create index if not exists idx_doctors_specialty on public.doctors(specialty);
create index if not exists idx_doctors_area on public.doctors(area);
create index if not exists idx_doctors_user_id on public.doctors(user_id);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_doctors_updated_at on public.doctors;
create trigger trg_doctors_updated_at
  before update on public.doctors
  for each row execute function public.set_updated_at();

-- Prevent non-admin users from self-approving or altering protected columns
create or replace function public.protect_doctor_protected_columns()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- Allow server-side / SQL Editor migrations (auth.uid() is null) and admins
  if auth.uid() is not null and not public.is_admin() then
    if new.status is distinct from old.status then
      raise exception 'Only admins can change doctor approval status';
    end if;
    if new.is_verified is distinct from old.is_verified then
      raise exception 'Only admins can change doctor verification flag';
    end if;
    if new.user_id is distinct from old.user_id then
      raise exception 'Cannot reassign doctor user_id directly';
    end if;
    if new.rating is distinct from old.rating
       or new.reviews_count is distinct from old.reviews_count
       or new.profile_views is distinct from old.profile_views
       or new.direct_calls is distinct from old.direct_calls
       or new.whatsapp_chats is distinct from old.whatsapp_chats then
      raise exception 'Cannot modify rating or metric counters directly';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_doctors_protect_columns on public.doctors;
create trigger trg_doctors_protect_columns
  before update on public.doctors
  for each row execute function public.protect_doctor_protected_columns();

-- ----------------------------------------------------------------------------
-- 5. ADMIN REQUESTS (new registrations & sensitive profile update requests)
-- ----------------------------------------------------------------------------
create table if not exists public.admin_requests (
  id text primary key default gen_random_uuid()::text,
  doctor_id text not null references public.doctors(id) on delete cascade,
  doctor_name text not null,
  specialty text not null,
  clinic_name text not null,
  address text not null,
  phone text not null,
  whatsapp text not null,
  email text not null,
  syndicate_license_number text not null,
  syndicate_card_image text,
  working_hours text not null,
  type text not null default 'new_registration' check (type in ('new_registration', 'profile_update')),
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  requested_changes jsonb,
  submission_date timestamptz not null default now(),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz
);

create index if not exists idx_admin_requests_status on public.admin_requests(status);
create index if not exists idx_admin_requests_doctor_id on public.admin_requests(doctor_id);

-- ----------------------------------------------------------------------------
-- 6. SAFE METRIC INCREMENT RPC (for public profile_views / calls / whatsapp)
-- ----------------------------------------------------------------------------
create or replace function public.increment_doctor_metric(
  p_doctor_id text,
  p_metric text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_metric = 'profile_views' then
    update public.doctors set profile_views = profile_views + 1 where id = p_doctor_id;
  elsif p_metric = 'direct_calls' then
    update public.doctors set direct_calls = direct_calls + 1 where id = p_doctor_id;
  elsif p_metric = 'whatsapp_chats' then
    update public.doctors set whatsapp_chats = whatsapp_chats + 1 where id = p_doctor_id;
  else
    raise exception 'Invalid metric: %', p_metric;
  end if;
end;
$$;

grant execute on function public.increment_doctor_metric(text, text) to anon, authenticated;

-- Safely link a seeded/unlinked doctor row to the authenticated user whose
-- verified auth.users email matches doctors.email (only when user_id is null).
create or replace function public.link_my_doctor_profile()
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_email text;
  v_doctor_id text;
begin
  if v_uid is null then
    return null;
  end if;

  select email into v_email
  from auth.users
  where id = v_uid;

  if v_email is null or v_email = '' then
    return null;
  end if;

  update public.doctors
  set user_id = v_uid
  where user_id is null
    and lower(email) = lower(v_email)
  returning id into v_doctor_id;

  return v_doctor_id;
end;
$$;

revoke all on function public.link_my_doctor_profile() from public, anon;
grant execute on function public.link_my_doctor_profile() to authenticated;

-- ----------------------------------------------------------------------------
-- 7. ROW LEVEL SECURITY (RLS) POLICIES
-- ----------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.specialties enable row level security;
alter table public.areas enable row level security;
alter table public.doctors enable row level security;
alter table public.admin_requests enable row level security;

-- PROFILES
drop policy if exists "Users read own profile" on public.profiles;
create policy "Users read own profile"
  on public.profiles for select
  using (auth.uid() = id or public.is_admin());

drop policy if exists "Only admins insert profiles" on public.profiles;
create policy "Only admins insert profiles"
  on public.profiles for insert
  with check (public.is_admin());

drop policy if exists "Only admins update profiles" on public.profiles;
create policy "Only admins update profiles"
  on public.profiles for update
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Only admins delete profiles" on public.profiles;
create policy "Only admins delete profiles"
  on public.profiles for delete
  using (public.is_admin());

-- SPECIALTIES (Public read, Admin write)
drop policy if exists "Public read specialties" on public.specialties;
create policy "Public read specialties"
  on public.specialties for select
  using (true);

drop policy if exists "Admin manage specialties" on public.specialties;
create policy "Admin manage specialties"
  on public.specialties for all
  using (public.is_admin())
  with check (public.is_admin());

-- AREAS (Public read, Admin write)
drop policy if exists "Public read areas" on public.areas;
create policy "Public read areas"
  on public.areas for select
  using (true);

drop policy if exists "Admin manage areas" on public.areas;
create policy "Admin manage areas"
  on public.areas for all
  using (public.is_admin())
  with check (public.is_admin());

-- DOCTORS
drop policy if exists "Public read approved doctors" on public.doctors;
create policy "Public read approved doctors"
  on public.doctors for select
  using (
    status = 'approved'
    or user_id = auth.uid()
    or public.is_admin()
  );

drop policy if exists "Doctor or public registration insert" on public.doctors;
create policy "Doctor or public registration insert"
  on public.doctors for insert
  with check (
    (status = 'pending' and is_verified = false and (user_id is null or user_id = auth.uid()))
    or public.is_admin()
  );

drop policy if exists "Doctor updates own profile" on public.doctors;
create policy "Doctor updates own profile"
  on public.doctors for update
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

drop policy if exists "Admin deletes doctors" on public.doctors;
create policy "Admin deletes doctors"
  on public.doctors for delete
  using (public.is_admin());

-- ADMIN REQUESTS
drop policy if exists "Read own or admin requests" on public.admin_requests;
create policy "Read own or admin requests"
  on public.admin_requests for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.doctors d
      where d.id = admin_requests.doctor_id and d.user_id = auth.uid()
    )
  );

drop policy if exists "Insert registration or update request" on public.admin_requests;
create policy "Insert registration or update request"
  on public.admin_requests for insert
  with check (
    (
      status = 'pending'
      and reviewed_by is null
      and reviewed_at is null
      and (
        type = 'new_registration'
        or exists (
          select 1 from public.doctors d
          where d.id = admin_requests.doctor_id and d.user_id = auth.uid()
        )
      )
    )
    or public.is_admin()
  );

drop policy if exists "Admin updates requests" on public.admin_requests;
create policy "Admin updates requests"
  on public.admin_requests for update
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Admin deletes requests" on public.admin_requests;
create policy "Admin deletes requests"
  on public.admin_requests for delete
  using (public.is_admin());

-- ----------------------------------------------------------------------------
-- 8. STORAGE BUCKETS & POLICIES (Doctor photos & Syndicate license cards)
-- ----------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values
  ('doctor-photos', 'doctor-photos', true),
  ('syndicate-cards', 'syndicate-cards', false)
on conflict (id) do nothing;

drop policy if exists "Public view doctor photos" on storage.objects;
create policy "Public view doctor photos"
  on storage.objects for select
  using (bucket_id = 'doctor-photos');

drop policy if exists "Authenticated upload doctor photos" on storage.objects;
create policy "Authenticated upload doctor photos"
  on storage.objects for insert
  with check (
    bucket_id = 'doctor-photos'
    and auth.role() = 'authenticated'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "Owner update doctor photos" on storage.objects;
create policy "Owner update doctor photos"
  on storage.objects for update
  using (
    bucket_id = 'doctor-photos'
    and auth.uid()::text = (storage.foldername(name))[1]
  )
  with check (
    bucket_id = 'doctor-photos'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "Owner or admin view syndicate cards" on storage.objects;
create policy "Owner or admin view syndicate cards"
  on storage.objects for select
  using (
    bucket_id = 'syndicate-cards'
    and (
      auth.uid()::text = (storage.foldername(name))[1]
      or public.is_admin()
    )
  );

drop policy if exists "Authenticated upload syndicate cards" on storage.objects;
create policy "Authenticated upload syndicate cards"
  on storage.objects for insert
  with check (
    bucket_id = 'syndicate-cards'
    and auth.role() = 'authenticated'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "Owner update syndicate cards" on storage.objects;
create policy "Owner update syndicate cards"
  on storage.objects for update
  using (
    bucket_id = 'syndicate-cards'
    and auth.uid()::text = (storage.foldername(name))[1]
  )
  with check (
    bucket_id = 'syndicate-cards'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

-- ----------------------------------------------------------------------------
-- 9. SEED DATA (Specialties, Aswan Areas, 15 Approved Doctors, 5 Pending Requests)
-- ----------------------------------------------------------------------------
insert into public.specialties (id, name, icon_emoji, sort_order) values
  ('pediatrics', 'أطفال', '👶', 1),
  ('internal', 'باطنة', '🩺', 2),
  ('dermatology', 'جلدية', '✨', 3),
  ('orthopedics', 'عظام', '🦴', 4),
  ('cardiology', 'قلب', '❤️', 5),
  ('ophthalmology', 'عيون', '👁️', 6),
  ('dentistry', 'أسنان', '🦷', 7),
  ('gynecology', 'نساء وتوليد', '🤰', 8),
  ('ent', 'أنف وأذن', '👂', 9),
  ('neurology', 'مخ وأعصاب', '🧠', 10),
  ('urology', 'مسالك بولية', '💧', 11),
  ('physiotherapy', 'علاج طبيعي', '🏃', 12),
  ('surgery', 'جراحة عامة', '🩹', 13)
on conflict (id) do nothing;

insert into public.areas (id, name, sort_order) values
  ('sadat', 'شارع السادات', 1),
  ('corniche', 'كورنيش النيل', 2),
  ('mahatta', 'ميدان المحطة', 3),
  ('atlas', 'شارع أطلس', 4),
  ('khazan', 'طريق الخزان', 5),
  ('kasr_elhagar', 'كسر الحجر', 6),
  ('aqqad', 'ميدان العقاد', 7),
  ('mahmoudia', 'المحمودية', 8),
  ('seil', 'السيل الجديد', 9),
  ('daraw', 'دراو', 10),
  ('kom_ombo', 'كوم أمبو', 11),
  ('edfu', 'إدفو', 12),
  ('sahari', 'صحاري', 13)
on conflict (id) do nothing;

insert into public.doctors (
  id, name, title, specialty_id, specialty, clinic_name, address, area,
  phone, whatsapp, landline, photo_url, rating, reviews_count, is_open_now,
  working_hours_morning, working_hours_evening, working_days,
  syndicate_license_number, status, is_verified, profile_views, direct_calls,
  whatsapp_chats, email, bio
) values
  ('doc_1', 'د. أحمد حسن', 'استشاري طب الأطفال وحديثي الولادة', 'pediatrics', 'أطفال', 'عيادة السادات للأطفال', 'شارع السادات، بجوار التأمين الصحي، أسوان', 'شارع السادات', '01145678910', '01145678910', '0972345678', 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80', 4.9, 120, true, 'من 10:00 ص حتى 02:00 م', 'من 04:00 م حتى 10:00 م', 'السبت - الخميس', '54982 / أسوان', 'approved', true, 1420, 312, 184, 'ahmed.hassan@aswanmed.com', 'استشاري طب الأطفال وحديثي الولادة، خبرة أكثر من 15 عاماً في تشخيص وعلاج أمراض الأطفال ومتابعة النمو والتطور الحركي والذهني.'),
  ('doc_2', 'د. سارة عبد الرحمن', 'أخصائية الأمراض الباطنية والجهاز الهضمي', 'internal', 'باطنة', 'مجمع النيل الطبي', 'كورنيش النيل، برج الأطباء، أسوان', 'كورنيش النيل', '01098765432', '01098765432', '0972314567', 'https://images.unsplash.com/photo-1594824813589-3543b5936440?w=300&auto=format&fit=crop&q=80', 4.8, 88, true, 'من 11:00 ص حتى 03:00 م', 'من 05:00 م حتى 11:00 م', 'السبت - الأربعاء', '61230 / أسوان', 'approved', true, 980, 215, 130, 'sara.rahman@aswanmed.com', 'علاج أمراض الجهاز الهضمي والكبد، علاج القولون العصبي وجرثومة المعدة، ومتابعة مرضى السكري وضغط الدم بأحدث البروتوكولات العلاجية.'),
  ('doc_3', 'د. محمود القناوي', 'استشاري الأمراض الجلدية والليزر', 'dermatology', 'جلدية', 'عيادات الشفا التخصصية', 'طريق الخزان، عمارة الأمل، أسوان', 'طريق الخزان', '01234567890', '01234567890', '0972389123', 'https://images.unsplash.com/photo-1537368910025-700350fe46c7?w=300&auto=format&fit=crop&q=80', 4.7, 64, false, 'مغلق صباحاً', 'يفتح غداً 2 ظهراً (02:00 م - 09:00 م)', 'السبت - الخميس', '48901 / أسوان', 'approved', true, 750, 140, 85, 'mahmoud.qenawy@aswanmed.com', 'استشاري الأمراض الجلدية والتناسلية والليزر، علاج حب الشباب والصدفية وتساقط الشعر والعناية بالبشرة.'),
  ('doc_4', 'د. مينا إبراهيم', 'أخصائي طب وجراحة الأطفال', 'pediatrics', 'أطفال', 'عيادة الأمل للأطفال', 'شارع أطلس، عمارة برج أسوان', 'شارع أطلس', '01123498765', '01123498765', null, 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=300&auto=format&fit=crop&q=80', 4.9, 95, true, 'من 09:30 ص حتى 01:30 م', 'من 04:00 م حتى 09:00 م', 'السبت - الخميس', '73412 / أسوان', 'approved', true, 1100, 240, 160, 'mina.ibrahim@aswanmed.com', 'أخصائي طب وجراحة الأطفال.'),
  ('doc_5', 'د. فاطمة الزهراء علي', 'استشاري كلى وأطفال حديثي الولادة', 'pediatrics', 'أطفال', 'مركز النيل التخصصي', 'طريق الكورنيش، ميدان المحطة، أسوان', 'ميدان المحطة', '01011223344', '01011223344', null, 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=300&auto=format&fit=crop&q=80', 4.8, 72, false, 'مغلق صباحاً', 'يفتح اليوم 6:00 مساءً', 'السبت - الأربعاء', '58902 / أسوان', 'approved', true, 890, 195, 110, 'fatma.ali@aswanmed.com', 'استشاري كلى وأطفال حديثي الولادة.'),
  ('doc_6', 'د. مصطفى عبد السلام كمال الدين', 'استشاري أمراض القلب والقسطرة التداخلية', 'cardiology', 'قلب', 'عيادات النيل التخصصية لأمراض القلب والأوعية الدموية', 'أسوان، طريق الكورنيش، برج الأطباء والنيل سيتي، الدور الثالث', 'كورنيش النيل', '01145678910', '01098765432', '0972314567', 'https://images.unsplash.com/photo-1582750433449-648ed127bb54?w=300&auto=format&fit=crop&q=80', 5.0, 154, true, 'من 10:00 ص حتى 02:00 ظهراً', 'من 06:00 م حتى 10:30 مساءً', 'السبت - الخميس (يومياً عدا الجمعة)', '54982 / أسوان', 'approved', true, 1420, 312, 184, 'doctor@aswanmed.com', 'استشاري أمراض القلب والأوعية الدموية والقسطرة التداخلية. حاصل على زمالة القلب المصرية وعضو الجمعية المصرية لأمراض القلب.'),
  ('doc_7', 'د. أحمد عبد الوهاب البدراني', 'استشاري جراحة العظام والمفاصل', 'orthopedics', 'عظام', 'مجمع الأمل لجراحة العظام', 'أسوان، ميدان العقاد، مجمع الأمل، كشف العيادة بالدور الثاني', 'ميدان العقاد', '01087654321', '01087654321', null, 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80', 4.9, 130, true, 'من 11:00 ص حتى 02:00 م', 'مفتوح الآن حتى 10:00 م', 'السبت - الخميس', '39081 / أسوان', 'approved', true, 850, 180, 95, 'badrani@aswanmed.com', 'استشاري جراحة العظام والمفاصل.'),
  ('doc_8', 'د. هاني عبد المجيد', 'استشاري طب وجراحة الفم وزراعة الأسنان', 'dentistry', 'أسنان', 'مركز النيل التخصصي للأسنان', 'أسوان، شارع أطلس، برج الأطباء، الدور الأول', 'شارع أطلس', '01223456789', '01223456789', '0972321144', 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80', 4.9, 112, true, 'من 10:00 ص حتى 02:00 م', 'من 05:00 م حتى 11:00 م', 'السبت - الخميس', '44521 / أسوان', 'approved', true, 850, 180, 95, 'hani.dent@aswanmed.com', 'علاج وتجميل الأسنان، زراعة الأسنان الفورية، وتركيبات الزيركون واللومينير بأحدث الأجهزة الرقمية.'),
  ('doc_9', 'د. ريهام الشاذلي', 'استشارية أمراض النساء والتوليد والحقن المجهري', 'gynecology', 'نساء وتوليد', 'عيادة الأمومة والطفولة التخصصية', 'أسوان، كسر الحجر، بجوار مستشفى الحميات القديم', 'كسر الحجر', '01065432109', '01065432109', null, 'https://images.unsplash.com/photo-1594824813589-3543b5936440?w=300&auto=format&fit=crop&q=80', 4.8, 98, true, 'من 11:00 ص حتى 03:00 م', 'من 06:00 م حتى 10:00 م', 'السبت - الأربعاء', '51203 / أسوان', 'approved', true, 850, 180, 95, 'reham.shazly@aswanmed.com', 'متابعة الحمل الحرج، السونار رباعي وخماسي الأبعاد (4D/5D)، الولادة بدون ألم، وعلاج تأخر الإنجاب.'),
  ('doc_10', 'د. خالد النجار', 'استشاري جراحة الأنف والأذن والحنجرة ومناظير الجيوب الأنفية', 'ent', 'أنف وأذن', 'عيادات النجار التخصصية', 'أسوان، ميدان المحطة، عمارة مصر للتأمين، الدور الرابع', 'ميدان المحطة', '01187654321', '01187654321', '0972338899', 'https://images.unsplash.com/photo-1537368910025-700350fe46c7?w=300&auto=format&fit=crop&q=80', 4.9, 140, true, 'من 10:00 ص حتى 01:30 م', 'من 05:30 م حتى 10:30 م', 'السبت - الخميس', '38914 / أسوان', 'approved', true, 850, 180, 95, 'khaled.naggar@aswanmed.com', 'عمليات اللحمية واللوزتين بالليزر وموجات الراديو، علاج الشخير ومناظير الجيوب الأنفية وجراحات الأذن الميكروسكوبية.'),
  ('doc_11', 'د. طارق الفولي', 'استشاري جراحة المخ والأعصاب والعمود الفقري', 'neurology', 'مخ وأعصاب', 'المركز التخصصي لجراحات المخ والفقرات', 'أسوان، طريق كورنيش النيل، برج الأطباء والنيل سيتي', 'كورنيش النيل', '01033221100', '01033221100', null, 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80', 5.0, 165, false, 'مغلق صباحاً', 'يفتح اليوم 06:00 م', 'السبت - الأربعاء', '29871 / أسوان', 'approved', true, 850, 180, 95, 'tarek.fouly@aswanmed.com', 'جراحات الانزلاق الغضروفي بالميكروسكوب والمنظار، علاج آلام العمود الفقري، وعلاج أورام المخ وإصابات الأعصاب الطرفية.'),
  ('doc_12', 'د. شريف البابلي', 'أخصائي جراحة المسالك البولية والتناسلية وتفتيت الحصوات', 'urology', 'مسالك بولية', 'عيادة الشفاء لجراحة الكلى والمسالك', 'أسوان، السيل الجديد، الشارع الرئيسي أمام البوستة', 'السيل الجديد', '01288776655', '01288776655', null, 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=300&auto=format&fit=crop&q=80', 4.7, 82, true, 'من 11:30 ص حتى 02:30 م', 'من 05:00 م حتى 09:30 م', 'السبت - الخميس', '63421 / أسوان', 'approved', true, 850, 180, 95, 'sherif.bably@aswanmed.com', 'أخصائي جراحة المسالك البولية والتناسلية وتفتيت الحصوات.'),
  ('doc_13', 'د. إيمان عبد العاطي', 'أخصائية العلاج الطبيعي والتأهيل الحركي وإصابات الملاعب', 'physiotherapy', 'علاج طبيعي', 'مركز أسوان للعلاج الطبيعي والتأهيل', 'أسوان، طريق الخزان، عمارة النيل بلازا، الدور الثاني', 'طريق الخزان', '01155443322', '01155443322', null, 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=300&auto=format&fit=crop&q=80', 4.9, 91, true, 'من 09:00 ص حتى 01:00 م', 'من 04:00 م حتى 08:30 م', 'السبت - الخميس', '71120 / أسوان', 'approved', true, 850, 180, 95, 'eman.physical@aswanmed.com', 'أخصائية العلاج الطبيعي والتأهيل الحركي وإصابات الملاعب.'),
  ('doc_14', 'د. عمرو السويفي', 'استشاري الجراحة العامة وجراحة الجهاز الهضمي والأورام', 'surgery', 'جراحة عامة', 'مجمع الرواد الجراحي التخصصي', 'دراو، الشارع العام بجوار البنك الأهلي المصري', 'دراو', '01099887766', '01099887766', '0974801122', 'https://images.unsplash.com/photo-1537368910025-700350fe46c7?w=300&auto=format&fit=crop&q=80', 4.8, 115, true, 'من 10:00 ص حتى 02:00 م', 'من 05:00 م حتى 10:00 م', 'السبت - الخميس', '34902 / أسوان', 'approved', true, 850, 180, 95, 'amr.soweify@aswanmed.com', 'استشاري الجراحة العامة وجراحة الجهاز الهضمي والأورام.'),
  ('doc_15', 'د. ولاء محمود عبد الرحيم', 'استشارية أمراض الباطنة والدم والمناعة', 'internal', 'باطنة', 'عيادة الأمل التخصصية لأمراض الباطنة', 'أسوان، المحمودية، عمارة المحمودية سنتر، الدور الأول', 'المحمودية', '01211009988', '01211009988', null, 'https://images.unsplash.com/photo-1594824813589-3543b5936440?w=300&auto=format&fit=crop&q=80', 4.9, 104, true, 'من 10:30 ص حتى 02:30 م', 'من 05:30 م حتى 10:00 م', 'السبت - الأربعاء', '46890 / أسوان', 'approved', true, 850, 180, 95, 'walaa.internal@aswanmed.com', 'استشارية أمراض الباطنة والدم والمناعة.'),
  -- Pending doctors linked to initial admin_requests
  ('doc_pending_1', 'د. كريم الأدفوي', 'أخصائي باطنة وجهاز هضمي ومناظير', 'internal', 'باطنة', 'عيادة النيل التخصصية', 'كورنيش النيل، أسوان', 'كورنيش النيل', '097-2345678', '01123456789', null, 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80', 0.0, 0, true, 'مغلق صباحاً', 'يومياً 5م - 10م', 'السبت - الخميس', '84920 / نقابة أطباء مصر', 'pending', false, 0, 0, 0, 'karim.edfawi@aswanmed.com', 'باطنة وجهاز هضمي ومناظير.'),
  ('doc_pending_2', 'د. مريم يوسف', 'استشاري طب وجراحة العيون', 'ophthalmology', 'عيون', 'مركز أسوان للعيون', 'ميدان المحطة، أسوان', 'ميدان المحطة', '01123498765', '01123498765', null, 'https://images.unsplash.com/photo-1594824813589-3543b5936440?w=300&auto=format&fit=crop&q=80', 0.0, 0, true, 'مغلق صباحاً', 'السبت - الأربعاء 4م', 'السبت - الأربعاء', '79214 / نقابة أطباء مصر', 'pending', false, 0, 0, 0, 'maryam.youssef@aswanmed.com', 'استشاري طب وجراحة العيون.'),
  ('doc_pending_3', 'د. ياسر منصور', 'أخصائي جراحة العظام والمفاصل', 'orthopedics', 'عظام', 'عيادة السادات للعظام', 'شارع كسر الحجر، أسوان', 'كسر الحجر', '01098765432', '01098765432', null, 'https://images.unsplash.com/photo-1537368910025-700350fe46c7?w=300&auto=format&fit=crop&q=80', 0.0, 0, true, 'مغلق صباحاً', 'الأحد - الخميس 6م', 'الأحد - الخميس', '68512 / نقابة أطباء مصر', 'pending', false, 0, 0, 0, 'yasser.mansour@aswanmed.com', 'أخصائي جراحة العظام والمفاصل.'),
  ('doc_pending_4', 'د. إبراهيم كمال السويفي', 'استشاري جراحة الأوعية الدموية والقدم السكري', 'surgery', 'جراحة عامة', 'مركز الشفاء للأوعية الدموية', 'كوم أمبو، شارع بورسعيد بجوار بنك الإسكندرية', 'كوم أمبو', '01077665544', '01077665544', null, 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=300&auto=format&fit=crop&q=80', 0.0, 0, true, 'مغلق صباحاً', 'السبت - الخميس 4م - 10م', 'السبت - الخميس', '55432 / نقابة أطباء مصر', 'pending', false, 0, 0, 0, 'ibrahim.sw@aswanmed.com', 'استشاري جراحة الأوعية الدموية والقدم السكري.'),
  ('doc_pending_5', 'د. نورهان فهمي خليل', 'أخصائية التغذية العلاجية والسمنة والنحافة', 'internal', 'باطنة', 'مركز لايف ستايل الطبي', 'أسوان، صحاري، عمارة الأطباء أمام الجامعة', 'صحاري', '01244332211', '01244332211', null, 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=300&auto=format&fit=crop&q=80', 0.0, 0, true, 'مغلق صباحاً', 'يومياً 12ظ - 6م', 'السبت - الخميس', '78231 / نقابة أطباء مصر', 'pending', false, 0, 0, 0, 'nourhan.diet@aswanmed.com', 'أخصائية التغذية العلاجية والسمنة والنحافة.')
on conflict (id) do nothing;

insert into public.admin_requests (
  id, doctor_id, doctor_name, specialty, clinic_name, address, phone,
  whatsapp, email, syndicate_license_number, working_hours, type, status, submission_date
) values
  ('req_1', 'doc_pending_1', 'د. كريم الأدفوي', 'باطنة وجهاز هضمي ومناظير', 'عيادة النيل التخصصية', 'كورنيش النيل، أسوان', '097-2345678', '01123456789', 'karim.edfawi@aswanmed.com', '84920 / نقابة أطباء مصر', 'يومياً 5م - 10م', 'new_registration', 'pending', now() - interval '2 hours'),
  ('req_2', 'doc_pending_2', 'د. مريم يوسف', 'استشاري طب وجراحة العيون', 'مركز أسوان للعيون', 'ميدان المحطة، أسوان', '01123498765', '01123498765', 'maryam.youssef@aswanmed.com', '79214 / نقابة أطباء مصر', 'السبت - الأربعاء 4م', 'new_registration', 'pending', now() - interval '5 hours'),
  ('req_3', 'doc_pending_3', 'د. ياسر منصور', 'أخصائي جراحة العظام والمفاصل', 'عيادة السادات للعظام', 'شارع كسر الحجر، أسوان', '01098765432', '01098765432', 'yasser.mansour@aswanmed.com', '68512 / نقابة أطباء مصر', 'الأحد - الخميس 6م', 'new_registration', 'pending', now() - interval '1 day'),
  ('req_4', 'doc_pending_4', 'د. إبراهيم كمال السويفي', 'استشاري جراحة الأوعية الدموية والقدم السكري', 'مركز الشفاء للأوعية الدموية', 'كوم أمبو، شارع بورسعيد بجوار بنك الإسكندرية', '01077665544', '01077665544', 'ibrahim.sw@aswanmed.com', '55432 / نقابة أطباء مصر', 'السبت - الخميس 4م - 10م', 'new_registration', 'pending', now() - interval '2 days'),
  ('req_5', 'doc_pending_5', 'د. نورهان فهمي خليل', 'أخصائية التغذية العلاجية والسمنة والنحافة', 'مركز لايف ستايل الطبي', 'أسوان، صحاري، عمارة الأطباء أمام الجامعة', '01244332211', '01244332211', 'nourhan.diet@aswanmed.com', '78231 / نقابة أطباء مصر', 'يومياً 12ظ - 6م', 'new_registration', 'pending', now() - interval '8 hours')
on conflict (id) do nothing;
