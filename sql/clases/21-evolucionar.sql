-- 21. Al evolucionar, la clase anterior pasa a ser la nueva, aunque en la hoja
-- estén dos del mismo camino, como Archer y Hunter. Las habilidades se quedan.
-- Se puede ejecutar más de una vez
create or replace function public.anadir_origen(hoja bigint, nuevo bigint) returns void
language plpgsql set search_path = '' as $$
declare
-- La más avanzada que tenga de ese camino deja su sitio y su nivel a la nueva
era bigint := (select p.origen_id from public.personaje_origenes p
join public.origenes o on o.id = p.origen_id
where p.personaje_id = hoja and p.origen_id in (select privado.camino(nuevo))
order by o.nivel desc, p.nivel desc limit 1);
begin
if era is null then
insert into public.personaje_origenes (personaje_id, origen_id)
values (hoja, nuevo);
else
delete from public.personaje_origenes where personaje_id = hoja
and origen_id <> era and origen_id in (select privado.camino(nuevo));
update public.personaje_origenes set origen_id = nuevo
where personaje_id = hoja and origen_id = era;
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

select 'Las clases ya evolucionan al subir de nivel' as listo;
