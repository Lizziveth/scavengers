-- Anti-clase: escoge una clase y recibe sus habilidades como contras, "Anti Slash".
-- Son solo el nombre, y viven en la hoja: no llenan la wiki.
-- Se puede volver a ejecutar encima del anterior

-- Cuántas evoluciones lleva una clase: Espadachín 0, Knight 1, White Knight 2. Godlike, 9
create or replace function privado.evoluciones(clase bigint) returns int
language sql stable set search_path = '' as $$
select case when (select nivel from public.origenes where id = clase) >= 200 then 9
else (select count(*)::int - 1 from privado.camino(clase)) end;
$$;
-- Anti-clase solo puede con las clases base. Con cada evolución suya llega a una más
create or replace function public.contrarresta(hoja bigint, clase bigint) returns void
language plpgsql set search_path = '' as $$
declare
anti bigint := (select id from public.origenes where slug = 'anti-class');
de text := (select nombre from public.origenes where id = clase and tipo = 'clase');
llega int := (select max(privado.evoluciones(p.origen_id))
from public.personaje_origenes p
where p.personaje_id = hoja and anti in (select privado.camino(p.origen_id)));
begin
if de is null or anti in (select privado.camino(clase)) then
raise exception 'Esa clase no se puede contrarrestar';
elsif llega is null then
raise exception 'Solo para Anti-clase';
elsif privado.evoluciones(clase) > llega then
raise exception 'Todavía no puede contrarrestar %', de;
end if;
insert into public.personaje_habilidades
(personaje_id, origen_id, grupo, nombre, tipo, efecto, orden)
select hoja, anti, 'Anti ' || de, 'Anti ' || h.nombre, 'utilidad',
'Contra de ' || h.nombre || '.', h.id::int
from public.habilidades h
where h.origen_id = clase and not h.oculta
-- Si ya la tenía, solo entran las que le falten
and not exists (select 1 from public.personaje_habilidades p
where p.personaje_id = hoja and p.origen_id = anti
and p.grupo = 'Anti ' || de and p.nombre = 'Anti ' || h.nombre);
end $$;
revoke execute on function public.contrarresta(bigint, bigint) from public, anon;
grant execute on function public.contrarresta(bigint, bigint) to authenticated;
revoke execute on function privado.evoluciones(bigint) from public;
grant execute on function privado.evoluciones(bigint) to authenticated;
-- Lo que se crea en una hoja sale en la wiki, menos las "Anti"
drop trigger if exists a_la_wiki on public.personaje_habilidades;
create trigger a_la_wiki before insert or update of personaje_id
on public.personaje_habilidades for each row
when (new.habilidad_id is null and new.donde <> 'calculadora'
and not (coalesce(new.grupo, '') like 'Anti %' and coalesce(new.nombre, '') like 'Anti %'))
execute function privado.habilidad_a_la_wiki();
