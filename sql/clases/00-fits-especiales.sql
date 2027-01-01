-- Los fits especiales, los de "700 de STR", no vienen con la clase: se ganan al llegar a esa
-- estadística. Cuenta lo de la hoja (base, nivel, evolución y bonos), sin el equipo.
-- Vale para cualquier fit de clase o raza que en "Qué pide" ponga "700 de STR"
create or replace function privado.llega(pide text, stats jsonb) returns boolean
language sql immutable set search_path = '' as $$
select case when pide ~ '^\d+ de [A-Z]+$' then (
select (coalesce((s ->> 'base')::numeric, 0) + coalesce((s ->> 'evo')::numeric, 0)
+ coalesce((s ->> 'bonos')::numeric, 0)
-- En LCK, CHR y SAB, 10 puntos de nivel son 1
+ coalesce((s ->> 'nivel')::numeric, 0)
/ case when split_part(pide, ' ', 3) in ('LCK', 'CHR', 'SAB') then 10 else 1 end)
* coalesce((s ->> 'factor')::numeric, 1)
from (select coalesce(stats -> split_part(pide, ' ', 3), '{}') as s) x
) >= split_part(pide, ' ', 1)::numeric else true end;
$$;
create or replace function public.anadir_origen(hoja bigint, nuevo bigint) returns void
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
and privado.llega(f.requisito, (select stats from public.personajes where id = hoja))
on conflict do nothing;
end $$;
create or replace function privado.reparte() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
-- Al editar no hace nada, salvo que estuviera oculta y deje de estarlo
if new.oculta or (tg_op = 'UPDATE' and not old.oculta) then
return null;
end if;
if tg_table_name = 'fits' then
insert into public.personaje_fits (personaje_id, fit_id)
select distinct o.personaje_id, new.id from public.personaje_origenes o
join public.personajes p on p.id = o.personaje_id
where new.origen_id in (select privado.camino(o.origen_id))
and privado.llega(new.requisito, p.stats)
on conflict do nothing;
else
insert into public.personaje_habilidades
(personaje_id, habilidad_id, origen_id, orden)
select distinct o.personaje_id, new.id, new.origen_id, new.id::int
from public.personaje_origenes o
where new.origen_id in (select privado.camino(o.origen_id))
on conflict do nothing;
end if;
return null;
end $$;
-- Al subir una estadística, los que se acaban de ganar
create or replace function privado.gana_fits() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
insert into public.personaje_fits (personaje_id, fit_id)
select distinct new.id, f.id from public.personaje_origenes o
join public.fits f on f.origen_id in (select privado.camino(o.origen_id))
where o.personaje_id = new.id and not f.oculta
and privado.llega(f.requisito, new.stats)
and not privado.llega(f.requisito, old.stats)
on conflict do nothing;
return null;
end $$;
drop trigger if exists gana_fits on public.personajes;
create trigger gana_fits after update of stats on public.personajes
for each row when (old.stats is distinct from new.stats)
execute function privado.gana_fits();
grant execute on function privado.llega(text, jsonb) to anon, authenticated;
