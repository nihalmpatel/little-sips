-- Add an optional clinician-entered rolling bottle-intake tracking goal.
alter table public.profiles
  add column if not exists bottle_window_target_ml integer
    check (bottle_window_target_ml between 1 and 2000),
  add column if not exists bottle_window_hours numeric(4,1)
    check (bottle_window_hours between 0.5 and 24 and bottle_window_hours * 2 = round(bottle_window_hours * 2));

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'profiles_bottle_window_goal_pair'
      and conrelid = 'public.profiles'::regclass
  ) then
    alter table public.profiles
      add constraint profiles_bottle_window_goal_pair
      check ((bottle_window_target_ml is null) = (bottle_window_hours is null));
  end if;
end
$$;
