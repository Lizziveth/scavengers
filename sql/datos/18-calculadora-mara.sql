-- datos 18. La calculadora de Mara
update public.personajes set ajustes = ajustes ||
'{"multiplicadorDeDado": 10, "elementoAlto": "luz", "afines": ["luz"], '
'"habilidadElegida": "Tiro certero", "tiradas": {"Doble flecha": {"2D10": 0}, '
'"Ataque de Bestia": {"1D20": 0}, "Arrow Chain": {"peso": 0}, '
'"Arrow Sword": {"1D20": 0}, "Mina": {"3D20": 0}, "Blaster": {"1D20": 0}, '
'"Claymore": {"3D20": 0}}}'
where slug = 'mara';
-- En su calculadora, estas dos llevan un × 2 que el texto no dice
update public.personaje_habilidades ph set formula = d.formula
from public.personajes p, public.habilidades h, (values
('Tiro certero', '(DEX + STR) × 2'),
('Impacto de Halcón', '(DEX + LCK) × 2')
) as d (nombre, formula)
where p.id = ph.personaje_id and p.slug = 'mara' and h.id = ph.habilidad_id
and h.nombre = d.nombre;
insert into public.personaje_habilidades
(personaje_id, origen_id, orden, grupo, nombre, efecto, formula, etiquetas,
tipo, critico, donde)
select p.id, o.id, 0, 'Archer', 'Ataque de flecha', 'Un disparo normal con el arco.',
'DEX × ASPD / 3', '{arco,distancia}', 'dano', true, 'calculadora'
from public.personajes p, public.origenes o
where p.slug = 'mara' and o.slug = 'archer';
insert into public.modificadores
(personaje_id, origen, nombre, detalle, control, encendido, valor, rondas, quedan,
fijado, orden, opciones, propio, efectos)
select p.id, d.origen, d.nombre, d.detalle, d.control, d.encendido, d.valor,
d.rondas::int, d.rondas::int, d.fijado, d.orden, d.opciones::text[], d.propio,
d.efectos::jsonb
from public.personajes p, (values
('Archer y Hunter', 'Asalto de bestias', '+100 DEX por cada 30 niveles',
'interruptor', true, 0, null, false, 1,
'{}', false,
'[{"que": "DEX", "cantidad": "suelo(NIVEL / 30) × 100"}]'),
('Archer y Hunter', 'Ataque con mascota', '+50 % cuando ataca tu mascota',
'interruptor', true, 0, null, false, 2,
'{}', false,
'[{"que": "dano", "cantidad": 50, "unidad": "%", "paso": "terceros", '
'"ambito": {"etiquetas": ["mascota"]}}]'),
('Archer y Hunter', 'Concentración', 'Duplica el siguiente disparo', 'interruptor',
false, 0, null, true, 3,
'{}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "final", '
'"ambito": {"etiquetas": ["arco"]}}]'),
('Archer y Hunter', 'Aim', 'Suma 10 por cada punto que saques', 'contador', false,
0, null, true, 4,
'{}', false,
'[{"que": "suma", "cantidad": 10, "ambito": {"etiquetas": ["arco"]}}]'),
('Archer y Hunter', 'Coordinación cazador y bestia', 'Duplica el resultado',
'interruptor', false, 0, null, true, 5,
'{}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "final"}]')
) as d (origen, nombre, detalle, control, encendido, valor, rondas, fijado, orden,
opciones, propio, efectos)
where p.slug = 'mara';
