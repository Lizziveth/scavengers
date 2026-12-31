-- 20. Lo que necesita el Panel GM
alter table public.cronica add column fecha date;
-- Sin publicar es un borrador: solo lo ve el GM
drop policy ver on public.cronica;
create policy ver on public.cronica for select to anon, authenticated
using ((publicada is not null and not oculta) or (select privado.es_gm()));
-- Cuándo se cambió cada cosa. Lo apunta la base de datos, no la web
create function privado.apunta_cambio() returns trigger
language plpgsql set search_path = '' as $$
begin
new.cambiada := now();
return new;
end $$;
do $$
declare
t text;
begin
foreach t in array array['origenes', 'habilidades', 'fits', 'objetos', 'paginas',
'cronica'] loop
execute format('alter table public.%I
add column cambiada timestamptz not null default now()', t);
execute format('create trigger al_cambiar before update on public.%I
for each row execute function privado.apunta_cambio()', t);
end loop;
end $$;
-- Todas las páginas de la wiki en una sola lista
create view public.panel with (security_invoker = true) as
select 'origenes' as tabla, id, nombre,
case tipo when 'clase' then 'Clases' when 'raza' then 'Razas'
else 'Otros poderes' end as categoria,
oculta, cambiada,
case tipo when 'clase' then '/mecanicas/clases/' || slug
when 'raza' then '/mecanicas/razas/' || slug
else '/mecanicas/habilidades?de=' || slug end as ruta
from public.origenes
union all
select 'habilidades', h.id, h.nombre, 'Habilidades', h.oculta, h.cambiada,
'/mecanicas/habilidades?q=' || h.nombre
from public.habilidades h
union all
select 'fits', id, nombre, 'Fits', oculta, cambiada, '/mecanicas/fits?q=' || nombre
from public.fits
union all
select 'objetos', id, nombre, 'Objetos', oculta, cambiada,
'/mecanicas/objetos/' || slug
from public.objetos
union all
select 'paginas', id, nombre,
case tipo when 'regla' then 'Reglas' when 'estado' then 'Estados alterados'
when 'termino' then 'Glosario' else 'Portadas' end,
oculta, cambiada,
case tipo when 'regla' then '/mecanicas/reglas#' || slug
when 'estado' then '/mecanicas/estados/' || slug
when 'termino' then '/mecanicas/glosario#' || slug
else case slug when 'portada-inicio' then '/'
when 'portada-historia' then '/historia'
when 'portada-sesiones' then '/historia/sesiones'
else '/mecanicas/' || substr(slug, 9) end end
from public.paginas;
grant select on public.panel to anon, authenticated;
