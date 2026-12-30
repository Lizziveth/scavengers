-- datos 09. La hoja de Katherine Kinker, con los números de su Excel tal cual
insert into public.personajes
(slug, nombre, titulo, apodo, nivel, imagen, identidad, stats, recursos, ajustes)
values (
'katherine', 'Katherine Kinker', null,
'Guardiana de Fab’Huritus, Emisaria de un nuevo dolor', 127, 'retrato-katherine',
'{"edad": "22", "sexo": "F", "genero": "Mujer", "sexualidad": "Pan", '
'"nacimiento": "4 de mayo", "altura": "1,64 m", "peso": "54 kg", '
'"alineamiento": "Chaotic Neutral", "rol": "Tanque", '
'"elementos": "Los ocho naturales, Tiempo y Gravedad", '
'"afiliacion": "Albus Nox Luna, Silbatos del Abismo", '
'"rango": "Retador dracónico, Silbato Blanco", '
'"religion": "Panteón de los Doce Dioses, Gaia", '
'"soundtrack": "Experience, de Ludovico Einaudi"}',
'{"STR": {"base": 20, "nivel": 700, "evo": 100, "bonos": 1446.132}, '
'"AGI": {"base": 20, "nivel": 700, "evo": 260, "bonos": 225}, '
'"DEX": {"base": 10, "nivel": 700, "evo": 280, "bonos": 10}, "CNS": {"base": 9, '
'"nivel": 700, "evo": 220, "bonos": 135.4, "de20": 4000}, "INT": {"base": 17, '
'"nivel": 700, "evo": 380, "bonos": 195.2, "factor": 0.5}, "LCK": {"base": 9, '
'"nivel": 1040, "evo": 150, "bonos": 0}, "CHR": {"base": 15, "nivel": 1000, '
'"evo": 100, "bonos": 0}, "SAB": {"base": 17, "nivel": 4050, "evo": 220, '
'"bonos": 430, "factor": 0.7}, "ATK": {"base": 0, "nivel": 0, "evo": 0, '
'"bonos": 0}, "MATK": {"base": 0, "nivel": 0, "evo": 0, "bonos": 0}}',
'{"vida": {"ahora": 855450, "base": 113, "nivel": 18637, "evo": 16500, '
'"extra": 477200}, "sp": {"nombre": "NE", "ahora": 65178.6, "base": 113, '
'"nivel": 17317, "evo": 16800, "extra": 948.6}, "xp": 0}',
'{"ataque": "propio", "aspd": 6, "movimiento": 7, "critico": 5, '
'"multiplicadorDeDado": 1000, "fitsLibres": ["AGI", "DEX"], '
'"notaDeStats": "INT se divide entre 2 y SAB pierde un 30 %: Bendición del dios '
'yopuka.", "rotulos": {"avatar": "Elementalista y Avatar", '
'"dynara": "Aguja y Dynara"}, "dinero": 3130000, '
'"horas": "4 de 12 horas activas", '
'"conjuntos": [{"nombre": "Pureza Inmaculada", "piezas": "5 piezas", '
'"efecto": "Cada 5 rondas quita los estados alterados negativos. Si no hay '
'ninguno, duplica el acierto del siguiente estado que apliques. Permite lanzar '
'Flash, que aplica Blind durante 2 turnos."}, {"nombre": "Set elemental de '
'cartas", "piezas": "6 cartas", '
'"efecto": "+15 % de daño elemental, sin sumarse a la carta de fuego. De cada 6 '
'habilidades, la última no cuesta NE."}]}'
);
insert into public.personaje_origenes (personaje_id, origen_id, nivel, experiencia)
select p.id, o.id, d.nivel, d.experiencia
from public.personajes p, public.origenes o, (values
('avatar', 114, 35225),
('fallen-guard', 114, 35225),
('xelor', 111, 0),
('yopuka', 99, 14550),
('ifrit', 1, 0),
('dynara', 1, 0),
('brazaletes-kinker', 1, 0)
) as d (origen, nivel, experiencia)
where p.slug = 'katherine' and o.slug = d.origen;
-- Sus habilidades: las de estos orígenes, en el grupo que toca
insert into public.personaje_habilidades
(personaje_id, habilidad_id, origen_id, grupo, orden)
select p.id, h.id, d2.id, coalesce(d.grupo, h.elemento), h.id
from public.personajes p, public.habilidades h, public.origenes o,
public.origenes d2, (values
('elementalista', 'avatar', null),
('espadachin', 'fallen-guard', 'Swordman'),
('crusader', 'fallen-guard', 'Crusader'),
('dark-crusader', 'fallen-guard', 'Dark Crusader'),
('fallen-guard', 'fallen-guard', 'Fallen Guard'),
('xelor', 'xelor', null),
('yopuka', 'yopuka', null),
('ifrit', 'ifrit', null),
('dynara', 'dynara', null),
('brazaletes-kinker', 'brazaletes-kinker', null)
) as d (origen, destino, grupo)
where p.slug = 'katherine' and h.origen_id = o.id
and o.slug = d.origen and d2.slug = d.destino
-- Lo que añadió la hoja de Edevane al Elementalista no es suyo
and (o.slug <> 'elementalista' or h.id <= (select id from public.habilidades
where nombre = 'Wild Fire Devastation'));
insert into public.personaje_fits (personaje_id, fit_id, requisito, efecto)
select p.id, f.id, d.requisito, d.efecto
from public.personajes p, public.fits f, (values
('Fisicoculturismo', '20, 200, 500', null),
('Stamina', '600', 'Te cansas menos al hacer acciones.'),
('Reacción natural', '700', null),
('Movimiento rápido ++', '20, 200, 500', null),
('Manos rápidas', '600', null),
('Meditación', '100, 300, 600', null),
('Armadura ósea', '100, 300, 600', null),
('Piel tosca', '700', null),
('Fuerza energética', '100, 300, 700', null),
('Cambio elemental', '700', null),
('Ingenio', 'Accesorio', null),
('Prospección', 'Orbe', null),
('Reducción crítica', 'Nivel 90', null),
('Carismático', '100', null),
('Reliquias familiares', '100', null),
('Destino familiar', '400, nivel 127', null),
('Brazo derecho, tierra', null, null),
('Brazo izquierdo, fuego', null, null),
('Natura Love', null, null),
('Armonía elemental', null, null),
('Neo Natura Born', null, null),
('Obsidian', null, null),
('Moldeamiento', null, null),
('Sentido sísmico', null, null),
('Extremidad Temporal', null, null),
('Extremidad Gravedad', null, null),
('Maestría Elemental', null, null),
('Maestría en espadas', null, null),
('Excomulgado', null, null),
('Revelación', null, null),
('Camino de la Corrupción', null, null),
('Maestría en guadaña y hoz', null, null),
('Vida a oscuras', null, null),
('Darkness Strength', null, null),
('Virilidad', null, null),
('Potencia', null, null),
('Demostración', null, null),
('Intimidación', null, null),
('Mano a Mano', null, null),
('Combos', null, null),
('Guerreros sin cerebro', null, null),
('Herbolaria', null, null),
('Orientación', null, null),
('Mecánica Xelor', null, null),
('Lenguaje demoníaco para principiantes', null, null),
('Bendición de Xelor', null, null),
('Bendición del dios yopuka', null, null)
) as d (fit, requisito, efecto)
where p.slug = 'katherine' and f.nombre = d.fit;
insert into public.personaje_objetos
(personaje_id, objeto_id, nombre, cantidad, puesto, equipado, mejora, bonos, cartas)
select p.id, o.id, d.nombre, d.cantidad, d.puesto, d.equipado, d.mejora,
coalesce(d.bonos::jsonb, o.bonos, '{}'), d.cartas::jsonb
from public.personajes p, (values
('Casco Pureza', 1, 'Casco', true, 0, null,
'[{"nombre": "Kraken Card", '
'"efecto": "+10 INT y +2.000 MATK. Al recibir un golpe, oleada en 3 × 3 '
'durante 3 rondas."}]'),
('Luminous Jewel', 1, 'Capa', true, 0, null, '[]'),
('Hombreras Pureza', 1, 'Hombreras', true, 0,
'{"HP": 10000, "DEX": 80, "INT": 90, "CHR": 100, "SAB": 80, "noSuma": true}',
'[null]'),
('Coraza Pureza', 1, 'Pechera', true, 0, null,
'[{"nombre": "Carta elemental tierra", "efecto": "+5 % de Vida."}]'),
('Crystal Walker', 1, 'Cinturón', true, 0,
'{"HP": 15000, "STR": 95, "AGI": 105, "DEX": 80, "LCK": 60, "CHR": 50, '
'"noSuma": true}',
'[{"nombre": "Carta elemental agua", "efecto": "+5 % de NE."}]'),
('Pantalón Pureza', 1, 'Pantalón', true, 0,
'{"HP": 15000, "SP": 10000, "STR": 80, "AGI": -70, "CNS": 150, "noSuma": true}',
'[null]'),
('Botas Pureza', 1, 'Botas', true, 0, null,
'[{"nombre": "Carta elemental aire", "efecto": "+15 pies de movimiento."}]'),
('Precious Hands', 1, 'Guantes', true, 0,
'{"HP": 50000, "STR": 115, "CNS": 150, "LCK": 40, "CHR": 95, "noSuma": true}',
'[]'),
('Aguja del Guardatiempo', 1, 'Arma principal', true, 5, null,
'[{"nombre": "Carta elemental rayo", '
'"efecto": "Recupera un 5 % de Vida y NE por ronda."}, null]'),
('Maw of the Void', 1, 'Segunda mano', true, 1, null,
'[null]'),
('Listón de Sekusell', 1, 'Accesorio 1', true, 0, null,
'[null, null]'),
('Amuleto elemental', 1, 'Accesorio 2', true, 0, null,
'[{"nombre": "Carta elemental fuego", '
'"efecto": "+15 % de daño de fuego."}, null]'),
('Anillos de Tinlin', 1, 'Accesorio 3', true, 0,
'{"HP": 150000, "STR": 500, "MOV": "−20 %", "noSuma": true}',
'[]'),
('Obsidian Ring', 1, 'Accesorio 4', true, 0, null, '[]'),
('Furia de Volcán', 1, 'Arma principal', false, 0, null, '[]'),
('Espada gravitacional', 1, 'Arma principal', false, 0, null, '[]'),
('Cartas sin colocar', 1, 'Cartas', false, 0, null,
'[{"nombre": "Maid of Thorns", '
'"efecto": "+25 % a las habilidades elementales, que cuestan un 10 % más. Cada '
'5 rondas, +1 al dado."}, {"nombre": "Shivefant", '
'"efecto": "Ignora cortes y empalamientos con un 80 %. Si falla, evita el '
'sangrado."}, {"nombre": "Primagma Turtle Lord", '
'"efecto": "Dos veces por combate, convierte un ataque perforante en uno '
'normal."}]'),
('Mind gems', 1200, null, false, 0, null, '[]'),
('Power gems', 200, null, false, 0, null, '[]'),
('Speed gems', 200, null, false, 0, null, '[]'),
('Material de Kraken, rango A', 75, null, false, 0, null, '[]'),
('Metal de rango B', 55, null, false, 0, null, '[]'),
('Tinta', 35, null, false, 0, null, '[]'),
('Cuero abisal', 20, null, false, 0, null, '[]'),
('Pedazos de kraken', 10, null, false, 0, null, '[]'),
('Tela de las Profundidades', 5, null, false, 0, null, '[]'),
('Pociones de Mega SP', 3, null, false, 0, null, '[]'),
('Libros de la biblioteca: Dofus, y Dofus y dragones', 2, null, false, 0, null, '[]'),
('Cristal de teleportación a la biblioteca', 1, null, false, 0, null, '[]'),
('Silbato Blanco en forma de espada', 1, null, false, 0, null, '[]'),
('Llave con forma de minutero Xelor', 1, null, false, 0, null, '[]'),
('Chatarra y recursos metálicos', 1, null, false, 0, null, '[]'),
('Traje espacial', 1, null, false, 0, null, '[]'),
('Emblema de Nightfall', 1, null, false, 0, null, '[]')
) as d (nombre, cantidad, puesto, equipado, mejora, bonos, cartas)
left join public.objetos o on o.nombre = d.nombre
where p.slug = 'katherine';

