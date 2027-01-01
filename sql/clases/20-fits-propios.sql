-- 20. Cada jugador puede crear fits naturales desde su hoja. Salen también en Mecánicas.
-- Se puede ejecutar más de una vez
alter table public.fits add column if not exists creada_en bigint
references public.personajes (id) on delete set null;
create index if not exists fits_creada_en_idx on public.fits (creada_en);

-- Sin "cual", lo crea y lo pone en la hoja. Con "cual", cambia uno creado en esa hoja
create or replace function public.guarda_fit_propio(
hoja bigint, cual bigint, su_nombre text, su_peso int, su_efecto text, evolucion_de text
) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
limpio text := regexp_replace(trim(su_nombre), '\s+', ' ', 'g');
pide text := 'Evolución de ' || nullif(trim(evolucion_de), '');
era text;
nuevo bigint;
begin
if not coalesce(privado.puede_editar(hoja), false) then
raise exception 'Esa hoja no es tuya' using errcode = '42501';
end if;
if coalesce(limpio, '') = '' or length(limpio) > 80
or coalesce(trim(su_efecto), '') = '' or length(su_efecto) > 3000
or su_peso not between 0 and 99 then
raise exception 'Faltan datos o son demasiado largos' using errcode = '22023';
end if;
if exists (select 1 from public.fits f where f.id is distinct from cual
and privado.sin_tildes(f.nombre) = privado.sin_tildes(limpio)) then
raise exception 'Ya hay un fit con ese nombre' using errcode = '23505';
end if;
if cual is null then
-- El de un personaje oculto no se enseña en Mecánicas
insert into public.fits (nombre, tipo, peso, requisito, efecto, creada_en, oculta)
values (limpio, 'natural', su_peso, pide, trim(su_efecto), hoja, privado.esta_oculto(hoja))
returning id into nuevo;
insert into public.personaje_fits (personaje_id, fit_id) values (hoja, nuevo);
return nuevo;
end if;
select nombre into era from public.fits
where id = cual and tipo = 'natural' and creada_en = hoja;
if era is null then
raise exception 'Ese fit no se creó en esta hoja' using errcode = '42501';
end if;
update public.fits set nombre = limpio, peso = su_peso, requisito = pide,
efecto = trim(su_efecto) where id = cual;
update public.fits set requisito = 'Evolución de ' || limpio
where tipo = 'natural' and requisito = 'Evolución de ' || era and era <> limpio;
update public.personaje_fits set efecto = null where personaje_id = hoja and fit_id = cual;
return cual;
end $$;
revoke execute on function
public.guarda_fit_propio(bigint, bigint, text, int, text, text) from public, anon;
grant execute on function
public.guarda_fit_propio(bigint, bigint, text, int, text, text) to authenticated;
notify pgrst, 'reload schema';

select 'Los jugadores ya pueden crear fits naturales' as listo;
