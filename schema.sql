-- Little Sips: database setup
-- Paste this whole file into Supabase → SQL Editor → New query, then click Run.

-- Baby profile: one row per account
create table if not exists public.profiles (
  user_id    uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  name       text not null default 'Baby',
  birth      date not null,
  birth_kg   numeric(6,3),
  chart_sex  text check (chart_sex in ('female','male')),
  gestation_weeks smallint check (gestation_weeks between 22 and 44),
  bottle_window_target_ml integer check (bottle_window_target_ml between 1 and 2000),
  bottle_window_hours numeric(4,1) check (bottle_window_hours between 0.5 and 24 and bottle_window_hours * 2 = round(bottle_window_hours * 2)),
  vol_unit   text not null default 'ml' check (vol_unit in ('ml','oz')),
  wt_unit    text not null default 'kg' check (wt_unit in ('kg','lb')),
  check ((bottle_window_target_ml is null) = (bottle_window_hours is null)),
  updated_at timestamptz not null default now()
);

-- Feeds: bottles and nursing sessions
create table if not exists public.feeds (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  fed_at      timestamptz not null,
  type        text not null check (type in ('bottle','nurse')),
  ml          integer check (ml is null or (ml >= 0 and ml <= 1000)),
  side        text check (side is null or side in ('L','R','B')),
  minutes     integer check (minutes is null or (minutes >= 0 and minutes <= 240)),
  wanted_more boolean not null default false,
  note        text check (note is null or char_length(note) <= 500),
  created_at  timestamptz not null default now()
);
create index if not exists feeds_user_time on public.feeds (user_id, fed_at desc);

-- Weigh-ins: one per day per account
create table if not exists public.weights (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  weighed_on date not null,
  kg         numeric(6,3) not null check (kg > 0 and kg < 50),
  created_at timestamptz not null default now(),
  unique (user_id, weighed_on)
);

-- Row-level security: each signed-in person can only see and change their own rows
alter table public.profiles enable row level security;
alter table public.feeds    enable row level security;
alter table public.weights  enable row level security;

drop policy if exists "Own profile" on public.profiles;
create policy "Own profile" on public.profiles
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Own feeds" on public.feeds;
create policy "Own feeds" on public.feeds
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Own weights" on public.weights;
create policy "Own weights" on public.weights
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Let signed-in users reach these tables through the API (RLS still applies).
grant select, insert, update, delete on public.profiles, public.feeds, public.weights to authenticated;
revoke all on public.profiles, public.feeds, public.weights from anon;
