-- RSCL secure database setup for Supabase
-- Run this in Supabase Dashboard > SQL Editor.
-- Public visitors can read levels. Only profiles with role admin/owner can edit.
-- Never put a service_role key in index.html.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'visitor' check (role in ('visitor','admin','owner')),
  created_at timestamptz not null default now()
);

create table if not exists public.levels (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  creator text not null,
  verifier text not null default '',
  difficulty text not null default 'Unrated',
  note text not null default '',
  is_banned boolean not null default false,
  created_at timestamptz not null default now()
);

create or replace function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, email, role)
  values (new.id, new.email, 'visitor')
  on conflict (id) do update set email = excluded.email;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_rscl on auth.users;
create trigger on_auth_user_created_rscl
after insert on auth.users
for each row execute procedure public.create_profile_for_new_user();

create or replace function public.rscl_is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role in ('admin','owner')
  );
$$;

create or replace function public.rscl_is_owner()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'owner'
  );
$$;

alter table public.profiles enable row level security;
alter table public.levels enable row level security;

drop policy if exists "profile read self or owner" on public.profiles;
create policy "profile read self or owner"
on public.profiles for select
to authenticated
using (id = (select auth.uid()) or public.rscl_is_owner());

drop policy if exists "owner can update profile roles" on public.profiles;
create policy "owner can update profile roles"
on public.profiles for update
to authenticated
using (public.rscl_is_owner())
with check (public.rscl_is_owner());

drop policy if exists "public can read levels" on public.levels;
create policy "public can read levels"
on public.levels for select
to anon, authenticated
using (true);

drop policy if exists "admins can add levels" on public.levels;
create policy "admins can add levels"
on public.levels for insert
to authenticated
with check (public.rscl_is_admin());

drop policy if exists "admins can update levels" on public.levels;
create policy "admins can update levels"
on public.levels for update
to authenticated
using (public.rscl_is_admin())
with check (public.rscl_is_admin());

drop policy if exists "admins can delete levels" on public.levels;
create policy "admins can delete levels"
on public.levels for delete
to authenticated
using (public.rscl_is_admin());

grant usage on schema public to anon, authenticated;
grant select on public.levels to anon, authenticated;
grant insert, update, delete on public.levels to authenticated;
grant select, update on public.profiles to authenticated;

-- IMPORTANT: After creating your own account in Supabase Authentication,
-- find your exact email and run the OWNER bootstrap command shown in README.txt.
