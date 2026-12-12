-- DIGIMART Supabase schema
-- Run this entire script in Supabase SQL Editor for project vihbsfrwnslnmheowkhy.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  created_at timestamptz not null default now()
);
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 2 and 100),
  category text not null check (category in ('Ebooks','Templates','Courses','Design assets','Software','Audio','Other')),
  price_ngn numeric(12,2) not null check (price_ngn >= 100),
  description text not null check (char_length(description) between 5 and 1000),
  seller_name text not null check (char_length(seller_name) between 2 and 80),
  commission_percent integer not null default 15 check (commission_percent in (10,15,20)),
  status text not null default 'published' check (status in ('published','draft','removed')),
  created_at timestamptz not null default now()
);
-- Upgrade existing installations where products was created before status existed.
alter table public.products add column if not exists status text not null default 'published';
alter table public.products add column if not exists file_path text;
create index if not exists products_public_listing_idx on public.products(status, created_at desc);
create index if not exists products_seller_idx on public.products(seller_id, created_at desc);
alter table public.profiles enable row level security;
alter table public.products enable row level security;
drop policy if exists "Profiles are viewable by owner" on public.profiles;
create policy "Profiles are viewable by owner" on public.profiles for select to authenticated using (auth.uid() = id);
drop policy if exists "Users can create own profile" on public.profiles;
create policy "Users can create own profile" on public.profiles for insert to authenticated with check (auth.uid() = id);
drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);
drop policy if exists "Anyone can read published products" on public.products;
create policy "Anyone can read published products" on public.products for select to anon, authenticated using (status = 'published' or auth.uid() = seller_id);
drop policy if exists "Sellers can create own products" on public.products;
create policy "Sellers can create own products" on public.products for insert to authenticated with check (auth.uid() = seller_id);
drop policy if exists "Sellers can update own products" on public.products;
create policy "Sellers can update own products" on public.products for update to authenticated using (auth.uid() = seller_id) with check (auth.uid() = seller_id);
drop policy if exists "Sellers can delete own products" on public.products;
create policy "Sellers can delete own products" on public.products for delete to authenticated using (auth.uid() = seller_id);
-- Create a profile row automatically when a user signs up.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name',''));
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();


-- Private storage for seller digital product files.
alter table public.products add column if not exists file_path text;
insert into storage.buckets (id, name, public, file_size_limit)
values ('product-files', 'product-files', false, 104857600)
on conflict (id) do update set public = false, file_size_limit = 104857600;

drop policy if exists "Sellers upload own product files" on storage.objects;
create policy "Sellers upload own product files"
on storage.objects for insert to authenticated
with check (bucket_id = 'product-files' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Sellers read own product files" on storage.objects;
create policy "Sellers read own product files"
on storage.objects for select to authenticated
using (bucket_id = 'product-files' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Sellers update own product files" on storage.objects;
create policy "Sellers update own product files"
on storage.objects for update to authenticated
using (bucket_id = 'product-files' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'product-files' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Sellers delete own product files" on storage.objects;
create policy "Sellers delete own product files"
on storage.objects for delete to authenticated
using (bucket_id = 'product-files' and (storage.foldername(name))[1] = auth.uid()::text);
