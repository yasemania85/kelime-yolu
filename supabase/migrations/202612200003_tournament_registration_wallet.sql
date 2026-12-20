-- Tournament registration wallet and prize pool.
-- Apply this migration in the Supabase SQL Editor before enabling the app button.

create table if not exists public.tournaments (
  id uuid primary key default gen_random_uuid(),
  title text not null default 'Kelime Yolu Turnuvası',
  status text not null default 'registration'
    check (status in ('registration', 'in_progress', 'completed')),
  registration_started_at timestamptz not null default now(),
  registration_ends_at timestamptz not null default (now() + interval '24 hours'),
  entry_fee integer not null default 25 check (entry_fee = 25),
  prize_pool integer not null default 0 check (prize_pool >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.tournament_wallets (
  user_id uuid primary key references auth.users(id) on delete cascade,
  balance integer not null default 0 check (balance >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.tournament_entries (
  id uuid primary key default gen_random_uuid(),
  tournament_id uuid not null references public.tournaments(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  paid_stars integer not null default 25 check (paid_stars = 25),
  joined_at timestamptz not null default now(),
  unique (tournament_id, user_id)
);

alter table public.tournaments enable row level security;
alter table public.tournament_wallets enable row level security;
alter table public.tournament_entries enable row level security;

drop policy if exists "Authenticated users can view tournaments" on public.tournaments;
create policy "Authenticated users can view tournaments"
on public.tournaments for select to authenticated using (true);

drop policy if exists "Players can view their tournament wallet" on public.tournament_wallets;
create policy "Players can view their tournament wallet"
on public.tournament_wallets for select to authenticated using (auth.uid() = user_id);

drop policy if exists "Authenticated users can view tournament entries" on public.tournament_entries;
create policy "Authenticated users can view tournament entries"
on public.tournament_entries for select to authenticated using (true);

create or replace function public.tournament_overview(p_local_balance integer default 0)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_tournament public.tournaments%rowtype;
  v_user uuid := auth.uid();
  v_balance integer := 0;
  v_joined boolean := false;
  v_count integer := 0;
begin
  if v_user is null then raise exception 'Turnuvaya katılmak için giriş yapmalısın.'; end if;
  select * into v_tournament
  from public.tournaments
  where status = 'registration'
  order by created_at desc limit 1;

  if not found then
    select * into v_tournament
    from public.tournaments
    where status = 'in_progress'
    order by created_at desc limit 1;
  end if;

  if not found then
    return jsonb_build_object('active', false, 'balance', 0, 'joined', false, 'participants', 0, 'prize_pool', 0);
  end if;

  select balance into v_balance from public.tournament_wallets where user_id = v_user;
  select exists(select 1 from public.tournament_entries where tournament_id = v_tournament.id and user_id = v_user) into v_joined;
  select count(*) into v_count from public.tournament_entries where tournament_id = v_tournament.id;

  return jsonb_build_object(
    'active', true,
    'tournament_id', v_tournament.id,
    'status', case when now() >= v_tournament.registration_ends_at and v_tournament.status = 'registration' then 'registration_closed' else v_tournament.status end,
    'registration_ends_at', v_tournament.registration_ends_at,
    'entry_fee', v_tournament.entry_fee,
    'balance', coalesce(v_balance, 0),
    'joined', v_joined,
    'participants', v_count,
    'prize_pool', v_tournament.prize_pool
  );
end;
$$;

create or replace function public.join_tournament(p_local_balance integer default 0)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
  v_tournament public.tournaments%rowtype;
  v_balance integer;
begin
  if v_user is null then raise exception 'Turnuvaya katılmak için giriş yapmalısın.'; end if;
  if p_local_balance < 0 or p_local_balance > 1000000 then raise exception 'Yıldız bakiyesi geçersiz.'; end if;

  select * into v_tournament
  from public.tournaments
  where status = 'registration' and now() < registration_ends_at
  order by created_at desc
  limit 1
  for update;

  if not found then raise exception 'Başvuru süresi sona ermiş veya aktif turnuva bulunmuyor.'; end if;

  if exists (
    select 1 from public.tournament_entries
    where tournament_id = v_tournament.id and user_id = v_user
  ) then raise exception 'Bu turnuvaya zaten katıldın.'; end if;

  insert into public.tournament_wallets(user_id, balance)
  values (v_user, p_local_balance)
  on conflict (user_id) do nothing;

  select balance into v_balance
  from public.tournament_wallets
  where user_id = v_user
  for update;

  if v_balance < v_tournament.entry_fee then
    raise exception 'Katılım için 25 yıldız gerekiyor. Sunucu bakiyen: %', v_balance;
  end if;

  update public.tournament_wallets
  set balance = balance - v_tournament.entry_fee, updated_at = now()
  where user_id = v_user
  returning balance into v_balance;

  insert into public.tournament_entries(tournament_id, user_id, paid_stars)
  values (v_tournament.id, v_user, v_tournament.entry_fee);

  update public.tournaments
  set prize_pool = prize_pool + v_tournament.entry_fee
  where id = v_tournament.id;

  return jsonb_build_object(
    'success', true,
    'balance', v_balance,
    'prize_pool', v_tournament.prize_pool + v_tournament.entry_fee
  );
end;
$$;

revoke all on function public.tournament_overview(integer) from public;
revoke all on function public.join_tournament(integer) from public;
grant execute on function public.tournament_overview(integer) to authenticated;
grant execute on function public.join_tournament(integer) to authenticated;

insert into public.tournaments(title, status, registration_started_at, registration_ends_at, entry_fee)
select 'Kelime Yolu Turnuvası', 'registration', now(), now() + interval '24 hours', 25
where not exists (
  select 1 from public.tournaments where status in ('registration', 'in_progress')
);
