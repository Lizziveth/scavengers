-- 25. Los dados por nivel, lo que crece con cada ronda y los sets.
-- Se puede ejecutar más de una vez

-- Reglas que el GM cambia en el panel y valen para todas las hojas
create table if not exists public.reglas (
  clave text primary key,
  valor jsonb not null
);
alter table public.reglas enable row level security;
grant select on public.reglas to anon, authenticated;
grant insert, update on public.reglas to authenticated;
drop policy if exists ver on public.reglas;
create policy ver on public.reglas for select to anon, authenticated using (true);
drop policy if exists del_gm on public.reglas;
create policy del_gm on public.reglas for all to authenticated
using ((select privado.es_gm())) with check ((select privado.es_gm()));
-- Lo que vale cada punto de un dado, desde cada nivel
insert into public.reglas values ('dados', '[{"desde": 1, "por": 1},
{"desde": 30, "por": 10}, {"desde": 60, "por": 100}, {"desde": 100, "por": 1000}]')
on conflict do nothing;

-- Al pasar de ronda, lo que crece "por cada ronda" suma una más
create or replace function public.pasar_ronda(hoja bigint, nueva int) returns void
language plpgsql set search_path = '' as $$
declare
  pasan int;
begin
  select nueva - coalesce((ajustes ->> 'ronda')::int, 1) into pasan
  from public.personajes where id = hoja;
  update public.personajes
  set ajustes = ajustes || jsonb_build_object('ronda', nueva) where id = hoja;
  update public.modificadores set valor = greatest(1, least(99, valor + pasan))
  where personaje_id = hoja and valor > 0 and efectos @> '[{"cuando": "ronda"}]';
  update public.modificadores set quedan = least(rondas, quedan - pasan)
  where personaje_id = hoja and encendido and rondas > 0;
  update public.modificadores set encendido = false, quedan = rondas
  where personaje_id = hoja and encendido and rondas > 0 and quedan <= 0;
end $$;
revoke execute on function public.pasar_ronda(bigint, int) from public, anon;
grant execute on function public.pasar_ronda(bigint, int) to authenticated;

-- Cuántas piezas hay que llevar para que un set cuente. Vacío: todas
alter table public.conjuntos add column if not exists pide int check (pide > 0);
drop view if exists public.sets;
create view public.sets with (security_invoker = true) as
select c.*, (select count(*)::int from public.objetos o
  where o.conjunto = c.nombre and not o.oculta) as piezas
from public.conjuntos c;
grant select on public.sets to anon, authenticated;

-- Aim: +1D6 por cada ronda cargada, en las habilidades de Hunter
update public.habilidades h set tipo = 'buff', formula = null,
formula_estado = 'no_lleva', efectos = '[{"que": "suma", "cantidad": "1D6",
"cuando": "ronda", "ambito": {"grupo": ["Hunter"]}}]'
from public.origenes o where o.id = h.origen_id and o.slug = 'archer'
and h.nombre = 'Aim' and h.efectos = '[]';
notify pgrst, 'reload schema';

select h.nombre, h.tipo, h.efectos,
(select count(*) from public.modificadores m where m.habilidad_id = h.id) as en_hojas
from public.habilidades h join public.origenes o on o.id = h.origen_id
where h.nombre = 'Aim' and o.slug = 'archer';
