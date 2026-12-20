-- Shared bonus-word pool. A word is inserted once globally; the first discovery earns 5 stars.
create table if not exists public.bonus_words (
  word text primary key,
  first_discovered_at timestamptz not null default now()
);

alter table public.bonus_words enable row level security;

-- Only the trusted Edge Function (service role) may register new words.
revoke all on table public.bonus_words from anon, authenticated;
grant select on table public.bonus_words to service_role;
grant insert on table public.bonus_words to service_role;

create or replace function public.register_bonus_word(p_word text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inserted integer;
begin
  if p_word is null or char_length(trim(p_word)) < 3 then
    raise exception 'Invalid bonus word';
  end if;

  insert into public.bonus_words (word)
  values (upper(trim(p_word)))
  on conflict (word) do nothing;

  get diagnostics v_inserted = row_count;
  return v_inserted = 1;
end;
$$;

revoke all on function public.register_bonus_word(text) from public, anon, authenticated;
grant execute on function public.register_bonus_word(text) to service_role;
