create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '',
 role text not null default 'client' check (role in ('admin','client')),
 active boolean not null default true,
 created_at timestamptz not null default now()
);
create table if not exists public.app_settings (
 key text primary key,
 value jsonb not null
);
create table if not exists public.concessionaires (
 uf char(2) not null,
 municipality text not null,
 name text not null,
 updated_at timestamptz not null default now(),
 primary key (uf, municipality)
);
alter table public.profiles enable row level security;
alter table public.app_settings enable row level security;
alter table public.concessionaires enable row level security;
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.profiles where id=auth.uid() and role='admin' and active=true);
$$;
create policy "read own profile" on public.profiles for select to authenticated using (id=auth.uid() or public.is_admin());
create policy "admin manage profiles" on public.profiles for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "authenticated read settings" on public.app_settings for select to authenticated using (true);
create policy "admin manage settings" on public.app_settings for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "authenticated read concessionaires" on public.concessionaires for select to authenticated using (true);
create policy "admin manage concessionaires" on public.concessionaires for all to authenticated using (public.is_admin()) with check (public.is_admin());
insert into public.app_settings(key,value) values ('panel_wp','620'::jsonb),('pr','0.80'::jsonb),('days','30'::jsonb) on conflict(key) do nothing;
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
 begin insert into public.profiles(id,full_name,role,active) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''),'client',true) on conflict(id) do nothing; return new; end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
