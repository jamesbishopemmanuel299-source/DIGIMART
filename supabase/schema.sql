-- DIGIMART: safe, repeatable Supabase schema and signup-trigger repair
-- Run in the Supabase SQL Editor for project vihbsfrwnslnmheowkhy.
-- This migration keeps existing data and adds columns used by index.html.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  created_at timestamptz not null default now()
);

alter table public.profiles
  add column if not exists display_name text not null default '',
  add column if not exists created_at timestamptz not null default now();

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  category text not null,
  price_ngn numeric(12,2) not null,
  description text not null,
  seller_name text not null,
  commission_percent integer not null default 15,
  status text not null default 'published',
  file_path text,
  created_at timestamptz not null default now()
);

-- Add every column used by the live website when upgrading an older table.
alter table public.products
  add column if not exists seller_id uuid references auth.users(id) on delete cascade,
  add column if not exists name text,
  add column if not exists category text,
  add column if not exists price_ngn numeric(12,2),
  add column if not exists description text,
  add column if not exists seller_name text,
  add column if not exists commission_percent integer not null default 15,
  add column if not exists status text not null default 'published',
  add column if not exists file_path text,
  add column if not exists created_at timestamptz not null default now();

create index if not exists products_public_listing_idx
  on public.products(status, created_at desc);
create index if not exists products_seller_idx
  on public.products(seller_id, created_at desc);

-- RLS: public can browse published listings; sellers can manage only their own.
alter table public.profiles enable row level security;
alter table public.products enable row level security;

drop policy if exists "Profiles are viewable by owner" on public.profiles;
create policy "Profiles are viewable by owner"
  on public.profiles for select to authenticated
  using (auth.uid() = id);

drop policy if exists "Users can create own profile" on public.profiles;
create policy "Users can create own profile"
  on public.profiles for insert to authenticated
  with check (auth.uid() = id);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update to authenticated
  using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "Anyone can read published products" on public.products;
create policy "Anyone can read published products"
  on public.products for select to anon, authenticated
  using (status = 'published' or auth.uid() = seller_id);

drop policy if exists "Sellers can create own products" on public.products;
create policy "Sellers can create own products"
  on public.products for insert to authenticated
  with check (auth.uid() = seller_id);

drop policy if exists "Sellers can update own products" on public.products;
create policy "Sellers can update own products"
  on public.products for update to authenticated
  using (auth.uid() = seller_id) with check (auth.uid() = seller_id);

drop policy if exists "Sellers can delete own products" on public.products;
create policy "Sellers can delete own products"
  on public.products for delete to authenticated
  using (auth.uid() = seller_id);

grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;
grant select, insert, update on public.profiles to authenticated;

-- Keep signup profile creation deliberately minimal. This avoids failures caused
-- by older profiles tables that do not have email/full_name/role/status columns.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_display_name text;
begin
  v_display_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
    nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
    nullif(trim(new.raw_user_meta_data ->> 'name'), ''),
    nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
    'DIGIMART user'
  );

  -- Profile creation must never prevent Supabase Auth from creating the user.
  begin
    insert into public.profiles (id, display_name)
    values (new.id, v_display_name)
    on conflict (id) do update
      set display_name = excluded.display_name;
  exception when others then
    raise warning 'DIGIMART profile creation failed for auth user %: SQLSTATE %, message %',
      new.id, SQLSTATE, SQLERRM;
  end;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Private storage bucket for digital files (100 MB maximum).
insert into storage.buckets (id, name, public, file_size_limit)
values ('product-files', 'product-files', false, 104857600)
on conflict (id) do update
  set public = false, file_size_limit = 104857600;

drop policy if exists "Sellers upload own product files" on storage.objects;
create policy "Sellers upload own product files"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'product-files'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Sellers read own product files" on storage.objects;
create policy "Sellers read own product files"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'product-files'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Sellers update own product files" on storage.objects;
create policy "Sellers update own product files"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'product-files'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'product-files'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Sellers delete own product files" on storage.objects;
create policy "Sellers delete own product files"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'product-files'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
