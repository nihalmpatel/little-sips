-- Add profile details needed for sex-specific growth references.
alter table public.profiles
  add column if not exists chart_sex text
    check (chart_sex in ('female', 'male')),
  add column if not exists gestation_weeks smallint
    check (gestation_weeks between 22 and 44);
