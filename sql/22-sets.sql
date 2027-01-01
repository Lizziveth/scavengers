-- 22. Los sets: lo que dan cuando llevas todas sus piezas
create table public.conjuntos (
id bigint generated always as identity primary key,
nombre text not null unique,
efecto text not null default '',
-- Lo que suma a la hoja: {"STR": 500, "HP": 2000}
bonos jsonb not null default '{}',
-- Lo que cambia en la calculadora, como en los fits
efectos jsonb not null default '[]',
-- Si es de cartas, sus nombres
cartas text[] not null default '{}',
oculta boolean not null default false,
cambiada timestamptz not null default now()
);
alter table public.conjuntos enable row level security;
grant select on public.conjuntos to anon, authenticated;
grant insert, update, delete on public.conjuntos to authenticated;
create policy ver on public.conjuntos for select to anon, authenticated
using (not oculta or (select privado.es_gm()));
create policy del_gm on public.conjuntos for all to authenticated
using ((select privado.es_gm())) with check ((select privado.es_gm()));
create trigger al_cambiar before update on public.conjuntos
for each row execute function privado.apunta_cambio();
-- Al escribir un set nuevo en un objeto, el set se crea solo
create function privado.crea_conjunto() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
insert into public.conjuntos (nombre) values (new.conjunto) on conflict do nothing;
return null;
end $$;
create trigger crea_conjunto after insert or update of conjunto on public.objetos
for each row when (new.conjunto is not null)
execute function privado.crea_conjunto();
insert into public.conjuntos (nombre)
select distinct conjunto from public.objetos where conjunto is not null;
-- Si un set cambia de nombre o se borra, sus piezas se enteran
create function privado.avisa_a_sus_piezas() returns trigger
language plpgsql set search_path = '' as $$
begin
update public.objetos set conjunto = new.nombre where conjunto = old.nombre;
return null;
end $$;
create trigger avisa_a_sus_piezas after delete or update of nombre on public.conjuntos
for each row execute function privado.avisa_a_sus_piezas();
-- Cada set con cuántas piezas tiene
create view public.sets with (security_invoker = true) as
select c.*, (select count(*)::int from public.objetos o
where o.conjunto = c.nombre and not o.oculta) as piezas
from public.conjuntos c;
grant select on public.sets to anon, authenticated;
-- Los sets salen también en la lista del Panel GM, al final de lo que ya había
do $$
begin
execute 'create or replace view public.panel with (security_invoker = true) as '
|| rtrim(pg_get_viewdef('public.panel'::regclass), ';')
|| ' union all select ''conjuntos'', id, nombre, ''Sets'', oculta, cambiada,
''/mecanicas/objetos?set='' || nombre from public.conjuntos';
end $$;
-- El efecto que ya estaba escrito a mano en la hoja de Katherine
update public.conjuntos set efecto = coalesce((
select c ->> 'efecto' from public.personajes p,
jsonb_array_elements(p.ajustes -> 'conjuntos') c
where c ->> 'nombre' = 'Pureza Inmaculada' limit 1), '')
where nombre = 'Set Pureza';
