-- Friend match bonus words and hint stars.
alter table public.friend_match_players
  add column if not exists hint_stars integer not null default 0,
  add column if not exists bonus_words text[] not null default '{}';

create or replace function public.award_friend_match_bonus(
  p_match_id uuid,
  p_word text
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_match public.friend_matches;
  v_round public.friend_match_rounds;
  v_word text := upper(trim(p_word));
  v_source text;
  v_char text;
  v_remaining text[];
  v_player public.friend_match_players;
begin
  select * into v_match from public.friend_matches
  where id = p_match_id and status = 'active' for update;
  if not found then raise exception 'Maç aktif değil.'; end if;

  select * into v_player from public.friend_match_players
  where match_id = p_match_id and user_id = auth.uid() for update;
  if not found then raise exception 'Bu maçta oyuncu değilsin.'; end if;

  select * into v_round from public.friend_match_rounds
  where match_id = p_match_id and round_no = v_match.current_round;

  if char_length(v_word) < 3 then
    return jsonb_build_object('result','invalid','hint_stars',v_player.hint_stars);
  end if;
  if v_word = v_round.correct_answer or v_word = any(v_player.bonus_words) then
    return jsonb_build_object('result','duplicate','hint_stars',v_player.hint_stars);
  end if;

  select array_agg(ch) into v_remaining
  from regexp_split_to_table(v_round.correct_answer, '') ch
  where ch <> '';
  foreach v_char in array regexp_split_to_array(v_word, '')
  loop
    if v_char = '' then continue; end if;
    if array_position(v_remaining, v_char) is null then
      return jsonb_build_object('result','invalid','hint_stars',v_player.hint_stars);
    end if;
    v_remaining := array_remove(v_remaining, v_char);
  end loop;

  update public.friend_match_players
  set hint_stars = hint_stars + 1,
      bonus_words = array_append(bonus_words, v_word)
  where match_id = p_match_id and user_id = auth.uid()
  returning * into v_player;

  return jsonb_build_object('result','bonus','hint_stars',v_player.hint_stars);
end;
$$;

create or replace function public.use_friend_match_hint(
  p_match_id uuid,
  p_position integer
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_match public.friend_matches;
  v_round public.friend_match_rounds;
  v_player public.friend_match_players;
  v_letter text;
begin
  select * into v_match from public.friend_matches
  where id = p_match_id and status = 'active' for update;
  if not found then raise exception 'Maç aktif değil.'; end if;

  select * into v_player from public.friend_match_players
  where match_id = p_match_id and user_id = auth.uid() for update;
  if not found then raise exception 'Bu maçta oyuncu değilsin.'; end if;
  if v_player.hint_stars < 1 then
    return jsonb_build_object('result','no_stars','hint_stars',v_player.hint_stars);
  end if;

  select * into v_round from public.friend_match_rounds
  where match_id = p_match_id and round_no = v_match.current_round;
  if p_position < 0 or p_position >= char_length(v_round.correct_answer) then
    return jsonb_build_object('result','invalid_position','hint_stars',v_player.hint_stars);
  end if;

  v_letter := substr(v_round.correct_answer, p_position + 1, 1);
  update public.friend_match_players
  set hint_stars = hint_stars - 1
  where match_id = p_match_id and user_id = auth.uid()
  returning * into v_player;

  return jsonb_build_object('result','hint','letter',v_letter,'hint_stars',v_player.hint_stars);
end;
$$;

grant execute on function public.award_friend_match_bonus(uuid, text) to authenticated;
grant execute on function public.use_friend_match_hint(uuid, integer) to authenticated;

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

  return jsonb_build_object(
    'status', v_match.status,
    'current_round', v_match.current_round,
    'total_rounds', v_match.total_rounds,
    'question', v_round.question_text,
    'answer_length', char_length(v_round.correct_answer),
    'round_started_at', v_round.started_at,
    'winner_id', v_round.winner_id,
    'players', v_players
  );
end;
$$;

grant execute on function public.get_friend_match_state(uuid) to authenticated;
