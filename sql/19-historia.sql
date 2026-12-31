-- 19. Lo que necesitan las sesiones y el mundo
alter table public.sesiones
add column lugar text,
-- Los personajes que jugaron
add column participan bigint[] not null default '{}',
-- [["Liz", "perdió un ojo"]]
add column cambios jsonb not null default '[]';
alter table public.mundo
-- Debajo del nombre en su página, y debajo de la imagen en la lista
add column subtitulo text,
add column resumen text,
-- [["Relación", "Aliada"], ["Raza", ""]]
add column ficha jsonb not null default '[]',
-- La imagen grande de su página y qué parte se ve: '98% 77% 2.28'
add column escena text,
add column encuadre text;
-- El buscador encuentra también el mundo y las sesiones
create or replace view public.indice with (security_invoker = true) as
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
select 7, 'mundo', nombre, null, coalesce(resumen, subtitulo), null,
case tipo when 'lugar' then 'Lugar' when 'faccion' then 'Facción'
when 'criatura' then 'Bestiario' else 'Personaje' end,
'/historia/mundo/' || slug, '{}'
from public.mundo where tipo <> 'hito'
union all
select 8, 'personaje', nombre, null, apodo, null, 'Nivel ' || nivel,
'/personajes/' || slug, '{}'
from public.personajes
union all
select 9, 'sesion', titulo, null, resumen, null, 'Sesión ' || numero,
'/historia/sesiones/' || numero, '{}'
from public.sesiones
) i;
