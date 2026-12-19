-- Extend each friend-match question to three minutes (180 seconds).
create or replace function public.submit_friend_match_answer(
  p_match_id uuid,
  p_answer text
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_match public.friend_matches;
  v_round public.friend_match_rounds;
  v_correct boolean;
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

  if v_round.winner_id is not null then
    return jsonb_build_object('result', 'already_answered', 'winner_id', v_round.winner_id);
  end if;
  if now() > v_round.started_at + interval '180 seconds' then
    return jsonb_build_object('result', 'time_expired');
  end if;

  v_correct := upper(trim(coalesce(p_answer, ''))) = v_round.correct_answer;
  if not v_correct then
    return jsonb_build_object('result', 'wrong');
  end if;

  update public.friend_match_rounds
  set winner_id = auth.uid(), answered_at = now()
  where match_id = p_match_id and round_no = v_match.current_round;

  update public.friend_match_players
  set score = score + 1
  where match_id = p_match_id and user_id = auth.uid();

  return jsonb_build_object('result', 'correct', 'winner_id', auth.uid());
end;
$$;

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

  if v_round.winner_id is null and now() < v_round.started_at + interval '180 seconds' then
    return jsonb_build_object('result', 'wait');
  end if;

  if v_match.current_round >= v_match.total_rounds then
    update public.friend_matches set status = 'completed', finished_at = now()
    where id = p_match_id;
    return jsonb_build_object('result', 'completed');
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


grant execute on function public.submit_friend_match_answer(uuid, text) to authenticated;
grant execute on function public.advance_friend_match(uuid) to authenticated;
