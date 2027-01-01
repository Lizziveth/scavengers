-- Mago y sus evoluciones, parte 1 de 2. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('sage', 'clase', 'Sage', 30, 1, false, false),
('professor', 'clase', 'Professor', 60, 1, false, false),
('sorcerer', 'clase', 'Sorcerer', 100, 1, false, false),
('aether-sage', 'clase', 'Elemental Master', 150, 1, false, false),
('aritmetico', 'clase', 'Aritmético', 200, 1, false, false),
('chaman', 'clase', 'Chamán', 60, 2, false, false),
('druid', 'clase', 'Druid', 100, 1, false, false),
('animalist', 'clase', 'Animist', 150, 1, false, false),
('wizard', 'clase', 'Wizard', 30, 2, false, false),
('high-wizard', 'clase', 'High Wizard', 60, 1, false, false),
('warlock', 'clase', 'Warlock', 100, 1, false, false),
('arch-mage', 'clase', 'Archmage', 150, 1, false, false),
('white-mage', 'clase', 'White Mage', 30, 3, false, false),
('mystic', 'clase', 'Mystic', 60, 1, false, false),
('celestial-mage', 'clase', 'Celestial Mage', 100, 1, false, false),
('celebrant', 'clase', 'Celebrant', 150, 1, false, false),
('combat-mage', 'clase', 'Combat Mage', 30, 4, false, false),
('magic-striker', 'clase', 'Magic Striker', 60, 1, false, false),
('battle-mage', 'clase', 'Battle Mage', 100, 1, false, false),
('war-mage', 'clase', 'War Mage', 150, 1, false, false),
('tecnomage', 'clase', 'Tecnomage', 30, 5, false, false),
('engineer', 'clase', 'Engineer', 60, 1, false, false),
('technomancer', 'clase', 'Technomancer', 100, 1, false, false),
('nanomancer', 'clase', 'Nanomancer', 150, 1, false, false),
('developer', 'clase', 'Developer', 60, 2, false, false),
('innovator', 'clase', 'Innovator', 100, 1, false, false),
('enforcer', 'clase', 'Enforcer', 150, 1, false, false),
('nigromante', 'clase', 'Nigromancer', 30, 6, false, false),
('necromancer', 'clase', 'Necromancer', 60, 1, false, false),
('reaper', 'clase', 'Reaper', 100, 1, false, false),
('grim-reaper', 'clase', 'Grim Reaper', 150, 1, false, false),
('blue-mage', 'clase', 'Blue Mage', 30, 7, false, false),
('fencer', 'clase', 'Fencer', 60, 1, false, false),
('duelist', 'clase', 'Duelist', 100, 1, false, false),
('spell-blade', 'clase', 'Spell Blade', 150, 1, false, false),
('black-mage', 'clase', 'Black Mage', 30, 8, false, false),
('time-mage', 'clase', 'Time Mage', 60, 1, false, false),
('summoner', 'clase', 'Summoner', 100, 1, false, false),
('thaumaturgo', 'clase', 'Thaumaturge', 150, 1, false, false),
('brujo', 'clase', 'Brujo/a', 60, 2, false, false),
('magus', 'clase', 'Magus', 100, 1, false, false),
('oz', 'clase', 'Oz', 150, 1, false, false),
('red-mage', 'clase', 'Red Mage', 60, 9, false, true),
('crimson-mage', 'clase', 'Crimson Mage', 100, 1, false, true)
on conflict (slug) do nothing;
update public.origenes set nombre = 'Elemental Master' where slug = 'aether-sage' and nombre = 'Aether Sage';
update public.origenes set nombre = 'Animist' where slug = 'animalist' and nombre = 'Animalist';
update public.origenes set nombre = 'Archmage' where slug = 'arch-mage' and nombre = 'Arch Mage';
update public.origenes set nombre = 'Nigromancer' where slug = 'nigromante' and nombre = 'Nigromante';
update public.origenes set nombre = 'Brujo/a' where slug = 'brujo' and nombre = 'Brujo';
update public.origenes set nombre = 'Thaumaturge' where slug = 'thaumaturgo' and nombre = 'Thaumaturgo';
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('mago', null::text, null::text, 0, '{"porNivel":{"HP":10,"SP":15}}', null::text),
('sage', 'mago', null::text, 1, '{"porNivel":{"HP":110,"SP":210},"bonos":{"STR":50,"DEX":80,"CNS":50,"INT":50,"CHR":20,"SAB":50,"HP":2500,"SP":2600}}', null::text),
('professor', 'sage', null::text, 1, '{"bonos":{"STR":10,"DEX":150,"INT":140,"AGI":20,"CNS":40,"SAB":60,"CHR":100}}', null::text),
('sorcerer', 'professor', null::text, 1, '{}', null::text),
('aether-sage', 'sorcerer', null::text, 1, '{}', null::text),
('aritmetico', 'mago', null::text, 1, '{}', null::text),
('chaman', 'sage', null::text, 2, '{"bonos":{"STR":20,"DEX":120,"INT":120,"AGI":20,"CNS":70,"SAB":80,"CHR":100}}', null::text),
('druid', 'chaman', null::text, 1, '{}', null::text),
('animalist', 'druid', null::text, 1, '{}', null::text),
('wizard', 'mago', null::text, 2, '{"porNivel":{"HP":100,"SP":300},"bonos":{"INT":150,"DEX":50,"SAB":20,"LCK":10,"HP":1000,"SP":2000}}', null::text),
('high-wizard', 'wizard', null::text, 1, '{}', null::text),
('warlock', 'high-wizard', null::text, 1, '{}', null::text),
('arch-mage', 'warlock', null::text, 1, '{}', null::text),
('white-mage', 'mago', null::text, 3, '{"porNivel":{"HP":150,"SP":270},"bonos":{"DEX":50,"CNS":50,"INT":200,"SAB":30,"LCK":20,"HP":1500,"SP":2000}}', 'Dados mínimos elementales: Elemental débil 6+, Ra (Regen - Esuna) 10+, Raise-Protect-Shell 13+, Ga Ja - Wall - Raise 15+, Arise 17+. Casteos de la clase [White Mage] junto a (Regen - Protect - Shell): 1d6 - Elementales mas débiles (Cura - Dia - Esuna): 1d3 - Clase Ra: 1d6 - Ga, Ja y Wall: 1d10 - Arise: 1d13.'),
('mystic', 'white-mage', null::text, 1, '{}', null::text),
('celestial-mage', 'mystic', null::text, 1, '{}', null::text),
('celebrant', 'celestial-mage', null::text, 1, '{}', null::text),
('combat-mage', 'mago', null::text, 4, '{"porNivel":{"HP":220,"SP":110},"bonos":{"STR":120,"AGI":50,"INT":90,"SAB":30,"HP":2700,"SP":2000}}', null::text),
('magic-striker', 'combat-mage', null::text, 1, '{"bonos":{"STR":150,"AGI":80,"INT":100,"SAB":70,"CHR":50}}', null::text),
('battle-mage', 'magic-striker', null::text, 1, '{}', null::text),
('war-mage', 'battle-mage', null::text, 1, '{}', null::text),
('tecnomage', 'mago', null::text, 5, '{"porNivel":{"HP":135,"SP":150},"bonos":{"DEX":100,"CNS":60,"INT":180,"SAB":70,"HP":2000,"SP":2500}}', null::text),
('engineer', 'tecnomage', null::text, 1, '{}', null::text),
('technomancer', 'engineer', null::text, 1, '{}', null::text),
('nanomancer', 'technomancer', null::text, 1, '{}', null::text),
('developer', 'tecnomage', null::text, 2, '{"porNivel":{"HP":200,"SP":300},"bonos":{"DEX":50,"INT":160,"LCK":50,"CHR":30,"SAB":150,"HP":2200,"SP":4000}}', null::text),
('innovator', 'developer', null::text, 1, '{}', null::text),
('enforcer', 'innovator', null::text, 1, '{}', null::text),
('nigromante', 'mago', null::text, 6, '{"porNivel":{"HP":100,"SP":190},"bonos":{"DEX":50,"CNS":50,"INT":80,"SAB":150,"HP":2000,"SP":2000}}', 'Hellhound: su HP es un tercio del tuyo y su SP, el tuyo. Lich: HP/2 y SP/2. Golem: su HP y su SP son tu HP.'),
('necromancer', 'nigromante', null::text, 1, '{"bonos":{"DEX":100,"CNS":50,"INT":150,"SAB":170}}', null::text),
('reaper', 'necromancer', null::text, 1, '{}', null::text),
('grim-reaper', 'reaper', null::text, 1, '{}', null::text),
('blue-mage', 'mago', null::text, 7, '{"porNivel":{"HP":170,"SP":190},"bonos":{"STR":40,"DEX":60,"INT":80,"SAB":30,"LCK":30,"HP":2300,"SP":1700}}', null::text),
('fencer', 'blue-mage', null::text, 1, '{"porNivel":{"HP":250,"SP":250},"bonos":{"STR":120,"DEX":150,"AGI":100,"INT":90,"CNS":90,"SAB":10,"LCK":20,"CHR":70,"HP":2900,"SP":2500}}', null::text),
('duelist', 'fencer', null::text, 1, '{}', null::text),
('spell-blade', 'duelist', null::text, 1, '{}', null::text),
('black-mage', 'mago', null::text, 8, '{"porNivel":{"HP":100,"SP":250},"bonos":{"DEX":100,"INT":250,"HP":1000,"SP":2000}}', 'Dados mínimos elementales: Elemental débil 6+, Ra 10+, Ga Ja 15+. Casteos de la clase [Black Mage] junto a Toad y Poison: 1d6 - Elementales mas débiles: 1d3 - Clase Ra: 1d6 - Ga, Ja y Death: 1d10.'),
('time-mage', 'black-mage', null::text, 1, '{"porNivel":{"HP":150,"SP":500},"bonos":{"STR":20,"DEX":150,"INT":300,"CHR":50,"SAB":50,"HP":1500,"SP":2500}}', null::text),
('summoner', 'time-mage', null::text, 1, '{}', null::text),
('thaumaturgo', 'summoner', null::text, 1, '{}', null::text),
('brujo', 'black-mage', null::text, 2, '{}', null::text),
('magus', 'brujo', null::text, 1, '{}', null::text),
('oz', 'magus', null::text, 1, '{}', null::text),
('red-mage', 'white-mage', 'black-mage', 9, '{"requisitos":["Ser White Mage y Black Mage a la vez","Nivel 60"]}', 'Si se obtienen las habilidades de Aero-Terra al evolucionar a MYSTIC, estas también obtienen su versión VERS.'),
('crimson-mage', 'red-mage', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Mago
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('SP Recovery', 'pasiva', 'Restaura tu SP por Turno. (10% del SP total) (La recuperación solo funciona en caso de no hacer nada en el turno, acciones como castear o usar magia de cualquier tipo desactiva esta función)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sight', 'utilidad', 'Revelas la ubicación de entes invisibles.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Casteo","1D3"]]'),
('Fire Bolt', 'dano', 'Hechizo elemental en forma de Fuego.', 'INT + 1D3', 'lista', '{elemental,fuego}', '[["Categoría","Activa"],["Casteo","1D3"]]'),
('Thunder Bolt', 'dano', 'Hechizo elemental en forma de Trueno.', 'INT + 1D3', 'lista', '{elemental,rayo}', '[["Categoría","Activa"],["Casteo","1D3"]]'),
('Cold Bolt', 'dano', 'Hechizo elemental en forma de Hielo rígido.', 'INT + 1D3', 'lista', '{elemental,agua}', '[["Categoría","Activa"],["Casteo","1D3"]]'),
('Fire Wall', 'dano', 'Hechizo elemental de barrera en forma de Fuego que proteje/bloquea los ataques de los enemigos y los daña.', 'INT + 1D3', 'lista', '{elemental,fuego}', '[["Categoría","Activa"],["Casteo","1D3"]]'),
('Soul Strike', 'dano', 'Hechizo que envía energía espiritual para atacar al objetivo. Está skill hace daño adicional a los undeads.', 'INT + 1D3', 'lista', '{}', '[["Categoría","Activa"],["Casteo","1D3"]]'),
('Nepal Bass', 'dano', 'Hechizo que inflige daño al enemigo desde una distancia considerable con el poder de la energía psicokinetica.', 'INT + 1D3', 'lista', '{}', '[["Categoría","Activa"],["Casteo","Instacast"]]'),
('Thunder Storm', 'dano', 'Hechizo de área: Tormenta de Truenos que dañan al enemigo en un área predeterminada.', 'INT + 1D6', 'lista', '{elemental,rayo}', '[["Categoría","Activa"],["Casteo","1D3"]]'),
('Frost Driver', 'dano', 'Hechizo de área: Daña al enemigo con el poder elemental del agua con probabilidad de congelar al objetivo en un área determinada.', 'INT + 1D3', 'lista', '{elemental,agua}', '[["Categoría","Activa"],["Casteo","Instacast"]]'),
('FireWorks', 'dano', 'Hechizos elementales juntados (Fire Bolt, Thunder Bolt, Cold Bolt) que provocan daño y una variedad de debuffs al enemigo. Cada efecto elemental tiene un 30% de aplicarle el debuff propio del elemento (Quemadura, Parálisis y Congelado).', 'INT + 3D3', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Casteo","1D3"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'mago' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Sage
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Fenómeno Atmosférico', 'pasiva', 'Al invocar un fenomeno atmosferico, aumenta en un 15% la potencia de tus hechizos de dicho elemento.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Abracadabra', 'pasiva', 'Copia y reserva habilidades que hayan sido impactadas al usuario, las cuales no serán efectivas si no contienen el intermediario apropiado (Ejemplo: Espada).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cancelar casteo', 'pasiva', 'Suprime la emisión de la habilidad arrojada recientemente por el sabio (No requiere tirada).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Free Cast', 'pasiva', 'Permite moverse mientras se castea.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Double Cast', 'buff', 'Crea 2 círculos de casteo que pueden ser utilizados para disminuir turnos preparando un hechizo o como doble habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Paseo celestial', 'buff', 'Erige un pasillo de rocas alrededor del usuario que funciona tanto como protección como encerramiento. Al hacer un mínimo contacto con éstas, se activan haciéndose aún más afiladas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Volcano', 'utilidad', 'Permite la formación de un volcán.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tormenta', 'utilidad', 'Permite la formación de una tormenta.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spell Shield', 'buff', 'Conforma una barrera mágica que cubre de energías.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Land Protector', 'buff', 'Conforma una barrera que evita todas las habilidades terrenales (De área).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dispell', 'cura', 'A través de la misma se logra la eliminación de estados, buffs y debuffs de más de 3 turnos (Ejemplo: Frenezy - Steel Body). Además de poder deshacer ciertas maldiciones y efectos varios (Por tirada).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spell Breaker', 'debuff', 'Anula la estructura del casteo de una habilidad en específico del oponente, absorbiendo adyacente a ello su SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Llamado salvaje', 'utilidad', 'Transformación a determinado animal: Modo oso. Modo águila. Modo lobo. Modo simio.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aura arcoíris', 'buff', 'Hechizo que invoca elementalmente una bendición o una catástrofe. Se utiliza dice 20 para determinar si será bendición (Arriba de 10) o catástrofe (Abajo de 10). Así mismo, a través de un pick, se podrá conocer de qué tipo elemental será, los cuales pueden ser: Agua. Fuego. Viento. Tierra. Electricidad.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'sage' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Professor
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Mitícologo', 'pasiva', 'Al enfrentarse a seres mágicos, la INT y SAB del Professor aumenta en un valor determinada por la especie. A su vez, incrementa su M.ATK.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Detector Elemental', 'pasiva', 'El Professor utiliza sus conocimientos para confirmar el elemento de un objetivo, así como sus posibles debilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Conocer de Magia', 'utilidad', 'El Professor es capaz de aprender y crear hechizos mágicos con mayor facilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Deluge', 'utilidad', 'Permite la formación de una ola o agua en el terreno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tornado', 'utilidad', 'Permite la formación de un tornado en el terreno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Eartquake', 'utilidad', 'Permite la formación de picos de tierra en el terreno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Elemental Sphere', 'dano', 'Creas un cristal elemental que aplica daño del elemento. Necesitas de una gema común para esta habilidad. Los elementos disponibles son (Fuego, Agua, Viento, Rayo y Tierra).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Elemental Endow', 'utilidad', 'Permite imbuir las [Elemental Sphere] en equipo/armas y brindarles dicho elemento de manera temporal.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Elemental Convertor', 'utilidad', 'Permite cambiar el elemento imbuido por [Elemental Endow].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Conversion E. Magia', 'utilidad', 'Permite mediante un [SD] cambiar el elemento de un objetivo. Requiere que el objetivo cuente con un elemento. Además, tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blinding Mist', 'debuff', 'Creas una misteriosa niebla que proteje de ciertos ataques en una zona de 4x4, además, aplica el estado [Blind] a los enemigos dentro de la zona.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Double Magia', 'buff', 'Permite al Professor castea una habilidad mágica y que esta se active dos veces.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fiber Lock', 'dano', 'Lanza una telaraña mágica de 5x5 que a los enemigos afectados, les aplica el estado [Inmobilize].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Foresight', 'buff', 'Reduce los siguientes 5 casteos a la mitad. Los casteos fijos en -1. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Indulge', 'cura', 'Consumes un 10% de tu HP para regenerar tu SP en un 30%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Mind Breaker', 'dano', 'Lanzas un potente hechizo [HD] con el cual entras en la mente del objetivo para alterarlo, incrementando su M.ATK en un 20%, pero reduciendo su defensa mágica en un 30%. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Soul Exhale', 'utilidad', 'Mediante un [SD] el Professor intercambia su SP con el de un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Soul Siphon', 'debuff', 'Mediante un [SD] y tras esto, el objetivo perderia un 10% de su SP. Esta habilidad se mejora al nivel 100, pues del 10% para a un 30%. A demás, esta habilidad al nivel 80, aplica daño de forma verdadera (Al HP) igual al SP robado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hocus Pocus', 'cura', 'Utilizas un ademán extraño para utilizar este hechizo tan raro. Tienes un 50% de utilizar/aprender (durante el combate) un hechizo mágico de cualquier clase de la rama mago menor a trascendido de forma aleatoria (Solo podrías aprender un máximo de 5 hechizos) o, en el otro 50% que se utilicen/aprendan uno de los efectos de Hocus Pocus, el aprendizaje se pierde al usarlos. [13+]. Beast Hypnosis: Aplica el estado [Hipnosis] solo a seres de tipo animal/bestia/monstruo. Lock Pocus: Aplica el estado [Provoke] sobre un objetivo, siendo capaz de elegir a quien se lo aplicas y contra que lo aplicas. Hocus Coma: El usuario queda a 1 de HP y SP, pero se cura de cualquier estado alterado negativo que posea. Además, gana un turno extra de ataque y defensa durante 3 rondas. Gold Digger: Hechizo que aumenta la ganancia de dinero u aplica ganandia monetaria al terminar el combate de forma victoriosa. Grampus Morph: Lanzas un hechizo mediante un [SD] que cambia la forma del objetivo en un monstruo aleatorio. [Tiene sus detalles]. Gravity: Aplica el estado [Gravity]. Monster Reaper: Hechizo que al ser lanzado sobre un animal/bestia/monstruo, asegura un objetivo relativamente raro al derrotarlo. Mono Cell: Hechizo que hace que el siguiente ataque lanzado, solo afecte a melee. Rejunevenetion: Recupera SP y SP totalmente. Suicide: El usuario comete suicidio, quedando K.O de forma instantanea. * Nota: Rejuvenention y Suicide se usan automaticamente al salir en la ruleta', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Magic Rod', 'utilidad', 'Al conocer una habilidad con [Abra Cadabra], puedes anularla y robar el SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Phenomena Atmosphere', 'dano', 'Se lanza una habilidad clímatica sobre el terreno que hace daño elemental, esta habilidad se ve potenciada si se utilizan los efectos de terrenos respectivos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Pyschic Wave', 'dano', 'Lanzas ondas de magia psiquica que daña al objetivo en cono, aplicando [Confuse], hace daño de tipo psiquico.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Crystal Dust', 'dano', 'Generas una tormenta de cristales que se lanza a los objetivos aplicando cortes con un 20%, de efectuarse, aplica también el estado [Sangrado Grave]. Si se usan con los cristales de [Elemental Sphere] toman dicho elemento.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hazard Trio', 'dano', 'Se utilizan 3 hechizos de tipo bolt (Viento, Tierra, Luz, Oscuridad y Planta se incluyen) y se lanzan hacia un objetivo aplicando daño desgarrante del elemento. El desgarrante es un 15% y dura 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ally Energia', 'buff', 'Permite conectar con el SP de un aliado/alumno y utilizarlo como catalizador/potenciador, aumentando la potencia/área de sus hechizos en un 30% durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Light Escense', 'dano', 'Creas una espada de luz que se lanza sobre un enemigo, aplicando el estado [Stun] y anclandolo durante 5 turnos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Darkness Escense', 'dano', 'Creas una espada de oscuridad que se lanza sobre un enemigo, aplicando el estado [Silencio] durante 5 turnos, adempas de hace daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Mental Strike', 'dano', 'Lanzas un hechizo de tipo psiquico, que al impactar reduce el dado de ataque de un objetivo en -1 durante 2 rondas. Además de hace daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Elemental Fusion', 'buff', 'Utilizas dos círculos de casteo para generar magia de dos elementos diferentes, lanzando ambos hechizos para combinarlos en uno solo, brindando una nueva habilidad que se lanza en el campo de batalla o sobre un enemigo. (20 NATURAL - REDUCIBLE HASTA 17) Esta habilidad cuenta con detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'professor' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Sorcerer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Pacto de Elementales', 'pasiva', 'El Sorcerer tiene la capacidad de pactar con seres elementales tanto de poco como de gran nivel para ser invocados a futuro.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Spirit Sympathy', 'pasiva', 'Incrementa el HP/SP del espiritu invocado, al igual que sus valores de ATK y M.ATK.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Elemental Action', 'pasiva', 'El espíritu invocado cuenta con un turno propio. Además, se puede usar para que el espíritu sea comandado por el Sorcerer.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Insignia Elemental', 'pasiva', 'El Sorcerer tiene la capacidad de crear insignas elementales que aplica en el campo de batalla, las cuales puede crear según diferentes elementos que conozca/posea. Las mismas poseen un máximo de tres niveles. Cada insignia tiene un efecto de 3x3, las cuales tiene el efecto de boostear un 50% su elemento contrario. Cada insignia puede curar o hacer 1% de daño cada turno según el elemento usado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Raíces de Conocimiento', 'pasiva', 'Reduce en 1 ronda el tiempo de canalización (C.F) de habilidades de invocación o creación de espíritus. Además, la primera vez que se invoca un espíritu en combate, este gana un escudo elemental que reduce una fuente de daño según el espíritu.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Arrullo', 'debuff', 'Aplica [Sueño Profundo]. (SD)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Diamond Dust', 'dano', 'Lanza un potente viendo gélido que golpea con el elemento agua en una zona de 7x7. Tiene un 20% de aplicar [Cristalización].', null::text, 'pendiente', '{elemental,agua}', '[["Categoría","Activa"]]'),
('Earth Grave', 'dano', 'Se generar lanzas picadas de tierra sólida que se originan desde el suelo en un área de 7x7 aplicando daño de tierra. Tiene un 40% de aplicar [Sangrado Grave].', null::text, 'pendiente', '{elemental,tierra}', '[["Categoría","Activa"]]'),
('Electric Walk', 'dano', 'Crea una destello electrico detrás del usuario que aplica daño de rayo. Esta habilidad se puede usar al caminar, dejando una estela electrica que daña a los oponentes que pisen esa zona.', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"]]'),
('Extreme Vacuum', 'utilidad', 'Crea un torbellino que inmobiliza a los enemigos en un área de 4x4.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fire Strike', 'dano', 'Se genera unas (2d5) llamas mágicas que se lanzan a hacia los enemigos en un área de 7x7. Pueden aplicar [Burn V].', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Poison Cloud', 'dano', 'Genera una nube tóxica de elemento veneno que aplica daño en área de 7x7. Además, esta si bien no aplica [Poison] reduce las resistencias sobre el estado y aumenta el nivel del estado de aplicarse.', null::text, 'pendiente', '{elemental,veneno}', '[["Categoría","Activa"]]'),
('Poison Burst', 'dano', 'Explota veneno en un objetivo único, aplicando daño y otorgando el estado [Posion V].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Pyshic Wave', 'dano', 'Lanza una onda de energía psíquica con este tipo de daño en objetivos dentro de un 7x7.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Furia Psiquica', 'buff', 'Reduce en 1 ronda el tiempo de canalización (C.F) de habilidades de invocación o creación de espíritus. Además, la primera vez que se invoca un espíritu en combate, este gana un escudo elemental que bloquea una fuente de daño.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spell Fist', 'dano', 'Encantas en tu mano los hechizos de elementales de tipo Bolt para atacar a melee.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Striking', 'buff', 'Incrementas el poder de un arma mediante encantamientos, si tiene elemental endow, incrementa el daño base del arma.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Varetyr Spear', 'dano', 'Crea una lanza de viento que se lanza hacia una zona de 7x7 para hacer daño. Tiene un [30%] de aplicar [Stun].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Warmer', 'cura', 'Crea una luz que te cura y cura en área de 7x7 a los aliados. Además previene de los estados: [Frozen, Escarchado, Scorch, Burn, Silence, Stun y Cristalization].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Call Aqua', 'utilidad', 'Mediante un [C.F] de 1 ronda, se invoca a un espíritu de elemento agua llamado Aqua. Se puede invocar otro espíritu al sucitar su nombre en el canto de la habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Call Ignis', 'utilidad', 'Mediante un [C.F] de 1 ronda, se invoca a un espíritu de elemento fuego llamado Ignis. Se puede invocar otro espíritu al sucitar su nombre en el canto de la habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Call Tera', 'utilidad', 'Mediante un [C.F] de 1 ronda, se invoca a un espíritu de elemento tierra llamado Tera. Se puede invocar otro espíritu al sucitar su nombre en el canto de la habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Call Ventus', 'utilidad', 'Mediante un [C.F] de 1 ronda, se invoca a un espíritu de elemento viento llamado Ventus. Se puede invocar otro espíritu al sucitar su nombre en el canto de la habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Elemental Change', 'dano', 'El Sorcerer es capaz de cambiar el atributo al momento de efectuar el daño de una habilidad elemental.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Spirit Control', 'utilidad', 'Permite cambiar el estado del espíritu entre: Pasivo, Defensivo u Ofensivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Insignia', 'utilidad', 'Crea una insignia de un elemento. Se necesita una piedra elemental de dicho elemento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Elemental Shield', 'buff', 'Crea una barrera con un elemento u elementos para protegerse asi mismo o a su equipo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Elemental Break', 'debuff', 'Crea un debuffo elemental que reduce las resistencias de un elemento sobre un objetivo en 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Peace of Natura', 'buff', 'Utilizando el concepto de bendición del crítico del Sabio, el Sorcerer libera el poder elemental de los elementos que conoce para crear un efecto conjunto de dichos elementos para ayudar en batalla y a sus aliados. [20 NATURAL E IREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico y Crítico inverso"]]'),
('Apocalipse of Natura', 'dano', 'Utilizando el concepto de catástrofe del crítico del Sabio, el Sorcerer libera el poder elemental de los elementos que conoce para liberar una catástrofe de diversos elementos naturales para hacer mucho daño además de devastar el terreno. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico inverso y Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'sorcerer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Chamán
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Creación de Totem', 'pasiva', 'Permite crear totems como media acción. Requiere de madera y una daga o cuchillo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Contrato Espiritual', 'pasiva', 'Permite al Cháman pactar con los espíritus y entes para su futura invocación. Necesita una aceptación de ambas partes.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Shinkigame', 'utilidad', 'Permite la invocación del espíritu contratado y/o pactado por [Contrato Espiritual]. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Llamado Del Terreno', 'utilidad', 'El Chamán realiza un llamado para invocar a un espíritu y demás seres de la naturaleza según el terreno donde se encuentre el usuario. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Invocación Ancestral', 'utilidad', 'Permite la invocación de un espíritu de tiempos remotos mediante el gasto de un totem. [15+] No se puede invocar a más de un Espíritu Ancestral a la vez.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('¡Aparece, Héroe Elemental!', 'utilidad', 'El Cháman gasta una ronda en invocar a un héroe elemental que acude en apoyo de su invocador. [15+] Para llamar a este héroe elemental, debes haber sido bendecido por Gaia. Y, para invocar a otros, debes haberlos pactado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sucesión de Poder', 'utilidad', 'El Cháman puede transferir la autoridad sobre su espíritu a otro jugador. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Totem Primario', 'dano', 'Requiere el sacrificio de 2 totems y el 20% de HP y SP del Cháman. Se creara un totem, que quien lo posea, al lanzar una habilidad o ataque elemental, esta tomará su forma primigenia, aumentando drásticamente todos sus valores. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Totem Helbredelse', 'buff', 'Le otorgas magia a este Totem para que otorge una zona de curación constante a los aliados en 5x5 de HP y SP a coste de la energía del Chamán. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Nextornitorium Totem', 'utilidad', 'Se le confiere energía al totem, para luego de 1 ronda como C.F. este tenga la capacidad de aplicar TP a una zona designada dentro de 15x15, tomando como centro la ubicación actual del usuario. Además, el Chamán decide a que personas y/u objetos serán teletransportados. [12+] 1 Persona [+1 cada 300 de INT-CNS Natural] / 3 Objetos [+1 cada 50 de INT Natural]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Totem de Protección', 'buff', 'Se le carga energía natural en conjunto a una alabanza hacia Gaia, que tras 5 turnos (No Haste, ni similares, ni summons, ni pets) otorgara en una zona de 6x6 una protección del 50% a los ataques físicos durante 4 rondas. [CD: 3 rondas] [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Totem Acelerado', 'buff', 'En una zona de 3x3 otorga el estado [Frenzy] a los aliados dentro de esta área por 2 rondas. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Totem Caótico', 'debuff', 'Se le llena de energía negativa a este totem, el cual mediante una tirada HD [15+ mínimo], se le otorga a un objetivo el estado [Caos], además de otros tres estados alterados (Parálisis - Sueño - Debilidad - Quemadura - Veneno - Silencio - Berserk) al azar.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Totem Enredado', 'debuff', 'Un totem de forma diferente. De este se generan raíces que atrapan a los enemigos cercanos con el fin de aprisionar a los oponentes. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Totem De Rabia', 'dano', 'Se utiliza un totem que se lanza en una zona designada de 4x4, liberando energía elemental que daña de forma consecutiva a los objetivos dentro de la zona durante 5 turnos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Totem Envidioso', 'debuff', 'Se utiliza un totem para invertir (de ser posible) los estados beneficiosos de un objetivo mediante una tirada SD. [13+ mínimo]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Totem Consecuente', 'buff', 'Se le otorga un efecto basado en la magia aplicada en el totem, pudiendo aplicar solo el estado o efecto alterado del hechizo dentro del totem en un objetivo. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Totem Observador', 'dano', 'Se lanza a un totem a una zona alejada donde no llegue la vista del Chamán, para que mediante su magia, compartan visión. Usado con un 16+, otorga visión verdadera.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Polymerización', 'buff', 'Acata la fusión entre 2 almas para conformar un nuevo espíritu renovado, aumentando así sus poderes y obteniendo habilidades dependiendo del material de fusión. Los dos entes deben ser aptos para dicha fusión. Se recomienda utilizar esta habilidad entre H.E. [20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'chaman' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Wizard
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Shadow hand', 'utilidad', 'Creas una mano sombría que se solidifica. Con un máximo de 3 SH por turno. (5+:1 / 10+:2 / 15+: 3). En defensa se requiere de un 13+. Las manos tienen el mismo valor de [CNS] del Wizard, con un máximo de 8 manos en total. Tiene un costo de 5% de SP por ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fire Pillar', 'dano', 'Casteas un pilar de fuego en una zona del terreno que causa (Matk +1d20) de daño de fuego.', 'MATK + 1D20', 'lista', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Jupiter Thunder', 'dano', 'Casteas magia de trueno para crear una esfera eléctrica que empuja y causa daño (matk +1d6 cada 10 pies empujados max:60)', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"]]'),
('Ice wall', 'buff', 'Conjuras una pared de hielo que resiste 50% de tu mana.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Meteor Storm', 'dano', 'Conjuras una tormenta de meteoritos que causan daño fuego en área y pueden aturdir (Matk por meteoro impactado + 1d10 para calcular los meteoros que caen) (50% stun)', 'MATK * 1D10', 'lista', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Storm Gust', 'dano', 'Se conjura una tormenta invernal que causa daño de agua y tiene probabilidad de congelar además de empujar a los enemigos en la zona (Matk + 3d6) (60% congelar).(se puede castear con Dd 5+)', 'MATK + 3D6', 'lista', '{elemental,agua}', '[["Categoría","Activa"]]'),
('Sense', 'utilidad', 'Te permite identificar las características y elementos de un enemigo. Dado mínimo 5+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Wind Storm', 'dano', 'Casteas una tormenta de viento que causa daño mágico de viento y puede dejar el estado Bleeding. (30%(Int + 3d20)', 'INT + 3D20', 'lista', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Waterball', 'dano', 'Se conjura una magia de agua en forma de esferas que causan 10 impacto (20%matk x impacto) Si se está cerca de una zona con agua los impacto se duplican y el hechizo cuesta la mitad de mana.', 'MATK * 20% * impactos', 'lista', '{elemental,agua}', '[["Categoría","Activa"]]'),
('Quagmire', 'utilidad', 'Se conjura una zona pantanosa de 2x2 en una parte del escenario que crea arenas movedizas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Amplificación Mágica', 'buff', 'Te tomas un turno para cargar y aumentar 60% el daño del siguiente hechizo que lances.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('SightTrasher', 'dano', 'Si [Sight] ha sido casteado de forma pasiva esta habilidad al detectar un enemigo creará una onda mágica de fuego que revelará e impactar a quien descubra.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Lord of Vermilion', 'dano', 'Tras castea durante varios turnos,, conjuras el llamado de los truenos creando un círculo de casteo en la zona de impacto donde se desatará el conjuro creando una tormenta de relámpagos que causan daño de viento (Matk + 1d10 el dado se repite cada 3+)(aturde con una posibilidad del 80%)(daño 2d de 10). [20 natural e irreducible]', 'MATK + 1D10', 'lista', '{elemental,viento}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'wizard' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- High Wizard
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Reacción elemental en cadena', 'pasiva', 'Tus hechizos elementales aplican estado elemental. Aumenta un 20% de daño o lo reduce. Por cada elemento generado en un enemigo, ganas 5% de daño de ese elemento.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Puntos mágicos', 'pasiva', 'Cada habilidad exitosa de HW, genera un punto mágico, con un máximo de 10.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Magia Poderosa', 'pasiva', 'Cada habilidad de la clase HW requiere un [13] como mínimo para ser utilizada, y sus críticos requiere la existencia de 5 [Puntos Mágicos].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Soul drain', 'debuff', 'Te permite absorber el SP de otro objetivo. 16+ (20%)(No gastas SP)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ganbantein', 'utilidad', 'Te permite eliminar o interferir una habilidad que afecte el terreno. (10+)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Nepal Vulcan', 'dano', 'Ocasiona 10 impactos de [Int enemiga] + (1d6 por cada 250 de int tuyas)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Campo gravitacional', 'debuff', 'Creas un campo que aplica gravedad. [Int+cons enemiga/2] Impide skills que movimiento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Magic Crash', 'dano', 'Impacto de magia pura. [Media acción, defensa u ataque] En defensa puede detener una skill que no supere tu INT, en ataque aplica solo la mitad. [máximo 3 impactos por turno]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Magic Rocket', 'dano', 'Dañas a un solo objetivo en línea recta. Daño igual a la mitad de tu SP. Explota al contacto, añade carga mágica. * Cuando un hechizo golpea a un objetivo o varios, genera +1 por objetivo impactado. Cada + suma un 2% el daño mágico. [Máximo 10 cargas](15+ para usarse)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cañon mágico elemental', 'dano', 'Cargas durante un turno un elemento de algún hechizo, para luego lanzar un cañon mágico a un solo objetivo. [1 carga por elemento, el daño aumenta dependiendo de los turnos de cargados]. [40% de INT+1d6 por cañón] Puedes gastar 5 puntos de carga mágica para recuperar SP.(puedes crear un cañon cada 4 en el dado)(cada cañon toma 8% sp)', '(INT * 40% + 1D6) * cañones', 'lista', '{}', '[["Categoría","Activa"]]'),
('Magic Shield', 'buff', 'Creas un escudo mágico que te defiende de habilidad mágicas. No es a distancia.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Nube de polvo', 'dano', '(Tierra en área) Lanzas mucho polvo mágica que explota al tener como mínimo 3 enemigos en el area. [Int+agi enemiga/2]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Diluvio', 'dano', 'Generas una gran cantidad de agua que se concentra en una esfera que lanzas en area. [+5% x cada 20% de hp/sp faltante del enemig + mi int]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Francotirador mágico', 'utilidad', 'El rango de hechizos a +1. [5% de prob crítica para tus hechizos] *1 punto de carga mágica para aumentar a +5% la probabilidad)1 de 6 rondas', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fiery blade', 'dano', 'Hechizo que pega en línea de 3 frente al mago, daño de fuego que causa quemadura extrema. [INT+SAB x 1d3](critico x 1d6) * Daño de quemadura equivalente al 10% INT del HW', 'INT + SAB * 1D3', 'lista', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Lighting Saber', 'dano', '(Rayo) causa como daño fijo 2k y lanza un ataque en cadena que rebota en un enemigo como 5 veces. (Aumenta el 20% por rebote) Es melee. * Con puntos de carga mágica aumenta 1 rebote.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ice arrow', 'dano', 'Conjuras una flecha de hielo en una zona en forma de cruz, los objetivos impactador obtienen escarchado. [-1 en tirada, +1 por cada 200 de int] [SUB+3D6] * Si gastas 4 puntos, cambia SAB por INT', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sacred Impact', 'dano', 'Magia de luz que crea un circulo de casteo en el cielo del cual salen diversas cadenas de luz que impactan a los enemigos en area. [Se castea por 3 turnos] El enemigo anclado recibira 50%+ de daño mágico * Por 3 cargas, recibe daño igual a [20% de INT por turno](Casteo es de 1d10, menos Magic Crash)', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Zona 0', 'utilidad', '(Oscuridad) Creas un circulo de casteo donde no se puede usar skill.Dura 1 turno. (Cooldown de 5 rondas) Cuesta 50% de SP', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Wind''s Chaos', 'dano', 'Creas un circulo de casteo que libera vientos huracanados que causan daño y reposicionan a los enemigos. [3d20]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Magma Storm', 'dano', 'Generas 3 circulos de casteo encima de ti, de los cuales salen cañones de magma. (Cada critico elemental cuesta 5 pts de carga mágica)Cada impacto puede ir a un enemigo en area. [INT2] + Ïncurable en 50% Las skills mágicas críticas en area puede afectar el terreno.', 'INT * 2', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Absolute Zero', 'debuff', 'Casteo alrededor tuyo que congela a los enemigos. Insta cast, No causa daño, pero causa Cristalización: 60% + de daño rayo y viento, congelado de 3 turnos. +15 para salir del estado. 20 * 4 cuadros al rededor del caster', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Combustible caotico', 'buff', '(Tierra) Afecta al terreno, vuelves una zona de puro combustible que cuando cae un hechizo mágico en esa zona, explota y genera el doble de daño a todos que esten dentro', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Bobina de Rélampago', 'dano', '[20] Creas 5 circulos de casteo al rededor de una zona, del cual sale un rayo rebotante que puede pegar a un solo objetivo o varios. [25% de paralisis por impacto] [4k de daño fijo] [20% de INT por cada impacto] + paralisis por 3 turnos. [+15 para salir del estado]', '4000 + INT * 20%', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Eclipse', 'dano', '(oscuridad) Generas un circulo de casteo en el cielo que asemeja a un eclipse, donde se acumula 10% dele status mayor de cada objetivo en la batalla, se lanza solo a 1 objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Todd', 'buff', '(Luz) Daño sobre el tiempo, generas un circulo de casteo de luz, que replica con doble de poder el ultimo hechizo lanzado. Por 3 turnos', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Typhoon', 'dano', '(Viento) Generas un círculo de casteo en el suelo, que se libera como una tormenta de viento potente que hace mucho daño a los enemigos dentro del área.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'high-wizard' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Warlock
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Magia Poderosa', 'utilidad', 'Baja a 12+.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Reading Spell Book', 'pasiva', 'El Warlock es capaz de imbuir en magia un libro en blanco para hacerlo propio y poder guardar sus hechizos allí. Al hacer esto, el WL libera estos hechizos sin requerir de casteo. Tiene un máximo de 5 hechizos que puede guardar en su libro en cualquier momento. Además, según la calidad del libro, podrá almacenar magias más poderosas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Radius', 'pasiva', 'Incrementa el rango de las habilidades del Warlock, además, reduce el tiempo de casteo de las mismas, sin contar el C.F.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Intensification', 'pasiva', 'Aumenta el poder de los ataques de categoría espiritual, además de reducir en gran cantidad su consumo de SP.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Recognized Spell', 'pasiva', 'Al aumentar una ronda fija la carga de cualquier hechizo que poseas, eres capaz de expandir los horizontes de tu poder y liberar dicho hechizo con su mayor potencial de daño.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Magia Apta', 'pasiva', 'El WL es capaz de decidir si atacar a un objetivo o al escenario, pudiendo aplicar ambos efectos en caso de no especificar. Al atacar al terreno, este recibe un efecto según el elemento o tipo de daño usado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Encadenación Mágica', 'pasiva', 'Al encadenar de 3 ataques mágicos a más, obtiene un punto extra de [Puntos Mágicos]. Además, aumenta su daño de forma pasiva si encadena elementos del mismo tipo o contrarios entre sí. Solo funciona por habilidad, no por hits.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Maná Absortion', 'buff', 'Permite canalizar su maná de forma más compleja, para recuperar una mayor cantidad de magia al usar esta habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Drain Life', 'dano', 'Lanza un ataque de magia hacia un objetivo con un ataque hacia su espíritu o cuerpo mediante la oscuridad mágica, absorbiendo parte del daño causado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Exponencia', 'buff', 'Permite amplificar el efecto de la habilidad lanzada duplicando su valor, a cambio de un turno entero de casteo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Break Shield', 'debuff', 'Lanza una fuerza mágica una barrera/escudo mágico de igual o menor poder al del WL, para eliminar dicha barrera.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Soul Expansion', 'dano', 'Lanza una potente ataque de categoria espiritual de larga distancia hacia un enemigo y tiene un 20% de provocar [Stun].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('White Imprision', 'utilidad', 'Canalizas magia al rededor de un enemigo en un 3x3 encapsulandolo en un cristal. Impidiendo su desplazamiento. Al estar encerrado, solo puede ser atacado con ataques mágicos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Stasis', 'debuff', 'Genera una zona de maná de 6x6, en donde todos las personas dentro, incluida el WL, son incapaces de realizar cualquier tipo de casteo o carga.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Marsh of Abyss', 'debuff', 'Lanza una maldición mágica sobre un objetivo, en donde reduce altamente su [AGI], además de reducir su evasión y defensa física según la [INT] del Warlock.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Crimson Rock', 'dano', 'Invoca meteoritos ardientes para hacer [Daño Caótico] de elemento fuego a un objetivo y a sus alrededores.', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Hell Inferno', 'dano', 'Crea una llama infernal sobre el objetivo y sus alrededores para aplicarle daño de elemento fuego y sombra. Además de aplicarle [Burn VII].', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Astral Comet', 'debuff', 'Invoca mediante una cantidad de turnos, un meteorito gigante que ataca a todos los enemigos en un rango de 15x15. Aplicando daño neutro a todos los enemigos y [Veneno Mágico] que reduce el SP gradualmente. [18+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Frost Misty', 'dano', 'Lanza una niebla congenlante a todos los enemigos aplicando daño de dicho elemento, además todos los afectados reciben el estado de [Freezing].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Jack Frost', 'dano', 'Realiza picos de hielo gigantes sobre un objetivo y el terreno a su alrededor para aplicar daño de este elemento y aplicarle [Sangrado Grave].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Thunder Enervation', 'dano', 'Del suelo se produce una explosión electrica que hace daño de rayo y tiene un 30% de hacer que las habilidades de los afectados se lancen hacia la posición incorrecta.', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"]]'),
('Volt Spear', 'dano', 'Creas un rayo condensado de magia de trueno que se lanza en línea recta y atraviesa a los enemigos, cada enemigo impactado aumenta en un 15% el daño del siguiente objetivo.', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"]]'),
('Sienna Execrate', 'debuff', 'Se lanza mediante un [SD] un dado de petrificación por una ronda a un objetivo, y si hay objetivos cercanos, estos reciben el mismo efecto en una zona de 3x3.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Earth Strain', 'dano', 'Eleva una parte del terreno para luego, impactar con esta misma el suelo y hacer daño del elemento tierra. Si la zona posea un estado, este se duplica hacia los objetivos ignorando sus defensas o inmunidades.', null::text, 'pendiente', '{elemental,tierra}', '[["Categoría","Activa"]]'),
('Stone Edge', 'buff', 'Elevas picos de tierra hacia enemigos del aire a rápida velocidad para dañarlos y evitar que puedan volar si son alcanzados. Esta habilidad solo se puede lanzar hacia arriba y pose un margen de rango desde 2x2 a 5x5.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Radiant Beam', 'dano', 'Lanza un potente rayo de luz condensando hacia un oponente que lo perfora y elimina estados beneficiosos. Este ataque va en línea recta, pero puede ser usado en abanico.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('White Rain', 'dano', 'Se crean esferas de magia de luz que caen del cielo como pequeñas agujas que hacen daño a los enemigos y pueden ser anclados, además de recibir sangrado III.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Pressure Cyclone', 'debuff', 'Canaliza la magia latente del ambiente para crear una zona de turbulencia que impide el accionar correcto de ataques físicos, y que produce cortes de aire.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gale Strom', 'dano', 'Mediante magia de viento, lanzas un torbellino de este elemento que al impactar o absorber a uno o más personajes, les disminuyes su ASPD y VdM.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Abyss Bloom', 'debuff', 'Se crea una flor negra en el escenario que abarca un 5x5, al estallar, libera energía oscura que elimina regeneraciones, y en caso de no poseerlas, impide la curación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sinbind', 'dano', 'Mediante magia de oscuridad, lanzas un ataque de daño fijo de este elemento, de baja potencia, pero que reduce mucho la M.DEF del afectado en un 60%.', null::text, 'pendiente', '{elemental,oscuridad}', '[["Categoría","Activa"]]'),
('Elemental Summon', 'utilidad', 'Permite invocar esferas de magia elemental condensada según el elemento a cantar. (3) [+1 cada 250 de INT]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tetra Vortex', 'dano', 'Usando el poder del Ether, evocas el poder de los cuatro elementos primordales para atacar dando un hit potente por elemento hacia el enemigo, causando un daño devastador. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Ancestral Maná', 'buff', 'Canalizando durante 2 rondas como C.F (IRREDUCIBLE), te conectas directamente con las líneas ley, manifestando un poder mágico que tu cuerpo sea capaz o no de soportar, que, al cantar un elemento mágico, tipo de daño o magia neutral, se libera un potente ataque arcano que supera los límites de la actualidad. En caso no contar con el SP necesario, el WL caerá K.O, con 4 rondas hasta poder intentar ser revivido. [20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'warlock' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- White Mage
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Regenerator', 'pasiva', 'Si se inicia con una tirada de [15+] el White Mage obtiene regeneración de HP en forma permanente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Defensa arcana', 'pasiva', 'Recibes 20% menos de daño de los ataques mágicos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cure', 'cura', 'Alivia durante 5 turnos los estados Bleeding, poison, silence.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cura', 'cura', 'Cura a un objetivo con magia de luz. [M.Atk + 3D6]', 'MATK + 3D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Curaga', 'cura', 'Cura mucho a un objetivo y a los objetivos alrededor de si en cruz. [M.Atk3]', 'MATK * 3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Curaja', 'cura', 'Restaura masivamente el HP de un objetivo y todos los objetivos alrededor de el. [M.Atk5]', 'MATK * 5', 'lista', '{}', '[["Categoría","Activa"]]'),
('Raise', 'cura', 'Levanta a un objetivo en KO restaurando 50% de su HP y SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Arise', 'cura', 'Levanta a un objetivo en KO restaurando 100% de su hp', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Reraise', 'cura', 'Otorga el estado [Angel]. Al caer en K.O el objetivo se restaura con 50% de HP y SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Regen', 'buff', 'Otorga regeneración de 5% de HP y SP por turno a un objetivo durante 10 turnos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Protect', 'dano', 'Causa el estado de [Protect]. Otorga 50% de [Armor Class].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Protectja', 'buff', 'Otorga el estado de [Protect] potenciado en un 100%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shell', 'buff', 'Otorga el estado [Shell], que reduce 50% el daño mágico durante 5 turnos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shellja', 'buff', 'Otorga el estado [Shell ]en cruz y solo afecta a aliados.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Wall', 'buff', 'Crea una barrera con [Protect] y [Shell] a distancia.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Esuna', 'cura', 'Remueve los estatus: Stone, Blind, Confuse, Silence, Berserk, Toad, Poison, Sleep, Immobilize, Disable.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dia', 'dano', 'Lanza un ataque no elemental hacia un objetivo de tipo undead/demon que le es efectivo. Solo es efectivo contra estos seres, al resto le hace un tercio del daño original.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Diara', 'dano', 'Castea un ataque no elemental aún más potente. M.ATK * 2', 'MATK * 2', 'lista', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Diaga', 'dano', 'Castea una estrella de luz que se crea sobre el objetivo y en cruz que causa daño no elemental y aplica [Blind]. (M.ATK * 3)', 'MATK * 3', 'lista', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Diaja', 'dano', 'Castea sobre el objetivo una gran estrella de 8 puntas que hace mucho daño no elemental en un área muy grande al rededor del objetivo. (M.ATK * 5)', 'MATK * 5', 'lista', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Holy', 'dano', 'Magia de luz que ataca con un rayo santo. Se castea sobre un objetivo durante un turno. [20]', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'white-mage' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Mystic
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Defense Boost', 'pasiva', 'Reduce en un 5% los daños físicos recibidos. Aumenta cada 10 niveles en 5% hasta un máximo del 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Manafont', 'pasiva', 'Recupera un 10% del HP al realizar la acción de moverse. Esta habilidad requiere que el Mystic solo se mueva, realizar una habilidad al caminar niega este efecto.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ignore Weather', 'pasiva', 'Ignora las condiciones clímaticas y del terreno al momento de desplazarse o comenzar un casteo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Poder Místico', 'pasiva', 'Otorga +2 en tiradas SD del Mystic y solo su rama de clase. No aplica para [Induration].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Surecast', 'buff', 'Estado que permite al Mystic realizar casteos sin interrupciones de su al rededor. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Heal Increase', 'buff', 'Aumenta la potencia de curas en 20% durante 2 rondas. Media acción. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aero', 'dano', 'Castea un tornado en cruz que aplica daño al rededor del mismo. [M.ATK + 3d6]', 'MATK + 3D6', 'lista', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Aera', 'dano', 'Castea un tornado aún más intenso en un único objetivo. [M.ATK * 2]', 'MATK * 2', 'lista', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Aeroga', 'dano', 'Castea un torbellino que se crea sobre el objetivo y en cruz que causa mucho daño de viento y el estado [Confuse]. [M.ATK * 3]', 'MATK * 3', 'lista', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Aeroja', 'dano', 'Castea un inmenso tornado que ocaciona daño de viento en un área muy grande al rededor del objetivo. [M.ATK * 5]. Aplica [Confuse].', 'MATK * 5', 'lista', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Terra', 'dano', 'Castea un pico de roca en cruz que aplica daño al rededor del mismo. [M.ATK + 3d6]', 'MATK + 3D6', 'lista', '{elemental,tierra}', '[["Categoría","Activa"]]'),
('Terrara', 'dano', 'Castea un pico de roca aún más intenso en un único objetivo. [M.ATK * 2]', 'MATK * 2', 'lista', '{elemental,tierra}', '[["Categoría","Activa"]]'),
('Terraga', 'dano', 'Castea diversos picos de roca que se crea sobre el objetivo y en cruz que causa mucho daño de tierra y el estado [Sangrado]. [M.ATK * 3]', 'MATK * 3', 'lista', '{elemental,tierra}', '[["Categoría","Activa"]]'),
('Terraja', 'dano', 'Castea un violento crecimiento de pilares y picos de roca y tierra que ocaciona daño de viento en un área muy grande al rededor del objetivo. [M.ATK * 5]. Aplica [Sangrado].', 'MATK * 5', 'lista', '{elemental,viento,tierra}', '[["Categoría","Activa"]]'),
('Umbra', 'debuff', 'Robas la vista de los objetivos, reduciendo la tasa de éxito de sus ataques físicos. Aplica [Blind]. Durante 2 rondas. SD. w/: Aplica un 30% de reducción en el éxito de ataques mágicos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Empowerment', 'debuff', 'Absorbe SP del objetivo en un 15%. Se puede utilizar en habilidades mágicas para mermar su poder o cancelar el hechizo con [12+]. w/: Impide la utilización de energía (SP, Stamina, NE, etc.) sobre una habilidad determinada que queda bloqueada durante 5 rondas. Dicha habilidad debe de ser conocida o vista por el Mystic.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Invigoration', 'debuff', 'Absorbes un 10% del HP del objetivo. Tiene sus detalles según el tipo de objetivo. SD. [15+] w/: Aumenta a 15%. Además, aplica [Sangrado Grave].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Belief', 'buff', 'Aplicas magia mística para hacer creer al objetivo en una creencia falsa. Aplica [Fé], aumenta el valor de [Faith] en 10. SD. Durante 3 rondas. [13+] w/: El objetivo te ve a ti como su deidad y te hará caso en lo que dure su estado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Disbelief', 'debuff', 'Aplicas magia mística para arrebatar la creencia del objetivo, impidiendo que este realice ataques sobre ti. Reduce el valor de [Faith] en 15%. Aplica [Incredulidad]. SD. Durante 3 rondas. [13+] w/: Aumenta el arrebato de la creencia, aplicando [Melancólico] sobre el objetivo, haciendo que este tan triste que no atacara a ningún objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Corruption', 'debuff', 'Transformas a el objetivo seleccionado en un muerto viviente mediante magia mística. Aplica [Undead]. SD. Durante 2 rondas. w/: Imposibilita el habla normal del objetivo, hablando como un zombie, impidiendo el casteo o uso de habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Quiescence', 'debuff', 'Roba el habla de los objetivos, impidiendo el casteo de habilidades mágica. Aplica [Silencio]. Durante 2 rondas. SD. w/: Aplica [Calma] sobre el objetivo, lo que impedirá que el objetivo realize ataques de daño.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fervor', 'debuff', 'Imparte sed de destrucción, volviendo loco al objetivo por la sangre. Aplica [Berserker]. Durante 3 rondas. SD. w/: Permite rebotar en 2 objetivos más.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Trepidation', 'debuff', 'Reduce la [Bravery] del objetivo mediante un SD. Reduce el valor de la INT del ejecutor /3. [15+] w/: Reduce la [Bravery] en un [INT/2].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Delirium', 'debuff', 'Haces que el objetivo delira y actúe irracionalmente. Aplica [Confuse] mediante un SD. Durante 2 rondas. w/: Aumenta el delirio de la persona para cambiar el estado a [Stun].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Harmony', 'debuff', 'Neutraliza los efectos de estado beneficiosos en el objetivo. Remueve [Float, Reraise, Invisible, Regen, Protect, Shell, Haste, Faith, Reflect] SD. [15+] w/: Permite remover esos estados beneficiosos en área, se vuelve Hard Defense.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hesitation', 'debuff', 'Hacer que el objetivo sea incapaz de acción. Aplica [Inútil] por SD. Dura 1 ronda. w/: Aumenta la duración a 2 rondas enteras.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Repose', 'debuff', 'Pone al objetivo en un sueño profundo. Aplica [Sleep] mediante un SD. Durante 3 rondas o si supera el dado natural de la habilidad. w/: Aplica el estado [Sueño Profundo], debiendo superar el dado natural en +2.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Induration', 'buff', 'Convierte el cuerpo del objetivo en piedra. Aplica [Stone] por tirada. Durante 2 rondas. w/: Aumenta en un 30% que el próximo ataque que recibe el objetivo en ese estado, la piedra se rompa.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Nul', 'debuff', 'Esta habilidad permite al Mystic disminuir un tipo de daño elemental a elección sobre un objetivo. Se puede usar varias veces.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Reflect', 'buff', 'Magia de luz que causa el estado Reflect en el objetivo. (Reflect refleja todo tipo de magias) [15+] w/cántico: Se vuelve en área. (Cúpula)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Asize', 'utilidad', 'permite aplicar [Gigante] o [Mini] según la necesidad mediante un SD. [13+] Dura 2 rondas. w/cántico: Dura 4 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Muerte Mística', 'debuff', 'Aplica el estado [Coma] con un 30%. Aquellos con [Coma] no se pueden defender, atacar, ni realizar cualquier acción. En caso de no aplicar el estado, el objetivo ve todas sus defensas, reducciones y armaduras reducidas a 0 durante 5 rondas. w/: Aumenta a un 50%.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'mystic' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Celestial Mage
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Presence of Mind', 'pasiva', 'Reduce los tiempos de casteo a la mitad, además, las acciones se vuelven medias acciones y las reacciones mejoran en +1.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Power of the Cult', 'pasiva', 'Otorga diversas bonificaciones según la especialización de tu culto y la cantidad de adeptos a ella.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Adeptos del Culto', 'pasiva', 'Obtienes +10 de [INT-SAB-DEX] por cada adepto en tu culto, si un adepto se retira, pierdes -20 en [INT y DEX].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Maim and Mend', 'pasiva', 'Incrementa cualquier efecto de [AC], [Armadura] y regeneración en 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Clamor', 'pasiva', 'Otorga una bendición dada por la adoración de su culto, que puede ser real o autoimpuesta.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Inmaculate White Armor', 'pasiva', 'Si una cura sobrepasa tus puntos de vida, estos se vuelven armadura.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Entice', 'debuff', 'Habilidad de [Oratoria] que hace que un solo objetivo se vuelve tu aliado momentaneamente durante 2 rondas. Al salir de tu equipo, convserva todo lo que haya recibido. Y tiene sus detalles. [Indíce de éxito = 20%+FAITH/10] Se tira un (SD) primero.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Praise', 'buff', 'Habilidad de [Oratoria] que incrementa el [Bravery] sobre un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Intimidate', 'debuff', 'Habilidad de [Oratoria] que solo reduce el [Bravery] de un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Preach', 'buff', 'Habilidad de [Oratoria] que aumenta la [Faith] de un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Enlighten', 'debuff', 'Habilidad de [Oratoria] que reduce la [Faith] de un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Condena', 'debuff', 'Habilidad de [Oratoria] que hace que el objetivo decida tomar su propia vida (aplica Doom). [30%] Luego de un [SD].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Llamado del Orador', 'utilidad', 'Esta habilidad permite invocar momentáneamente a personas o seres que hayan sido persuadidos por el [Celestial Mage], cada llamado tiene un precio en [SP] por ser, a su vez, puede que alguno no decida hacer caso a tu llamado. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Invis', 'buff', 'Aplica el estado [Hide] sobre un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Agistis', 'buff', 'Incrementa la capacidad evasiva.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Swiftcast', 'buff', 'Durante 2 rondas, los hechizos se lanzan sin ningún tipo de casteo al precio de duplicar o triplicar el costo de SP. Tiene sus detalles. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Benediction', 'buff', 'Aumenta el HP de un objetivo o del propio mago. [15+] Una vez por combate o si el objetivo no cae K.O.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Essence', 'cura', 'Cura el SP del Celestial y los aliados cercanos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Helios', 'cura', 'Cura el HP del Celestial y de los aliados cercanos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rescue', 'debuff', 'Atrae instantáneamente al miembro del grupo objetivo a tu lado. No se puede utilizar fuera de combate o cuando el objetivo sufre ciertos debilitamientos. [11+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Thin Air', 'buff', 'Cancelas tu regeneración de SP durante 2 rondas, para hacer que tu próximo hechizo, no crítico, sea lanzado sin coste de SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shield', 'buff', 'Otorga reducción del daño físico en 20% durante 1 ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shieldja', 'buff', 'Otorga [Shield] en zona.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Asylum', 'cura', 'Envuelve un área designada en un velo de socorro (3x3), otorgando regeneración de 5% por ronda de HP. Además, aumenta durante 2 rondas, la potencia de las habilidades curativas y de objetos de los aliados que hayan recibido este efecto. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Affletus Solace', 'cura', 'Se castea una potente brillo sobre el Celestial, el cual al ser lanzado hacia sus aliados, cura diversos estados alterados negativos graves. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Affletus Rapture', 'dano', 'Castea una estrella de luz que se lanza sobre una zona para aplicar daño de elemento luz a (3x3). Los afectados reciben daño desgarrante de atributo elemental (20%).', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Affletus Misery', 'cura', 'Creas una flor blanca (5 pétalos) en el escenario la cual va curando 1/4 el daño que recibas como contador. Cada ataque recibido hace que un pétalo caiga, al caer los 5, se libera de forma autómatica el hechizo [Holy] sin casteo. ESta habilidad no funciona con daños de estados, ni de escenario, artefactos o daño repititivo. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Star Connect', 'buff', 'Reflejas en el escenario diversos puntos los cuales marcas, asemejando la forma de una constelación. La cantidad de estrellas o puntos que conformen la constelación, será la duración de turnos que demoraras en castear la habilidad. Al encerrar a un enemigo, este recibirá daño de la constelación (Estelar + Elemento propio en caso de ser un signo). Si es un aliado, este recibe un aumento en sus defensas y un buff aleatorio. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Synastry', 'cura', 'Genera un vínculo etérico con el miembro del grupo objetivo. Cada vez que lanzas un hechizo de curación para un solo objetivo sobre ti mismo o sobre un miembro del grupo, el miembro del grupo con el que tienes el vínculo también recuperará HP equivalente al 40 % del hechizo original.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Stellar Barrier', 'utilidad', 'Creas un muro hecho de magia estelar para defenderte de ciertas habilidades aprovechando las defensas del elemento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Boost Star', 'buff', 'Creas una círculo de casteo al cual al aplicarse a un aliado o a ti mismo, otorga un incremento en una o algunas estadísticas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Divination', 'buff', 'Mediante la utilización de la magia de las estrellas, aumentas la potencia de daño tuyo y de tu party en un 20% durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Collective Unconscious', 'buff', 'Creas un anillo celestial de 4x4 al rededor tuyo. Durante 3 rondas. Este anillo aplica un +10% de reduccion de daños a todos dentro de la zona. Así como regeneración del 5% por ronda. Si se castea otro hizo durante la duración de [Collective Unconscious] la habilidad se deshace. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Celestial Opposition', 'dano', 'Crea una estrella fugaz que impacta sobre un único objetivo. Esta habilidad de impactar, niega regeneraciones, además, durante 2 rondas, quita un 5% de HP y SP al afectado. [15+].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Earthly Star', 'dano', 'Crea una estrella de magia que explota cerca de los enemigos, curando el daño efectuado al Celestial y a los aliados cercanos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Pure Star', 'cura', 'Canaliza tu magia blanca, que al unisono de la estelar, elimina cualquier estado alterado negativo que tenga, así como contadores.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Stellar Detonation', 'dano', 'Al contar con [1] [Star Connection] o más, puedes hacer que la misma detone, aplicando daño cáotico en zona de elemento estelar, que aplica [Escarchado] y [Stone] con 30%. [13+].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ceslestial Intersection', 'buff', 'Te antepones ante una habilidad de daño mágico, creando una barrera celestial que absorbe el daño, permitiendo recuperar un cuarto del daño, permitiendo refljear la habilidad tras dos rondas de guardado. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Neutral Sect', 'buff', 'Al utilizar una habilidad de curación, se castea de forma automatica, una barrera mágica que reduce un porcentaje determinado de daño mágico o elemental según la habilidad usada para curar.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Exaltation', 'dano', 'Niega efectos del terreno de ataque condensando la magia estelar y mística a su al rededor.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Macrocosmos', 'cura', 'Condensas en el campo diversos puntos de magia, los cuales al ser cargados explotan en el campo con magia de luz potente y devastadora. Esta habilidad cura a los aliados, drenando el SP de los afectados. [18+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Étoile Rapide', 'buff', 'Incrementas mediante magia celesial, la agilidad y capacidad de reacción del oponente. Además de esto, el objetivo obtiene el estado [Haste] durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Salle Blanche', 'debuff', 'Conjuras mediante tu poder de luz, una pared transparente que impide el paso de los oponentes, pudiendo aplicar esta habilidad como un encierro. Sí se usa como 15+, permite reflejas habilidades mágicas de bajo rango o repelerlas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Pleaides', 'dano', 'Manifiesta el poder de 7 espadas de luz que el Celestial puede manipular y utilizar a voluntad.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Stellar Arrow', 'dano', 'Creas un círculo de casteo arriba tuyo, del cual descienden 9 flechas celestiales que persiguen al oponente para dañarlo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rescue (mejorada)', 'debuff', 'Atrae instantáneamente al miembro del grupo objetivo a tu lado. No se puede utilizar fuera de combate o cuando el objetivo sufre ciertos debilitamientos. Tiene sus detalles. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shield (mejorada)', 'buff', 'Otorga reducción del daño físico en 30% durante 1 ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cloche de Bénédiction', 'cura', 'Canaliza el poder de la magia de luz en una gigantesca campana que al sonar, cura por completo y elimina cualquier estado negativo, debuffo, CD. Además, revive a aliados al 50% de vitalidad, dandoles incurable durante 5 rondas enteras. Esta habilidad mágica gasta un 50% de SP del Celestial, además cancela su regeneración y cura de la misma por 5 rondas. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Lux Albarie', 'cura', 'Utilizas el poder de la magia blanca para emitir una luz pura y cálida que restaura al completo el HP de tu equipo, asimismo como estados alterados negativos, contadores negativos, y los previene de estados alterados durante 4 rondas, además de revivir a aliados cercanos en (4x4) con un 50% de HP. Esta habilidad gasta un 50% de SP que no se podrá comenzar a recuperar hasta pasadas 3 rondas. [20 NATURAL E IRREDUCIBLE].', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Lumière des Étoiles', 'buff', 'Canalizas la unión de magia de las estrellas y de luz, otorgando un buffo especial a cada aliado según su clasa y raza. El mismo dura 4 rondas y potencia de gran manera la potencia y efectividad de sus habilidad, desbloqueando su poder. [1 NATURAL E INALTERABLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'celestial-mage' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Combat Mage
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Spell Fist', 'pasiva', 'Maestría para concentrar tu magia en tus puños y hacerlos más fuertes.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Spell Leg', 'pasiva', 'Maestría para concentrar tu magia en tus piernas y aumentar tu velocidad y fuerza.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Análisis de Batalla Mágica', 'pasiva', 'Permite analizar skills mágicas y aprenderlas, incluye a clases mayores que la tuya, es decir, de otras ramas. [Se debe activar] [Valor mínimo de hechizos 5. - Aumenta 1 cada 100 de SAB natural] [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Spell Boost', 'buff', 'Permite otorgar una mejora de tus extremidades a un aliado por 5 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Magic Impact', 'dano', 'Habilidad que dobla la [STR] al impactar a un enemigo. Maximo [1000 de STR a nivel 60] [Solo ejecutable tras aplicar un daño a melee primero] [Duplica únicamente el valor de STR natural del usuario. No aplica en bonos y extras] [Requiere golpear antes de ser usado en cada ocasión]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Jumper', 'utilidad', 'Se crea una plataforma mágica que permite dar un salto aumentado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dynamic Magic', 'dano', 'Realizas una carga con tus extremidades para crear un gran impacto mágico y físico sobre el enemigo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Magic Strike', 'dano', 'El Combat Mage se abalanza hacia un objetivo o zona determinado y liberando una ráfaga de ataques en conjunto a los sellos que tenga en sus extremidades aplicando mucho daño y los efectos de las mismas sobre el terreno u objetivo. ([INT+STR+AGI]*ASPD NATURAL)', '(INT + STR + AGI) * ASPD', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'combat-mage' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Magic Striker
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Spell Change', 'pasiva', 'El Magic Striker puede cambiar el hechizo que cuente con sus extremidades por otro sin necesidad de gastar su turno si no declara un ataque. En caso de declarar un ataque, su dado debe ser igual o mayor al hechizo que aplico como sello en su extremidad, esto último cuenta como media acción. Si el hechizo requiere un dado específico o es un crítico, se aplica este dado para el cambio.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cuerpo Adaptado', 'pasiva', 'El cuerpo del Magic Striker se adaptó al estilo de pelea. Ahora no existe penalidad de utilizar hechizos mágicos que superen el poder mágico del Mago. [Tiene sus detalles con determinadas skills]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Combatiente Mágico', 'pasiva', 'El Magic Striker debido a sus peleas y su noción sobre la magia, es capaz de leer un sello mágico antes de que este sea creado por completo, por ende es capaz de reaccionar de mejor manera ante sus oponentes mágicos. Obtiene +2 en reacción y defensa contra habilidades y oponentes mágicos. Aplica solo el bono base de "Maestro del Combate Cercano".', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Repertorio de Combate', 'pasiva', 'Aumenta la cantidad de hechizos que puedes aprender y utilizar mediante "Análisis de Batalla Mágica". [Reduce la SAB necesaria a 70. Además, aumenta el valor inicial de 5 a 10]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Estrategia Trampa', 'buff', 'Estado que no requiere ser cantado (Se requiere especificar esta acción). Permite que al atacar con un sello mágico, este solo aplique el daño de STR o INT (ATK - M.ATK), pero que asegure el efecto del hechizo utilizado. En caso de ser un efecto con 100%, el efecto no aplica pero aumenta en 50% la fórmula del daño.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spell Corpus', 'buff', 'Permite concentrar magia en tu cuerpo para ser más resistente y eficaz en combate u otras actividades. Se puede usar en conjunto con otros hechizos para imbuir estos en el cuerpo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Stronger Boost', 'buff', 'Boost que aumenta la STR o ATK en 15%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inteli Boost', 'buff', 'Boost que aumenta la INT o M.ATK en 15%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Agidae Boost', 'buff', 'Boost que aumenta la AGI en 10%y ASPD en +1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sabitae Boost', 'utilidad', 'Boost que permite aprender una habilidad mágica solo durante el combate, aún si el "Repertorio de Combate" se encuentra en su capacidad. [+15] Solo con el primer hechizo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Stomper', 'dano', 'El Magic striker lanza un pisotón que sacude la tierra y permite que los objetivos caigan al suelo reduciendo su reacción. Si este cuenta con un sello en sus piernas, aplica el efecto del hechizo en el terreno.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Vit Strike', 'dano', 'Sucesión de golpes que permite encadenar un combo de golpes al mago. Utilizando y generando sus sellos para golpear al objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Accelration', 'dano', 'El Magic Striker utiliza la fuerza de sus piernas para lanzar potentes golpeas con las mismas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Magic Redir', 'buff', 'Permite redirigir o desviar las habilidades mágicas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Energy Spurt', 'dano', 'El Magic Striker puede liberar una onda de su magia magia o hechizo en un área de 3x3 que daña a los enemigos con la fórmula base u original de la misma, además de aplicar con 15% el estado [Blind].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Space Leap', 'dano', 'El Magic Striker al tener su cuerpo cargado de energía, gasta un porcentaje de la misma para teletransportarse a su enemigo y golpearlo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Impact Hammer', 'dano', 'El Magic Striker lanza un potente golpe descendente a un objetivo que tras impactar lo deja anclado en el suelo y aumenta el daño que este reciba en 30%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Metamorphy', 'buff', 'Estado de Boost que no puede ser cancelado ni eliminado del cuerpo del Magic Striker, que requiere de un cantico único. En este estado, el cuerpo completo del mago es imbuido en magia o en un hechizo especifico, aumentando todas sus capacidades en 20%, además de aplicar el efecto de la magia o hechizo en cada ataque o habilidad. Además, aumenta el daño de las habilidades en un 50%. Esta habilidad, genera una cambio en la apariencia del mago, dándole un aspecto de guerrero mágico. Si el mago cae por debajo del 30% de SP o pasa más de 6 rondas en este estado, el efecto desaparecerá y obtendrá el estado [Agotado]. Desbloquea [Screw Driver]. [20]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Screw Driver', 'dano', 'El Magic Striker utiliza toda la acumulación de "Metamorphy" para lanzar una devastadora tacleada a los objetivos que hace bastante daño y les aplica el estado [Debilitado]. [20] Tras la ejecución se termina el estado "Metamorphy", pero solo obtendrá el estado [Agotado] durante una ronda.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'magic-striker' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Battle Mage
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Sellos Corporales', 'pasiva', 'Permite crear y ubicar sellos mágicos en cualquier zona del cuerpo del Battle Mage. A su vez, aumenta la cantidad de sellos que puede crear por turno y la cantidad de sellos que puede aplicar por zona.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Control en Sellos', 'pasiva', 'Permite crear sus sellos sobre un objeto o superficie y que esta no se vea afectada por los efectos del sello. Esta capacidad cuenta con sus detalles (Sellos de Flare, LoV, etc.)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Combo', 'pasiva', 'Permite la capacidad de desarrollar combos de ataques utilizando su cuerpo. [10+] No aplica para habilidades críticas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Zona de Impacto', 'pasiva', 'Aumenta el rango de las habilidades ofensivas del Battle Mage.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Spirit Up', 'pasiva', 'El Battle Mage tiene la capacidad de atacar seres no etéreos si es capaz de percibirlos. Tiene un 10% de daño extra contra estas entidades. Además de ser inmune a efectos de [Hide].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Seal Breaker Spell', 'pasiva', 'Permite aplicar como un sello las habilidades Breaker.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sellos Duraderos', 'pasiva', 'En caso de aplicar un combo o ataque básico, el sello permanece hasta terminar el combo o el ataque básico, aplicando el daño del mismo en todos los ataques.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Thousand Strikes', 'pasiva', 'Todos los ataques a melee de la rama BaM se usan mediante su ASPD.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Break Limitation', 'pasiva', 'El BaM ignora el ASPD negativo. Además, sus básicos aplican [M.ATK+SAB]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Guerrero en Entrenamiento', 'pasiva', 'El BaM puede especializarse en cualquier tipo de arma que no se base en golpear a distancia (Arcos, pistolas, cadenas, shurikens, etc.) Permitiendo aprendes su [Maestría] al entrenar y obtener experiencia con el arma.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Magic Breaker', 'buff', 'Estado que hace que los efectos de las habilidades [Wall Breaker - Blunt Blow Breaker - Gladius Impact Breaker - Estatus Breaker] duren dos tres rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spell Breaker Strike', 'dano', 'Al sentir un casteo, el Battle Mage sacrifica su turno de defensa de esta ronda para lanzarse a atacar a un caster e interrumpir su acción utilizando una habilidad. Es una media acción. También aplica en habilidades o casteos que sean instantáneos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Warrior Seal Breaker', 'debuff', 'Utilizas tus habilidades o un toque con tu magia para romper otros sellos y maldiciones sobre ti u otros objetivos. (10+ tiene sus detalles)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spell Parry Breaker', 'buff', 'Permite desviar habilidades mágicas. Si el dado de defensa NATURAL supera al del atacante, se redirige hacia el mismo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desvío Energético', 'buff', 'Permite desviar habilidades de energía (Magia, Ki, Natural Energy, etc.) que se realicen a distancia con un porcentaje determinado(30%). Además, permite replicarlo con habilidades a melee, pero con un porcentaje menor (15%). Tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Siempre listo para el combate', 'buff', 'Permite aplicarse un máximo de 5 buffos/estados en total en una sola acción. Aplica también para sellos, pero no para habilidades críticas, a menos de que se use con 20. [15+] se puede usar como preparación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Wall Breaker', 'dano', 'Utilizando tus extremidades o tu cabeza, te lanzas hacia un objetivo para quebrar sus defensas y otorgarle [Debilidad] Aplica un daño fijo. En caso de contar con una barrera o escudo, el daño no aplica, pero quiebra la barrera o escudo. (15+)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blunt Blow Breaker', 'dano', 'Te lanzas hacia un objetivo para quitarle sus regeneraciones y armaduras aplicando daño fijo. (15% de su hp actual) 13+', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Gladius Impact Breaker', 'dano', 'Te lanzas a un enemigo impidiendo que este pueda ser curado (Vitalidad, Energía, Cura de estados, Revive). 13+', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Nova Batalla', 'dano', 'Estado del BaM donde, sus sellos se crean delante suyo o en el terreno, para proceder a darle un golpe liberando la habilidad. (5 rondas 3 de cd) 10+', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Objetivo en Blanco!', 'debuff', 'Fijas a un objetivo como blanco de tu siguiente ataque que lo perseguirá hasta impactarlo. Se puede aplicar de forma en sello en el oponente o liberar la habilidad y que este lo persiga. 12+', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Estatus Breaker', 'dano', 'Mediante un golpe permite romper los estados que reciba el oponente. 14+', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Full Extremids', 'utilidad', 'Permite aplicar sellos en toda una extremidad con un máximo de 5. 15+ [+1 cada 120 de SAB - 300 INT].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Potence Mixys', 'buff', 'Permite aumentar 2000 ATK / 2000 M.ATK / 100 FAITH / 100 BRAVERY a elección durante 2(+1 cada 700 de sab e int) rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Nova Idea', 'buff', 'Permite hacer que tus habilidades al romper el sello, apliquen a distancia y no a melee. (5 rondas 2 de cd)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Screw Strike', 'dano', 'Realizas un giro estratégico para atacar a un punto del oponente.(matk + 2d12) Si se utiliza con 17+, aplica a un punto vital.', 'MATK + 2D12', 'lista', '{}', '[["Categoría","Activa"]]'),
('Forza Natura', 'dano', 'Si el BaM conoce una habilidad elemental, puede imbuir este elemento en sus habilidades normales o golpes básicos.12+', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sacrificio Poderoso', 'buff', 'Permite sacrificar una habilidad a cambio de un punto en ASPD solo durante el combate.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Smash Impact', 'dano', 'Golpe potente mágico donde gasta una cantidad numérica (de su matk) de la misma para quebrar o romper armas o equipo (def/atk).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Great Rebirth', 'buff', 'El Battle Mage utiliza su cuerpo ya cargado previamente para obtener un nuevo poder. Requiriendo de colocarse todos sus buffos, el Battle Mage renace con un nuevo cuerpo mágico cargado de [PRANA] (Recupera su HP un 50% y su SP un 100%) y un nuevo poder denominado bajo el concepto del "Elemento Bélico". En este estado que no puede ser negado, reducido o interrumpido una vez ya activado; el BaM duplica todos sus estadísticas, incrementando, además, su M.ATK y ATK de la misma forma. En este estado obtiene el estado [Frenesí Bélico] que le otorga de un turno extra de ataque y defensa durante la duración del crítico. Todos los ataques se vuelve de este elemento conceptual + el elemento base. En adición, en este estado el BaM desviar cualquier ataque que utilice energía (Tiene sus detalles). Debido a su cuerpo cargado de Prána realiza una versión más potente de sus habilidades mágicas(añadiendo 30% de su mana como daño adicional). Asimismo, en melee obtiene prioridad de impacto, pero desventaja en distancia. Cada habilidad aplica un efecto [Breaker] que debe ser cantado. Esta habilidad tiene un máximo de 10 rondas. De sobrepasarse este límite, el jugador caerá K.O. Durante el estado es inmune a estados alterados negativos debido a su cuerpo mágico. Este estado permite utilizar una nueva habilidad del BaM [Masterful Blow].', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Masterful Blow', 'dano', 'Concentras todo el poder del [Great Rebirth] en un puñetazo o pisotón contra el suelo, donde se crea una gigantesco cráter de donde brota una esfera de Prána concentrado que explota causando una devastación gigantes. Al terminar, el estado [GR] se desvanece, manteniendo al BaM como estaba antes de activar el estado, pero con su SP en tan solo 5%. [Ignora habilidades defensivas de terreno] [17+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'battle-mage' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Tecnomage
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Actualización', 'pasiva', 'Cada nivel aumenta su eficacia/daño en un 5%. Permite subir 1 nivel a invenciones. (Hasta nivel 3)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Artesanía tecnomagica', 'pasiva', 'tiene un mejor entendimiento en lo tecnológico y puede recrear herramientas simples si tiene los artefactos adecuados.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('TecnoHelp', 'pasiva', 'Te permite crear diversos dispositivos para tus habilidades de soporte.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Maná Inteligente', 'pasiva', 'Permite al tecnomago tranaformas las fuentes de energia en mana propio.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ingeniería Tecnomágica', 'pasiva', 'Te permite recrear dispositivos simples con elementos a tu alcance,para apoyar tus skills de enlace.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Archive', 'pasiva', 'el mago DEBE preparar los hechizos antes de usarlos,usando su herramienta TM. Max 10 Hechizos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Enlace técnico', 'utilidad', 'el tecnomago crea un enlace unidireccional hacia uno de sus inventos o máquina con la que pueda establecer una conexión unica. (Invenciones propias 10+ Máquina o dispositivo ajeno 18+).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tecno enlace -Defensa-', 'buff', 'Esta herramienta te permite canalizar tu magia en un dispositivo que despliega una barrera que te cubre de proyectiles.(varía según el dispositivo al que se le dé la orden)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Herramienta TC lvl 1', 'buff', 'Esta herramienta te permite inbuir parte de tu magia (1d5 x tu int) Para aumentar el dmg de la siguiente skill tuya o de un aliado.', '1D5 * INT', 'lista', '{}', '[["Categoría","Activa"]]'),
('Herramienta TM Gravedad lvl 1', 'utilidad', 'Enlace de comando que crea un campo gravitatorio generado desde la TC de enlace que uses en ese momento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Torreta mágica. Lvl1', 'utilidad', 'Te permite crear una torreta después de 2 turnos. (Obj. requeridos,disparador,motor sencillo,munición o mana directo. Rango de 4 casillas)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Herramienta TM lvl1', 'buff', 'Actualizas brevemente el arma de un aliado optando por aditamento o infucion de mana para mejorar sus capacidades ofensivas.(15+)(varía según el objetivo)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mecano defensa lv1', 'buff', 'Esta herramienta te permite canalizar tu magia en un dispositivo que Aumenta la defensa mágica del objetivo que se la coloque (max 3 cargas a lvl max)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tecno Blaster', 'dano', 'Esta skill te permite canalizar tu magia a través de una herramienta de expulsión mágica. (Para meterle un hechizo 13 o más en dado o el dado requerido para el hechizo)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Shock charge', 'dano', 'Te permite lanzar un dispositivo pequeño a un área que al sentir movimiento cerca esta libera una carga de electricidad paralizando a los enemigos. 30% de probabilidad de no funcionar', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Innovation', 'utilidad', 'Te permite aumentar al nivel 4 una de tus creaciones para darle efectos mas potentes y nuevos usos (20). (Tiene sus detalles)', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'tecnomage' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Engineer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Archive', 'buff', 'Al evolucionar en [ENGINEER] el máximo de hechizos aumenta a 15, aumentando +1 cada 120 de SAB Natural.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Alteración Actualizada', 'pasiva', 'El Engineer al darle un nuevo funcionamiento a algo, hace que este cambio se vuelva permanente en la habilidad, cambiando el efecto u funcionamiento original. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Integración de Campo', 'pasiva', 'El Engineer puede diseñar varias creaciones para trabajar conjuntamente. Sus aliados pueden utilizar gadgets creados por él aunque no comprendan su funcionamiento interno.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ingenieria Colaborativa', 'pasiva', 'Cuando un aliado utiliza correctamente una creación del Engineer, este obtiene información sobre su desempeño. Las futuras versiones o niveles pueden mejorarse en función de la experiencia acumulada.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Compatibilidad Universal', 'pasiva', 'Las creaciones propias aceptan modificaciones con mayor facilidad. Reduce la dificultad de integración entre materiales y componentes compatibles.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Despligue Rápido', 'utilidad', '[Media acción] Estado que reduce el tiempo necesario para comprender un mecanismo u el tiempo de creación del Engineer.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gadget Personalizado', 'utilidad', 'El Engineer construye un gadget con una función específica. (Ejem: Detector, Gancho, Respirador, Linterna, Polea, Lanzacables, Emisor de humo, etc.) La complejidad depende de los materiales al igual que su durabilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('MOD-Changer', 'buff', 'Instala una mejora temporal sobre una creación, arma, armadura o herramienta, con materiales o magia que poseas. Dura 4 rondas. [CD: 2 rondas].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Adaptador Universal', 'utilidad', 'Permite conectar temporalmente dos objetos incompatibles para darles un nuevo efecto. La duración de este objeto depende del GM. [CD: 3 rondas].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Integración Arkana', 'buff', 'Permite almacenar un hechizo preparado mediante [Archive] dentro de una creación propia. El hechizo será liberado cuando se cumpla la condición definida al momento de su instalación. Se puede utilizar mediante un gadget en un objeto que no haya creado el Engineer, pero tiene sus detalles. [13+] En aliados [15+].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Engineer''s Craft', 'buff', 'Permite la creación de objetos que no sean gadgets (torretas, armas, mecanismos, estructuras, escudos, etc.) y darles un efecto al ser creados, haciendo que se vuelva permanente, hasta que sean modificados. También permite unir objetos que sean compatibles. La herramienta obtiene un bono significativo cuando se utiliza para la función para la cual fue creada (cambia con su modificación).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Reparación Técnica', 'utilidad', 'Permite al Engineer reparar una de sus creaciones en combate usando materiales. El tiempo depende del GM y es una acción completa.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Kit de Emergencia', 'utilidad', 'Utilizando materiales disponibles, el Engineer construye rápidamente una solución para una situación crítica. [17+] Su efecto depende del contexto y aprobación del GM.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Distribuidor Arkano', 'buff', 'El Engineer construye un pequeño regulador de energía. Este se puede colocar sobre una creación, aliado, arma (ajena) u mecanismo/estructura con una función fija. Esta función se vuelve la única incluso al terminar la batalla, y solo puede cambiar al ser modificado su efecto.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Punto de Anclaje', 'utilidad', 'El Engineer instala un anclaje tecnomágico, que mientras este activo: puede fijar estructuras, asegurar mecanismos, evitar desplazamientos, servir como punto de conexión para gadgets.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Forgeframe', 'buff', '[20 NATURAL E IRREDUCIBLE] El Engineer despliega su máxima obra de ingeniería. Antes de activarlo debe declarar el diseño general del de su creación y función. Necesita de 5 gadgets como mínimo o de 3 mecanismos propios, al igual que consume un 40% del SP del Engineer. En esta creación se pueden incorporar hasta 3 hechizos de [Archive] (+1 cada 200 de SAB natural). Además, duplica la resistencia de las partes con las que fue creada. Recibe las modificaciones/efectos/bonos que esten aplicados a sus partes con las que fue creado. El Engineer obtiene un +3 en tiradas de mantenimiento y reparación. Además el HP de dicha creación depende de los materiales/gadgets/mecanismos, al pasar 7 rondas activo, comienza a perder el 10% de HP/SP por ronda. Y al ser destruido o finalize su efecto, el Engineer queda [Inhabilitado] por 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'engineer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Developer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Archive', 'buff', 'Al evolucionar en [DEVELOPER] el máximo de hechizos aumenta a 15, aumentando +1 cada 120 de SAB Natural. Las habilidades tipo T.M.D. S. tienen un máximo de 4 (Aparte), sin embargo, las T.M.D.S de tipo Invocación, no están restringidas.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Arquitectura de maná', 'pasiva', 'El desarrollador tiene un bono de mana (Sabiduría*2) Y un bono de sabiduría (Cada nivel gana 5 de sabiduría en bono).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Tecno análisis', 'pasiva', 'El desarrollador crea una herramienta tecnológica que analiza a los aliados por 5 turnos y recopila información de los mismos. Permite ver su información de Stats, HP, SP, etc. Tarda la propia acción del developer crearla y se autodestruye sin causar daño pasado los 5 turnos. Este dispositivo no puede subir de nivel.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Prueba y Error', 'pasiva', 'Cuando una de sus skills falla, debe declarar la acción y la skill que usa. La siguiente vez que utilice esta skill obtendrá un bono de +1 (máximo +3). Al funcionar, se resetea.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Metodolomagia', 'pasiva', 'El desarrollador gana un bono de sabiduría de 50 por cada T.M.D.S activo en el campo (Solo durante el combate).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Proceso', 'pasiva', 'Permite analizar la creación de los dispositivos conocidos del Desarrollador o que vaya a conocer en un futuro.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Enlace Desarrollado', 'dano', 'Le permite unirse a un aliado para otorgar una curación, armadura o algún bono de estadística que el desarrollador posea. Compartimos los bonos que me den. Reducción de stats aplica también al aliado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Procesamiento', 'utilidad', '[15+] Tras una canalización de 3 turnos permite al desarrollador crear una copia holográfica de alguna habilidad o invocación que haya visto en el combate. Tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Innovación desarrollada', 'buff', 'Un estado de buff que puede activar (Puede hacerlo durante su tirada de preparación) para mejorar una de sus herramientas del TMDS de nivel. Pueden avanzar hasta el nivel 2 al tener 800 de sabiduría, y al nivel 3 pueden cuando tenga por lo menos 1600 de sabiduría general. NIVELES EN TMDS: @ En el nivel 2: Las herramientas consumen la mitad de SP por turno de lo que normalmente consumiría, y potencia sus efectos en un 20%. En el caso de no tener un valor fijo, se especificará al momento de potenciar la herramienta. @ En el nivel 3: La herramienta no tendrá costo de SP por turno, además otorgará un bono en la zona donde se coloque, dependiendo del tipo de herramienta que sea y se conectará directamente al tecnomago.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Visión Mejorada', 'dano', 'El desarrollador crea un cañón con sellos mágicos en su brazo que concentran y canalizan la magia y energía eléctrica en un círculo de casteo que dependiendo de la skill mágica que utilice tendrá diversos efectos. Además, de que causa un daño igual a [M.ATK+SAB] * 1d2 (+1 por cada T.M.D.S en el campo) También, puede utilizar esta habilidad desde un T.M.D.S con un 15+.', '(MATK + SAB) * 1D2', 'lista', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Reflect Barrier', 'buff', 'Coloca un dispositivo mágico en un aliado o una creación, permite reflejar 1 skill de algún tipo (Se debe declarar si se refleja: Mägico, Físico, Distancia, Espiritual, Energía, Elemental). Máximo 1 uso por combate.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Multiusos', 'utilidad', 'Permite al desarrollador colocar T.M.D.S’s que tienen un máximo de 5 usos variados en aliados, invocaciones o en el campo. Se puede colocar un T.M.D.S por media acción, cuesta 5% cada uno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Holoweapon', 'dano', 'Crea un dispositivo o herramienta mágica que crea un holograma, este se adhiere a un arma aliada o propia, en caso de no poseer arma, se transforma en una que el tecnomago sepa cómo crearla. Al colocarse en un arma existente otorga un bono de (10% SAB + CAR del tecnomago) como daño mágico. Al crear el arma, esta causa daño (INT del portador, aplica para invocaciones)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Barrera', 'buff', 'Puede crear un dispositivo que funciona como una barrera de maná y algún material que el tecnomago utilice. Bloquea la visión y además, puede bloquear ataques y cosas tangibles.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Movilizar', 'buff', 'Permite al desarrollador mover e invocar sus T.M.D.S en el campo (Recuperar los que tenga en un aliado) Además, si hay más de 3 T.M.D.S en uso, el tecnomago obtiene armadura igual a ( T.M.D.S en combate * 500 Cada ronda).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Repetidor', 'buff', 'Dispositivo que a costa del SP del tecnomago permite duplicar una skill que lance algún aliado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Círculo Adaptable', 'utilidad', 'Crea un dispositivo en forma de círculo que puede usar un aliado o invocación que al ser activado o pisado (Al contacto) libera la skill mediante un sello mágico que se configurará tras recibir una skill previa. El RECIBIR implica literalmente tirar la skill sobre el circulo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - Aumento', 'buff', '[15+] Aumenta una de las características, otorgando un buff según la estadística mayor de quien posea la herramienta durante 5 rondas. @ STR: Aumenta el Atk ( INT/2 del desarrollador.). @ AGI: Aumenta el ASPD +2. @ DEX: Aumenta los siguientes 5 daños a distancia (INT/2). @ CNS: Otorga regeneración de HP y SP (INT/2) Durante 5 rondas. @ INT: Aumenta el MAtk (INT/2). @ SAB: Otorga un bono de Resistencia mágica (INT/2). @ LCK: Otorga 20% de chance de Golpe crítico. @ CHR:- Otorga un bono de tiradas de +2.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - DE INVOCACIÓN', 'utilidad', '(SOLO EN LAS QUE TIENEN 5 SLOTS PARA TMDS SE DEBE ESPECIFICAR CUÁLES SERÁN):. Lanzador: Es una summon que tiene su propio turno y solamente permite lanzar, atraer o empujar objetivos. No causa daño. Sensor: Colocas un sensor para obtener información de aquellos que se encuentren cerca del sensor, está estabilizado pues está anclado al suelo y es visible para todos. Tarda 1 ronda en activarse igual que cualquier otra invocación del Desarrollador. Dron de Combate: Invoca un pequeño dron con 5 T.M.D.S sobre el de un solo uso. El dron no tiene tirada propia, pero durante cada turno del Desarrollador puede gastar media acción para que el Dron utilice un T.M.D.S. La media accion se puede fraccionar, pero tienen su "peso". Gancho de Viuda: Crea una extensión de un brazo metálico que no tiene tirada propia, pero que al equiparse en un aliado, le permite estirarse y atrapar a un objetivo. Además que tiene 2 slots de T.M.D.S de un solo uso. El gancho puede controlarlo y de hecho, así funciona, al crearse sobre un aliado. Botón de Emergencia: Esta habilidad solo puede ser utilizada estando debajo del 20% de HP del Desarrollador. Al usarse, se invoca un pequeño botón rojo que luego de 1 ronda se activa automáticamente, tras activarlo se produce la autodestrucción de todos los T.M.D.S haciendo daño de [M.ATK + SAB * # de dispositivos] Cada dispositivo tiene un rango de 3 casillas de exploción. TecnoCannon: El desarrollador crea un cañón con sellos mágicos en su brazo que concentran y canalizan la magia y energía eléctrica en un círculo de casteo que dependiendo de la skill mágica que utilice tendrá diversos efectos. Además, de que causa un daño igual a [M.ATK+SAB] * 1d2 (+1 por cada T.M.D.S en el campo) También, puede utilizar esta habilidad desde un T.M.D.S con un 15+.', 'MATK + SAB * dispositivos', 'lista', '{}', '[["Categoría","Activa"]]'),
('T.M.D.S - IDTMCM (Inovation Device Tecno Magic Combat Machine)', 'utilidad', '[20 Natural e Irreducible] [5+ T.M.D.S en campo] El Desarrollador atrae y consume todos los T.M.D.S en campo para crear el dispositivo innovador IDTMCM que le otorgara un bono de INT y SAB igual al 10% por T.M.D.S (también invocaciones) Le otorga un turno extra, +100 de resistencia magica y fisica por cada T.M.D.S absorbido, le permite utilizar [Tecno Cannon] con 10+. Además, le otorga un par de disparadores de maná que causan daño igual al [(ASPDM.ATK)#Canon] También, todas las invocaciones que haya absorbido puede utilizar su efecto sin coste de acción y puede utilizar como media acción los efectos de cada T.M.D.S tanto en ataque como en defensa. El HP y SP es (((HP+SAB2+M.ATK)# T.M.D.S absorbido )/2) Una vez es destruido, el Desarrollador se queda inhabilitado durante 2 rondas, no se puede mover o hacer acciones y recibe el daño igual a el último ataque recibido por su mecha. Después de 8 rondas de estar activado, la mecha comienza a perder 10% de su HP y SP por ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'developer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Nigromancer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Contratos Oscuros', 'pasiva', 'El Nigromante y sus evolucione pueden acceder a diferentes contratos mediante rituales de magia oscura. Cada pacto (que no sea propia de clase) aumenta la [SAB] en +20.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Resentment', 'pasiva', 'Otorga un +2 a las tiradas SD de la clase Nigromante y solo su rama en adelante.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Maldición del pantano', 'debuff', 'Mediante un [SD], se reduce la [AGI] en [INT/2) y movimiento de un objetivo en -4 CdM.[13+]. Durante (1 ronda + 2d6 turnos)', 'INT / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Levantamiento', 'utilidad', 'Te permite invocar [Zombies] de los guerreros caídos que poseen tu [INT] como HP y SP. Se puede usar con [6+] y cada [3] en tirada te permite invocar un zombie, es decir, si sacas 12, puedes invocar 4 zombies. Para invocarlos con clase y/o raza se requiere de un [20]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('NecroPulso', 'dano', 'Esfera de magia oscura que daña y maldice a un enemigo (INT + 6d6). La maldición reduce en un 20% la defensa mágica del objetivo.', 'INT + 6D6', 'lista', '{elemental,oscuridad}', '[["Categoría","Activa"]]'),
('Maldición del Sapo', 'debuff', 'Otorga a un enemigo el estado [Toad] con 20% mediante un [SD]. La maldición dura 1 ronda entera fija.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Summon-Hellhound', 'utilidad', 'Te permite invocar un sabueso infernal.Este aplicará 2 debuffos/estados alterados al impactar: Blind, reducción de Defensa (30%), reducción de defensa mágica (20%), poison, silence y slow cast. [Requiere Hellhound Contract]. Hellhound Contract: Canino adulto, sangre, 10000 sp, un tipo de enfermedad de cualquier tipo dentro de un círculo de casteo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Summon-Lich', 'utilidad', 'Permite invocar a una calavera mágica y maligna que puede castear tus skills de nigromante y de tus evoluciones (algunas). [Requiere Lich Contract] Lich Contract: Cuerpo muerto, líquido, 15000 sp, un hechizo de nigromante guardado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Summon-Golem', 'utilidad', 'Te permite invocar un golem demoníaco que te protegera. [Requiere Golem Contract] Golem Contract: 5 Cuerpos humanos, 50 huesos, 15 litros de líquido, hierba revivir, 20000 sp, algo de tu pertenencia.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Summon Change', 'utilidad', 'Te permite cambiar entre las invocaciones que poseas. [8+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Maldicion del Destino', 'debuff', '(15+) Mediante un [SD] Otorgas una maldicion en un objetivo que le otorga el estado [Doom] el cúal hará efecto en 5 rondas. Esta habilidad no se mejora mediante [Resentment]. En caso de que el objetivo no caiga K.O, perdera un 20% de su HP de forma permanente durante el combate.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Call of the Abyss', 'utilidad', 'Haces un ritual de 2 rondas que, te permite invocar demonios del infierno. Cada demonio posee 1/4 de tu HP y SP, además pueden lanzar [Necropulse] teniendo como daño un [INT]. Las invocaciones son demonios básicos, de querer uno poderoso u potente, se debe lanzar con [20] la habilidad, en este caso el casteo se vuelve [C.F].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Reconstruccion Calaberifica', 'cura', 'Puedes revivir 1 de tus invocaciones de contrato o ritual caídas en batalla a costa de tu turno.(CD: 7 rondas).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sacrificio', 'utilidad', 'Matas a una de tus invocaciones para absorber su HP y SP. No se puede usar en la misma summon dos veces seguidas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blood of Darknes', 'cura', 'Te permite recuperar la salud de una de tus invocaciones (SAB + (2d6 * 200)).', 'SAB + (2D6 * 200)', 'lista', '{}', '[["Categoría","Activa"]]'),
('Plaga', 'debuff', 'Produces el debuff plaga que reduce un 4% del hp del enemigo cada ronda, este estado tiene 5 stacks, que se pueden acumular. Tiene una duración de 2d3 rondas. Esta habilidad se puede lanzar mediante un [SD] o se activa y se aplica en la siguiente habilidad impactada por parte del Nigromancer.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Maldicion', 'debuff', 'Produces una [Maldicion] en el enemigo que le puede causar: envenamiento, paralisis, fear, silence y blind.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Embestida Rapaz', 'dano', 'Una embestida con el cuerpo completo levemente fuerte a un enemigo en concreto. (Daño = STR)', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Hellhound"]]'),
('Darkness Rush', 'dano', 'Embestida con cuerpo completo embullido en aura oscura directo a un enemigo a toda velocidad. (Daño = 1d20 *100), si es crítico, el daño se duplica.', '1D20 * 100', 'lista', '{}', '[["Categoría","Activa"],["Grupo","Hellhound"]]'),
('Spooky Spooky Boom', 'debuff', '[20] Lanza un aullido de magia negra que aplica [Stun], [Silence] y reduce ambas defensa de los enemigos en un 30%. [Stun] se aplica durante 2 rondas y [Silence] durante 3.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Hellhound"]]'),
('Ephemeral Life', 'utilidad', '[Se debloquea al Lvl 60] Sacrifica la vida del Lich y se desactiva su invocación durante todo el combate, permitiendo que el Nigromancer pueda caer en HP negativo sin caer derrotado. [Tiene sus detalles].', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Lich"]]'),
('Muralla Oscura', 'utilidad', 'El Golem se coloca delante del invocador, recibiendo todo el daño y en caso de que no, gran parte del mismo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Golem"]]'),
('Armadura Negra', 'buff', 'El Golem se separa en fragmentos, colocándose como armadura para el Nigromancer.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Golem"]]'),
('Ataúd Maligno', 'dano', 'El Golem se dispersa en fragmentos, creando picos en un 3x3 de zona, donde si un oponente se encuentra allí, el Golem lo aprisiona volviendo a formarse, aplicando daño cada turno.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Golem"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'nigromante' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- En la Crónica salen las clases nuevas, no cada habilidad
delete from public.cambios where tabla in ('habilidades', 'fits') and cuando = now();
-- Lo que ha quedado
select o.nivel, o.nombre as clase, m.nombre as sale_de,
(select count(*) from public.habilidades h where h.origen_id = o.id) as habilidades,
(select count(*) from public.fits f where f.origen_id = o.id) as fits
from public.origenes o left join public.origenes m on m.id = o.padre_id
where o.slug in ('mago', 'sage', 'professor', 'sorcerer', 'aether-sage', 'aritmetico', 'chaman', 'druid', 'animalist', 'wizard', 'high-wizard', 'warlock', 'arch-mage', 'white-mage', 'mystic', 'celestial-mage', 'celebrant', 'combat-mage', 'magic-striker', 'battle-mage', 'war-mage', 'tecnomage', 'engineer', 'technomancer', 'nanomancer', 'developer', 'innovator', 'enforcer', 'nigromante', 'necromancer', 'reaper', 'grim-reaper', 'blue-mage', 'fencer', 'duelist', 'spell-blade', 'black-mage', 'time-mage', 'summoner', 'thaumaturgo', 'brujo', 'magus', 'oz', 'red-mage', 'crimson-mage')
order by o.nivel, o.nombre;
