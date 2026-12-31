-- 14. Añadir una clase, raza o poder con todo lo suyo, y quitarlo
-- De una clase hacia atrás: Hunter, Archer
create function privado.camino(hasta bigint) returns setof bigint
language sql stable set search_path = '' as $$
with recursive pasos as (
select id, padre_id from public.origenes where id = hasta
union
select o.id, o.padre_id from public.origenes o join pasos p on o.id = p.padre_id
)
select id from pasos;
$$;
create function public.anadir_origen(hoja bigint, nuevo bigint) returns void
language plpgsql set search_path = '' as $$
begin
-- Si ya tenía una anterior del mismo camino, la nueva ocupa su sitio y su nivel
update public.personaje_origenes set origen_id = nuevo
where personaje_id = hoja and origen_id in (select privado.camino(nuevo));
if not found then
insert into public.personaje_origenes (personaje_id, origen_id)
values (hoja, nuevo);
end if;
insert into public.personaje_habilidades
(personaje_id, habilidad_id, origen_id, orden)
select hoja, h.id, h.origen_id, h.id from public.habilidades h
where h.origen_id in (select privado.camino(nuevo)) and not h.oculta
on conflict do nothing;
insert into public.personaje_fits (personaje_id, fit_id)
select hoja, f.id from public.fits f
where f.origen_id in (select privado.camino(nuevo)) and not f.oculta
on conflict do nothing;
end $$;
create function public.quitar_origen(hoja bigint, viejo bigint) returns void
language plpgsql set search_path = '' as $$
declare
sobran bigint[];
begin
delete from public.personaje_origenes
where personaje_id = hoja and origen_id = viejo;
-- Lo de esa clase, menos lo que comparte con otra que se queda
select array_agg(c) into sobran from privado.camino(viejo) c
where c not in (
select privado.camino(p.origen_id) from public.personaje_origenes p
where p.personaje_id = hoja
);
delete from public.personaje_habilidades
where personaje_id = hoja and origen_id = any (sobran);
delete from public.personaje_fits p using public.fits f
where p.personaje_id = hoja and f.id = p.fit_id and f.origen_id = any (sobran);
end $$;
grant execute on function privado.camino(bigint) to anon, authenticated;
revoke execute on function
public.anadir_origen(bigint, bigint), public.quitar_origen(bigint, bigint)
from public, anon;
grant execute on function
public.anadir_origen(bigint, bigint), public.quitar_origen(bigint, bigint)
to authenticated;
