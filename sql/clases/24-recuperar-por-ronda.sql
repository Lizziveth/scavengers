-- 24. HP Recovery y SP Recovery, en Modificadores. Se encienden y suman al pasar de ronda.
-- Sirve para cualquier habilidad que lleve efectos. Se puede ejecutar más de una vez
alter table public.habilidades
add column if not exists efectos jsonb not null default '[]';
alter table public.modificadores add column if not exists habilidad_id bigint
references public.habilidades (id) on delete cascade;
create unique index if not exists modificadores_habilidad_idx
on public.modificadores (personaje_id, habilidad_id);
create index if not exists modificadores_de_habilidad_idx
on public.modificadores (habilidad_id);

-- Pone en Modificadores lo que hacen las habilidades de una hoja, o de todas
create or replace function privado.modificadores_de(hoja bigint, cual bigint)
returns void language sql security definer set search_path = '' as $$
insert into public.modificadores
(personaje_id, habilidad_id, nombre, origen, fijado, efectos)
select p.personaje_id, h.id, h.nombre, coalesce(o.nombre, 'Habilidades'), true, h.efectos
from public.personaje_habilidades p
join public.habilidades h on h.id = p.habilidad_id
left join public.origenes o on o.id = h.origen_id
where h.efectos <> '[]' and (hoja is null or p.personaje_id = hoja)
and (cual is null or h.id = cual)
on conflict (personaje_id, habilidad_id) do update
set nombre = excluded.nombre, origen = excluded.origen, efectos = excluded.efectos;
$$;
revoke execute on function privado.modificadores_de(bigint, bigint) from public;

create or replace function privado.habilidad_en_hoja() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
if tg_op = 'DELETE' then
delete from public.modificadores
where personaje_id = old.personaje_id and habilidad_id = old.habilidad_id;
elsif new.habilidad_id is not null then
perform privado.modificadores_de(new.personaje_id, new.habilidad_id);
end if;
return null;
end $$;
drop trigger if exists a_modificadores on public.personaje_habilidades;
create trigger a_modificadores after insert or delete on public.personaje_habilidades
for each row execute function privado.habilidad_en_hoja();

create or replace function privado.habilidad_cambiada() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
if new.efectos = '[]' then
delete from public.modificadores where habilidad_id = new.id;
else
perform privado.modificadores_de(null, new.id);
end if;
return null;
end $$;
drop trigger if exists a_modificadores on public.habilidades;
create trigger a_modificadores after update of efectos, nombre on public.habilidades
for each row when (new.efectos <> old.efectos or new.nombre <> old.nombre)
execute function privado.habilidad_cambiada();

-- HP Recovery: 10 de Vida, y desde la primera evolución, un 2 %
update public.habilidades h set formula_estado = 'no_lleva', efectos = '[
{"que": "vida_ronda", "cantidad": 10, "cuando": "base"},
{"que": "vida_ronda", "cantidad": 2, "unidad": "%", "cuando": "evolucion"}]'
from public.origenes o where o.id = h.origen_id and h.efectos = '[]'
and h.nombre = 'HP Recovery' and o.slug = 'espadachin';
-- SP Recovery: la de Mago dice un 10 % del SP total. Las de Priest y Dark Priest no
-- dicen cuánto: llevan un 2 %, como HP Recovery en una evolución
update public.habilidades h set formula_estado = 'no_lleva', efectos = case o.slug
when 'mago' then '[{"que": "sp_ronda", "cantidad": 10, "unidad": "%"}]'::jsonb
else '[{"que": "sp_ronda", "cantidad": 2, "unidad": "%"}]' end
from public.origenes o where o.id = h.origen_id and h.efectos = '[]'
and h.nombre = 'SP Recovery' and o.slug in ('mago', 'priest', 'dark-priest');
select privado.modificadores_de(null, null);
notify pgrst, 'reload schema';

select o.nombre as clase, h.nombre as habilidad,
(select count(*) from public.modificadores m where m.habilidad_id = h.id) as en_hojas
from public.habilidades h join public.origenes o on o.id = h.origen_id
where h.efectos <> '[]' order by 1;
