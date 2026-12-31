-- datos 20. Las clases y razas de la wiki, con el árbol del Mago
insert into public.origenes (slug, tipo, nombre, nombre_en, expandida, nivel, orden)
values
('mago', 'clase', 'Mago', 'Mage', false, 0, 1),
('espadachin', 'clase', 'Espadachín', 'Swordman', false, 0, 2),
('acolito', 'clase', 'Acólito', null, false, 0, 3),
('thief', 'clase', 'Thief', null, false, 0, 4),
('archer', 'clase', 'Archer', null, false, 0, 5),
('bard', 'clase', 'Bard', null, false, 0, 6),
('dancer', 'clase', 'Dancer', null, false, 0, 7),
('striker', 'clase', 'Striker', null, false, 0, 8),
('chairer', 'clase', 'Chairer', null, false, 0, 9),
('gunslinger', 'clase', 'Gunslinger', null, false, 0, 10),
('merchant', 'clase', 'Merchant', null, false, 0, 11),
('evasor', 'clase', 'Evasor', null, true, 0, 12),
('elementalista', 'clase', 'Elementalista', null, true, 0, 13),
('anti-class', 'clase', 'Anti Class', null, true, 0, 14),
('espiritista', 'clase', 'Espiritista', null, true, 0, 15),
('dresser', 'clase', 'Dresser', null, true, 0, 16),
('apreciador', 'clase', 'Apreciador', null, true, 0, 17),
('novato', 'clase', 'Novato', null, true, 0, 18),
('codexcer', 'clase', 'Codexcer', null, true, 0, 19),
-- Las evoluciones del Mago, rama por rama. 200 es Godlike
('sage', 'clase', 'Sage', null, false, 30, 1),
('wizard', 'clase', 'Wizard', null, false, 30, 2),
('blue-mage', 'clase', 'Blue Mage', null, false, 30, 3),
('combat-mage', 'clase', 'Combat Mage', null, false, 30, 4),
('nigromante', 'clase', 'Nigromante', null, false, 30, 5),
('tecnomage', 'clase', 'Tecnomage', null, false, 30, 6),
('white-mage', 'clase', 'White Mage', null, false, 30, 7),
('black-mage', 'clase', 'Black Mage', null, false, 30, 8),
('professor', 'clase', 'Professor', null, false, 60, 1),
('chaman', 'clase', 'Chamán', null, false, 60, 2),
('high-wizard', 'clase', 'High Wizard', null, false, 60, 1),
('fencer', 'clase', 'Fencer', null, false, 60, 1),
('magic-striker', 'clase', 'Magic Striker', null, false, 60, 1),
('necromancer', 'clase', 'Necromancer', null, false, 60, 1),
('engineer', 'clase', 'Engineer', null, false, 60, 1),
('developer', 'clase', 'Developer', null, false, 60, 2),
('mystic', 'clase', 'Mystic', null, false, 60, 1),
('red-mage', 'clase', 'Red Mage', null, false, 60, 2),
('time-mage', 'clase', 'Time Mage', null, false, 60, 1),
('brujo', 'clase', 'Brujo', null, false, 60, 2),
('sorcerer', 'clase', 'Sorcerer', null, false, 100, 1),
('druid', 'clase', 'Druid', null, false, 100, 1),
('warlock', 'clase', 'Warlock', null, false, 100, 1),
('duelist', 'clase', 'Duelist', null, false, 100, 1),
('battle-mage', 'clase', 'Battle Mage', null, false, 100, 1),
('reaper', 'clase', 'Reaper', null, false, 100, 1),
('technomancer', 'clase', 'Technomancer', null, false, 100, 1),
('innovator', 'clase', 'Innovator', null, false, 100, 1),
('celestial-mage', 'clase', 'Celestial Mage', null, false, 100, 1),
('summoner', 'clase', 'Summoner', null, false, 100, 1),
('magus', 'clase', 'Magus', null, false, 100, 1),
('aether-sage', 'clase', 'Aether Sage', null, false, 150, 1),
('animalist', 'clase', 'Animalist', null, false, 150, 1),
('arch-mage', 'clase', 'Arch Mage', null, false, 150, 1),
('spell-blade', 'clase', 'Spell Blade', null, false, 150, 1),
('war-mage', 'clase', 'War Mage', null, false, 150, 1),
('grim-reaper', 'clase', 'Grim Reaper', null, false, 150, 1),
('nanomancer', 'clase', 'Nanomancer', null, false, 150, 1),
('enforcer', 'clase', 'Enforcer', null, false, 150, 1),
('celebrant', 'clase', 'Celebrant', null, false, 150, 1),
('thaumaturgo', 'clase', 'Thaumaturgo', null, false, 150, 1),
('oz', 'clase', 'Oz', null, false, 150, 1),
('aritmetico', 'clase', 'Aritmético', null, false, 200, 1),
('elfo', 'raza', 'Elfo', null, false, 0, 1),
('angel', 'raza', 'Ángel', null, false, 0, 2),
('humano', 'raza', 'Humano', null, false, 0, 3),
('quincy', 'raza', 'Quincy', null, false, 0, 4),
('vampiro', 'raza', 'Vampiro', null, false, 0, 5),
('akuma-no-mi', 'raza', 'Akuma no Mi', null, false, 0, 6),
('xelor', 'raza', 'Xelor', null, false, 0, 7),
('yopuka', 'raza', 'Yopuka', null, false, 0, 8),
('hada', 'raza', 'Hada', null, false, 0, 9),
('selatrop', 'raza', 'Selatrop', null, false, 0, 10)
on conflict (slug) do update set orden = excluded.orden, nivel = excluded.nivel,
expandida = excluded.expandida;
-- De quién viene cada evolución
update public.origenes o set padre_id = p.id
from (values
('mago', 'sage,wizard,blue-mage,combat-mage,nigromante,tecnomage,white-mage'),
('mago', 'black-mage,aritmetico'),
('sage', 'professor,chaman'),
('wizard', 'high-wizard'),
('blue-mage', 'fencer'),
('combat-mage', 'magic-striker'),
('nigromante', 'necromancer'),
('tecnomage', 'engineer,developer'),
('white-mage', 'mystic,red-mage'),
('black-mage', 'time-mage,brujo'),
('professor', 'sorcerer'),
('chaman', 'druid'),
('high-wizard', 'warlock'),
('fencer', 'duelist'),
('magic-striker', 'battle-mage'),
('necromancer', 'reaper'),
('engineer', 'technomancer'),
('developer', 'innovator'),
('mystic', 'celestial-mage'),
('time-mage', 'summoner'),
('brujo', 'magus'),
('sorcerer', 'aether-sage'),
('druid', 'animalist'),
('warlock', 'arch-mage'),
('duelist', 'spell-blade'),
('battle-mage', 'war-mage'),
('reaper', 'grim-reaper'),
('technomancer', 'nanomancer'),
('innovator', 'enforcer'),
('celestial-mage', 'celebrant'),
('summoner', 'thaumaturgo'),
('magus', 'oz')
) as d (padre, hijas)
join public.origenes p on p.slug = d.padre
where o.slug = any (string_to_array(d.hijas, ','));
-- Red Mage es secreta y sale también de Black Mage
update public.origenes set oculta = true,
otro_padre_id = (select id from public.origenes where slug = 'black-mage')
where slug = 'red-mage';
-- Los textos y datos que ya se saben
update public.origenes o set descripcion = coalesce(d.texto, o.descripcion),
ficha = o.ficha || d.ficha::jsonb
from (values
('mago', null, '{"porNivel": {"HP": 10, "SP": 15}}'),
('sorcerer', null, '{
"requisitos": ["Artilugio mágico", "Sortilegio",
"Condensar elementos naturales", "Círculo de hechizos elementales"],
"bonos": {"HP": 2500, "SP": 2500, "STR": 50, "DEX": 80, "CNS": 50, "INT": 50,
"CHR": 20, "SAB": 30},
"porNivel": {"HP": 110, "SP": 210}}'),
('elfo', 'Un pueblo mágico de bosques antiguos. Pueden vivir hasta 750 años y no '
|| 'duermen: entran en trance.', '{
"historia": ["Un pueblo mágico que vive en bosques antiguos y ama la naturaleza, '
'la música y la poesía. Pueden llegar a los 750 años, aunque no crecen al mismo '
'ritmo que un humano.",
"No duermen ni sueñan: entran en trance, y sus ejercicios mentales ocupan ese '
'lugar. Tienden al caos, y más todavía al bien."],
"subrazas": [["Alto elfo", ""], ["Elfo del bosque", ""], ["Elfo oscuro, drow", ""],
["Elfo del mar", ""], ["Elfo hada", ""], ["Elfo pálido", ""]],
"datos": [["Alineación", "Neutral Good"], ["Movimiento base", "70 pies"],
["Ventajas", "Hechizos y sueño"], ["Visión", "Oscuridad, 70 pies"],
["Evoluciones", "6 subrazas"]]}'),
('angel', 'Raza sagrada, creada por Jebús, el Dios de la misma y de todos los '
|| 'acólitos.', '{"evoluciones": 1}'),
('humano', 'La raza más común del mundo moderno, capaz de sobrevivir a cualquier '
|| 'desastre.', '{}'),
('quincy', 'Los hijos del hombre conocido como Su Majestad, con el poder de '
|| 'convocar arcos y flechas de Reishi.', '{
"personaje": "mara", "nota": "la última quincy que queda en su familia",
"historia": ["Los hijos del hombre conocido como [[Su Majestad]]. Son aquellos '
'que fueron seleccionados por esta entidad y su descendencia, que portan el '
'poder de convocar diversos tipos de arcos y flechas de una energía conocida '
'como [[Reishi]].",
"Deben su poder a su rey, y sin él, perderían el acceso a su raza.",
"Aquellos que son los más fuertes y son reconocidos por el [[Rey Quincy]] '
'reciben una Letra, que les otorga un poder único. Además, acceden a una '
'transformación en base a la letra que tienen."],
"datos": [["Alineación", "Legal Bueno o Legal Neutral"], ["Ventajas", ""],
["Visión", ""], ["Evoluciones", ""]]}'),
('vampiro', 'Seres pálidos con una fascinación por la sangre. Unos siguen a la '
|| 'Luna Carmesí y otros a la Luna Azul.', '{"evoluciones": 2}'),
('akuma-no-mi', 'Seres que han consumido una Fruta del Diablo, que les '
|| 'proporciona poderes únicos.', '{}')
) as d (slug, texto, ficha)
where o.slug = d.slug;
-- Quincy ya tiene imagen
update public.origenes set imagen = '/imagenes/mara.webp' where slug = 'quincy';

