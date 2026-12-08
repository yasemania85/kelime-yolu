-- Benzersiz oyuncu nick name kayıtları.
-- Nick name karşılaştırması küçük harfe çevrilmiş anahtar üzerinden yapılır.
create table if not exists public.player_nicknames (
  nickname_key text primary key,
  display_name text not null,
  player_id uuid not null unique,
  created_at timestamptz not null default now(),
  constraint player_nicknames_display_name_length
    check (char_length(display_name) between 3 and 18),
  constraint player_nicknames_key_format
    check (nickname_key = lower(display_name))
);

alter table public.player_nicknames enable row level security;

drop policy if exists "Anyone can check registered nicknames" on public.player_nicknames;
create policy "Anyone can check registered nicknames"
  on public.player_nicknames for select
  to anon, authenticated
  using (true);

drop policy if exists "Players can register a nickname" on public.player_nicknames;
create policy "Players can register a nickname"
  on public.player_nicknames for insert
  to anon, authenticated
  with check (true);

grant select, insert on public.player_nicknames to anon, authenticated;
