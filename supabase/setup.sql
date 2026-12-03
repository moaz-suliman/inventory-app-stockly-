-- WARNING: this script DROPS the tables below before recreating them.
-- Run it only on a new or test Supabase project.

-- =====================================================
-- 0) Cleanup
-- =====================================================
drop function if exists public.record_movement(uuid, text, integer, text);
drop table if exists public.movements  cascade;
drop table if exists public.products   cascade;
drop table if exists public.categories cascade;
drop function if exists public.set_updated_at() cascade;

-- =====================================================
-- 1) Tables
-- =====================================================
create table public.categories (
  id          bigint generated always as identity primary key,
  name        text not null unique,
  created_at  timestamptz not null default now()
);

insert into public.categories (name) values
  ('Electronics'),
  ('Furniture'),
  ('Stationery');

create table public.products (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid()
               references auth.users (id) on delete cascade,
  name         text not null check (length(trim(name)) > 0),
  description  text,
  price        numeric(10, 2) not null default 0 check (price >= 0),
  quantity     integer not null default 0 check (quantity >= 0),
  min_quantity integer not null default 0 check (min_quantity >= 0),
  category_id  bigint references public.categories (id) on delete set null,
  image_url    text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create table public.movements (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid()
              references auth.users (id) on delete cascade,
  product_id  uuid not null
              references public.products (id) on delete cascade,
  type        text not null check (type in ('IN', 'OUT')),
  quantity    integer not null check (quantity > 0),
  notes       text,
  created_at  timestamptz not null default now()
);

-- =====================================================
-- 2) updated_at trigger
-- =====================================================
create function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger products_set_updated_at
before update on public.products
for each row execute function public.set_updated_at();

-- =====================================================
-- 3) Indexes
-- =====================================================
create index products_user_id_idx  on public.products (user_id);
create index products_category_idx on public.products (category_id);
create index movements_user_id_idx on public.movements (user_id);
create index movements_product_idx on public.movements (product_id);

-- =====================================================
-- 4) Base privileges for signed-in users
-- =====================================================
grant usage on schema public to authenticated;
grant select                         on public.categories to authenticated;
grant select, insert, update, delete on public.products   to authenticated;
grant select                         on public.movements  to authenticated;

-- =====================================================
-- 5) Row Level Security and policies
-- =====================================================
alter table public.categories enable row level security;
alter table public.products   enable row level security;
alter table public.movements  enable row level security;

create policy "categories_select_authenticated"
on public.categories for select to authenticated
using (true);

create policy "products_select_own"
on public.products for select to authenticated
using (user_id = (select auth.uid()));

create policy "products_insert_own"
on public.products for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "products_update_own"
on public.products for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "products_delete_own"
on public.products for delete to authenticated
using (user_id = (select auth.uid()));

create policy "movements_select_own"
on public.movements for select to authenticated
using (user_id = (select auth.uid()));

-- =====================================================
-- 6) record_movement (atomic and secure)
-- =====================================================
create function public.record_movement(
  p_product_id uuid,
  p_type       text,
  p_quantity   integer,
  p_notes      text default null
)
returns public.movements
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user     uuid := auth.uid();
  v_current  integer;
  v_movement public.movements;
begin
  if v_user is null then
    raise exception 'Not authenticated';
  end if;

  if p_type not in ('IN', 'OUT') then
    raise exception 'Invalid movement type';
  end if;

  if p_quantity is null or p_quantity <= 0 then
    raise exception 'Quantity must be greater than zero';
  end if;

  select quantity into v_current
  from public.products
  where id = p_product_id
    and user_id = v_user
  for update;

  if not found then
    raise exception 'Product not found';
  end if;

  if p_type = 'OUT' and v_current < p_quantity then
    raise exception 'Not enough stock. Available: %', v_current;
  end if;

  update public.products
  set quantity = case
    when p_type = 'IN' then quantity + p_quantity
    else quantity - p_quantity
  end
  where id = p_product_id
    and user_id = v_user;

  insert into public.movements (user_id, product_id, type, quantity, notes)
  values (v_user, p_product_id, p_type, p_quantity, p_notes)
  returning * into v_movement;

  return v_movement;
end;
$$;

revoke execute on function public.record_movement(uuid, text, integer, text) from public, anon;
grant  execute on function public.record_movement(uuid, text, integer, text) to authenticated;