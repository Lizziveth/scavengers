-- 26. Lo que se crea en una hoja sale también en la wiki
alter table public.habilidades add column creada_en bigint
references public.personajes (id) on delete set null;
alter table public.objetos add column creada_en bigint
references public.personajes (id) on delete set null;
-- Lo que crea un jugador va a la wiki, pero no a las hojas de los demás
drop trigger reparte on public.habilidades;
create trigger reparte after insert or update of oculta on public.habilidades
for each row when (new.creada_en is null) execute function privado.reparte();
-- Aquí van las habilidades que no son de ninguna clase ni raza
insert into public.origenes (slug, tipo, nombre, orden)
values ('sin-clase', 'poder', 'Sin clase ni raza', 999);
-- "Ángel caído" → angel-caido. Si ya existe, con cuatro letras detrás
create function privado.slug_libre(nombre text, tabla text) returns text
language plpgsql security definer set search_path = '' as $$
declare
s text := trim(both '-' from
regexp_replace(privado.sin_tildes(nombre), '[^a-z0-9]+', '-', 'g'));
hay boolean;
begin
execute format('select exists (select 1 from public.%I where slug = $1)', tabla)
into hay using s;
return case when hay or s = ''
then s || '-' || substr(md5(random()::text), 1, 4) else s end;
end $$;
create function privado.esta_oculto(hoja bigint) returns boolean
language sql stable security definer set search_path = '' as $$
select oculta from public.personajes where id = hoja
$$;
-- Habilidades. Si en esa clase ya hay una con el mismo nombre, se usa esa
create function privado.habilidad_a_la_wiki() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
clase bigint := coalesce(new.origen_id,
(select id from public.origenes where slug = 'sin-clase'));
ya public.habilidades;
begin
select * into ya from public.habilidades h where h.origen_id = clase
and privado.sin_tildes(h.nombre) = privado.sin_tildes(new.nombre);
if privado.esta_oculto(new.personaje_id) or ya.oculta or exists (
select 1 from public.personaje_habilidades
where personaje_id = new.personaje_id and habilidad_id = ya.id) then
return new;
end if;
new.habilidad_id := ya.id;
if ya.id is not null then
return new;
end if;
insert into public.habilidades (origen_id, nombre, tipo, efecto, formula,
formula_estado, critico, datos, etiquetas, creada_en)
values (clase, new.nombre, new.tipo, coalesce(new.efecto, ''), new.formula,
case when new.formula is not null then 'lista'
when new.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end,
coalesce(new.critico, false), new.datos, coalesce(new.etiquetas, '{}'),
new.personaje_id)
returning id into new.habilidad_id;
-- La hoja ya la lee de la wiki: lo repetido se vacía
new.nombre := null; new.tipo := null; new.efecto := null; new.formula := null;
new.critico := null; new.etiquetas := null; new.datos := '[]';
return new;
end $$;
create trigger a_la_wiki before insert or update of personaje_id
on public.personaje_habilidades for each row
when (new.habilidad_id is null and new.donde <> 'calculadora')
execute function privado.habilidad_a_la_wiki();
-- Objetos, lo mismo
create function privado.objeto_a_la_wiki() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
if privado.esta_oculto(new.personaje_id) then
return new;
end if;
select id into new.objeto_id from public.objetos
where privado.sin_tildes(nombre) = privado.sin_tildes(new.nombre)
and not oculta limit 1;
if new.objeto_id is null then
insert into public.objetos
(slug, nombre, puesto, ranuras, efecto, bonos, imagen, creada_en)
values (privado.slug_libre(new.nombre, 'objetos'), new.nombre,
regexp_replace(new.puesto, ' \d$', ''), jsonb_array_length(new.cartas),
new.efecto, new.bonos, new.imagen, new.personaje_id)
returning id into new.objeto_id;
end if;
return new;
end $$;
create trigger a_la_wiki before insert or update of personaje_id
on public.personaje_objetos for each row
when (new.objeto_id is null and new.puesto is distinct from 'Cartas')
execute function privado.objeto_a_la_wiki();
-- Compañeros y aliados, a Historia, Mundo
create function privado.conocido_a_la_wiki() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
clave text := privado.sin_tildes(new.titulo);
begin
if privado.esta_oculto(new.personaje_id)
or exists (select 1 from public.mundo where privado.sin_tildes(nombre) = clave)
or exists (select 1 from public.personajes
where privado.sin_tildes(nombre) = clave) then
return null;
end if;
insert into public.mundo
(slug, tipo, nombre, subtitulo, resumen, contenido, imagen, orden, ficha)
select privado.slug_libre(new.titulo, 'mundo'),
case new.tipo when 'companero' then 'criatura' else 'personaje' end,
new.titulo, nullif(new.datos ->> 'etiqueta', ''), nullif(new.contenido, ''),
new.contenido, new.datos ->> 'imagen', 500,
jsonb_build_array(jsonb_build_array('De la hoja de', p.nombre))
from public.personajes p where p.id = new.personaje_id;
return null;
end $$;
create trigger a_la_wiki after insert or update of personaje_id
on public.personaje_textos for each row
when (new.tipo = 'companero' or new.datos ->> 'que' = 'aliado')
execute function privado.conocido_a_la_wiki();
