-- DIGIMART signup hotfix
-- Run this whole file in Supabase SQL Editor. This makes profile creation
-- best-effort so a legacy profiles-table constraint cannot roll back auth signup.
-- Profile failures are written as PostgreSQL WARNINGs in Supabase database logs.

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

  begin
    insert into public.profiles (id, display_name)
    values (new.id, v_display_name)
    on conflict (id) do update
      set display_name = excluded.display_name;
  exception when others then
    raise warning 'DIGIMART profile creation failed for auth user %: SQLSTATE %, message %',
      new.id, SQLSTATE, SQLERRM;
    -- Do not abort the auth.users insert. The account can still be created.
  end;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Diagnostic query to run separately if profile creation still needs repair:
-- select column_name, is_nullable, column_default, data_type
-- from information_schema.columns
-- where table_schema='public' and table_name='profiles'
-- order by ordinal_position;
