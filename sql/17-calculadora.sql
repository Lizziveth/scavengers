-- 17. Lo que necesita la calculadora
-- Qué es una habilidad: elemental, fuego, espada… Cada bono dice a cuáles afecta
alter table public.habilidades
add column etiquetas text[] not null default '{}';
-- En la hoja, vacío quiere decir "las de Mecánicas"
alter table public.personaje_habilidades
add column etiquetas text[],
add column donde text not null default 'ambas'
check (donde in ('ambas', 'hoja', 'calculadora'));
alter table public.modificadores
-- Ninguna, Ventaja, Desventaja. La primera es apagado
add column opciones text[] not null default '{}',
-- Rondas que le quedan ahora mismo
add column quedan int,
add column orden int not null default 0,
-- Si sale de un objeto, solo cuenta cuando está puesto
add column objeto_id bigint
references public.personaje_objetos (id) on delete cascade;
create index modificadores_objeto_idx on public.modificadores (objeto_id);
-- Cambia la ronda, descuenta las que quedan y apaga lo que se acaba
create function public.pasar_ronda(hoja bigint, nueva int) returns void
language plpgsql set search_path = '' as $$
declare
pasan int;
begin
select nueva - coalesce((ajustes ->> 'ronda')::int, 1) into pasan
from public.personajes where id = hoja;
update public.personajes
set ajustes = ajustes || jsonb_build_object('ronda', nueva) where id = hoja;
update public.modificadores set quedan = least(rondas, quedan - pasan)
where personaje_id = hoja and encendido and rondas > 0;
update public.modificadores set encendido = false, quedan = rondas
where personaje_id = hoja and encendido and rondas > 0 and quedan <= 0;
end $$;
revoke execute on function public.pasar_ronda(bigint, int) from public, anon;
grant execute on function public.pasar_ronda(bigint, int) to authenticated;
