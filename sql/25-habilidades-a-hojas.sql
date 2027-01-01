-- 24. Lo que se añade a una clase o raza llega a quien ya la tiene
create function privado.reparte() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
-- Al editar no hace nada, salvo que estuviera oculta y deje de estarlo
if new.oculta or (tg_op = 'UPDATE' and not old.oculta) then
return null;
end if;
if tg_table_name = 'fits' then
insert into public.personaje_fits (personaje_id, fit_id)
select distinct o.personaje_id, new.id from public.personaje_origenes o
where new.origen_id in (select privado.camino(o.origen_id))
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
create trigger reparte after insert or update of oculta on public.habilidades
for each row execute function privado.reparte();
create trigger reparte after insert or update of oculta on public.fits
for each row execute function privado.reparte();
