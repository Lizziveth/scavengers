-- 27. Los fits de clase por elemento, y los que solo se ponen a mano.
-- Se puede ejecutar más de una vez
alter table public.fits
-- "Fuego": solo lo ve quien tiene ese elemento. Vacío, todos los de la clase
add column if not exists elemento text,
-- No llega con la clase: lo pone el GM en la hoja que quiera
add column if not exists a_mano boolean not null default false;

-- Con la clase llegan todos menos esos
do $$
declare
  f regprocedure;
  suya text;
begin
  foreach f in array array['public.anadir_origen(bigint, bigint)'::regprocedure,
  'privado.gana_fits()'::regprocedure] loop
    suya := pg_get_functiondef(f);
    if suya not like '%f.a_mano%' then
      execute replace(suya, 'not f.oculta', 'not f.oculta and not f.a_mano');
    end if;
  end loop;
end $$;
create or replace function privado.reparte() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  -- Las habilidades no tienen "a mano": para ellas solo cuenta si está oculta
  no_llega boolean := new.oculta
  or coalesce((to_jsonb(new) ->> 'a_mano')::boolean, false);
  no_llegaba boolean := tg_op = 'INSERT';
begin
  if tg_op = 'UPDATE' then
    no_llegaba := old.oculta
    or coalesce((to_jsonb(old) ->> 'a_mano')::boolean, false);
  end if;
  -- Al editar no hace nada, salvo que no llegara y ahora sí
  if no_llega or not no_llegaba then
    return null;
  end if;
  if tg_table_name = 'fits' then
    insert into public.personaje_fits (personaje_id, fit_id)
    select distinct o.personaje_id, new.id from public.personaje_origenes o
    join public.personajes p on p.id = o.personaje_id
    where new.origen_id in (select privado.camino(o.origen_id))
    and privado.llega(new.requisito, p.stats)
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

-- Las extremidades de Elementalista, una por elemento. En la hoja de quien ya las
-- tenía queda apuntado qué parte del cuerpo era
do $$
declare
  clase bigint := (select id from public.origenes where slug = 'elementalista');
  x record;
begin
  for x in select * from (values
  ('Brazo izquierdo, fuego', 'Extremidad fuego', 'Fuego', 'Brazo izquierdo'),
  ('Brazo derecho, tierra', 'Extremidad tierra', 'Tierra', 'Brazo derecho'),
  ('Pierna Derecha (Agua)', 'Extremidad agua', 'Agua', 'Pierna derecha'),
  ('Pierna Izquierda (Viento)', 'Extremidad viento', 'Viento', 'Pierna izquierda'),
  ('Brazo Izquierdo (Luz)', 'Extremidad luz', 'Luz', 'Brazo izquierdo'),
  ('Extremidad Gravedad', 'Extremidad gravedad', 'Gravedad', null),
  ('Extremidad Temporal', 'Extremidad tiempo', 'Tiempo', null))
  as v (antes, ahora, elemento, parte) loop
    update public.personaje_fits pf set requisito = x.parte
    from public.fits f, public.personajes p
    where f.id = pf.fit_id and p.id = pf.personaje_id and f.origen_id = clase
    and f.nombre = x.antes and pf.requisito is null and p.nivel > 1;
    update public.fits set nombre = x.ahora, elemento = x.elemento
    where origen_id = clase and nombre = x.antes;
  end loop;
  -- Los demás eran de un personaje concreto: se ponen a mano
  update public.fits set a_mano = true where origen_id = clase and nombre in
  ('Natura Fire', 'Natura Light', 'Brazo Derecho (Fuego Primordial)',
  'Sentido sísmico', 'Moldeamiento', 'Obsidian', 'Neo Natura Born',
  'Armonía elemental', 'Natura Love');
  -- Y se van de las hojas recién creadas, que los habían recibido todos
  delete from public.personaje_fits pf using public.fits f, public.personajes p
  where f.id = pf.fit_id and p.id = pf.personaje_id and p.nivel = 1
  and f.origen_id = clase and f.a_mano;
end $$;
-- La de tierra restaba defensa a niveles bajos. Ahora, como dice su texto: 0,1 % por
-- nivel. A niveles altos da lo mismo que antes
update public.fits set efecto = 'Aumenta la resistencia al daño físico en 0,1% por '
|| 'nivel del usuario y, desde el nivel 101, en 0,5% por nivel.',
bonos = '[{"de": "fisica", "que": "reduccion", "unidad": "%",
"cantidad": "max(NIVEL / 10; 10 + (NIVEL - 109) / 2)"}]'
where nombre = 'Extremidad tierra' and bonos::text like '%10 + (NIVEL - 109) / 2%'
and bonos::text not like '%max(%';
notify pgrst, 'reload schema';

select nombre, coalesce(elemento, '') as elemento,
case when a_mano then 'A mano' else 'Con la clase' end as llega
from public.fits where origen_id =
(select id from public.origenes where slug = 'elementalista')
order by a_mano, elemento;
