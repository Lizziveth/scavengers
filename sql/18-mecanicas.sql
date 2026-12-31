-- 18. Lo que necesita la wiki
-- El orden en que salen, y una segunda clase de la que también se llega
alter table public.origenes
add column orden int not null default 0,
add column otro_padre_id bigint references public.origenes (id) on delete set null;
create index origenes_otro_padre_idx on public.origenes (otro_padre_id);
alter table public.paginas
add column orden int not null default 0,
-- De los estados: buff, debuff, control, turno o terreno
add column categoria text
check (categoria in ('buff', 'debuff', 'control', 'turno', 'terreno'));
alter table public.paginas drop constraint paginas_tipo_check;
alter table public.paginas add constraint paginas_tipo_check
check (tipo in ('regla', 'estado', 'termino', 'portada'));
alter table public.objetos
add column subtitulo text,
add column orden int not null default 100,
-- La imagen se sale de su hueco, como el arco
add column sobresale boolean not null default false;
-- Vacío: el peso todavía no se sabe
alter table public.fits alter column peso drop not null, alter column peso drop default;
-- "Canción" y "cancion" se buscan igual
create function privado.sin_tildes(t text) returns text
language sql immutable set search_path = '' as $$
select lower(translate(t, 'áéíóúüñÁÉÍÓÚÜÑ', 'aeiouunAEIOUUN'))
$$;
-- Dónde hay una evolución secreta, sin su nombre. Así el árbol puede poner ???
create function privado.ramas_ocultas()
returns table (id bigint, padre_id bigint, otro_padre_id bigint, nivel int, orden int)
language sql stable security definer set search_path = '' as $$
select o.id, o.padre_id, o.otro_padre_id, o.nivel, o.orden
from public.origenes o where o.oculta and o.tipo = 'clase' and o.nivel > 0
$$;
revoke execute on function privado.ramas_ocultas(), privado.sin_tildes(text)
from public;
grant execute on function privado.ramas_ocultas(), privado.sin_tildes(text)
to anon, authenticated;
create view public.ramas_ocultas with (security_invoker = true) as
select * from privado.ramas_ocultas();
-- Todo lo que se puede buscar, en una sola lista
create view public.indice with (security_invoker = true) as
select i.*, privado.sin_tildes(i.nombre) as clave,
privado.sin_tildes(concat_ws(' ', i.nombre, i.nombre_en, i.resumen)) as busca
from (
select 1 as sitio, case tipo when 'termino' then 'termino' else 'estado' end as tipo,
nombre, nombre_en, resumen, categoria as color,
nullif(jsonb_array_length(niveles), 0) || ' niveles' as detalle,
case tipo when 'termino' then '/mecanicas/glosario#' else '/mecanicas/estados/'
end || slug as ruta, '{}'::jsonb as datos
from public.paginas where tipo in ('estado', 'termino')
union all
select 2, 'regla', nombre, null, contenido, null, null,
'/mecanicas/reglas#' || slug, '{}'
from public.paginas where tipo = 'regla'
union all
select 3, case when o.tipo = 'clase' then 'clase' else 'raza' end, o.nombre,
o.nombre_en, o.descripcion, null, nullif(o.nivel, 0)::text,
case when o.tipo = 'clase' then '/mecanicas/clases/' else '/mecanicas/razas/' end
|| o.slug, o.ficha
from public.origenes o
union all
select 4, 'fit', f.nombre, null, f.efecto, f.tipo,
coalesce(f.stat, o.nombre), '/mecanicas/fits?q=' || f.nombre,
jsonb_build_object('peso', f.peso)
from public.fits f left join public.origenes o on o.id = f.origen_id
union all
select 5, 'objeto', nombre, subtitulo, efecto, null, puesto,
'/mecanicas/objetos/' || slug, bonos
from public.objetos
union all
select 6, 'habilidad', h.nombre, h.nombre_en, h.efecto, h.tipo, o.nombre,
'/mecanicas/habilidades?q=' || h.nombre, jsonb_build_object('formula', h.formula)
from public.habilidades h left join public.origenes o on o.id = h.origen_id
union all
select 7, 'personaje', nombre, null, apodo, null, 'Nivel ' || nivel,
'/personajes/' || slug, '{}'
from public.personajes
) i;
grant select on public.ramas_ocultas, public.indice to anon, authenticated;
-- Cuántas entradas tiene cada sección, para el índice
create view public.recuentos with (security_invoker = true) as
select 'clases' as que, count(*) from public.origenes
where tipo = 'clase' and nivel = 0
union all select 'razas', count(*) from public.origenes where tipo = 'raza'
union all select 'habilidades', count(*) from public.habilidades
union all select 'fits', count(*) from public.fits
union all select 'objetos', count(*) from public.objetos
union all select tipo, count(*) from public.paginas group by tipo;
grant select on public.recuentos to anon, authenticated;

