-- Return the scrambled answer letters together with the match state.
-- This avoids a second RPC dependency for the letter-circle UI.
create or replace function public.get_friend_match_state(p_match_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_match public.friend_matches;
  v_round public.friend_match_rounds;
  v_players jsonb;
  v_letters text[];
begin
  select * into v_match from public.friend_matches where id = p_match_id;
  if not found then raise exception 'Maç bulunamadı.'; end if;
  if not exists (
    select 1 from public.friend_match_players
    where match_id = p_match_id and user_id = auth.uid()
  ) then raise exception 'Bu maçta oyuncu değilsin.'; end if;

  select * into v_round from public.friend_match_rounds
  where match_id = p_match_id and round_no = v_match.current_round;

  select coalesce(jsonb_agg(jsonb_build_object(
    'user_id', p.user_id, 'display_name', pr.display_name, 'score', p.score,
    'hint_stars', p.hint_stars
  )), '[]'::jsonb) into v_players
  from public.friend_match_players p
  join public.profiles pr on pr.id = p.user_id
  where p.match_id = p_match_id;

  if v_match.status = 'active' and v_round.correct_answer is not null then
    select array_agg(letter order by random()) into v_letters
    from regexp_split_to_table(v_round.correct_answer, '') as letter
    where letter <> '';
  end if;

  return jsonb_build_object(
    'status', v_match.status,
    'current_round', v_match.current_round,
    'total_rounds', v_match.total_rounds,
    'question', v_round.question_text,
    'answer_length', char_length(v_round.correct_answer),
    'letter_bank', coalesce(to_jsonb(v_letters), '[]'::jsonb),
    'round_started_at', v_round.started_at,
    'winner_id', v_round.winner_id,
    'players', v_players
  );
end;
$$;

grant execute on function public.get_friend_match_state(uuid) to authenticated;
