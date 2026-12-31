-- 15. Equipo y compañeros
alter table public.personaje_objetos
add column efecto text,
add column imagen text;
alter table public.personaje_textos
drop constraint personaje_textos_tipo_check;
alter table public.personaje_textos
add constraint personaje_textos_tipo_check check (tipo in
('capitulo', 'hecho', 'objetivo', 'combate', 'relacion', 'lugar', 'nota',
'companero'));
-- Pone un objeto en un puesto y guarda el que hubiera
create function public.equipar(cual bigint, hueco text) returns void
language plpgsql set search_path = '' as $$
declare
de bigint;
begin
select personaje_id into de from public.personaje_objetos where id = cual;
update public.personaje_objetos set equipado = false
where personaje_id = de and puesto = hueco and equipado and id <> cual;
update public.personaje_objetos set equipado = true, puesto = hueco
where id = cual;
end $$;
revoke execute on function public.equipar(bigint, text) from public, anon;
grant execute on function public.equipar(bigint, text) to authenticated;
