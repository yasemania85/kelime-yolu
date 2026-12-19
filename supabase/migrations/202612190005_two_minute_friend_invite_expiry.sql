-- Pending friend-match invitations expire exactly two minutes after creation.
create or replace function public.cleanup_expired_friend_match_invites()
returns integer language plpgsql security definer set search_path = public as $$
declare v_deleted integer;
begin
  if auth.uid() is null then raise exception 'Giriş yapmalısın.'; end if;
  delete from public.friend_matches
  where status = 'pending' and created_at <= now() - interval '2 minutes';
  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;

create or replace function public.accept_friend_match(p_match_id uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_match public.friend_matches; v_question text;
begin
  select * into v_match from public.friend_matches where id = p_match_id for update;
  if not found then raise exception 'Maç davetinin süresi dolmuş veya maç bulunamıyor.'; end if;
  if auth.uid() = v_match.created_by then raise exception 'Maç davetini yalnızca davet edilen arkadaşın kabul edebilir.'; end if;
  if not exists (select 1 from public.friend_match_players where match_id = p_match_id and user_id = auth.uid()) then
    raise exception 'Bu maça katılma yetkin yok.';
  end if;
  if v_match.status <> 'pending' then raise exception 'Bu maç daveti artık beklemede değil.'; end if;
  if v_match.created_at <= now() - interval '2 minutes' then
    delete from public.friend_matches where id = p_match_id;
    raise exception 'Davetin 2 dakikalık süresi dolmuş.';
  end if;
  if not exists (
    select 1 from public.friend_requests
    where status = 'accepted'
      and ((sender_id = v_match.created_by and receiver_id = auth.uid())
        or (sender_id = auth.uid() and receiver_id = v_match.created_by))
  ) then raise exception 'Maçı oluşturan oyuncu arkadaş listende değil.'; end if;

  update public.friend_matches set status = 'active', started_at = now() where id = p_match_id;
  update public.friend_match_rounds set started_at = now() where match_id = p_match_id and round_no = 1;
  select question_text into v_question from public.friend_match_rounds where match_id = p_match_id and round_no = 1;
  return jsonb_build_object('status','active','current_round',1,'total_rounds',v_match.total_rounds,
    'question',v_question,'round_started_at',now());
end;
$$;

grant execute on function public.cleanup_expired_friend_match_invites() to authenticated;
grant execute on function public.accept_friend_match(uuid) to authenticated;
