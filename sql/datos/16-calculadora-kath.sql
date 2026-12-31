-- datos 16. La calculadora de Katherine
update public.personajes set ajustes = ajustes ||
'{"ronda": 3, "elementoAlto": "tierra", "afines": ["fuego", "agua", "viento", '
'"tierra", "rayo", "planta", "luz", "oscuridad", "tiempo", "gravedad"], '
'"gruposDeCalculadora": ["Tierra y obsidiana", "Swordman", "Fuego y lava", '
'"Tiempo", "Gravedad", "Hidrolimo", "Mixtos", "Ifrit", "Xelor", "Crusader", '
'"Dark Crusader", "Fallen Guard"], "habilidadElegida": "Obsidian Cascade"}'
where slug = 'katherine';
update public.personajes set ajustes = ajustes ||
'{"tiradas": {"Obsidian Cascade": {"1D10": 7, "dagas": 5}, '
'"Tectonic Drill": {"dados": 0}, "Terra Ring": {"1D20": 0, "enemigos": 1}, '
'"Earthquake": {"3D20": 0}, "Filo de Gaia": {"dados": 0}, '
'"Slash y Bash": {"1D6": 1}, "Bowling Bash": {"3D6": 3}, '
'"Magnum Break": {"1D6": 1}, "Ignition Blast": {"1D20": 1}, '
'"Inferno": {"2D20": 0}, "Tiempo Acumulado": {"cargas": 1}, '
'"Orbes Paralelos": {"1D20": 3}, "Chrono Ruptura": {"1D6": 1}, '
'"Gravity Onslaught": {"dados": 1}, "Ifrit Volcano": {"zonas": 1}, '
'"Meteor Rain": {"meteoros": 1}, "Aguja": {"1D6": 0}, "Suspensión": {"1D4": 1}, '
'"Shield Boomerang": {"peso": 200}, "Pride''s Delirium": {"cortes": 1, '
'"golpes": 2}, "Malediction Fall, área": {"dados": 1}, '
'"Malediction Fall, mono": {"dados": 2}, "Burning Phantom": {"dados": 1}, '
'"Blood Explosion": {"leves": 1, "graves": 1}, "Overbrand": {"sacrificio": 0, '
'"dados": 0}}}'
where slug = 'katherine';
-- Estas salen en la hoja y no en la calculadora
update public.personaje_habilidades ph set donde = 'hoja'
from public.personajes p, public.habilidades h
where p.id = ph.personaje_id and h.id = ph.habilidad_id and p.slug = 'katherine'
and h.nombre in ('Slash', 'Bash', 'Malediction Fall', 'Terreno peligroso',
'Thundershock', 'Ignición', 'Refresh', 'Jabs', 'Ráfaga', 'Uppercut',
'Darkness Recovery', 'Neo Fire', 'Fire Road');
-- Y estas, solo en la calculadora
insert into public.personaje_habilidades
(personaje_id, origen_id, orden, grupo, nombre, efecto, formula, etiquetas,
tipo, critico, donde)
select p.id, o.id, d.orden, d.grupo, d.nombre, d.efecto, d.formula,
d.etiquetas::text[], 'dano', true, 'calculadora'
from public.personajes p, public.origenes o, (values
('fallen-guard', 'Swordman', 70, 'Básicos',
'El ataque normal con el arma, tantas veces como ASPD.',
'STR × ASPD', '{espada,arma,magica}'),
('fallen-guard', 'Swordman', 71, 'Slash y Bash',
'Los dos primeros golpes del espadachín hacen el mismo daño.',
'STR + 1D6', '{espada,arma,magica}'),
('avatar', 'Fuego y lava', 37, 'Ignición', 'Prende fuego al objetivo.',
'INT', '{elemental,natura,natural,distancia,fuego,fuego_tierra}'),
('avatar', 'Mixtos', 303, 'Natural Canon',
'Junta tu elemento más alto con Tierra, Fuego y Viento.',
'MAYOR + STR + INT + AGI', '{elemental,natura,natural,otro_elemento}'),
('fallen-guard', 'Fallen Guard', 304, 'Malediction Fall, área',
'La caída, sobre todos los de la zona.',
'CNS × 3 + dados', '{elemental,oscuridad,espada}'),
('fallen-guard', 'Fallen Guard', 305, 'Malediction Fall, mono',
'La caída, sobre un solo objetivo.',
'CNS × 5 + dados', '{elemental,oscuridad,espada}')
) as d (origen, grupo, orden, nombre, efecto, formula, etiquetas)
where p.slug = 'katherine' and o.slug = d.origen;
insert into public.modificadores
(personaje_id, origen, nombre, detalle, control, encendido, valor, rondas, quedan,
fijado, orden, opciones, propio, efectos)
select p.id, d.origen, d.nombre, d.detalle, d.control, d.encendido, d.valor,
d.rondas::int, d.rondas::int, d.fijado, d.orden, d.opciones::text[], d.propio,
d.efectos::jsonb
from public.personajes p, (values
('Propios', 'Bono de ejemplo', '+15 % de daño en Tierra y obsidiana',
'interruptor', true, 0, null, false, 1,
'{}', true,
'[{"que": "dano", "cantidad": 15, "unidad": "%", "paso": "terceros", '
'"ambito": {"grupo": "Tierra y obsidiana"}}]'),
('Propios', 'Ajuste de INT', '+187 INT, apuntado a mano', 'interruptor', true, 0,
null, false, 2,
'{}', true,
'[{"que": "INT", "cantidad": 187}]'),
('Equipo', 'Anillos de Tinlin', '+1.000 STR, ATK y MATK, +750 AGI, +3 ASPD',
'interruptor', true, 0, 4, false, 3,
'{}', false,
'[{"que": "STR", "cantidad": 1000}, {"que": "ATK", '
'"cantidad": 1000}, {"que": "MATK", "cantidad": 1000}, {"que": "AGI", '
'"cantidad": 750}, {"que": "ASPD", "cantidad": 3}, {"que": "MOV", '
'"cantidad": 5}, {"que": "aparte", "cantidad": "(STR + ATK + MATK) × 10", '
'"nombre": "de daño espiritual por impacto"}]'),
('Equipo', 'Set elemental de cartas', '+15 % de daño elemental', 'interruptor',
false, 0, null, false, 4,
'{}', false,
'[{"que": "dano", "cantidad": 15, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["natural"]}}]'),
('Equipo', 'Set Kalamérico', '+500 de HP y NE. Con su carta, +1.000 ATK y MATK',
'interruptor', false, 0, null, false, 5,
'{}', false,
'[{"que": "HPMAX", "cantidad": 500}, {"que": "SPMAX", '
'"cantidad": 500}, {"que": "ATK", "cantidad": 1000}, {"que": "MATK", '
'"cantidad": 1000}]'),
('Xelor y Aguja', 'Rayo temporal', '+50 % de daño a enemigos con Telefrag',
'interruptor', false, 0, null, true, 3,
'{}', false,
'[{"que": "dano", "cantidad": 50, "unidad": "%", "paso": "clase"}]'),
('Xelor y Aguja', 'Devoción', '+3 en las próximas 3 tiradas', 'interruptor', true,
0, null, false, 4,
'{}', false,
'[{"que": "tirada", "cantidad": 3}]'),
('Xelor y Aguja', 'Sinistro', '+3 a las tiradas de los aliados en 4 × 4',
'interruptor', false, 0, null, false, 5,
'{}', false,
'[{"que": "tirada", "cantidad": 3}]'),
('Xelor y Aguja', 'Distorsión', 'Suma (INT + STR) / 2 a cada ataque',
'interruptor', false, 0, null, true, 6,
'{}', false,
'[{"que": "suma", "cantidad": "(INT + STR) / 2"}]'),
('Xelor y Aguja', 'Ulykke Fab’hurita', '+20 % de daño a seres sagrados o de luz',
'interruptor', false, 0, null, false, 7,
'{}', false,
'[{"que": "dano", "cantidad": 20, "unidad": "%", "paso": "clase"}]'),
('Xelor y Aguja', 'Tic, tac',
'Impar, +30 % de daño. Par, +6 a la retirada de dado', 'automatica', true, 0,
null, false, 8,
'{}', false,
'[{"que": "dano", "cantidad": "suelo(SAB / 150) + 25", "unidad": "%", '
'"paso": "clase", "cuando": "impar", "nombre": "Tic"}, {"que": "dano", '
'"cantidad": -25, "unidad": "%", "paso": "clase", "cuando": "par", '
'"nombre": "Tac"}, {"que": "retirada", "cantidad": "suelo(SAB / 150) + 1", '
'"cuando": "par", "nombre": "Tac"}]'),
('Xelor y Aguja', 'Esfera de Xelor', 'Impar, +2 a tus tiradas. Par, +15 % de daño',
'opciones', false, 0, null, false, 9,
'{"Apagada","Impar","Par"}', false,
'[{"que": "tirada", "cantidad": 2, "cuando": "Impar"}, {"que": "dano", '
'"cantidad": 15, "unidad": "%", "paso": "clase", "cuando": "Par"}]'),
('Xelor y Aguja', 'Guardatiempo', '+10 % de INT por carga', 'contador', false, 0,
null, false, 10,
'{}', false,
'[{"que": "suma", "cantidad": "INT × 10 %"}]'),
('Elementalista e Ifrit', 'Neonatus Element',
'Duplica el daño de la siguiente habilidad', 'interruptor', false, 0, null, true,
1,
'{}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["elemental"]}}]'),
('Elementalista e Ifrit', 'Cambio elemental',
'Suma el 50 % de tu elemento más alto', 'interruptor', false, 0, null, true, 2,
'{}', false,
'[{"que": "base", "cantidad": "MAYOR / 2", '
'"ambito": {"etiquetas": ["otro_elemento"]}}]'),
('Elementalista e Ifrit', 'Batalla elemental',
'Ventaja, +100 %. Desventaja, −50 %', 'opciones', false, 0, null, true, 8,
'{"Ninguna","Ventaja","Desventaja"}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["elemental"]}, '
'"cuando": "Ventaja"}, {"que": "dano", "cantidad": -50, "unidad": "%", '
'"paso": "clase", "ambito": {"etiquetas": ["elemental"]}, '
'"cuando": "Desventaja"}]'),
('Elementalista e Ifrit', 'Influjo lento', '+2 % de crítico por carga, hasta 10',
'contador', false, 0, null, true, 7,
'{}', false,
'[{"que": "critico", "cantidad": 2}]'),
('Elementalista e Ifrit', 'Transformación ancestral',
'+100 % de daño, y otro +100 % en fuego y tierra. +50 % de STR e INT',
'interruptor', false, 0, null, false, 11,
'{}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["elemental"]}}, {"que": "dano", "cantidad": 100, '
'"unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["fuego_tierra"]}}, {"que": "STR", "cantidad": 50, '
'"unidad": "%"}, {"que": "INT", "cantidad": 50, "unidad": "%"}]'),
('Elementalista e Ifrit', 'Transformación completa',
'−35 % de daño recibido, −75 % de oscuridad y maldito. El agua y lo sagrado '
'hacen +200 %',
'interruptor', false, 0, null, false, 12,
'{}', false,
'[{"que": "reduccion", "cantidad": 35, "unidad": "%", '
'"de": "general"}, {"que": "reduccion", "cantidad": 75, "unidad": "%", '
'"de": "oscuridad"}, {"que": "reduccion", "cantidad": 75, "unidad": "%", '
'"de": "maldito"}, {"que": "reduccion", "cantidad": -200, "unidad": "%", '
'"de": "agua"}, {"que": "reduccion", "cantidad": -200, "unidad": "%", '
'"de": "sagrada"}]'),
('Elementalista e Ifrit', 'Rencor ancestral', '+100 % de daño elemental',
'interruptor', false, 0, null, false, 13,
'{}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["elemental"]}}]'),
('Elementalista e Ifrit', 'Obsidian Warrior',
'Duplica la Vida, −40 % de daño recibido y +200 % a tu magia natural',
'interruptor', false, 0, null, true, 15,
'{}', false,
'[{"que": "dano", "cantidad": 200, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["natura"]}}, {"que": "reduccion", "cantidad": 40, '
'"unidad": "%", "de": "fisica"}, {"que": "reduccion", "cantidad": 40, '
'"unidad": "%", "de": "magica"}, {"que": "HPMAX", "cantidad": 100, '
'"unidad": "%"}, {"que": "MOV", "cantidad": -50, "unidad": "%"}]'),
('Elementalista e Ifrit', 'Neo Rockarmor', 'Escudo igual al 80 % de tu Vida',
'interruptor', false, 0, null, true, 14,
'{}', false,
'[{"que": "escudo", "cantidad": "HPMAX × 80 %"}]'),
('Elementalista e Ifrit', 'Obsidian Armor',
'−50 % de daño físico y la mitad de movimiento', 'interruptor', false, 0, null,
false, 16,
'{}', false,
'[{"que": "reduccion", "cantidad": 50, "unidad": "%", '
'"de": "fisica"}, {"que": "MOV", "cantidad": -50, "unidad": "%"}]'),
('Elementalista e Ifrit', 'Peso extra', 'Suma tu SAB a cada ataque', 'interruptor',
false, 0, null, false, 17,
'{}', false,
'[{"que": "suma", "cantidad": "SAB"}]'),
('Fallen Guard', 'Brutal Cutter', '+20 % de daño con el arma', 'interruptor', true,
0, 3, false, 3,
'{}', false,
'[{"que": "dano", "cantidad": 20, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["arma"]}}]'),
('Fallen Guard', 'Inversed Cross',
'+20 % de daño mágico, +2 ASPD, +4 de movimiento', 'interruptor', false, 0, null,
true, 4,
'{}', false,
'[{"que": "dano", "cantidad": 20, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["magica", "elemental"]}}, {"que": "ASPD", '
'"cantidad": 2}, {"que": "MOV", "cantidad": 4}]'),
('Fallen Guard', 'Debour Evils', '+20 % de daño por un estado consumido',
'interruptor', false, 0, null, true, 5,
'{}', false,
'[{"que": "dano", "cantidad": 20, "unidad": "%", "paso": "clase"}]'),
('Fallen Guard', 'Sacrificio por poder',
'+1 % de daño por cada 1 % de Vida que gastes', 'contador', false, 0, null,
false, 20,
'{}', false,
'[{"que": "dano", "cantidad": 1, "unidad": "%", "paso": "clase"}]'),
('Fallen Guard', 'Debo... parar', 'Con el 20 % de Vida o menos, −30 % de daño',
'interruptor', false, 0, null, false, 21,
'{}', false,
'[{"que": "dano", "cantidad": -30, "unidad": "%", "paso": "clase"}]'),
('Fallen Guard', 'Protector de las sombras',
'−1 % de daño recibido por aliado golpeado, hasta 10', 'contador', false, 0,
null, true, 28,
'{}', false,
'[{"que": "reduccion", "cantidad": 1, "unidad": "%", "de": "general"}]'),
('Fallen Guard', 'Shadow Eater', '+1 % de daño de oscuridad por punto consumido',
'contador', false, 0, null, false, 23,
'{}', false,
'[{"que": "dano", "cantidad": 1, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["oscuridad"]}}]'),
('Fallen Guard', 'Inhuman Greed', '[cuánto suma por estado consumido]', 'contador',
false, 0, null, false, 24,
'{}', false,
'[]'),
('Fallen Guard', 'Aura de las sombras', '−15 % de daño espiritual', 'interruptor',
false, 0, null, true, 26,
'{}', false,
'[{"que": "reduccion", "cantidad": 15, "unidad": "%", "de": "espiritual"}]'),
('Fallen Guard', 'Armadura de oscuridad', '−15 % de daño mágico', 'interruptor',
false, 0, null, true, 25,
'{}', false,
'[{"que": "reduccion", "cantidad": 15, "unidad": "%", "de": "magica"}]'),
('Fallen Guard', 'Aura de defensa',
'−40 % de daño a distancia y la mitad de movimiento', 'interruptor', false, 0,
null, true, 22,
'{}', false,
'[{"que": "reduccion", "cantidad": 40, "unidad": "%", '
'"de": "distancia"}, {"que": "MOV", "cantidad": -50, "unidad": "%"}]'),
('Fallen Guard', 'Endure', 'Reduce un 10 % el daño físico y deja moverse',
'interruptor', true, 0, null, false, 19,
'{}', false,
'[{"que": "reduccion", "cantidad": 10, "unidad": "%", "de": "fisica"}]'),
('Fallen Guard', 'Pride’s Delirium',
'Tus defensas bajan a 0 hasta el siguiente golpe', 'interruptor', false, 0, null,
true, 29,
'{}', false,
'[{"que": "sin_defensa", "cantidad": 1}]'),
('Fallen Guard', 'Shade Illusion',
'−30 % en los dos golpes que recibas y −50 % en los que des', 'interruptor',
false, 0, null, true, 27,
'{}', false,
'[{"que": "reduccion", "cantidad": 30, "unidad": "%", '
'"de": "general"}, {"que": "dano", "cantidad": -50, "unidad": "%", '
'"paso": "clase"}]'),
('Fallen Guard', 'Filo Maligno', '−1 ASPD y −3 de movimiento, a ti y al objetivo',
'interruptor', false, 0, null, false, 31,
'{}', false,
'[{"que": "ASPD", "cantidad": -1}, {"que": "MOV", "cantidad": -3}]'),
('A quién atacas', 'Tipo de ser',
'Si es de luz o sagrado, enciende Ulykke Fab’hurita', 'opciones', false, 0, null,
false, 40,
'{"Otro","Luz o sagrado"}', false,
'[]')
) as d (origen, nombre, detalle, control, encendido, valor, rondas, fijado, orden,
opciones, propio, efectos)
where p.slug = 'katherine';
-- Los de un objeto solo cuentan si lo lleva puesto
update public.modificadores m set objeto_id = o.id
from public.personaje_objetos o
where o.personaje_id = m.personaje_id and o.nombre = m.nombre;
-- La carta de fuego suma en el último paso
update public.personaje_objetos o set cartas = (
select jsonb_agg(case when c ->> 'nombre' = 'Carta elemental fuego'
then c || '{"efectos": [{"que": "dano", "cantidad": 15, "unidad": "%",
"paso": "final", "ambito": {"etiquetas": ["fuego"]}}]}' else c end)
from jsonb_array_elements(o.cartas) c)
where o.cartas @> '[{"nombre": "Carta elemental fuego"}]';
