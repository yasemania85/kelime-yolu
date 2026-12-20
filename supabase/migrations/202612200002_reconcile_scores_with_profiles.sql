-- Reconcile historical game scores with the canonical registered nickname in public.profiles.
-- Keep the highest score for each registered nickname, then attach that row to profiles.id.
delete from public.leaderboard as older
using public.profiles as p, public.leaderboard as newer
where lower(trim(older.player_name)) = lower(trim(p.display_name))
  and lower(trim(newer.player_name)) = lower(trim(p.display_name))
  and (
    older.score < newer.score
    or (older.score = newer.score and older.ctid < newer.ctid)
  );

update public.leaderboard as l
set user_id = p.id,
    player_name = p.display_name
from public.profiles as p
where lower(trim(l.player_name)) = lower(trim(p.display_name))
  and (l.user_id is null or l.user_id = p.id);

-- Ensure one score row per registered account.
create unique index if not exists leaderboard_user_id_uidx
  on public.leaderboard(user_id);

