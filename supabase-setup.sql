-- Execute no Supabase: SQL Editor > New query > Run
create table if not exists public.task_states (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{"active":null,"queue":[],"done":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.task_states enable row level security;

drop policy if exists "Users can read their own task state" on public.task_states;
create policy "Users can read their own task state"
on public.task_states for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can insert their own task state" on public.task_states;
create policy "Users can insert their own task state"
on public.task_states for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can update their own task state" on public.task_states;
create policy "Users can update their own task state"
on public.task_states for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

grant select, insert, update on public.task_states to authenticated;
