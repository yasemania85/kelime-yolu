-- Keep one current game-score row per registered account.
-- Existing rows are linked through the username saved in Supabase Auth metadata.
alter table public.leaderboard
  add column if not exists user_id uuid references auth.users(id) on delete cascade;

update public.leaderboard as l
set user_id = u.id
from auth.users as u
where l.user_id is null
  and lower(l.player_name) = lower(coalesce(u.raw_user_meta_data ->> 'username', ''));

-- If historical duplicate rows exist for one account, retain its highest score.
delete from public.leaderboard as older
using public.leaderboard as newer
where older.user_id is not null
  and older.user_id = newer.user_id
  and (
    older.score < newer.score
    or (older.score = newer.score and older.ctid < newer.ctid)
  );

create unique index if not exists leaderboard_user_id_uidx
  on public.leaderboard(user_id)
  where user_id is not null;

alter table public.leaderboard enable row level security;

drop policy if exists "Authenticated players can view game leaderboard" on public.leaderboard;
create policy "Authenticated players can view game leaderboard"
  on public.leaderboard for select to authenticated
  using (true);

drop policy if exists "Players can insert their own game score" on public.leaderboard;
create policy "Players can insert their own game score"
  on public.leaderboard for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists "Players can update their own game score" on public.leaderboard;
create policy "Players can update their own game score"
  on public.leaderboard for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

grant select, insert, update on public.leaderboard to authenticated;
