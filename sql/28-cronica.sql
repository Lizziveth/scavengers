-- 27. La Crónica, sin versiones y con los cambios apuntados solos
alter table public.cronica alter column version drop not null;
-- Las que se publican solas, de madrugada
alter table public.cronica add column automatica boolean not null default false;
-- Lo que ha cambiado desde la última entrada. Una fila por cosa
create table public.cambios (
id bigint generated always as identity primary key,
tabla text not null,
cosa bigint not null,
tipo text not null check (tipo in ('+', '~', '-')),
nombre text not null,
-- Dónde sale en la entrada: "Habilidades de Hunter"
seccion text not null,
categoria text not null,
quien uuid references public.perfiles (id) on delete set null,
cuando timestamptz not null default now(),
unique (tabla, cosa)
);
create index cambios_quien_idx on public.cambios (quien);
alter table public.cambios enable row level security;
grant select, delete on public.cambios to authenticated;
create policy ver on public.cambios for select to authenticated
using ((select privado.es_gm()));
create policy quitar on public.cambios for delete to authenticated
using ((select privado.es_gm()));
create function privado.apunta() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
antes jsonb := case when tg_op <> 'INSERT' then to_jsonb(old) end;
ahora jsonb := case when tg_op <> 'DELETE' then to_jsonb(new) end;
fila jsonb := coalesce(ahora, antes);
-- Lo oculto no se apunta: para los jugadores todavía no existe
estaba boolean := not coalesce((antes ->> 'oculta')::boolean, antes is null);
esta boolean := not coalesce((ahora ->> 'oculta')::boolean, ahora is null);
clase text := (select nombre from public.origenes
where id = (fila ->> 'origen_id')::bigint);
-- Cambios que nadie nota
sin text[] := array['cambiada', 'orden', 'creada_en'];
signo text := case when esta and not estaba then '+' when esta then '~'
when tg_op = 'DELETE' and estaba then '-' end;
begin
if (signo = '~' and antes - sin = ahora - sin) or fila ->> 'tipo' = 'portada'
-- Al borrar una clase se van también las suyas: basta con la clase
or (signo = '-' and clase is null and fila ->> 'origen_id' is not null) then
return null;
end if;
-- Se creó y se borra, o se oculta, antes de publicarlo: no ha pasado nada
delete from public.cambios where tabla = tg_table_name
and cosa = (fila ->> 'id')::bigint
and (signo is null or (signo = '-' and tipo = '+'));
if signo is null or (signo = '-' and found) then
return null;
end if;
insert into public.cambios as c
(tabla, cosa, tipo, nombre, seccion, categoria, quien)
values (tg_table_name, (fila ->> 'id')::bigint, signo,
coalesce(fila ->> 'nombre', fila ->> 'titulo'),
case tg_table_name
when 'origenes' then case fila ->> 'tipo' when 'clase' then 'Clases'
when 'raza' then 'Razas' else 'Otros poderes' end
when 'paginas' then case fila ->> 'tipo' when 'regla' then 'Reglas'
when 'estado' then 'Estados alterados' else 'Glosario' end
when 'habilidades' then 'Habilidades de ' || clase
when 'fits' then 'Fits' when 'objetos' then 'Objetos'
when 'conjuntos' then 'Sets' when 'sesiones' then 'Sesiones'
when 'personajes' then 'Personajes' else 'Mundo' end,
case tg_table_name when 'objetos' then 'Objetos' when 'conjuntos' then 'Objetos'
when 'personajes' then 'Personajes' when 'mundo' then 'Historia'
when 'sesiones' then 'Historia' else 'Mecánicas' end,
(select id from public.perfiles where id = (select auth.uid())))
on conflict (tabla, cosa) do update set
-- Lo nuevo que se retoca sigue siendo nuevo
tipo = case when c.tipo = '+' then '+' else excluded.tipo end,
nombre = excluded.nombre, seccion = excluded.seccion,
quien = excluded.quien, cuando = now();
return null;
end $$;
do $$
declare
t text;
begin
foreach t in array array['origenes', 'habilidades', 'fits', 'objetos', 'paginas',
'conjuntos', 'mundo', 'sesiones'] loop
execute format('create trigger apunta after insert or update or delete
on public.%I for each row execute function privado.apunta()', t);
end loop;
end $$;
-- De las hojas, solo las nuevas y las borradas
create trigger apunta after insert or delete or update of oculta
on public.personajes for each row execute function privado.apunta();
-- Junta lo apuntado en una entrada y la publica. Solo ve lo apuntado el GM
create function public.publica_cambios(su_titulo text default '') returns bigint
language plpgsql set search_path = '' as $$
declare
lineas jsonb;
partes text[];
nueva bigint;
begin
select jsonb_agg(jsonb_build_object('tipo', g.tipo, 'seccion', g.seccion,
'n', cardinality(g.nombres),
-- "Dark Cross, Smite, Rugido y 9 más"
'texto', array_to_string(g.nombres[1:12], ', ') ||
case when cardinality(g.nombres) > 12
then ' y ' || cardinality(g.nombres) - 12 || ' más' else '' end)
order by g.seccion, position(g.tipo in '+~-')) into lineas
from (select tipo, seccion, array_agg(nombre order by id) as nombres
from public.cambios group by tipo, seccion) g;
if lineas is null then
return null;
end if;
-- "Crear Dark Cross y 3 más", o "Crear 5, cambiar 12 y eliminar 2"
select array_agg(g.verbo || ' ' || case when g.todos > cardinality(g.nombres)
then cardinality(g.nombres)::text else g.nombres[1] ||
case when g.todos > 1 then ' y ' || g.todos - 1 || ' más' else '' end end
order by position(g.tipo in '+~-')) into partes
from (select tipo, array_agg(nombre order by id) as nombres,
(sum(count(*)) over ())::int as todos,
case tipo when '+' then 'crear' when '~' then 'cambiar' else 'eliminar' end as verbo
from public.cambios group by tipo) g;
insert into public.cronica
(titulo, categoria, fecha, cambios, publicada, automatica)
values (
coalesce(nullif(trim(su_titulo), ''), overlay(
concat_ws(' y ', nullif(array_to_string(partes[:cardinality(partes) - 1], ', '),
''), partes[cardinality(partes)]) placing upper(left(partes[1], 1)) from 1)),
(select mode() within group (order by categoria) from public.cambios),
-- El día se cierra a las 4:00 de Bogotá
(now() at time zone 'America/Bogota' - interval '4 hours 1 minute')::date,
lineas, now(), (select auth.uid()) is null)
returning id into nueva;
delete from public.cambios where id > 0;
return nueva;
end $$;
revoke execute on function public.publica_cambios(text) from public, anon;
grant execute on function public.publica_cambios(text) to authenticated;
