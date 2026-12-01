-- SKINOVA starter schema for Supabase
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id,email) values (new.id,new.email)
  on conflict (id) do update set email=excluded.email;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.catalog_items (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null default 'skin' check (category in ('skin','event','service')),
  description text,
  image_url text,
  price_label text default 'Guide',
  published boolean not null default true,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  item_id uuid references public.catalog_items(id) on delete set null,
  note text,
  status text not null default 'pending' check (status in ('pending','contacted','completed','cancelled')),
  created_at timestamptz not null default now()
);

create index if not exists orders_user_id_idx on public.orders(user_id);
create index if not exists catalog_items_created_at_idx on public.catalog_items(created_at desc);

alter table public.profiles enable row level security;
alter table public.catalog_items enable row level security;
alter table public.orders enable row level security;

drop policy if exists "profiles read own or admin" on public.profiles;
create policy "profiles read own or admin" on public.profiles for select to authenticated
using (id = auth.uid() or exists (select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

drop policy if exists "users update own profile" on public.profiles;
create policy "users update own profile" on public.profiles for update to authenticated
using (id=auth.uid()) with check (id=auth.uid() and role='user');

drop policy if exists "public read published catalog" on public.catalog_items;
create policy "public read published catalog" on public.catalog_items for select to anon, authenticated
using (published=true or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

drop policy if exists "admin manage catalog" on public.catalog_items;
create policy "admin manage catalog" on public.catalog_items for all to authenticated
using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'))
with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

drop policy if exists "user create own orders" on public.orders;
create policy "user create own orders" on public.orders for insert to authenticated
with check (user_id=auth.uid());

drop policy if exists "user read own orders or admin" on public.orders;
create policy "user read own orders or admin" on public.orders for select to authenticated
using (user_id=auth.uid() or exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

drop policy if exists "admin update orders" on public.orders;
create policy "admin update orders" on public.orders for update to authenticated
using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'))
with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

-- After you sign up once, replace YOUR_EMAIL below and run this as project owner.
-- update public.profiles set role='admin' where email='YOUR_EMAIL';
