-- Administrasi Masjid At-Tajri. Cadangkan database sebelum menjalankan.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 username text unique not null, full_name text,
 role text not null default 'pengurus' check(role in ('admin','ketua','bendahara','sekretaris','pengurus')),
 active boolean not null default true, created_at timestamptz not null default now()
);
create table if not exists public.committee(id uuid primary key default gen_random_uuid(),name text not null,position text,phone text,address text,created_at timestamptz default now());
create table if not exists public.donors(id uuid primary key default gen_random_uuid(),name text not null,phone text,address text,notes text,created_at timestamptz default now());
create table if not exists public.income(id uuid primary key default gen_random_uuid(),date date not null default current_date,source text,category text,amount numeric(16,2) not null default 0 check(amount>=0),method text,notes text,created_at timestamptz default now());
create table if not exists public.expenses(id uuid primary key default gen_random_uuid(),date date not null default current_date,description text not null,category text,amount numeric(16,2) not null default 0 check(amount>=0),recipient text,notes text,created_at timestamptz default now());
create table if not exists public.inventory(id uuid primary key default gen_random_uuid(),item text not null,quantity numeric(12,2) not null default 0 check(quantity>=0),unit text,location text,notes text,created_at timestamptz default now());
create table if not exists public.settings(key text primary key,value text,updated_at timestamptz default now());
insert into public.settings(key,value) values('progress','0') on conflict(key) do nothing;
create or replace function public.current_role() returns text language sql stable security definer set search_path=public as $$ select role from public.profiles where id=auth.uid() and active=true $$;
alter table public.profiles enable row level security;
alter table public.committee enable row level security;
alter table public.donors enable row level security;
alter table public.income enable row level security;
alter table public.expenses enable row level security;
alter table public.inventory enable row level security;
alter table public.settings enable row level security;
create policy "read own profile" on public.profiles for select to authenticated using(id=auth.uid() or public.current_role()='admin');

create policy "authenticated read committee" on public.committee for select to authenticated using(public.current_role() is not null);
create policy "role insert committee" on public.committee for insert to authenticated with check(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'committee' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'committee' in ('committee','donors','inventory')));
create policy "role update committee" on public.committee for update to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'committee' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'committee' in ('committee','donors','inventory')))
with check(public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'committee' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'committee' in ('committee','donors','inventory')));
create policy "role delete committee" on public.committee for delete to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'committee' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'committee' in ('committee','donors','inventory')));

create policy "authenticated read donors" on public.donors for select to authenticated using(public.current_role() is not null);
create policy "role insert donors" on public.donors for insert to authenticated with check(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'donors' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'donors' in ('committee','donors','inventory')));
create policy "role update donors" on public.donors for update to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'donors' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'donors' in ('committee','donors','inventory')))
with check(public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'donors' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'donors' in ('committee','donors','inventory')));
create policy "role delete donors" on public.donors for delete to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'donors' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'donors' in ('committee','donors','inventory')));

create policy "authenticated read income" on public.income for select to authenticated using(public.current_role() is not null);
create policy "role insert income" on public.income for insert to authenticated with check(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'income' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'income' in ('committee','donors','inventory')));
create policy "role update income" on public.income for update to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'income' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'income' in ('committee','donors','inventory')))
with check(public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'income' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'income' in ('committee','donors','inventory')));
create policy "role delete income" on public.income for delete to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'income' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'income' in ('committee','donors','inventory')));

create policy "authenticated read expenses" on public.expenses for select to authenticated using(public.current_role() is not null);
create policy "role insert expenses" on public.expenses for insert to authenticated with check(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'expenses' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'expenses' in ('committee','donors','inventory')));
create policy "role update expenses" on public.expenses for update to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'expenses' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'expenses' in ('committee','donors','inventory')))
with check(public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'expenses' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'expenses' in ('committee','donors','inventory')));
create policy "role delete expenses" on public.expenses for delete to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'expenses' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'expenses' in ('committee','donors','inventory')));

create policy "authenticated read inventory" on public.inventory for select to authenticated using(public.current_role() is not null);
create policy "role insert inventory" on public.inventory for insert to authenticated with check(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'inventory' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'inventory' in ('committee','donors','inventory')));
create policy "role update inventory" on public.inventory for update to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'inventory' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'inventory' in ('committee','donors','inventory')))
with check(public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'inventory' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'inventory' in ('committee','donors','inventory')));
create policy "role delete inventory" on public.inventory for delete to authenticated using(
 public.current_role() in ('admin','ketua') or
 (public.current_role()='bendahara' and 'inventory' in ('income','expenses')) or
 (public.current_role()='sekretaris' and 'inventory' in ('committee','donors','inventory')));

create policy "authenticated read settings" on public.settings for select to authenticated using(public.current_role() is not null);
create policy "admin chair settings" on public.settings for all to authenticated using(public.current_role() in ('admin','ketua')) with check(public.current_role() in ('admin','ketua'));
-- Buat user di Authentication > Users, lalu masukkan UUID user tersebut:
-- insert into public.profiles(id,username,full_name,role,active)
-- values ('UUID_AUTH_USER','adminmasjid','Administrator Masjid','admin',true);
