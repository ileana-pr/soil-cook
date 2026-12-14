-- Soil Cook: each signed-in tester's own numbers and notes.
-- Run this once in Supabase: Dashboard → SQL Editor → New query → paste → Run.
-- Safe to run again.

create table if not exists public.user_data (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  key text not null check (key in ('plan', 'prices', 'premix', 'calls', 'quotes', 'tests')),
  value jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, key),
  -- one section of notes should never get near this; it stops runaway rows.
  constraint user_data_value_size check (octet_length(value::text) < 500000)
);

-- row level security: a tester can only see and change their own rows.
alter table public.user_data enable row level security;

drop policy if exists "user_data read own" on public.user_data;
drop policy if exists "user_data insert own" on public.user_data;
drop policy if exists "user_data update own" on public.user_data;
drop policy if exists "user_data delete own" on public.user_data;

create policy "user_data read own" on public.user_data
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "user_data insert own" on public.user_data
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "user_data update own" on public.user_data
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "user_data delete own" on public.user_data
  for delete to authenticated using ((select auth.uid()) = user_id);

-- signed-out visitors get nothing; signed-in testers get their own rows (policies above).
revoke all on public.user_data from anon;
grant select, insert, update, delete on public.user_data to authenticated;
