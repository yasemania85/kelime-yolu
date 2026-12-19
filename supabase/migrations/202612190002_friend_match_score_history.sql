-- Persist a final, immutable score snapshot for every completed friend match.
create table if not exists public.friend_match_results (
  match_id uuid primary key references public.friend_matches(id) on delete cascade,
  player_one_id uuid not null references public.profiles(id),
  player_one_name text not null,
  player_one_score integer not null,
  player_two_id uuid not null references public.profiles(id),
  player_two_name text not null,
  player_two_score integer not null,
  winner_id uuid references public.profiles(id),
  is_draw boolean not null default false,
  completed_at timestamptz not null default now()
);

alter table public.friend_match_results enable row level security;
drop policy if exists "Match participants can view saved results" on public.friend_match_results;
create policy "Match participants can view saved results"
on public.friend_match_results for select to authenticated
using (public.is_friend_match_participant(match_id));

create or replace function public.advance_friend_match(p_match_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_match public.friend_matches;
  v_round public.friend_match_rounds;
  v_question text;
  v_players jsonb;
  v_p1 record;
  v_p2 record;
  v_winner uuid;
  v_draw boolean;
begin
  select * into v_match from public.friend_matches
  where id = p_match_id for update;
  if not found or v_match.status <> 'active' then raise exception 'Maç aktif değil.'; end if;
  if not exists (select 1 from public.friend_match_players where match_id = p_match_id and user_id = auth.uid()) then
    raise exception 'Bu maçta oyuncu değilsin.';
  end if;

  select * into v_round from public.friend_match_rounds
  where match_id = p_match_id and round_no = v_match.current_round
  for update;

  if v_round.winner_id is null and now() < v_round.started_at + interval '30 seconds' then
    return jsonb_build_object('result', 'wait');
  end if;

  if v_match.current_round >= v_match.total_rounds then
    update public.friend_matches set status = 'completed', finished_at = now()
    where id = p_match_id;

    select p.user_id, pr.display_name, p.score
      into v_p1
    from public.friend_match_players p
    join public.profiles pr on pr.id = p.user_id
    where p.match_id = p_match_id
    order by p.joined_at, p.user_id
    limit 1;

    select p.user_id, pr.display_name, p.score
      into v_p2
    from public.friend_match_players p
    join public.profiles pr on pr.id = p.user_id
    where p.match_id = p_match_id and p.user_id <> v_p1.user_id
    order by p.joined_at, p.user_id
    limit 1;

    v_draw := v_p1.score = v_p2.score;
    v_winner := case when v_draw then null
      when v_p1.score > v_p2.score then v_p1.user_id else v_p2.user_id end;

    insert into public.friend_match_results(
      match_id, player_one_id, player_one_name, player_one_score,
      player_two_id, player_two_name, player_two_score, winner_id, is_draw
    ) values (
      p_match_id, v_p1.user_id, v_p1.display_name, v_p1.score,
      v_p2.user_id, v_p2.display_name, v_p2.score, v_winner, v_draw
    )
    on conflict (match_id) do nothing;

    return jsonb_build_object('result', 'completed', 'winner_id', v_winner, 'is_draw', v_draw,
      'player_one_score', v_p1.score, 'player_two_score', v_p2.score);
  end if;

  update public.friend_matches
  set current_round = current_round + 1
  where id = p_match_id;

  update public.friend_match_rounds
  set started_at = now()
  where match_id = p_match_id and round_no = v_match.current_round + 1;

  select question_text into v_question from public.friend_match_rounds
  where match_id = p_match_id and round_no = v_match.current_round + 1;

  return jsonb_build_object(
    'result', 'next',
    'current_round', v_match.current_round + 1,
    'total_rounds', v_match.total_rounds,
    'question', v_question,
    'round_started_at', now()
  );
end;
$$;

grant execute on function public.advance_friend_match(uuid) to authenticated;
