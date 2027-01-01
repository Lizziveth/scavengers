-- 22. La Constitución da Vida y la Inteligencia da SP. Antes iba a mano en "Extra".
-- Se puede ejecutar más de una vez

-- Katherine y Mara: los puntos de CNS de su Excel, cada uno en su nivel
update public.personajes set
ajustes = ajustes || '{"constitucion": [200, 200, 250, 50]}',
recursos = jsonb_set(jsonb_set(recursos, '{vida,extra}', '0'), '{sp,extra}', '0')
where slug = 'katherine' and recursos -> 'vida' -> 'extra' = '477200'
and recursos -> 'sp' -> 'extra' = '948.6';
update public.personajes set
ajustes = ajustes || '{"constitucion": [0, 45, 0, 0]}',
recursos = jsonb_set(jsonb_set(recursos, '{vida,extra}', '0'), '{sp,extra}', '0')
where slug = 'mara' and recursos -> 'vida' -> 'extra' = '450'
and recursos -> 'sp' -> 'extra' = '213';
-- Edevane: su Excel no dice en qué nivel puso cada punto. La Vida sigue a mano
update public.personajes set
ajustes = ajustes || '{"constitucionAMano": true}',
recursos = jsonb_set(recursos, '{sp,extra}', '1500')
where slug = 'edevane' and recursos -> 'vida' -> 'extra' = '245380'
and recursos -> 'sp' -> 'extra' = '2700';

-- Mecánicas, Reglas
update public.paginas set contenido = contenido || E'\n\n' ||
'En las demás, con 700 puntos puestos, subir 1 cuesta 20 puntos.'
where slug = 'estadisticas' and contenido not like '%cuesta 20 puntos%';
insert into public.paginas (slug, tipo, nombre, orden, contenido, niveles)
values ('constitucion-e-inteligencia', 'regla', 'Constitución e Inteligencia', 4,
'Cada punto de Inteligencia da 1 de SP, o de NE. Cuenta el total, con bonos y equipo.

La Constitución da Vida. Solo cuentan los puntos que se gastan en ella, y cada uno vale según el nivel en el que se pone:',
'[{"nombre": "0 a 30", "texto": "1 de Vida por punto"},
{"nombre": "31 a 60", "texto": "10 de Vida por punto"},
{"nombre": "61 a 89", "texto": "100 de Vida por punto. Hay que tener 400 puntos al nivel 60"},
{"nombre": "90 a 120", "texto": "1.000 de Vida por punto, 50.000 como máximo. Hay que tener 650 puntos al nivel 90"},
{"nombre": "700 +", "texto": "Desde ahí, cada punto de más da 2.000 de Vida"}]')
on conflict (slug) do nothing;
insert into public.paginas (slug, tipo, nombre, orden, resumen, contenido)
values
('cns', 'termino', 'CNS', 0, 'Constitución. Da Vida, más cuanto más alto es el nivel en que se pone el punto. Está en [[Constitución e Inteligencia]].', ''),
('int', 'termino', 'INT', 0, 'Inteligencia. Cada punto da 1 de SP. Está en [[Constitución e Inteligencia]].', '')
on conflict (slug) do nothing;
update public.paginas set contenido = contenido || E'\n\n' ||
'Todos empiezan con 100, más lo que da su clase en un nivel: un Mago, con 110 de HP y 115 de SP.'
where slug = 'vida-y-sp' and contenido not like '%Todos empiezan con 100%';

select slug, ajustes -> 'constitucion' as constitucion, ajustes -> 'constitucionAMano' as a_mano
from public.personajes where slug in ('mara', 'katherine', 'edevane') order by slug;
