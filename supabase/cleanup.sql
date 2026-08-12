-- ============================================================
-- FENTTY MAKEUP POS - SEGURIDAD Y LIMPIEZA DE DATOS
-- Ejecuta este script UNA sola vez en:
--   Supabase Dashboard > SQL Editor > New query > Run
--
-- Qué hace:
--   1) Activa Row Level Security (RLS) en las 5 tablas.
--   2) Da a la "anon key" (la app) permiso de LEER, INSERTAR y
--      ACTUALIZAR, pero NUNCA de BORRAR -> es imposible que la
--      app (o cualquier persona con la anon key) elimine datos.
--   3) Elimina los registros DUPLICADOS que quedaron por el bug
--      de sincronización anterior (ventas e historial).
--
-- IMPORTANTE: la service_role de Supabase sigue pudiendo
-- administrar los datos (mantenimiento manual) por diseño.
-- ============================================================

begin;

-- ---------- 1) Row Level Security (anti-borrado) ----------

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

-- NOTA: NO existe ninguna política de DELETE -> el rol anon
-- NO PUEDE borrar filas de ninguna tabla.

-- ---------- 2) Deduplicación de registros existentes ----------

-- Ventas duplicadas (la misma venta copiada con otro id por el bug
-- de sincronización). Se compara el JSON de la venta ignorando `_id`.
delete from public.ventas a
using public.ventas b
where a.id > b.id
  and (a.data - '_id') = (b.data - '_id');

-- Historial duplicado
delete from public.historial a
using public.historial b
where a.id > b.id
  and a.tipo   is not distinct from b.tipo
  and a.texto  is not distinct from b.texto
  and a.fecha  is not distinct from b.fecha;

-- Productos duplicados (solo difieren en mayúsculas/minúsculas)
delete from public.productos a
using public.productos b
where a.id > b.id
  and lower(a.nombre) = lower(b.nombre);

-- Usuarios duplicados (solo difieren en mayúsculas/minúsculas del email)
delete from public.usuarios a
using public.usuarios b
where a.id > b.id
  and lower(a.email) = lower(b.email);

-- Caja duplicada por fecha (defensivo; la tabla ya tiene restricción única)
delete from public.caja a
using public.caja b
where a.id > b.id
  and a.fecha = b.fecha;

commit;
