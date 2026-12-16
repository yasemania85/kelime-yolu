-- Backfill friend-search profiles for existing Kelime Yolu accounts.
-- Keeps auth users and all existing game data untouched.
-- Only creates profiles when a real nickname can be recovered safely.

insert into public.profiles (id, display_name)
select
  u.id,
  case
    when u.email ~ '^u([0-9a-f]{2}-?)+@kelimeyolu\\.app$' then
      convert_from(
        decode(
          replace(substring(split_part(u.email, '@', 1) from 2), '-', ''),
          'hex'
        ),
        'UTF8'
      )
    when nullif(trim(u.raw_user_meta_data->>'username'), '') is not null
      and position('@' in (u.raw_user_meta_data->>'username')) = 0 then
      trim(u.raw_user_meta_data->>'username')
    else null
  end as display_name
from auth.users as u
where
  u.email ~ '^u([0-9a-f]{2}-?)+@kelimeyolu\\.app$'
  or (
    nullif(trim(u.raw_user_meta_data->>'username'), '') is not null
    and position('@' in (u.raw_user_meta_data->>'username')) = 0
  )
on conflict (id) do nothing;

-- Existing nickname/password registrations continue to sync profiles
-- from lib/main.dart after successful sign-in/sign-up.
