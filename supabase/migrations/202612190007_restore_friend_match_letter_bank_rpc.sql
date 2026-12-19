-- Restore the missing letter-bank RPC used by the deployed friend-match screen.
create or replace function public.get_friend_match_letter_bank(p_match_id uuid)
returns text[]
language plpgsql
security definer
set search_path = public
as $$
declare
  v_match public.friend_matches;
  v_round public.friend_match_rounds;
  v_letters text[];
begin
  select * into v_match
  from public.friend_matches
  where id = p_match_id;

  if not found or v_match.status <> 'active' then
    raise exception 'Maç aktif değil.';
  end if;

  if not exists (
    select 1
    from public.friend_match_players
    where match_id = p_match_id
      and user_id = auth.uid()
  ) then
    raise exception 'Bu maçta oyuncu değilsin.';
  end if;

  select * into v_round
  from public.friend_match_rounds
  where match_id = p_match_id
    and round_no = v_match.current_round;

  select array_agg(letter order by random())
  into v_letters
  from regexp_split_to_table(v_round.correct_answer, '') as letter
  where letter <> '';

  return coalesce(v_letters, array[]::text[]);
end;
$$;

grant execute on function public.get_friend_match_letter_bank(uuid) to authenticated;
