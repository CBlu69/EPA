-- Eskan Intelligence: initial Supabase schema
-- Run in Supabase SQL Editor. Enable RLS and keep the service_role key server-side only.
create extension if not exists pgcrypto;

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  client text, contractor text, consultant text, location text, project_type text,
  contract_type text, contract_amount numeric, contract_no text,
  start_date date, end_date date, duration_days integer, notes text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create table if not exists public.takeoff_items (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  code text, description text not null, work_group text, unit text,
  item_count numeric, length numeric, width numeric, height numeric, thickness numeric,
  formula text, quantity numeric, waste_factor numeric,
  material_unit_cost numeric, labor_unit_cost numeric, equipment_unit_cost numeric, other_unit_cost numeric,
  source text, drawing_ref text, notes text, approval_status text not null default 'draft',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create table if not exists public.price_book (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null, unit text not null, unit_price numeric not null,
  cost_type text, price_date date, source text, supplier text, notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.project_change_log (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete cascade,
  entity_type text not null, entity_id uuid, action text not null,
  before_data jsonb, after_data jsonb, created_at timestamptz not null default now()
);

alter table public.projects enable row level security;
alter table public.takeoff_items enable row level security;
alter table public.price_book enable row level security;
alter table public.project_change_log enable row level security;

create policy "projects_owner_all" on public.projects for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "items_owner_all" on public.takeoff_items for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "prices_owner_all" on public.price_book for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "logs_owner_all" on public.project_change_log for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

create index if not exists takeoff_items_project_idx on public.takeoff_items(project_id);
create index if not exists projects_owner_idx on public.projects(owner_id);
create index if not exists price_book_owner_idx on public.price_book(owner_id);
