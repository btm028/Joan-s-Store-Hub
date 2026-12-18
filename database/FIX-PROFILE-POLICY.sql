-- Run this in the Supabase SQL Editor for an existing Joan's Store database.
-- It allows an authenticated account to read its own profile without
-- depending on the current_store_id helper.

drop policy if exists "members read own profiles" on public.profiles;

create policy "members read own profiles"
  on public.profiles
  for select
  to authenticated
  using (id = auth.uid());
