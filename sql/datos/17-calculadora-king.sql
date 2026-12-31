-- datos 17. Las fórmulas de la calculadora de Edevane y sus bonos
-- Veintisiete fórmulas salen de su Excel. Las tendrá quien use estas habilidades
update public.habilidades h set formula = d.formula, formula_estado = 'lista',
tipo = 'dano', critico = true,
datos = case when d.solo_critico
then h.datos || '[["Crítico", "Solo con crítico"]]' else h.datos end
from public.origenes o, (values
('elementalista', 'Neo Fire', 'INT × 2', false),
('elementalista', 'Fire Road', 'MAYOR × casillas', false),
('elementalista', 'Lagrima Centelleante', 'INT + DEX + STR / 2 + 10.000 × cargas',
false),
('elementalista', 'Mirror Light', 'CHR + cargas × INT × 5 % + dados', false),
('elementalista', 'Wind Sky', 'AGI', false),
('elementalista', 'Spiral Sphere', '(AGI + DEX) × cargas', false),
('elementalista', 'Viento Navaja', 'AGI + dados', false),
('elementalista', 'Windrill Breaker', 'AGI × casillas × golpes', true),
('elementalista', 'Water Shot', 'SAB + dados', false),
('elementalista', 'Rock Blast', 'STR', false),
('elementalista', 'Natural Canon', 'CHR + elementos', false),
('elementalista', 'Tornado de Viento y Fuego', '(INT + AGI) × rondas', false),
('elementalista', 'Dragon Elemental Gigante', 'INT + elemento', false),
('elementalista', 'Dragon Bielemental', '(INT + AGI) × 4', false),
('elementalista', 'Vapor Condensado', 'gasto + dados', false),
('elementalista', 'Steam Eruption', 'INT + SAB + dados + gasto × rondas', true),
('ignemikhal', 'Flama Ingemikhalica', 'INT + STR', false),
('sanctuketsu', 'Oceanic Rush',
'(STR + AGI + DEX + CNS + INT + LCK + CHR + SAB) × 2', false),
('sanctuketsu', 'Rainbow Canon',
'(STR + AGI + DEX + CNS + INT + LCK + CHR + SAB) × 10', true),
('sanctuketsu', 'Rainbow Glade',
'(STR + AGI + DEX + CNS + INT + LCK + CHR + SAB) × 2', true),
('samurai', 'Binding Darkness', '(STR + INT) / 2', false),
('samurai', 'Spirit Blade', '1500', false),
('samurai', 'Rain Of Wisdom', 'INT + AGI / 2 + dados', false),
('samurai', 'Sanguine Blossom', '(STR + INT + dados) / 2', false),
('samurai', 'Raging Inferno', 'STR + INT + SAB + dados', true),
('shogun', 'Shogun Court', '(STR + dados) / 2', false),
('shogun', 'Rugid', 'INT × golpes', false)
) as d (origen, nombre, formula, solo_critico)
where o.id = h.origen_id and o.slug = d.origen and h.nombre = d.nombre;
update public.habilidades set tipo = 'cura', formula = 'SAB + MAYOR × 2',
formula_estado = 'lista' where nombre = 'Water Veil';
-- En su hoja, Ignición es un tercio de INT y sus espadas usan otros bonos
update public.personaje_habilidades ph
set formula = d.formula, etiquetas = d.etiquetas::text[]
from public.personajes p, public.habilidades h, (values
('Ignición', 'INT / 3', null),
('Magnum Break', null, '{elemental,fuego,distancia}'),
('Slash', null, '{espada,katana,distancia}'),
('Bash', null, '{espada,katana,distancia}'),
('Bowling Bash', null, '{espada,katana,distancia}')
) as d (nombre, formula, etiquetas)
where p.id = ph.personaje_id and p.slug = 'edevane' and h.id = ph.habilidad_id
and h.nombre = d.nombre;
update public.personajes set ajustes = ajustes ||
'{"aspd": 5, "movimiento": 6, "elementoAlto": "luz", "afines": ["fuego", '
'"agua", "viento", "planta", "luz", "oscuridad"], '
'"habilidadElegida": "Neo Fire", "tiradas": {"Ignition Blast": {"1D20": 0}, '
'"Inferno": {"2D20": 0}, "Fire Road": {"casillas": 1}, '
'"Mirror Light": {"cargas": 3, "dados": 150}, '
'"Windrill Breaker": {"casillas": 10, "golpes": 10}, '
'"Spiral Sphere": {"cargas": 0}, "Lagrima Centelleante": {"cargas": 0}, '
'"Vapor Condensado": {"gasto": 15000, "dados": 37}, '
'"Steam Eruption": {"gasto": 10000, "dados": 7, "rondas": 5}, '
'"Natural Canon": {"elementos": 0}, '
'"Dragon Elemental Gigante": {"elemento": 0}, "Magnum Break": {"1D6": 0}, '
'"Rugid": {"golpes": 0}}}'
where slug = 'edevane';
insert into public.modificadores
(personaje_id, origen, nombre, detalle, control, encendido, valor, rondas, quedan,
fijado, orden, opciones, propio, efectos)
select p.id, d.origen, d.nombre, d.detalle, d.control, d.encendido, d.valor,
d.rondas::int, d.rondas::int, d.fijado, d.orden, d.opciones::text[], d.propio,
d.efectos::jsonb
from public.personajes p, (values
('Sanctuketsu', 'Primera forma', '+40 % de daño elemental', 'interruptor', true, 0,
null, false, 1,
'{}', false,
'[{"que": "dano", "cantidad": 40, "unidad": "%", "paso": "terceros", '
'"ambito": {"etiquetas": ["elemental"]}}]'),
('Sanctuketsu', 'Segunda forma', '+50 % a todas las estadísticas', 'interruptor',
true, 0, null, false, 2,
'{}', false,
'[{"que": "STR", "cantidad": 50, "unidad": "%"}, {"que": "AGI", '
'"cantidad": 50, "unidad": "%"}, {"que": "DEX", "cantidad": 50, '
'"unidad": "%"}, {"que": "CNS", "cantidad": 50, '
'"unidad": "%"}, {"que": "INT", "cantidad": 50, '
'"unidad": "%"}, {"que": "LCK", "cantidad": 50, '
'"unidad": "%"}, {"que": "CHR", "cantidad": 50, '
'"unidad": "%"}, {"que": "SAB", "cantidad": 50, "unidad": "%"}]'),
('Sanctuketsu', 'Tercera forma', '+2.000 DEF y +1.500 MDEF', 'interruptor', true,
0, null, false, 3,
'{}', false,
'[{"que": "DEF", "cantidad": 2000}, {"que": "MDEF", "cantidad": 1500}]'),
('Dofus e Ignemikhal', 'Dofus púrpura',
'+500 a todas las estadísticas, +50 % en fuego y luz y el doble de NE',
'interruptor', true, 0, null, false, 4,
'{}', false,
'[{"que": "STR", "cantidad": 500}, {"que": "AGI", '
'"cantidad": 500}, {"que": "DEX", "cantidad": 500}, {"que": "CNS", '
'"cantidad": 500}, {"que": "INT", "cantidad": 500}, {"que": "LCK", '
'"cantidad": 500}, {"que": "CHR", "cantidad": 500}, {"que": "SAB", '
'"cantidad": 500}, {"que": "dano", "cantidad": 50, "unidad": "%", '
'"paso": "terceros", "ambito": {"etiquetas": ["fuego", '
'"luz"]}}, {"que": "SPMAX", "cantidad": 100, "unidad": "%"}]'),
('Dofus e Ignemikhal', 'Transformación ancestral',
'Duplica todas las estadísticas. Más Vida con INT y más NE con STR',
'interruptor', true, 0, null, false, 5,
'{}', false,
'[{"que": "STR", "cantidad": 100, "unidad": "%"}, {"que": "AGI", '
'"cantidad": 100, "unidad": "%"}, {"que": "DEX", "cantidad": 100, '
'"unidad": "%"}, {"que": "CNS", "cantidad": 100, '
'"unidad": "%"}, {"que": "INT", "cantidad": 100, '
'"unidad": "%"}, {"que": "LCK", "cantidad": 100, '
'"unidad": "%"}, {"que": "CHR", "cantidad": 100, '
'"unidad": "%"}, {"que": "SAB", "cantidad": 100, '
'"unidad": "%"}, {"que": "HPMAX", '
'"cantidad": "suelo(INT / 400) × 1500"}, {"que": "SPMAX", '
'"cantidad": "suelo(STR / 400) × 1500"}]'),
('Dofus e Ignemikhal', 'Transformación completa', '+100 % en fuego y luz',
'interruptor', false, 0, null, false, 6,
'{}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "terceros", '
'"ambito": {"etiquetas": ["fuego", "luz"]}}]'),
('Dofus e Ignemikhal', 'Resistencia elemental de Azura',
'+2.000 DEF y +1.500 MDEF', 'interruptor', true, 0, null, false, 7,
'{}', false,
'[{"que": "DEF", "cantidad": 2000}, {"que": "MDEF", "cantidad": 1500}]'),
('Elementalista', 'Cambio elemental', 'Suma el 50 % de tu elemento más alto',
'interruptor', true, 0, null, false, 8,
'{}', false,
'[{"que": "base", "cantidad": "MAYOR / 2", '
'"ambito": {"etiquetas": ["otro_elemento"]}}]'),
('Elementalista', 'Neonatus Element', 'Duplica el daño de la siguiente habilidad',
'interruptor', true, 0, null, false, 9,
'{}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["elemental"]}}]'),
('Elementalista', 'Neo Firelight', 'Suma 1.665 a fuego y luz', 'interruptor', true,
0, null, false, 10,
'{}', false,
'[{"que": "suma", "cantidad": 1665, "ambito": {"etiquetas": ["fuego", "luz"]}}]'),
('Elementalista', 'Batalla elemental', 'Ventaja, +100 %. Desventaja, −50 %',
'opciones', false, 0, null, true, 11,
'{"Ninguna","Ventaja","Desventaja"}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["elemental"]}, '
'"cuando": "Ventaja"}, {"que": "dano", "cantidad": -50, "unidad": "%", '
'"paso": "clase", "ambito": {"etiquetas": ["elemental"]}, '
'"cuando": "Desventaja"}]'),
('Elementalista', 'Pureza', 'Duplica el resultado', 'interruptor', false, 0, null,
true, 12,
'{}', false,
'[{"que": "dano", "cantidad": 100, "unidad": "%", "paso": "final", '
'"ambito": {"etiquetas": ["elemental"]}}]'),
('Hada y otros', 'Gracia Iris', '+100 a todas las estadísticas por punto de 1D4',
'contador', false, 3, null, true, 13,
'{}', false,
'[{"que": "STR", "cantidad": 100}, {"que": "AGI", '
'"cantidad": 100}, {"que": "DEX", "cantidad": 100}, {"que": "CNS", '
'"cantidad": 100}, {"que": "INT", "cantidad": 100}, {"que": "LCK", '
'"cantidad": 100}, {"que": "CHR", "cantidad": 100}, {"que": "SAB", '
'"cantidad": 100}]'),
('Hada y otros', 'Purpurina', '+2 % de daño por carga', 'contador', false, 0, null,
true, 14,
'{}', false,
'[{"que": "dano", "cantidad": 2, "unidad": "%", "paso": "clase"}]'),
('Hada y otros', 'Acumulación de potencial', '+2 % de daño por carga', 'contador',
false, 0, null, true, 15,
'{}', false,
'[{"que": "dano", "cantidad": 2, "unidad": "%", "paso": "clase"}]')
) as d (origen, nombre, detalle, control, encendido, valor, rondas, fijado, orden,
opciones, propio, efectos)
where p.slug = 'edevane';
