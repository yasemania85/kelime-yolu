-- Remove stale pending friend-match invitations after 30 minutes.
-- Active and completed matches are never affected.
create or replace function public.cleanup_expired_friend_match_invites()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_deleted integer;
begin
  if auth.uid() is null then
    raise exception 'Giriş yapmalısın.';
  end if;

  delete from public.friend_matches
  where status = 'pending'
    and created_at < now() - interval '30 minutes';

  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;

grant execute on function public.cleanup_expired_friend_match_invites() to authenticated;
