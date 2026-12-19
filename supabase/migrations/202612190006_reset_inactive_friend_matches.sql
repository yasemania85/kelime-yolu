-- One-time reset: close all currently pending invitations and active matches.
-- Future cleanup closes pending invites after 2 minutes and active matches
-- when their current round has been untouched for 10 minutes.
update public.friend_matches
set status = 'cancelled', finished_at = now()
where status in ('pending', 'active');

create or replace function public.cleanup_inactive_friend_matches()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_closed integer;
begin
  if auth.uid() is null then
    raise exception 'Giriş yapmalısın.';
  end if;

  update public.friend_matches m
  set status = 'cancelled', finished_at = now()
  where m.status = 'pending'
    and m.created_at <= now() - interval '2 minutes';

  update public.friend_matches m
  set status = 'cancelled', finished_at = now()
  where m.status = 'active'
    and exists (
      select 1
      from public.friend_match_rounds r
      where r.match_id = m.id
        and r.round_no = m.current_round
        and r.started_at <= now() - interval '10 minutes'
        and r.winner_id is null
    );

  get diagnostics v_closed = row_count;
  return v_closed;
end;
$$;

grant execute on function public.cleanup_inactive_friend_matches() to authenticated;
