-- Friend-versus-friend real-time matches for Kelime Yolu.
-- Apply after the matching Flutter client is deployed.
create extension if not exists pgcrypto;

create table if not exists public.friend_matches (
  id uuid primary key default gen_random_uuid(),
  section_index integer not null check (section_index >= 0),
  status text not null default 'pending'
    check (status in ('pending', 'active', 'completed', 'cancelled')),
  current_round integer not null default 1 check (current_round >= 1),
  total_rounds integer not null check (total_rounds between 1 and 50),
  created_by uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  started_at timestamptz,
  finished_at timestamptz
);

create table if not exists public.friend_match_players (
  match_id uuid not null references public.friend_matches(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  score integer not null default 0 check (score >= 0),
  joined_at timestamptz not null default now(),
  primary key (match_id, user_id)
);

create table if not exists public.friend_match_rounds (
  match_id uuid not null references public.friend_matches(id) on delete cascade,
  round_no integer not null check (round_no >= 1),
  question_text text not null,
  correct_answer text not null,
  started_at timestamptz not null default now(),
  winner_id uuid references public.profiles(id) on delete set null,
  answered_at timestamptz,
  primary key (match_id, round_no)
);

create index if not exists friend_matches_created_by_idx
  on public.friend_matches (created_by, created_at desc);
create index if not exists friend_match_players_user_idx
  on public.friend_match_players (user_id, match_id);

alter table public.friend_matches enable row level security;
alter table public.friend_match_players enable row level security;
alter table public.friend_match_rounds enable row level security;

create or replace function public.is_friend_match_participant(p_match_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $fn$
  select exists (
    select 1 from public.friend_match_players
    where match_id = p_match_id and user_id = auth.uid()
  );
$fn$;


drop policy if exists "Match participants can view matches" on public.friend_matches;
create policy "Match participants can view matches"
on public.friend_matches for select to authenticated
using (public.is_friend_match_participant(id));

drop policy if exists "Players can view their match participants" on public.friend_match_players;
create policy "Players can view their match participants"
on public.friend_match_players for select to authenticated
using (public.is_friend_match_participant(match_id));

-- Round answers are deliberately not directly readable by clients.
-- Clients receive only the question text through the RPC below.

create or replace function public.create_friend_match(
  p_friend_id uuid,
  p_section_index integer,
  p_questions jsonb
) returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_match_id uuid;
  v_total integer;
  v_item jsonb;
begin
  if auth.uid() is null then raise exception 'Giriş yapmalısın.'; end if;
  if p_friend_id = auth.uid() then raise exception 'Kendine davet gönderemezsin.'; end if;
  if p_section_index < 0 then raise exception 'Geçersiz bölüm.'; end if;
  if jsonb_typeof(p_questions) <> 'array' then raise exception 'Sorular geçersiz.'; end if;
  v_total := jsonb_array_length(p_questions);
  if v_total < 1 or v_total > 50 then raise exception 'Soru sayısı geçersiz.'; end if;

  if not exists (
    select 1 from public.friend_requests
    where status = 'accepted'
      and ((sender_id = auth.uid() and receiver_id = p_friend_id)
        or (sender_id = p_friend_id and receiver_id = auth.uid()))
  ) then raise exception 'Bu oyuncu arkadaş listende değil.'; end if;

  insert into public.friend_matches(section_index, total_rounds, created_by)
  values (p_section_index, v_total, auth.uid())
  returning id into v_match_id;

  insert into public.friend_match_players(match_id, user_id)
  values (v_match_id, auth.uid()), (v_match_id, p_friend_id);

  for v_item in select value from jsonb_array_elements(p_questions)
  loop
    if coalesce(trim(v_item->>'question'), '') = ''
      or coalesce(trim(v_item->>'answer'), '') = '' then
      raise exception 'Soru veya cevap boş olamaz.';
    end if;
    insert into public.friend_match_rounds(match_id, round_no, question_text, correct_answer)
    values (
      v_match_id,
      (select count(*) + 1 from public.friend_match_rounds where match_id = v_match_id),
      trim(v_item->>'question'),
      upper(trim(v_item->>'answer'))
    );
  end loop;

  return v_match_id;
end;
$$;

create or replace function public.accept_friend_match(p_match_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_match public.friend_matches;
  v_question text;
begin
  select * into v_match from public.friend_matches
  where id = p_match_id for update;
  if not found then raise exception 'Maç bulunamadı.'; end if;
  if auth.uid() = v_match.created_by then
    raise exception 'Maç davetini yalnızca davet edilen arkadaşın kabul edebilir.';
  end if;
  if not exists (select 1 from public.friend_match_players where match_id = p_match_id and user_id = auth.uid()) then
    raise exception 'Bu maça katılma yetkin yok.';
  end if;
  if not exists (
    select 1 from public.friend_requests
    where status = 'accepted'
      and ((sender_id = v_match.created_by and receiver_id = auth.uid())
        or (sender_id = auth.uid() and receiver_id = v_match.created_by))
  ) then raise exception 'Maçı oluşturan oyuncu arkadaş listende değil.'; end if;
  if v_match.status <> 'pending' then
    raise exception 'Bu maç daveti artık beklemede değil.';
  end if;

  update public.friend_matches
  set status = 'active', started_at = now()
  where id = p_match_id;
  update public.friend_match_rounds
  set started_at = now()
  where match_id = p_match_id and round_no = 1;

  select question_text into v_question from public.friend_match_rounds
  where match_id = p_match_id and round_no = 1;
  return jsonb_build_object(
    'status', 'active',
    'current_round', 1,
    'total_rounds', v_match.total_rounds,
    'question', v_question,
    'round_started_at', now()
  );
end;
$$;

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
  if now() > v_round.started_at + interval '30 seconds' then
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

  if v_round.winner_id is null and now() < v_round.started_at + interval '30 seconds' then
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
  if not exists (select 1 from public.friend_match_players where match_id = p_match_id and user_id = auth.uid()) then
    raise exception 'Bu maçta oyuncu değilsin.';
  end if;
  select * into v_round from public.friend_match_rounds
  where match_id = p_match_id and round_no = v_match.current_round;
  select coalesce(jsonb_agg(jsonb_build_object(
    'user_id', p.user_id, 'display_name', pr.display_name, 'score', p.score
  )), '[]'::jsonb) into v_players
  from public.friend_match_players p
  join public.profiles pr on pr.id = p.user_id
  where p.match_id = p_match_id;

  return jsonb_build_object(
    'status', v_match.status,
    'current_round', v_match.current_round,
    'total_rounds', v_match.total_rounds,
    'question', v_round.question_text,
    'round_started_at', v_round.started_at,
    'winner_id', v_round.winner_id,
    'players', v_players
  );
end;
$$;

grant execute on function public.create_friend_match(uuid, integer, jsonb) to authenticated;
grant execute on function public.accept_friend_match(uuid) to authenticated;
grant execute on function public.submit_friend_match_answer(uuid, text) to authenticated;
grant execute on function public.advance_friend_match(uuid) to authenticated;
grant execute on function public.get_friend_match_state(uuid) to authenticated;

-- Realtime updates are published from the match and player tables.
do $$
begin
  alter publication supabase_realtime add table public.friend_matches;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.friend_match_players;
exception when duplicate_object then null;
end $$;
