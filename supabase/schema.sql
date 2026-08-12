-- ============================================================
-- FENTTY MAKEUP POS - Esquema de Supabase
-- Ejecuta este script en: Supabase Dashboard > SQL Editor > New query
-- RLS queda ACTIVADO con acceso mediante la "anon key" para LEER,
-- INSERTAR y ACTUALIZAR. BORRAR está PROHIBIDO para la anon key
-- (así es imposible que la app elimine datos por accidente).
-- ============================================================

create extension if not exists pgcrypto;

-- ---------- Usuarios (login y roles) ----------
create table if not exists public.usuarios (
    id         uuid primary key default gen_random_uuid(),
    nombre     text not null,
    email      text unique not null,
    password   text not null,
    role       text not null default 'CAJERO',
    created_at timestamptz default now()
);

-- ---------- Productos (incluye el stock del inventario) ----------
create table if not exists public.productos (
    id           uuid primary key default gen_random_uuid(),
    nombre       text unique not null,
    precio       numeric not null default 0,
    stock_minimo numeric not null default 0,
    codigo_barras text,
    vencimiento  text,
    stock        numeric not null default 0,
    created_at   timestamptz default now()
);

-- ---------- Ventas ----------
-- `data` guarda el objeto completo tal y como lo usa la app
-- (producto/cantidad/precio para venta simple, o `items` para venta múltiple).
create table if not exists public.ventas (
    id               uuid primary key default gen_random_uuid(),
    data             jsonb default '{}'::jsonb,
    fecha            text,
    vendedor         text,
    medio            text,
    ts               bigint,
    cliente_nombre   text,
    cliente_cedula   text,
    cliente_celular  text,
    cliente_direccion text,
    created_at       timestamptz default now()
);

-- ---------- Historial de actividad ----------
create table if not exists public.historial (
    id         uuid primary key default gen_random_uuid(),
    tipo       text,
    texto      text,
    fecha      text,
    created_at timestamptz default now()
);

-- ---------- Caja (base y egresos por día) ----------
create table if not exists public.caja (
    id         uuid primary key default gen_random_uuid(),
    fecha      text unique,
    base       numeric not null default 0,
    egresos    jsonb default '[]'::jsonb,
    created_at timestamptz default now()
);

-- ---------- Usuario administrador inicial ----------
-- Credenciales: admin@admin.com / admin123 (contraseña en SHA-256)
insert into public.usuarios (nombre, email, password, role)
select 'Administrador',
       'admin@admin.com',
       '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
       'ADMIN'
where not exists (select 1 from public.usuarios where email = 'admin@admin.com');

-- ============================================================
-- SEGURIDAD: RLS activo. La app (anon key) puede LEER/INSERTAR/
-- ACTUALIZAR pero NUNCA BORRAR. (Repetible: no genera errores.)
-- ============================================================

alter table public.usuarios  enable row level security;
alter table public.productos enable row level security;
alter table public.ventas    enable row level security;
alter table public.historial enable row level security;
alter table public.caja      enable row level security;

drop policy if exists "anon_select_usuarios"  on public.usuarios;
drop policy if exists "anon_insert_usuarios"  on public.usuarios;
drop policy if exists "anon_update_usuarios"  on public.usuarios;
drop policy if exists "anon_select_productos" on public.productos;
drop policy if exists "anon_insert_productos" on public.productos;
drop policy if exists "anon_update_productos" on public.productos;
drop policy if exists "anon_select_ventas"    on public.ventas;
drop policy if exists "anon_insert_ventas"    on public.ventas;
drop policy if exists "anon_update_ventas"    on public.ventas;
drop policy if exists "anon_select_historial" on public.historial;
drop policy if exists "anon_insert_historial" on public.historial;
drop policy if exists "anon_update_historial" on public.historial;
drop policy if exists "anon_select_caja"      on public.caja;
drop policy if exists "anon_insert_caja"      on public.caja;
drop policy if exists "anon_update_caja"      on public.caja;

create policy "anon_select_usuarios"  on public.usuarios  for select to anon, authenticated using (true);
create policy "anon_insert_usuarios"  on public.usuarios  for insert to anon, authenticated with check (true);
create policy "anon_update_usuarios"  on public.usuarios  for update to anon, authenticated using (true) with check (true);

create policy "anon_select_productos" on public.productos for select to anon, authenticated using (true);
create policy "anon_insert_productos" on public.productos for insert to anon, authenticated with check (true);
create policy "anon_update_productos" on public.productos for update to anon, authenticated using (true) with check (true);

create policy "anon_select_ventas"    on public.ventas    for select to anon, authenticated using (true);
create policy "anon_insert_ventas"    on public.ventas    for insert to anon, authenticated with check (true);
create policy "anon_update_ventas"    on public.ventas    for update to anon, authenticated using (true) with check (true);

create policy "anon_select_historial" on public.historial for select to anon, authenticated using (true);
create policy "anon_insert_historial" on public.historial for insert to anon, authenticated with check (true);
create policy "anon_update_historial" on public.historial for update to anon, authenticated using (true) with check (true);

create policy "anon_select_caja"      on public.caja      for select to anon, authenticated using (true);
create policy "anon_insert_caja"      on public.caja      for insert to anon, authenticated with check (true);
create policy "anon_update_caja"      on public.caja      for update to anon, authenticated using (true) with check (true);

-- NOTA: no existe política de DELETE -> la anon key no puede borrar nada.
-- Para instalar sobre una base que ya tiene datos con duplicados,
-- ejecuta tambien supabase/cleanup.sql.
