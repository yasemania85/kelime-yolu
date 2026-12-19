-- Friend-match leaderboard. A completed result is inserted once per match,
-- so this trigger awards the winner's match score plus a 20-point win bonus exactly once.
create table if not exists public.friend_match_leaderboard (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  player_name text not null,
  matches_played integer not null default 0,
  wins integer not null default 0,
  match_points integer not null default 0,
  bonus_points integer not null default 0,
  total_points integer not null default 0,
  updated_at timestamptz not null default now()
);

alter table public.friend_match_leaderboard enable row level security;

drop policy if exists "Authenticated players can view friend leaderboard" on public.friend_match_leaderboard;
create policy "Authenticated players can view friend leaderboard"
on public.friend_match_leaderboard for select to authenticated
using (true);

create or replace function public.update_friend_match_leaderboard()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_one_points integer := 0;
  v_one_bonus integer := 0;
  v_one_wins integer := 0;
  v_two_points integer := 0;
  v_two_bonus integer := 0;
  v_two_wins integer := 0;
begin
  if new.winner_id = new.player_one_id then
    v_one_points := new.player_one_score;
    v_one_bonus := 20;
    v_one_wins := 1;
  elsif new.winner_id = new.player_two_id then
    v_two_points := new.player_two_score;
    v_two_bonus := 20;
    v_two_wins := 1;
  end if;

  insert into public.friend_match_leaderboard (
    user_id, player_name, matches_played, wins,
    match_points, bonus_points, total_points, updated_at
  ) values (
    new.player_one_id, new.player_one_name, 1, v_one_wins,
    v_one_points, v_one_bonus, v_one_points + v_one_bonus, now()
  )
  on conflict (user_id) do update set
    player_name = excluded.player_name,
    matches_played = public.friend_match_leaderboard.matches_played + 1,
    wins = public.friend_match_leaderboard.wins + excluded.wins,
    match_points = public.friend_match_leaderboard.match_points + excluded.match_points,
    bonus_points = public.friend_match_leaderboard.bonus_points + excluded.bonus_points,
    total_points = public.friend_match_leaderboard.total_points + excluded.total_points,
    updated_at = now();

  insert into public.friend_match_leaderboard (
    user_id, player_name, matches_played, wins,
    match_points, bonus_points, total_points, updated_at
  ) values (
    new.player_two_id, new.player_two_name, 1, v_two_wins,
    v_two_points, v_two_bonus, v_two_points + v_two_bonus, now()
  )
  on conflict (user_id) do update set
    player_name = excluded.player_name,
    matches_played = public.friend_match_leaderboard.matches_played + 1,
    wins = public.friend_match_leaderboard.wins + excluded.wins,
    match_points = public.friend_match_leaderboard.match_points + excluded.match_points,
    bonus_points = public.friend_match_leaderboard.bonus_points + excluded.bonus_points,
    total_points = public.friend_match_leaderboard.total_points + excluded.total_points,
    updated_at = now();

  return new;
end;
$$;

drop trigger if exists friend_match_result_leaderboard on public.friend_match_results;
create trigger friend_match_result_leaderboard
after insert on public.friend_match_results
for each row execute function public.update_friend_match_leaderboard();

grant select on public.friend_match_leaderboard to authenticated;
