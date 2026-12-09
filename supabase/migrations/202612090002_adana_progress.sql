-- Adana chapter cloud progress, scoped to the authenticated player.
-- Apply this migration in Supabase SQL Editor before deploying the matching app build.

create table if not exists public.adana_progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  completed_level smallint not null default 0
    check (completed_level between 0 and 20),
  updated_at timestamptz not null default now()
);

alter table public.adana_progress enable row level security;

do $policy$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'adana_progress'
      and policyname = 'Players can read their own Adana progress'
  ) then
    create policy "Players can read their own Adana progress"
  on public.adana_progress
  for select
  to authenticated
      on public.adana_progress
      for select
      to authenticated
      using (auth.uid() = user_id);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'adana_progress'
      and policyname = 'Players can create their own Adana progress'
  ) then
    create policy "Players can create their own Adana progress"
  on public.adana_progress
  for insert
  to authenticated
      on public.adana_progress
      for insert
      to authenticated
      with check (auth.uid() = user_id);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'adana_progress'
      and policyname = 'Players can update their own Adana progress'
  ) then
    create policy "Players can update their own Adana progress"
  on public.adana_progress
  for update
  to authenticated
  using (auth.uid() = user_id)
      on public.adana_progress
      for update
      to authenticated
      using (auth.uid() = user_id)
      with check (auth.uid() = user_id);
  end if;
end
$policy$;

grant select, insert, update on public.adana_progress to authenticated;
