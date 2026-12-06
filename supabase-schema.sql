-- CHITTY KANAKKU V2. Run once in Supabase SQL Editor.
-- Safe additive setup. Does not drop existing tables or financial rows.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('admin','member')),
  member_id uuid unique,
  created_at timestamptz not null default now()
);
create table if not exists public.members (
  id uuid primary key default gen_random_uuid(), full_name text not null,
  phone text, email text, auth_user_id uuid unique references auth.users(id) on delete set null,
  savings_target numeric(12,2) check (savings_target is null or savings_target >= 0),
  active boolean not null default true, created_at timestamptz not null default now()
);
create table if not exists public.meetings (
  id uuid primary key default gen_random_uuid(), meeting_date date not null unique,
  status text not null default 'open' check(status in ('open','closed')),
  note text, created_by uuid default auth.uid() references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.deposits (
  id uuid primary key default gen_random_uuid(), member_id uuid not null references public.members(id),
  meeting_id uuid references public.meetings(id) on delete set null,
  amount numeric(12,2) not null check(amount > 0), entry_date date not null default current_date,
  note text, created_by uuid default auth.uid() references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.loans (
  id uuid primary key default gen_random_uuid(), member_id uuid not null references public.members(id),
  principal numeric(12,2) not null check(principal > 0), loan_date date not null,
  monthly_rate numeric(7,4) not null default 0.5 check(monthly_rate >= 0), note text,
  created_by uuid default auth.uid() references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.loan_payments (
  id uuid primary key default gen_random_uuid(), loan_id uuid not null references public.loans(id) on delete cascade,
  principal_paid numeric(12,2) not null default 0 check(principal_paid >= 0),
  interest_paid numeric(12,2) not null default 0 check(interest_paid >= 0),
  paid_date date not null default current_date, note text,
  created_by uuid default auth.uid() references auth.users(id), created_at timestamptz not null default now(),
  check(principal_paid + interest_paid > 0)
);
create table if not exists public.fund_entries (
  id uuid primary key default gen_random_uuid(), kind text not null check(kind in ('cash_adjustment_in','cash_adjustment_out')),
  amount numeric(12,2) not null check(amount > 0), entry_date date not null default current_date,
  note text not null, created_by uuid default auth.uid() references auth.users(id), created_at timestamptz not null default now()
);

-- Upgrade columns when a prior V2 draft schema was already installed.
alter table public.members add column if not exists savings_target numeric(12,2);
alter table public.deposits add column if not exists meeting_id uuid references public.meetings(id) on delete set null;
create unique index if not exists deposits_one_per_member_per_meeting on public.deposits(meeting_id, member_id) where meeting_id is not null;
alter table public.profiles drop constraint if exists profiles_member_id_fkey;
alter table public.profiles add constraint profiles_member_id_fkey foreign key(member_id) references public.members(id) on delete set null;

create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.profiles p where p.user_id=auth.uid() and p.role='admin');
$$;
create or replace function public.my_member_id() returns uuid language sql stable security definer set search_path=public as $$
  select p.member_id from public.profiles p where p.user_id=auth.uid() and p.role='member';
$$;
revoke all on function public.is_admin() from public;
revoke all on function public.my_member_id() from public;
grant execute on function public.is_admin() to authenticated;
grant execute on function public.my_member_id() to authenticated;

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin
  insert into public.profiles(user_id,role) values(new.id,'member') on conflict(user_id) do nothing;
  return new;
end; $$;
drop trigger if exists on_auth_user_created_chitty on auth.users;
create trigger on_auth_user_created_chitty after insert on auth.users for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.members enable row level security;
alter table public.meetings enable row level security;
alter table public.deposits enable row level security;
alter table public.loans enable row level security;
alter table public.loan_payments enable row level security;
alter table public.fund_entries enable row level security;

drop policy if exists profiles_read_self_or_admin on public.profiles;
create policy profiles_read_self_or_admin on public.profiles for select to authenticated using(user_id=auth.uid() or public.is_admin());
drop policy if exists members_admin_all on public.members;
create policy members_admin_all on public.members for all to authenticated using(public.is_admin()) with check(public.is_admin());
drop policy if exists members_member_self on public.members;
create policy members_member_self on public.members for select to authenticated using(auth_user_id=auth.uid());
drop policy if exists meetings_admin_all on public.meetings;
create policy meetings_admin_all on public.meetings for all to authenticated using(public.is_admin()) with check(public.is_admin());
drop policy if exists deposits_admin_all on public.deposits;
create policy deposits_admin_all on public.deposits for all to authenticated using(public.is_admin()) with check(public.is_admin());
drop policy if exists deposits_member_read on public.deposits;
create policy deposits_member_read on public.deposits for select to authenticated using(member_id=public.my_member_id());
drop policy if exists loans_admin_all on public.loans;
create policy loans_admin_all on public.loans for all to authenticated using(public.is_admin()) with check(public.is_admin());
drop policy if exists loans_member_read on public.loans;
create policy loans_member_read on public.loans for select to authenticated using(member_id=public.my_member_id());
drop policy if exists payments_admin_all on public.loan_payments;
create policy payments_admin_all on public.loan_payments for all to authenticated using(public.is_admin()) with check(public.is_admin());
drop policy if exists payments_member_read on public.loan_payments;
create policy payments_member_read on public.loan_payments for select to authenticated using(exists(select 1 from public.loans l where l.id=loan_id and l.member_id=public.my_member_id()));
drop policy if exists fund_admin_all on public.fund_entries;
create policy fund_admin_all on public.fund_entries for all to authenticated using(public.is_admin()) with check(public.is_admin());

revoke insert, update, delete on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant select, insert, update, delete on public.members, public.meetings, public.deposits, public.loans, public.loan_payments, public.fund_entries to authenticated;
-- No public/anonymous access. Member accounts are read-only; only admins can write records.
