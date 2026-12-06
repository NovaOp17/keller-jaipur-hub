-- Keller Jaipur Guest Hub. Run once: Supabase > SQL Editor > New query > Run

create table if not exists public.checkins (
  id               uuid primary key default gen_random_uuid(),
  created_at       timestamptz not null default now(),
  reference        text not null check (char_length(reference) <= 12),
  full_name        text not null check (char_length(full_name) between 1 and 80),
  email            text not null check (char_length(email) <= 120),
  phone            text check (char_length(phone) <= 20),
  office           text check (char_length(office) <= 60),
  designation      text check (char_length(designation) <= 60),
  arrival_flight   text check (char_length(arrival_flight) <= 12),
  landing_time     text check (char_length(landing_time) <= 10),
  arrival_date     text check (char_length(arrival_date) <= 20),
  departure_flight text check (char_length(departure_flight) <= 40),
  id_type          text check (char_length(id_type) <= 40),
  room             text check (char_length(room) <= 30),
  diet             text check (char_length(diet) <= 30),
  special_requests text check (char_length(special_requests) <= 300),
  emergency_name   text check (char_length(emergency_name) <= 80),
  emergency_phone  text check (char_length(emergency_phone) <= 20)
);

create table if not exists public.activities (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  full_name  text not null check (char_length(full_name) between 1 and 80),
  email      text not null check (char_length(email) <= 120),
  choices    text[] not null check (cardinality(choices) between 1 and 8)
);

create table if not exists public.feedback (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  rating     int not null check (rating between 1 and 5),
  best       text check (char_length(best) <= 500),
  improve    text check (char_length(improve) <= 500)
);

-- Organiser allow-list. Nobody can read this table directly.
create table if not exists public.admins (email text primary key);
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from public.admins where lower(email) = lower(auth.jwt() ->> 'email'))
$$;

alter table public.checkins   enable row level security;
alter table public.activities enable row level security;
alter table public.feedback   enable row level security;

-- Guests (anon): can ONLY insert. They cannot read, edit or delete anything.
create policy "guest insert" on public.checkins   for insert to anon with check (true);
create policy "guest insert" on public.activities for insert to anon with check (true);
create policy "guest insert" on public.feedback   for insert to anon with check (true);

-- Organisers (signed in AND listed in admins): can read and delete.
create policy "admin read"   on public.checkins   for select to authenticated using (public.is_admin());
create policy "admin read"   on public.activities for select to authenticated using (public.is_admin());
create policy "admin read"   on public.feedback   for select to authenticated using (public.is_admin());
create policy "admin delete" on public.checkins   for delete to authenticated using (public.is_admin());
create policy "admin delete" on public.activities for delete to authenticated using (public.is_admin());
create policy "admin delete" on public.feedback   for delete to authenticated using (public.is_admin());

-- AFTER creating your organiser user in Authentication > Users, add their email:
-- insert into public.admins (email) values ('organiser@yourcompany.com');

-- Data API access (needed on Supabase projects created after 30 May 2026)
grant insert         on public.checkins, public.activities, public.feedback to anon;
grant select, delete on public.checkins, public.activities, public.feedback to authenticated;
grant execute on function public.is_admin() to authenticated;
