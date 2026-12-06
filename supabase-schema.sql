-- Run this once in Supabase Dashboard > SQL Editor.
-- One encrypted vault row per authenticated user.
create table if not exists public.chitty_vault (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.chitty_vault enable row level security;

drop policy if exists "Users can read their own chitty vault" on public.chitty_vault;
create policy "Users can read their own chitty vault"
  on public.chitty_vault for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert their own chitty vault" on public.chitty_vault;
create policy "Users can insert their own chitty vault"
  on public.chitty_vault for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own chitty vault" on public.chitty_vault;
create policy "Users can update their own chitty vault"
  on public.chitty_vault for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- No public/anonymous access and no delete policy by design.
