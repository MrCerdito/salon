-- ============================================================
-- FENTTY MAKEUP POS - Esquema de Supabase
-- Ejecuta este script en: Supabase Dashboard > SQL Editor > New query
-- RLS queda DESACTIVADO (según la configuración elegida): el acceso
-- se realiza con la "anon key", igual que antes con localStorage.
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
