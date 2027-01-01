-- Swordman y sus evoluciones, parte 1 de 2. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('knight', 'clase', 'Knight', 30, 1, false, false),
('lord-knight', 'clase', 'Lord Knight', 60, 1, false, false),
('rune-knight', 'clase', 'Rune Knight', 100, 1, false, false),
('dragon-knight', 'clase', 'Dragon Knight', 150, 1, false, false),
('swordsoul', 'clase', 'Sword Soul', 200, 1, false, false),
('dragoon', 'clase', 'Dragoon', 100, 2, false, false),
('ascended-dragoon', 'clase', 'Ascended Dragoon', 150, 1, false, false),
('white-knight', 'clase', 'White Knight', 60, 2, false, false),
('holy-knight', 'clase', 'Holy Knight', 100, 1, false, false),
('savior-knight', 'clase', 'Savior Knight', 150, 1, false, false),
('sky-blue-knight', 'clase', 'Sky Blue Knight', 100, 2, false, false),
('celestial-knight', 'clase', 'Galacto Knight', 150, 1, false, false),
('dark-knight', 'clase', 'Dark Knight', 60, 3, false, false),
('ark-knight', 'clase', 'Ark Knight', 100, 1, false, false),
('nightmare-knight', 'clase', 'Nightmare Knight', 150, 1, false, false),
('bloody-knight', 'clase', 'Bloody Knight', 150, 2, false, false),
('dual-knight', 'clase', 'Dual Knight', 30, 2, false, false),
('ruler-knight', 'clase', 'Ruler Knight', 60, 1, false, false),
('grand-knight', 'clase', 'Grand Knight', 100, 1, false, false),
('emperor-knight', 'clase', 'Emperor Knight', 150, 1, false, false),
('samurai', 'clase', 'Samurai', 30, 3, false, false),
('shogun', 'clase', 'Shogun', 60, 1, false, false),
('rayzuke', 'clase', 'Rayzuke', 100, 1, false, false),
('susanoo', 'clase', 'Susanoo', 150, 1, false, false),
('kakuzu', 'clase', 'Kakuzu', 60, 2, false, false),
('shokuzu', 'clase', 'Shokuzu', 100, 1, false, false),
('murasamune', 'clase', 'Murasamune', 150, 1, false, false),
('ronin', 'clase', 'Ronin', 30, 4, false, false),
('chikuden', 'clase', 'Chikuden', 60, 1, false, false),
('hashira', 'clase', 'Hashira', 100, 1, false, false),
('misuta', 'clase', 'Misuta', 150, 1, false, false),
('crusader', 'clase', 'Crusader', 30, 5, false, false),
('paladin', 'clase', 'Paladín', 60, 1, false, false),
('holy-guard', 'clase', 'Holy Guard', 100, 1, false, false),
('imperial-divino', 'clase', 'Imperial Divino', 150, 1, false, false),
('dark-crusader', 'clase', 'Dark Crusader', 60, 2, false, false),
('fallen-guard', 'clase', 'Fallen Guard', 100, 1, false, false),
('mesias', 'clase', 'Mesías', 150, 1, false, false),
('gladiator', 'clase', 'Gladiator', 30, 6, false, false),
('contendiente', 'clase', 'Contendiente', 60, 1, false, false),
('kaiser', 'clase', 'Káiser', 100, 1, false, false),
('campeon', 'clase', 'Campeón', 150, 1, false, false),
('renegado', 'clase', 'Renegado', 30, 7, false, false),
('avenger', 'clase', 'Avenger', 60, 1, false, false),
('redimido', 'clase', 'Redimido', 100, 1, false, false),
('destinado', 'clase', 'Destinado', 150, 1, false, false),
('corrupto', 'clase', 'Corrupto', 60, 2, false, false),
('apocalipsis', 'clase', 'Apocálipsis', 100, 1, false, false),
('catastrofe', 'clase', 'Catástrofe', 150, 1, false, false)
on conflict (slug) do nothing;
update public.origenes set nombre = 'Galacto Knight' where slug = 'celestial-knight' and nombre = 'Celestial Knight';
update public.origenes set nombre = 'Sword Soul' where slug = 'swordsoul' and nombre = 'SwordSoul';
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('espadachin', null::text, null::text, 0, '{"porNivel":{"HP":15,"SP":10}}', null::text),
('knight', 'espadachin', null::text, 1, '{"porNivel":{"HP":200,"SP":90},"bonos":{"STR":150,"AGI":70,"DEX":40,"CNS":80,"HP":2200,"SP":1000}}', null::text),
('lord-knight', 'knight', null::text, 1, '{"porNivel":{"HP":350,"SP":220},"bonos":{"STR":150,"AGI":120,"CNS":70,"INT":100,"DEX":30,"CHR":50,"LCK":20,"SAB":50,"HP":3500,"SP":4000}}', null::text),
('rune-knight', 'lord-knight', null::text, 1, '{}', null::text),
('dragon-knight', 'rune-knight', null::text, 1, '{}', null::text),
('swordsoul', 'espadachin', null::text, 1, '{}', null::text),
('dragoon', 'lord-knight', null::text, 2, '{"porNivel":{"HP":410,"SP":300},"bonos":{"STR":300,"AGI":500,"DEX":100,"CNS":250,"INT":200,"LCK":150,"CHR":150,"SAB":100,"HP":17000,"SP":10000}}', null::text),
('ascended-dragoon', 'dragoon', null::text, 1, '{}', null::text),
('white-knight', 'knight', null::text, 2, '{"porNivel":{"HP":300,"SP":200},"bonos":{"STR":50,"AGI":65,"CNS":120,"INT":90,"SAB":180,"HP":2800,"SP":1500}}', null::text),
('holy-knight', 'white-knight', null::text, 1, '{}', null::text),
('savior-knight', 'holy-knight', null::text, 1, '{}', null::text),
('sky-blue-knight', 'white-knight', null::text, 2, '{}', 'Al evolucionar se pierde: Casteo Blanco.'),
('celestial-knight', 'sky-blue-knight', null::text, 1, '{}', null::text),
('dark-knight', 'knight', null::text, 3, '{"porNivel":{"HP":300,"SP":200},"bonos":{"STR":150,"AGI":75,"CNS":100,"INT":170,"SAB":80,"HP":2500,"SP":1800}}', null::text),
('ark-knight', 'dark-knight', null::text, 1, '{"porNivel":{"HP":330,"SP":340},"bonos":{"INT":400,"SAB":250,"CHR":150,"CNS":150,"STR":190,"FAITH":10,"MATK":1500,"HP":10000,"SP":14000}}', null::text),
('nightmare-knight', 'ark-knight', null::text, 1, '{}', null::text),
('bloody-knight', 'ark-knight', null::text, 2, '{}', null::text),
('dual-knight', 'espadachin', null::text, 2, '{"porNivel":{"HP":200,"SP":90},"bonos":{"STR":150,"AGI":90,"DEX":90,"CNS":30,"HP":2000,"SP":900}}', null::text),
('ruler-knight', 'dual-knight', null::text, 1, '{"porNivel":{"HP":340,"SP":250},"bonos":{"STR":170,"AGI":100,"CNS":100,"INT":70,"DEX":30,"CHR":70,"LCK":20,"SAB":30,"HP":3800,"SP":3999}}', null::text),
('grand-knight', 'ruler-knight', null::text, 1, '{}', null::text),
('emperor-knight', 'grand-knight', null::text, 1, '{}', null::text),
('samurai', 'espadachin', null::text, 3, '{"porNivel":{"HP":200,"SP":200},"bonos":{"STR":60,"INT":60,"SAB":50,"AGI":40,"CNS":50,"DEX":20,"CHR":30,"HP":1500,"SP":2000}}', null::text),
('shogun', 'samurai', null::text, 1, '{"porNivel":{"HP":300,"SP":220},"bonos":{"STR":50,"AGI":50,"DEX":70,"INT":100,"SAB":170,"CHR":50,"LCK":30,"HP":3500,"SP":2900}}', null::text),
('rayzuke', 'shogun', null::text, 1, '{}', null::text),
('susanoo', 'rayzuke', null::text, 1, '{}', null::text),
('kakuzu', 'samurai', null::text, 2, '{"porNivel":{"HP":320,"SP":200},"bonos":{"STR":120,"AGI":80,"DEX":20,"INT":120,"SAB":100,"LCK":20,"CHR":30,"HP":3000,"SP":2500}}', null::text),
('shokuzu', 'kakuzu', null::text, 1, '{}', null::text),
('murasamune', 'shokuzu', null::text, 1, '{}', null::text),
('ronin', 'espadachin', null::text, 4, '{"porNivel":{"HP":210,"SP":150},"bonos":{"AGI":80,"DEX":40,"STR":50,"CNS":10,"LCK":20,"HP":1800,"SP":1000}}', null::text),
('chikuden', 'ronin', null::text, 1, '{"porNivel":{"HP":350,"SP":200},"bonos":{"STR":120,"AGI":100,"DEX":100,"CNS":20,"INT":20,"LCK":50,"CHR":50,"HP":2800,"SP":2000}}', null::text),
('hashira', 'chikuden', null::text, 1, '{}', null::text),
('misuta', 'hashira', null::text, 1, '{}', null::text),
('crusader', 'espadachin', null::text, 5, '{"porNivel":{"HP":400},"bonos":{"STR":50,"CNS":120,"INT":30,"CHR":20,"LCK":10,"SAB":10,"HP":3000,"SP":1000}}', null::text),
('paladin', 'crusader', null::text, 1, '{"porNivel":{"HP":500,"SP":190},"bonos":{"STR":80,"AGI":-20,"DEX":40,"CNS":200,"INT":80,"LCK":30,"SAB":70,"CHR":10,"HP":6000,"SP":2000}}', 'Al nivel 80, la Vida por nivel pasa a ser 600.'),
('holy-guard', 'paladin', null::text, 1, '{}', null::text),
('imperial-divino', 'holy-guard', null::text, 1, '{}', null::text),
('dark-crusader', 'crusader', null::text, 2, '{}', 'Al evolucionar se pierde: Bautizo.'),
('fallen-guard', 'dark-crusader', null::text, 1, '{}', null::text),
('mesias', 'fallen-guard', null::text, 1, '{}', null::text),
('gladiator', 'espadachin', null::text, 6, '{"porNivel":{"HP":200,"SP":100},"bonos":{"STR":120,"INT":50,"DEX":60,"CNS":100,"HP":2100,"SP":1000}}', null::text),
('contendiente', 'gladiator', null::text, 1, '{}', null::text),
('kaiser', 'contendiente', null::text, 1, '{}', null::text),
('campeon', 'kaiser', null::text, 1, '{}', null::text),
('renegado', 'espadachin', null::text, 7, '{"bonos":{"STR":50,"DEX":30,"LCK":50,"CHR":50,"HP":2000}}', 'En vez de Vida y SP, suma 10 de STR y 10 de INT por nivel.'),
('avenger', 'renegado', null::text, 1, '{"bonos":{"STR":100,"AGI":100,"DEX":100,"CNS":100,"INT":100,"LCK":100,"CHR":100,"SAB":100,"HP":2500,"SP":2000}}', 'En vez de Vida y SP por nivel, suma 2.500 HP y 2.000 SP cada 10 niveles hasta evolucionar. Al evolucionar se pierde: Rencor.'),
('redimido', 'avenger', null::text, 1, '{"porNivel":{"HP":400,"SP":300},"bonos":{"STR":150,"INT":150,"AGI":500,"DEX":300,"CNS":200,"SAB":200,"CHR":200,"LCK":100,"HP":15000,"SP":5000}}', null::text),
('destinado', 'redimido', null::text, 1, '{}', null::text),
('corrupto', 'renegado', null::text, 2, '{"bonos":{"STR":250,"AGI":150,"DEX":100,"INT":200,"LCK":150,"HP":2000,"SP":1500}}', 'En vez de Vida y SP, suma 50 de STR y 50 de INT cada 2 niveles.'),
('apocalipsis', 'corrupto', null::text, 1, '{}', null::text),
('catastrofe', 'apocalipsis', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Los feats de Knight y sus evoluciones entraron como pasivas: pasan a fits
with son as (
select h.id, h.nombre, h.efecto, h.origen_id, o.nombre as clase
from public.habilidades h join public.origenes o on o.id = h.origen_id
join (values
('espadachin', 'Maestría de Espadas'),
('knight', 'Maestría en Lanza'),
('knight', 'Conocedor de Espadas'),
('lord-knight', 'Two Handed Sword Mastery'),
('rune-knight', 'Maestría en Runas'),
('rune-knight', 'Ardor Rúnico'),
('rune-knight', 'Portador de Runas'),
('rune-knight', 'Dragon Bond'),
('dragoon', 'Alma Dracónica'),
('dragoon', 'Dragon Ascendente'),
('dragoon', 'Impulso Celeste'),
('white-knight', 'Primeros Auxilios'),
('white-knight', 'Usuario de Luz'),
('white-knight', 'White Weapon'),
('holy-knight', 'Siervo del Señor'),
('holy-knight', 'Luz del Alba'),
('holy-knight', 'Combatiente Divino'),
('sky-blue-knight', 'Stellar Weapon'),
('sky-blue-knight', 'Astronomía Bélica'),
('sky-blue-knight', 'Elemento Estelar'),
('sky-blue-knight', 'Armamento Celeste'),
('sky-blue-knight', 'Equilibrio Cósmico'),
('dark-knight', 'Usuario de Oscuridad'),
('dark-knight', 'Dark Weapon'),
('dark-knight', 'Espada Encantada'),
('ark-knight', 'Lector de Sellos'),
('ark-knight', 'Familiar Arcano')
) as d (slug, nombre) on d.slug = o.slug and d.nombre = h.nombre
), pasan as (
insert into public.fits (nombre, tipo, origen_id, peso, efecto)
select case when exists (select 1 from public.fits f where f.nombre = s.nombre
and f.origen_id is distinct from s.origen_id)
then s.nombre || ' (' || s.clase || ')' else s.nombre end,
'clase', s.origen_id, null, s.efecto
from son s on conflict (nombre) do nothing
)
delete from public.habilidades where id in (select id from son);

-- Lo que el Excel nuevo cambia en Espadachín, si no lo has tocado
update public.habilidades set efecto = 'Permite recuperar una cierta cantidad de HP por ronda. (+10 HP) (*Luego de la primera evolución, pasa a curar un 2%)'
where nombre = 'HP Recovery' and efecto = 'Permite recuperar una cierta cantidad de HP por turnos.'
and origen_id = (select id from public.origenes where slug = 'espadachin');
update public.habilidades set efecto = 'Permite bloquear ataques físicos con el cuerpo de tu espada. Tiene sus detalles.'
where nombre = 'Parry' and efecto = 'Permite bloquear ataques físicos con la hoja de tu espada.'
and origen_id = (select id from public.origenes where slug = 'espadachin');
update public.habilidades set efecto = 'Estado en el cual el usuario se vuelve más resistente, así reduciendo un 10% del daño físico obtenido; además de posibilitar la movilidad mientras se es atacado.'
where nombre = 'Endure' and efecto = 'Estado en el cual el usuario se vuelve más resistente, así reduciendo un % del daño obtenido; además de posibilitar la movilidad mientras se es atacado.'
and origen_id = (select id from public.origenes where slug = 'espadachin');
update public.habilidades set efecto = '[15+] Cargas tu mano y preparas un corte parecido al slash que crea una ráfaga de cortes alrededor del enemigo impactado.'
where nombre = 'Bowling Bash' and efecto = 'Cargas tu mano y preparas un corte parecido al slash que crea una ráfaga de cortes alrededor del enemigo impactado. [3d6 en área].'
and origen_id = (select id from public.origenes where slug = 'espadachin');
update public.habilidades set formula = 'INT + 3D6', formula_estado = 'lista'
where nombre = 'Magnum Break'
and origen_id = (select id from public.origenes where slug = 'espadachin');

-- Dual Knight
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Aura Blade', 'dano', 'Cargas tu espada con energía vital para atacar a distancia o golpear de forma más potente.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Faster', 'dano', 'Cada turno que la uses golpearas mas y mas rápido con la espada, se acumula 5 veces.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dual Slash', 'buff', 'Slash Doble con ambas espadas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Frenezy', 'dano', 'Te da 1 turnos más de ataque.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Dura","5 rondas"]]'),
('Double Sparkle', 'debuff', 'Impacto con ambas espadas electrificadas que puede paralizar al rival.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dash', 'dano', 'Brincas a gran velocidad contra tu enemigo para golpearlo o esquivar un ataque.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Eclipse', 'dano', 'Combo de 16 golpes con tu espada cargada en energía a gran velocidad de forma circular.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Circular Doble', 'dano', 'Golpe circular que sirve para alejar enemigos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sword Tornado', 'buff', 'Después de cargar 1 turno el circular doble Puedes activar este skill para girar rápidamente con ambas espadas y hacer dmg a cualquier enemigo que se acerque.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gemelos Del Sonido', 'utilidad', 'Creas una réplica tuya al alcanzar los stacks de faster, te permite pegar 2 veces. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('StarBurst Stream', 'dano', 'Cuando impactes alguna skill de espada contra otro golpe físico o de energía puedes hacer una ráfaga de 32 impactos con gran reacción y velocidad. Esta habilidad sirve para contrarrestar críticos o como un contraataque épico. Al usarse, se lanzará un 3d20, si 2 de los valores son +10, golpeas o desvías el ataque. Sí los 3 dados superan un 14+, el daño aumenta y se agrega un stack de [Faster]. Tiene sus detalles según su uso y potencia del ataque. [20]', 'max(1D6; 3) * ASPD', 'lista', '{}', '[["Categoría","Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'dual-knight' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Ruler Knight
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Jefe del Estandarte', 'pasiva', 'Al poseer un estandarte con un emblema en él, la gente decide confiar más en tu palabra. Otorga +1 en tiradas de CHR. Además, si cuentas con el emblema del lugar en el que estas en tu estandarte, obtienes un +2 de CHR, en conjunto con ventajas dentro de la zona.', null::text, 'no_lleva', '{}', '[]'),
('A Doble Mano', 'pasiva', 'Permite utilizar espadas de a 2 manos en una sola. Sin embargo no se gana el bono de daño del [0.5%].', null::text, 'no_lleva', '{}', '[]'),
('Fuerza de los caídos', 'pasiva', 'Aumentan tus valores de daño en un 30% cuando tus aliados caen K.O o mueren.', null::text, 'no_lleva', '{}', '[]'),
('Espíritu de Combatiente', 'pasiva', 'Aumenta tu STR y CNS solo durante el combate mientras tengas a mínimo un compañero (no montura) dentro de un 10x10. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[]'),
('Llamado', 'utilidad', 'Permite convocar o llamar a tu montura desde cualquier lugar y que esta responda a tu llamado.', null::text, 'no_lleva', '{}', '[]'),
('Líder Nato', 'utilidad', 'Al ser el [LÍDER] de tu party, puedes modificar gastando tu turno de acción el orden de acción de tu equipo durante una pelea o situación.', null::text, 'no_lleva', '{}', '[]'),
('SwiftSkin', 'buff', 'El Ruler puede ceder su dado a un aliado/mascota para que este lo utilice sin penalidad. El beneficiado no pierde su dado propio. [CD: 3 rondas].', null::text, 'no_lleva', '{}', '[]'),
('Two by One', 'buff', 'Concentras energía en las espadas, lo cual permite unirlas, creando así una espada de doble filo. Esta habilidad se debe activar. En este estado, que requiere un 5% de SP por ronda (A menos que sean espadas con la capacidad de unirse) incrementa los hits de habilidades básicas y habilidades de espada (No críticos) en +1. La habilidades que quieran de ambas espadas necesariamente, ahora se bloquea, pero las que no, aumentan su potencia de daño en 25%.', null::text, 'no_lleva', '{}', '[]'),
('Desvío', 'dano', 'Utilizas dos espadas para frenar un ataque y con el otro ser capaz de desviarlo hacia el oponente o el suelo. Con 13+ y [AURA BLADE] puedes usarlo con algunos ataques mágicos o de energía.', null::text, 'pendiente', '{}', '[]'),
('Two Hand Quicken', 'pasiva', 'Permite golpear 2 veces por hit.', null::text, 'no_lleva', '{}', '[]'),
('Siempre listo para la batalla', 'utilidad', 'Activas 5 estados beneficiosos en un solo turno. Solo puedes activar 5. Y solo puede ser usado una vez mientres estes vivo (Si caes K.O, se puede volver a aplicar). [15+]', null::text, 'no_lleva', '{}', '[]'),
('Estandarte de Líder', 'buff', 'Manifiestas o activas el poder de tu estandarte aumento el [STR - CNS - INT - DEX] en +100. Cada tipo de estandarte puede dar bonificaciones diferentes. [15+] La habilidad aumenta su potencia según su nivel.', null::text, 'no_lleva', '{}', '[]'),
('Cañón de 72 Libras', 'dano', 'Mantienes tus espadas por detrás de los hombros horizontalmente, despúes, mueves los brazos hacia adelante, lanzando una ráfaga de aire comprimido contra el enemigo para aplicar [Sangrado] por los cortes (40%), además de daño.', null::text, 'pendiente', '{}', '[]'),
('Contra-Espada', 'dano', 'Aplicas [Parry] utilizando una de tus espadas, para acto seguido, con la otra, lanzar un corte o estocada hacia tu oponente.', null::text, 'pendiente', '{}', '[]'),
('Punto Ciego', 'dano', 'Desenvainas ambas espadas, cortando al oponente y volviendo a embainarlas rápidamente, a tal velocidad que es díficil ver el corte. [17+]', null::text, 'pendiente', '{}', '[]'),
('Strike Insert', 'dano', 'Clavas tu espada sobre un objetivo o terreno, para luego realizar un corte vertical que aplica [Sangrado Grave]. Si se lanza como [CRÍTICO] tiene un 10% de cercenar.', null::text, 'pendiente', '{}', '[]'),
('Fortaleza', 'buff', 'Aumentas tus defensas en un 30% a coste de reducir la potencia de tus ataques en un 50%.', null::text, 'no_lleva', '{}', '[]'),
('Steel Fang', 'dano', 'Te lanzas rápidamente hacia un objetivo para clavar ambas espadas en él, ocacionando [Sangrado Grave]. [13+]', null::text, 'pendiente', '{}', '[]'),
('Hunter Sting', 'dano', 'Utilizas ambas espadas para lanzar cortes o estocadas veloces a dentro de una zona determinada en 4x4 que tiene un 20% de ser daño perforante. [15+]', null::text, 'pendiente', '{}', '[]'),
('Spiral of Honor', 'buff', 'Giras rápidamente con ambas espadas, aumentando tu velocidad de movimiento, permitiendote avanzar varias casillas hacia un enemigo para hacerle daño.', null::text, 'no_lleva', '{}', '[]'),
('Ruler''s Will', 'dano', 'Concentras energía en las espadas, para lanzar un corte en forma de X (ascendente, descendente o hacia adelante) en el cual abarca 7 casillas (+1 cada 200 de INT). [12+]', null::text, 'pendiente', '{}', '[]'),
('Flaksting Strike', 'dano', 'Lanzas un corte o golpe descente con ambas espadas de mucha potencia que de acertar, aplica con 100% el estado [Anclado] durante 1 ronda.', null::text, 'pendiente', '{}', '[]'),
('Leader of Party', 'dano', 'El Ruler sacrifica un 10% de su SP [Incurable/Irregenerable] durante 2 rondas, para lanzarse casi como si fuese un TP hacia un aliado. Esta habilidad es una media acción.', null::text, 'pendiente', '{}', '[]'),
('Vicepit', 'dano', 'Lanzas un corte con una de tus espadas hacia el objetivo, mientras que utilizas la segunda para potencia el corte de la primera espada, otorgando un 10% de probabilidad de cercenamiento. [17+].', null::text, 'pendiente', '{}', '[]'),
('Bond of The Ruler', 'utilidad', 'Es una resonancia/habilidad conjunta entra el Ruler y su bestia. [18+]', null::text, 'no_lleva', '{}', '[]'),
('Force of The Ruler', 'cura', 'Permite revivir a la bestia del Ruler a coste del 15% del HP del Ruler.', null::text, 'pendiente', '{}', '[]'),
('Ruler''s Den', 'buff', 'El Ruler mueve rápidamente sus espadas en una maniobra defensiva que puede bloquear la totalidad de ataques multihit físicos y algunos mágicos.', null::text, 'no_lleva', '{}', '[]'),
('Jagged Maw', 'dano', 'El Ruler clava ambas espadas en el suelo, canalizando energía en ellas, luego de 3 turnos, este puede ordenas que liberen energía en línea recta de 5 casillas (+1 cada 100 NAT de INT) a su alrededor. [8+]', null::text, 'pendiente', '{}', '[]'),
('Reaving', 'dano', 'Lanzas ambas espadas hacia el objetivo como su fueran un boomerang, esta habilidad tiene un 60% de aplicar [Incurable] durante 2 rondas.', null::text, 'pendiente', '{}', '[]'),
('Rewakaen', 'dano', 'Sacrificas tu vida para realizar una cantidad de daño definitiva. [2 20s NATURAL E IRREDUCIBLE] Tiene sus detalles.', null::text, 'pendiente', '{}', '[]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'ruler-knight' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Grand Knight
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Voluntad Orgullosa', 'pasiva', 'Cuando el HP del GK cae por debajo del 30%, se vuelve inmune a estados alterados de control de masas/que impidan su accionar.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Tactico del Reino', 'pasiva', 'Si eres el primer jugador en actuar en un combate, puedes reorganizar la posición de hasta 2 aliados dentro de un rango de 4 casillas antes de que empiece el turno.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Honor Inquebrantable', 'pasiva', 'Cada vez que el Grand Knight recibe daño para proteger a un aliado, gana una acumulación de “Honor Forjado”. Al acumular 3 cargas, recupera un 10% de su vitalidad máxima y purga un efecto negativo aleatorio.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Espada del Juramento', 'pasiva', 'Mientras mantengas al menos un 60% de tu vida, tus ataques tienen un +10% de daño base y no pueden ser interrumpidos por efectos de control. Además, al defender a un aliado, ganas un escudo del 10% de HP de tu vida NATURAL al momento de calcular el daño.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Dueto de Acero', 'pasiva', 'Si usas ambas espadas, tus ataques consecutivos en el mismo turno tienen un +5% de daño acumulativo, hasta un máximo de +15%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Latido Mítico', 'pasiva', 'Aumenta el rango realizado con habilidades de montura. Además, duplica el efecto de la habilidad si el GK o su montura estan por debajo del 50% de HP.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Gracia del Reino', 'pasiva', 'Al iniciar combate, si hay 2 o más aliados a menos de 3 casillas de ti, ganas “Aura de Soberanía”, que otorga: 15% de DEF y M.DEF, -5% de daño recibido por aliado cercano, se reduce segun tu cercanía en combate y no se puede volver a ganar.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Estandarte Imperial', 'buff', 'Aplica un estandarte que aplica buffos únicos, además esta otorga diversos bonos según la intención del canto del GK.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Carisma Imperial', 'buff', 'Activando todo tu potencial de líder, aumentas tu carisma y poder de mando, lo que incrementa la moral de tus aliados, dándoles un bono de ataque y velocidad de movimiento. Si más de 3 aliados están cerca, todos ganan un bono de 10% en su velocidad de ataque.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('One Man', 'buff', 'Aumentas tu fuerza física y tu daño en combate cuerpo a cuerpo por un tiempo determinado, volviéndote más letal. Durante la duración de la habilidad, tus ataques tienen un 20% de probabilidad de infligir daño adicional.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Imperial Wall', 'buff', 'Al invocar esta habilidad, tu defensa aumenta considerablemente y eres capaz de resistir golpes que normalmente te harían retroceder. Durante el tiempo de duración, tu defensa aumenta un 30%, y puedes bloquear ataques físicos con un 30% de probabilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Patience of Warlord', 'buff', 'Aumentas tu determinación, lo que te permite recuperar una parte de tu salud por cada ataque realizado. Regeneras un pequeño porcentaje de salud cada vez que golpeas a un enemigo con un ataque físico.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ancient Myth', 'buff', 'Invocas el poder ancestral de tu montura, fortaleciendo sus capacidades físicas y otorgándole un aumento significativo en su velocidad, daño y resistencia durante un tiempo limitado. Aumenta un 30% la velocidad de movimiento y el daño físico de la montura, y reduce en un 20% el daño recibido.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Imperial Bond', 'buff', 'Fortaleces el vínculo entre tú y tu montura, permitiendo que ambos compartan energía y poder. Cada vez que infliges daño, tu montura también obtiene un bono de daño.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('One Strenght', 'buff', 'Mientras estés montado, tanto tú como tu montura ganan un aumento significativo de fuerza y daño. Tanto el caballero como la montura obtienen un aumento del 40% en su daño físico y una mejora del 15% en su velocidad de movimiento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('King and Beast', 'buff', 'El caballero y su montura combinan su fuerza en un solo movimiento, incrementando su poder colectivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('New Dawn', 'buff', 'El caballero lanza un grito de guerra para fortalecer el espíritu de sus aliados. Su presencia activa una poderosa oleada de energía que otorga un gran bono temporal a todas las unidades cercanas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Royal Inspiration', 'buff', 'La moral del Grand Knight refleja la de sus aliados. Cuando su propia voluntad está fuerte, inspira a los demás a seguir su ejemplo. Si está herido o abatido, los enemigos se benefician de su debilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lord of The Knight', 'dano', 'El caballero utiliza sus dos espadas o su mandoble para realizar un golpe que combina las virtudes de ambas armas. Se lanza un combo de ataques en rápida sucesión que golpea con gran potencia a un solo enemigo. Realiza 3 ataques rápidos a un solo objetivo con las espadas o mandoble, cada uno infligiendo un 60% de daño físico base. Si el objetivo recibe todos los golpes, recibe un debuff [Corte de Mandoble], lo que reduce su defensa en un 30% durante 2 turnos. Si el caballero está montado, el daño aumenta a un 75% por golpe. [18+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Doble Mandato', 'dano', 'Lanza una ráfaga de cortes en forma de X con ambas espadas, cada uno dirigido a un punto vital. Si ambos golpes conectan, el enemigo queda con [Sangrado Grave] por cortes profundos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Imperial Dash', 'dano', 'Te impulsas hacia adelante con velocidad sobrehumana y realizas dos cortes cruzados en milisegundos. Puede atravesar enemigos. Si se usa tras una contra, el daño obtiene un buffo del 20%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Viperian Slice', 'dano', 'Una combinación de cinco ataques rápidos con las dos espadas, que terminan con un doble tajo ascendente que lanza al enemigo al aire. Tiene un 15% de romper o quebrar huesos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Justice Flare', 'dano', 'Al girar tus espadas, invocas una llama ardiente que recubre ambas. Realizas un ataque en línea recta que inflige daño de fuego a todos los enemigos en su camino. Reciben [Burn VI].', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Royal Impact', 'dano', 'Golpeas con ambas espadas creando una onda expansiva de energía que afecta a todos los enemigos en un radio cercano, causando daño físico masivo. El ataque aplica [Strip] con un 30% a los enemigos afectados durante 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Mythic Soul', 'buff', 'Te cubres con ambas espadas en forma de barrera mientras invocas el espíritu de la bestia mítica. Aumentas tu resistencia física y mágica y reduces el daño recibido.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Imperial Breaker', 'dano', 'Realizas una serie de rápidos cortes que atraviesan a múltiples enemigos, causándoles daño masivo con cada golpe. Si la habilidad golpea a más de 3 enemigos, aumentas tu velocidad de ataque durante 2 rondas en +2.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Dual Stampede', 'dano', 'Con ambas espadas, realizas una secuencia de cortes rápidos dirigidos a un único enemigo. Cada corte aumenta el daño de los siguientes en un 10%. Se ve afectado por el ASPD.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Royal Fury', 'dano', 'Enfocas tu energía para canalizar un ataque devastador con ambas espadas, aumentando considerablemente tu daño por el próximo turno.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Eos Slice', 'dano', 'Balanceas ambas espadas de tal manera que creas un viento cortante, lanzando ondas de energía que atraviesan el aire e infligen daño a todos los enemigos en su camino. Empuja a los enemigos de 4-7 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Doble espada"]]'),
('Fuerza Imponente', 'dano', 'Levantas el mandoble con ambas manos y lo impactas en el suelo, liberando una onda que ignora hasta un 40% de la defensa física y destruye escudos. Aplica [Stun] de 2 turnos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('Fallen Crown', 'dano', 'Cargas tu propia energía en el mandoble, alzándolo como si llevaras la corona de un rey. Luego lo dejas caer con todo tu peso, creando una grieta vital en el suelo que daña a todos en un área frontal. Aplica [Knock Back] y [Lento].', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('Heraldo del Reino Eterno', 'buff', 'Clavas el mandoble en el suelo y emites una onda de autoridad real. Los enemigos débiles sufren [Miedo], y tus aliados ganan [Coraje del Reino] (aumento de 20% en STR y defensa).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('Grand Leader', 'buff', 'Enciendes la hoja del mandoble con una luz divina que fortalece el poder de tus aliados cercanos. Aumentas la fuerza de sus ataques y la defensa durante un corto período.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('Estrueno Imperial', 'dano', 'Acumulas energía durante 5 turnos, lo que te permite liberar un golpe de energía masiva con tu mandoble. El daño es devastador, pero consume gran parte de tu vitalidad. [16+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('One Strike', 'dano', 'Realizas un golpe vertical hacia el cielo con el mandoble, el cual libera una onda de choque que cae sobre los enemigos a tu alrededor.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('Thunder of the Empire', 'dano', 'Usas el poder de tu mandoble para crear un rayo de energía que golpea a todos los enemigos en un área grande.', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('Imperio Ascendente', 'dano', 'Realizas un golpe con tu mandoble que inflige daño masivo y lanza a los enemigos hacia atrás, interrumpiendo sus habilidades y dejándolos aturdidos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('Last Kingdom', 'dano', 'Acumulas la fuerza de todo tu ser para realizar un golpe cargado con el mandoble. Al liberar la habilidad, realizas un ataque físico devastador. El daño aumenta proporcionalmente a tu salud restante, y si tienes menos del 30% de salud, el daño se duplica.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Mandoble"]]'),
('Kingdom', 'dano', 'El caballero invoca el poder absoluto de su montura y su propia fuerza, desatando un ataque devastador que no solo golpea a un enemigo con una fuerza descomunal, sino que también corta a través de los corazones de todos los enemigos cercanos. Este golpe se hace con tal ferocidad que desgarra cualquier defensa. El golpe tiene una probabilidad del 20% de aplicar [Desgarrado], que aumenta el daño recibido por el objetivo en un 25% durante 2 turnos. Si la montura está presente y activa, el daño aumenta en un 30%. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Mandoble"]]'),
('Grand Knight', 'buff', 'El caballero se levanta en su totalidad, irradiando una poderosa aura de liderazgo, haciendo que todos los aliados cercanos a él sientan una renovada fuerza en su interior. Su presencia aumenta la moral y les da una increíble resistencia durante el combate. Los aliados también ganan [Coraje], un efecto que les permite ignorar hasta un 15% de la reducción de daño por resistencia durante el tiempo de duración. Si el caballero está montado, el área de efecto se amplía a 6 casillas, y el bono de daño aumenta a un 40%. Los aliados dentro de un rango de 10 metros alrededor del caballero reciben un aumento del 50% en su defensa y un 30% en su daño. Todos dura 3 rondas. (Requiere de un speech motivacional, solo se usa una vez en batalla) (1 NATURAL E INALTERABLE).', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"],["Grupo","Mandoble"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'grand-knight' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Samurai
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Spiritual Power', 'pasiva', 'Esta skill te permite almacenar espíritus dentro de tus katanas, cada skill consume [15%] de SP y recuperas [5%] de SP cuando no usas una skill de katana.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Katana Mastery', 'pasiva', 'Esta skill aumenta el daño mágico y físico de las skills de katana, además de aumentar su resistencia a los espíritus. [+10%]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Spirit Blade', 'dano', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, causando que una espada fantasma (invisible ante la vista) se presente para desenvolver cortes cometidos a un objetivo. [Daño: 1500 + Buffo]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Binding Darkness', 'debuff', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, enviando una ola de espíritus oscuros aulladores que someten al objetivo. [Daño: (Str + Int)/2]', '(STR + INT) / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Verse of Oblivion', 'dano', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, enviando susurros y lamentos de muertos que drenan la energía del objetivo. [Recupera el daño, daño de Spirit Blade]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rain Of Wisdom', 'debuff', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, provocando una lluvia de lágrimas de almas celestiales que recobran el HP del objetivo. [INT+AGI/2+d6]', 'INT + AGI / 2 * 1D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Cloud Sea Curse', 'debuff', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, liberando un fantasma de niebla translúcida que restaura estados anormales (Sleep, Deep sleep, Posion, Heridas graves, Sangrado, Curse, Stune, Stone, Theist/Creyente) y ocasiona el defecto [Sangrado] en enemigos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Purifying Breeze', 'buff', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, del cual otorga +Def. y +Def. Mág. mediante el uso de ebullición en la fuerza vital. [Escalado STR NATURAL * 5]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Doomed Aspirations', 'debuff', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, de éste surge un vórtice vacío de oscuridad y luz que provoca los estados 50% [Confusión] y 30% de [Infierno] en los objetivos del área. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sanguine Blossom', 'dano', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, donde se reproduce un limbo que consume estragos a través de la ira; pierdes -10% de HP a cambio de sangrados en el objetivo (causa 50% del daño realizado). [Requiere tirada +15]. Fórmula especial: [(STR + INT + 1d6) / 2]', '(STR + INT + 1D6) / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Ethernal Embrace', 'buff', 'Técnica que permite el desenlace del espíritu que yace en la katana del usuario, otorgando curación física y mayor agilidad. [Otorga "Haste": Que duplica los turnos ofensivos y defensivos.] [Cura: (STR)+1d6] [Dura 2 rondas] [15+] [CD: 2 rondas]', 'STR + 1D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Raging Inferno', 'dano', 'Una técnica que libera el espíritu en la katana del usuario, que persigue a los vivos como una banda de llama azul, esta flama tiene una fórmula especial al ser tu critico. Debes impactar físicamente (Hacer daño espiritual en general) a un enemigo por un corte espiritual antes, permite sellar espíritus en tus espadas.', 'INT + STR + AGI + SAB + 6D6', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'samurai' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Shogun
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Spiritual Power', 'pasiva', 'Ahora consume solo un 5%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Espíritu mayor', 'pasiva', 'El Shogun obtiene un espíritu mayor que puede manifestar para usar sus skills. El espíritu tiene HP y SP la combinación de stats del usuario.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Prosgre', 'pasiva', 'El Shogun obtiene 1 punto de status por cada alma obtenida que se suma directamente a alguno de sus 3 status más bajos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Apnema Espiritual', 'pasiva', 'El shogun alimenta a su espíritu mayor con almas menores aumentan su hp total en 1 y la de su espíritu en 2 por alma. Cada 10 niveles aumenta exponencialmente. [60: 1 y 2 / 70: 5 y 10 / 80: 50 y 100 / 90: 150 y 300 100: 300 y 600 / 110: 300+..]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Resonancia Espíritu - Usuario', 'pasiva', 'Al obtener una tirada igual al espíritu mayor se puede generar esta resonancia para combinarse y desbloquear el hechizo Resonancia total.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Espiritualismo', 'pasiva', 'Cuando el shogun obtiene almas puede almacenarlas para obtener puntos espirituales [5 puntos por alma] que puede utilizar para aumentar de forma falsa sus estadísticas. Los puntos de recuperan fuera de combate.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Tolerancia espiritual', 'pasiva', 'El shogun obtiene una armadura espiritual que le otorga su espíritu mayor. [50% de HP y SP falso para el Shogun] [100% de HP y SP para el espíritu]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Manifestación', 'utilidad', 'El shogun puede manifestar a su espíritu para que lo acompañe en la batalla. Puede usar tus habilidades. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sharim', 'buff', 'El shogun puede manifestar una parte de su poder espiritual con sus aliados otorgándoles bonus a su resistencias o a sus daños en 10%. [+1% por cada 1000 puntos de stats]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Resonancia total 5+', 'buff', 'El espíritu mayor se manifiesta físicamente alrededor del shogun y le otorga su poder al 100% transformándose en una armadura espiritual que varía según el espíritu utilizado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shogun Court', 'dano', 'Realizas un corte manifestando tu poder espiritual que reduce el SP de los enemigos impactados. [STR+4D6]. El SP cortado equivale al 5% que es incurable, además de irrenegerable durante 4 rondas. Se puede stakcear hasta un máximo del 30%, pero no se reinicia el contador de rondas.', 'STR + 4D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Spiritual Charge', 'buff', 'El shogun sacrifica su turno para recargar sus puntos espirituales y obtiene un -5 en su siguiente tirada.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Soul Pact', 'buff', 'El shogun liga su alma a un compañero otorgándole 50% de una de sus estadísticas a costo de su turno. [15+] Solo se activa durante esa ronda completa. Al gastar un 20% puede ceder hasta un máximo de 70%. Si gasta un 30% puede hacerlo con 3 estadísticas. No se puede otorgar stats falsos. Además, al declarar utilizar el efecto del 30% se aplica un CD del mismo durante 4 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rugid', 'dano', 'El shogun manifiesta parte del poder de su espíritu mayor lanzando un aura a su alrededor que otorga regeneración de 30% de HP o SP a sus aliados durante 1 turno. Es el jugador quien elige si a un aliado o enemigo, causa daño igual a su [INT x 1d20 a los enemigos].', 'INT * 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Blessid', 'debuff', 'El shogun manifiesta parte del poder de su espíritu mayor anulando el turno de 1 objetivo u otorgándole una acción instantánea [15+] En caso enemigo, se adjunta a un SD.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Brahma', 'debuff', 'Manifiestas el poder de tu espíritu mayor creando una onda espiritual que empuja a los enemigos utilizando tu fuerza como daño. Puedes empujar aliados. Aplica x2 a enemigos espirituales.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Retractism', 'debuff', 'El Shogun manifiesta el poder de su espíritu mayor atrayendo a todos los objetivos en la zona y anclándolos durante 3 turnos además, recibes una reducción del 30% de cualquier daño recibido (en tu turno de defensa de esa ronda). Los objetivos anclados no pueden utilizar habilidades de desplazamiento. 10+', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Empactum Ran', 'debuff', 'El Shogun manifiesta el poder de su espíritu mayor calmando las malas intenciones y guardándolas en un alma vacía que puede utilizar en otra ronda como un bonus de +3 a una tirada suya o de un aliado. 8+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Kumaris', 'buff', 'El shogun manifiesta el poder de su espíritu mayor adaptando una de las skills de sus aliados acomodándola en un alma vacía para después liberarla de forma potenciada en un 80%. [15+] [Se puede usar como preparación] Tras liberarse se toma un CD de 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Diss''harma', 'utilidad', 'Manifestando el poder de su espíritu mayor el Shogun puede revelar las trampas y a los enemigos escondidos revelando su alma y otorgándoles un -5 durante 2 turnos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Enfrantis', 'dano', 'El espíritu del Shogun se manifiesta atacando directamente con un rayo de energía espiritual utilizando su hp como daño. Te resta el hp usado. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Coperatim', 'buff', 'El shogun manifiesta el poder de su espíritu mayor otorgándoselo a un aliado para que este manifieste sus skills durante 2 rondas. Si la skill consume algo, se te gastará a ti. Si recibe daño, el daño va al Shogun. No puedes usar skill que requieran de tu espíritu mayor en ese tiempo. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Meditación', 'cura', 'El Shogun puede consumir la mitad de sus puntos de alma para recuperar 20% de SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sabiduría', 'dano', 'El shogun puede utilizar su espíritu mayor para crear una marca de debilidad en un objetivo causando 100% de daño extra de la próxima fuente de daño. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Esperanza', 'utilidad', 'Cuando el Shogun está por debajo del 10% de su HP o SP puede ocultar a su espíritu mayor durante x rondas para curarse. [10% por ronda] [Tiene un 50% de fallo]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Magnaminidad', 'buff', 'El Shogun puede aumentar durante 5 rondas sus tiradas en +5 sacrificando 30% de HP y SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Voluntad Espiritual', 'buff', 'El Shogun puede manifestar a su espíritu mayor para obtener defensas elementales en un 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Purezi', 'cura', 'El Shogun puede manifestar su poder espiritual para purificar los estados alterados de sus aliados [Sangrado, Maldición, Cristalización, Cansancio, Anclado, Debilitación, Escarchado, Pollo, Sapo, Teísta y Ateo].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Espejismo', 'utilidad', 'El Shogun puede manifestar a su espíritu mayor para realizar un espejismo de un rival, el Shogun toma su forma durante 5 rondas usando sus habilidades y objetos en una forma espiritual. [Se puede cancelar cuando quiera, el daño es la mitad de la unión de los 2 stats más bajos del Shogun] [18+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Juicio Espiritual', 'utilidad', 'El Shogun desafía a un objetivo a una pelea espiritual y ambos pasan al plano espiritual donde el espíritu del Shogun se manifiesta y empieza el combate en un 1 vs 1 que dura 5 rondas, si el Shogun derrota al enemigo, obtiene la mitad de sus características durante 5 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'shogun' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Kakuzu
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Spiritual Power', 'utilidad', 'Ahora consume solo un 5%.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Paz Interior', 'pasiva', 'Al entrar en meditación, el Rokuzu es capaz de acceder al M. Espiritual de forma fácil y sencilla.', null::text, 'no_lleva', '{}', '[]'),
('Especialista de Almas', 'pasiva', 'Consumir cierto tipo de almas te otorga diferentes bonos extras (positivos o negativos) de puntos espirituales. Asimismo, puedes encapsular almas para su uso posterior, además de clasificarlos.', null::text, 'no_lleva', '{}', '[]'),
('Sen', 'pasiva', 'Obtienes la mécanica del contado conocido como [Sen], este medido de carga son las habilidades [Setsu - Getsu - Ka], las cuales al utilizarlas otorgan un punto. Se puede obtener un máximo de 3 puntos de este contador. Los puntos se obtienen al realizar los combos necesarios de habilidades. Setsu: Hakaze > Yukikaze, Getsu: Hakaze > Jinpu > Gekko. Fuko > Mangetsu, Ka: Hakaze > Shifu > Kasha. Fuko > Oka,', null::text, 'no_lleva', '{}', '[]'),
('Iaijutsu', 'pasiva', 'Permite ejecutar habilidades según la cantidad de [Sen] con las que cuente el jugador: (1P - Hinganbana), (2P - Tenka Gokuen) y (3P - Midare Setsugekka)', null::text, 'no_lleva', '{}', '[]'),
('Kenki', 'pasiva', 'El espíritu dentro de la katana aprende a utilizar el [Kenki] que es una energía espíritual obtenida en combate. Este poder se obtiene de todas las habilidades de Katana y del espíritu que posea el Rokuzu. Cada ataque aumenta un 10% el contador hasta un máximo de 100% permitiendo liberar según el contador una habilidad de tipo [Hissatsu].', null::text, 'no_lleva', '{}', '[]'),
('Consumidor de Almas', 'pasiva', 'El Rokuzu tiene la capacidad de consumir almas para aumentar de forma falsa su [STR-INT-SAB] durante el combate. Cada alma consumida le otorga 10 puntos espirituales. Estos puntos al ser usados en batalla, desaparecerán. Y volverán a aparecer tras ser cargados o fuera de combate.', null::text, 'no_lleva', '{}', '[]'),
('Hakaze', 'dano', 'Lanzas un corte espiritual en cruz hacia un enemigo para aplicarle daño a melee. Con 10+ se pueden activar combos. Sin embargo, estos combos si otorgan dado de defensa.', null::text, 'pendiente', '{}', '[]'),
('Yukikaze', 'dano', 'Utilizas el frío sentimiento de la muerte para lanzar un corte hacia el oponente para dañarlo, finalizando con una estocada con tu espada hacia atrás que aplica un daño extra hecho por el espíritu dentro de la katana.', null::text, 'pendiente', '{}', '[]'),
('Jinpu', 'dano', 'Utilizas la energía dentro de la katana para lanzar un corte de lado a un objetivo, para seguidamente, realizar una estocada que marca un punto débil al enemigo, aplicando un 50% extra de daño en el punto marcado. Esta habilidad ignora [Barreras mágicas].', null::text, 'pendiente', '{}', '[]'),
('Gekko', 'buff', 'Tomas una postura calmada, para hacer que la hoja de tu espada, cargada con energía espiritual, dance en forma de medialuna sobre el oponente para aplicar mucho daño. Además, esta habilidad hace que el objetivo retroceda 5 casillas, además se le aplice [Knock back] por 1 ronda entera.', null::text, 'no_lleva', '{}', '[]'),
('Fuko', 'dano', 'Lanzas varios cortes hacia un objetivo para acercarte al objetivo y aplicarle [Focus].', null::text, 'pendiente', '{}', '[]'),
('Mangetsu', 'dano', 'Lanzas un corte rotatorio con tu katana espiritual para hacer daño a los enemigos circundantes en (2x2) para alejarlo y reducir su defensa física y espiritual en 15%.', null::text, 'pendiente', '{}', '[]'),
('Shifu', 'dano', 'Cargas energía espiritual en tu katana para lanzar un corte ascendente mediante un salto, para caer con un corte descendente hacia un objetivo. Esta habilidad otorga [Guardia Samurai] que elimina o reduce los efectos de ataques sorpresa.', null::text, 'pendiente', '{}', '[]'),
('Kasha', 'dano', 'Lanzas dos cortes con tu katana cargada, para hacer retroceder al objetivo, además de aplicar [Blind]. Esta habilidad incrementa su daño si el objetivo cuenta con HP mayor al del ejecutor.', null::text, 'pendiente', '{}', '[]'),
('Oka', 'dano', 'Giras violentamente sobre un enemigo, saltando, colocando tu katana para que realice cortes ascendentes que dañan mucho al enemigo repetidamente. Esta habilidad aplica [Anclado] además de [Sangrado Grave].', null::text, 'pendiente', '{}', '[]'),
('Kakure Basho', 'buff', 'Utilizando la energía espiritual que posees, entras en un estado avanzado de [Hide] que te otorga un bonificador de daño extra (30%) al realizar un ataque en este estado. [14+]', null::text, 'no_lleva', '{}', '[]'),
('Ukai', 'buff', 'Utilizas la energía espiritual dentro de la katana para desviar un ataque mágico o de energía mediante una postura limpia y recta. Tiene sus detalles.', null::text, 'no_lleva', '{}', '[]'),
('Third Eye', 'buff', 'Empleas el poder espiritual dentro tuyo para cubrir tu cuerpo y reducir el daño entrante en 20% a cambio de reducir la potencia de tus ataques en 30% durante 2 rondas. CD: 2.', null::text, 'no_lleva', '{}', '[]'),
('Reitikei Hyoui', 'debuff', '[18+ Natural] Permite mediante una [SD] tomar el control de un objetivo mediante una posesión espiritual. Al entrar en este estado, el alma tanto de Kakuzu como el del objetivo. La probabilidad de mantener la posesión disminuye cada ronda. Manifiesta el poder de la habilidad robada para utilizarse según los parametrós del Kakuzu.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"]]'),
('Hinganbana', 'dano', 'Envainas tu espada para cargar energía espiritual en la misma, bajo una postura de guardia, luego, la desenvainas rápidamente, para lanzar diversos cortes violentos (5) (+1 cada 100 natural en STR) en zona sobre los enemigos delante tuyo. Esta habilidad aplica [Sangrado Grave] al igual que [Confuse] con 40%. [15+]', null::text, 'pendiente', '{}', '[]'),
('Tenka Gokuen', 'dano', 'Envainas tu espada para cargar energía espiritual en la misma, bajo una postura de guardia, luego, la desenvainas rápidamente, para lanzar un corte que se dispersa en 3 (+1 cada 150 en INT natural) cortes en cono hacia los oponentes en zona, finalizando con una explosión de energía espiritual que persigue los cortes hacia el oponente. Aplica [Float], [Paralisis] y [Confuse] con 30% este último.', null::text, 'pendiente', '{}', '[]'),
('Midare Setsugekka', 'buff', 'Envainas tu espada para cargar energía espiritual en la misma, bajo una postura de guardia, luego, la desenvainas rápidamente, para lanzar dos cortes devastadores que aplican daño [Perforante] hacia el objetivo, permite absorber parte del daño efectuado como recuperación de HP igual al 20%. Además, otorga [Incurable] del daño realizado. [20 Natural].', null::text, 'no_lleva', '{}', '[]'),
('Hissatsu - Gyouten (20%)', 'dano', 'Lanzas un corte en embestida tomando desprevenido al oponente con ataque veloz.', null::text, 'pendiente', '{}', '[["Grupo","Habilidades kenki"]]'),
('Hissatsu - Yanten (30%)', 'dano', 'Lanzas un corte hacia un oponente con energía espiritual (6 casillas), tras esto, retrocedes de 2 a 4 casillas hacia atrás en un salto.', null::text, 'pendiente', '{}', '[["Grupo","Habilidades kenki"]]'),
('Hissatsu - Kyuten (40%)', 'debuff', 'Giras, lanzando una patada lateral, finiquitando con un corte espiritual al oponente que le aplica [Stun] por 3 turnos.', null::text, 'no_lleva', '{}', '[["Grupo","Habilidades kenki"]]'),
('Hissatsu - Guren (50%)', 'dano', 'Cargas la espada de energía epiritual, lanzando un único corte en línea recta, que al impactar, se divide en diversos cortes que atraviensan al oponente aplicando mucho daño, además de [Cansancio].', null::text, 'pendiente', '{}', '[["Grupo","Habilidades kenki"]]'),
('Hissatsu - Mugetsu (100%)', 'dano', 'Esta habilidad se puede usar tanto al tener cargado la barra de [Kenki] como con un dado de 20 [NATURAL E IRREDUCIBLE]. Canalizas la energía espiritual tuya y la que se haya dentro de tu katana, resonansando en una habilidad de ataque única según el espiritu dentro. Por tu parte, lanzas varios cortes desde todas las direcciones a los oponentes en una zona o a uno solo. Finiquitando con un corte ascendente que corta aquello que el ojo común no podría.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Habilidades kenki"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'kakuzu' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Shokuzu
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Sensutairu', 'pasiva', 'Al obtener 3 puntos de un mismo indicador [Setsu - Getsu - Ka], el jugador puede decidir si darle un efecto a sus dos siguientes habilidades. [Sensutairu] no elimina los puntos [Sen]. Setsu: Aplica [Escarchado] reduciendo la tirada en -5. Getsu: Aplica [Ignorante] haciendo que cualquier ataque que tenga efecto secundario, además del daño, no se aplique ni active. Ka: Aplica [Robo de vida] igual al 40% del daño efectuado. [Tiene sus detalles].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Bladedance', 'pasiva', 'Permite utilizar armas con filo como si fuesen katanas en caso de no portarlas. Tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Postura', 'pasiva', 'El Shokuzu aprende y sabe utilizar diferentes posturas que le otorgan beneficiosos en combate y fuera de este.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Potenciador por almas', 'pasiva', 'El Shokuzu puede incrementar la potencia o fórmula de un arma al impregnar parte de su alma en ella.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Domador de Almas', 'pasiva', 'El Shokuzu obtiene un bono de +2 en ataque y +1 en defensa contra espíritus y seres etericos. A su vez, obtiene +1 en CHR contra ellos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fearless', 'pasiva', 'Ignora el estado [Fear], [Chaos], [Confuse], [Panic] y cualquier basado en miedo por su entrenamiento.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ejército Funebre', 'pasiva', 'Al contar con mínimo 3 espíritus mayores en combate, obtienes un +2 en tus tiradas de ataque y +2 en tus tiradas de defensa. Obtienes +1 en tiradas SD y HD.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Soul Division', 'pasiva', 'El Shokuzu puede fragmentar parte de su alma, espiritus y otros seres espirituales para utilizarlo en batalla.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Combos útiles', 'pasiva', 'Otorga efectos a los combos realizados para obtener [Sen], aparte del original. Las ganancias de [PA] no se stackean, se reemplazan. Hakaze > Yukikaze: Otorga daño elemental a las siguiente 5 habilidades [Fuego, Rayo, Viento, Hielo]. Otorga 20 [PA] y el dado de reacción en +2 durante 5 rondas. Hakaze > Jinpu > Gekko: Incrementa el daño realizado en un 30%. Otorga 50 [PA] y sube el [Kenki] en 20%. Fuko > Mangetsu: Incrementa el rango de las siguientes 2 habilidades. Otorga 30 [PA] y sube el [kenki] en 30%. Hakaze > Shifu > Kasha: Aplica [Reflect] sobre el Shokuzu a las siguiente habilidad mágica que reciba. Otorga 60 [PA] y sube el [Kenki] en 10%. Fuko > Oka: Incrementa el ASPD en +2 (durante 3 rondas, no stackeable). Además, otorga reducción de daño elemental igual al 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Estancia de Meditación', 'dano', 'El Shokuzu guarda su katana para recuperar todos sus puntos espirituales a cambio de obtener un -3 en su siguiente dado de ataque y un -2 en su próximo dado de defensa.', null::text, 'pendiente', '{}', '[]'),
('Enpi', 'dano', 'Mediante el poder imbuido en la katana, despliegas un corte ascendente, que se transforma en un corte cruzado que se lanza hacia un enemigo hacia adelante que reduce sus siguientes dos dados de defensa contra ti en -3. [15+]', null::text, 'pendiente', '{}', '[]'),
('Fuga', 'dano', 'Lanzas un único corte que mediante el poder del espíritu mayor, se potencia en el ambiente, amplificando su zona, asemejandose a un tornado de cortes que impacta contra el oponente aplicando [Sangrado Grave] y [Gangrena].', null::text, 'pendiente', '{}', '[]'),
('Meikyo Shisui', 'buff', 'Canalizas el poder de los [Sen] para incrementar tu ASPD y VdM. Además, otorga prioridad de impacto y duplica los puntos de [Sen] obtenidos durante 4 rondas. CD: 5. [16+]', null::text, 'no_lleva', '{}', '[]'),
('Meditate', 'buff', 'Permite incrementar el porcentaje de [Kenki] en 20% tras gastar tu turno. Además, recuera SP. Activa una regeneración pasiva de HP del 5% durante 4 rondas.', null::text, 'no_lleva', '{}', '[]'),
('Hagakure', 'utilidad', 'A cambio de tu turno, transformas los puntos [Sen] en porcentaje de [Kenki]. Además cada punto obtenido desde ahora por [Sen] incrementa un 20% los [Kenki].', null::text, 'no_lleva', '{}', '[]'),
('Ikishoten', 'dano', 'Gastas tu turno de ataque, reduciendo tu siguiente tirada de defensa en -5 a cambio de obtener +50% de Kenki.', null::text, 'pendiente', '{}', '[]'),
('Tsubame-Gaeshi', 'dano', 'Gastanando un 30% de SP, replicas de forma consecutiva las dos últimas habilidades de [Iaijutsu]. [15+]', null::text, 'pendiente', '{}', '[]'),
('Shoha', 'dano', 'Lanzas con el poder de la katana y tu alma imbuida en ella, (ASPD) cortes (+1 cada 50 NAT de SAB) que aplican debuffos aleatorios al afectado. Estos cortes se pueden dispersar para atacar a más objetivos a coste de reducir su potencia.', null::text, 'pendiente', '{}', '[]'),
('Ogi Namikiri', 'buff', 'Concretando una postura base, incrementas la dificultad, tomando una postura más ergida e intimidante, abalanzandote sobre el oponente para lanzar cortes espirituales hacia los objetivos. Aquel que reciba el primer impacto, dará siempre golpe crítico, al resto será daño normal. [13+]', null::text, 'no_lleva', '{}', '[]'),
('Mineuchi', 'dano', 'Gastas un porcentaje de HP y SP, para convertirlo en daño dañando al oponente con daño verdadero.', null::text, 'pendiente', '{}', '[]'),
('Hyosetsu', 'dano', 'Clavando la katana en el suelo, convocas el poder del espíritu mayor, indicando que lanze sobre la zona una habilidad que se dispersa en violentos cortes hacia los enemigos cercanos, marcandolos y revelando su ubicación a todos los peleadores.', null::text, 'pendiente', '{}', '[]'),
('Bunkatsu', 'dano', 'Lanzas cortes hacia los oponentes para fragmentar su almas. Esto se traduce como diversos efectos según lo cante el Shokuzu [Reducción de defensas, Reducción de ataque, imposibilidad de activar activas/pasivas y perdida de memoria]. No se stackean. [15+]', null::text, 'pendiente', '{}', '[]'),
('Dapen-ka', 'dano', 'Utilizando tu katana carga de energía espíritual, lanzas un corte que anula barreras y regeneraciones.', null::text, 'pendiente', '{}', '[]'),
('Burando', 'debuff', 'Lanzas un estoque o corte que activa una "Marca Espíritual". Esta marca impide que el objetivo active cualquier tipo de Hide, además, reduce un porcentaje de cualquier estado beneficioso que se aplique.', null::text, 'no_lleva', '{}', '[]'),
('Goutou', 'utilidad', 'Estado. Permite robar una habilidad para manifestarla mediante el poder de tu espíritu mayor al utilizar [Reitikei Hyoui].', null::text, 'no_lleva', '{}', '[]'),
('Kagami', 'utilidad', 'Mediante el poder de un espirítu mayor, replicas la habilidad de un oponente para atacarlo en su contra. La habilidad ve su potencia reducida en un 50%.', null::text, 'no_lleva', '{}', '[]'),
('Seisei', 'cura', 'Clavas tu katana sobre un objetivo o terreno, para, mediante tus poderes, comenzar a purificar o exorcizar a un espíritu malvado. Sirve además, para eliminar estados o cambios de estadística.', null::text, 'no_lleva', '{}', '[]'),
('Hissatsu - Shinten', 'dano', 'Lanzas una estocada ascendente, desprendiendo violentamente tu energía espiritual en él, aplicando daño [Perforante], marcando a un oponente en ese punto.', null::text, 'pendiente', '{}', '[["Grupo","Habilidades kenki"]]'),
('Hissatsu - Senei', 'debuff', 'Manifiestas, espiritualmente, una segunda katana (en caso de no poseerla), para lanzar un corte cargado de energía espíritual en X, que reducen las defensas mágicas de los afectados en 30%. Además, lo hace retroceder, aplicando [Fear] durante 1 ronda.', null::text, 'no_lleva', '{}', '[["Grupo","Habilidades kenki"]]'),
('Hissatsu - Soten', 'dano', 'Lanzas un corte rápido que se dispersa en todas las direcciones aplicando mucho daño y [Sangrado Grave]. Durante 3 rondas, obtienes un "aura" de cortes, que aplican daño a los objetivos que te ataquen a melee (2x2).', null::text, 'pendiente', '{}', '[["Grupo","Habilidades kenki"]]'),
('Hissatsu - Chiten', 'dano', 'Mueves gracilmente tu espada, reduciendo el daño físico en un 50%, y el mágico/elemental en un 20%. Además, activa de forma pasiva, lanzas un corte físico o de energía espiritual cada vez que recibas daño, como valor fijo de 20k. Puedes cancelar este estilo, para lanzar un único corte violento que retira cualquier estado benefioso.', null::text, 'pendiente', '{}', '[["Grupo","Habilidades kenki"]]'),
('Zantetsuken', 'dano', 'Cargas absolutamente todo tu poder espiritual (70% de SP), para lanzar un corte que daña directamente el alma del oponente. Esta habilidad ignora cualquier tipo de barrera o cupula, pudiendo ser lanzada desde lejos como un corte espiritual de gran tamaño y potencia. Esta habilidad arranca el alma del cuerpo del portador, en caso de no cortarla, aplicando [Coma] sobre el cuerpo. Si el objetivo no regresa a su cuerpo, vagará por la eternidad. [2 20s NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Habilidades kenki"]]'),
('Hissatsu - Owari', 'dano', 'Desactivando las habilidades [Hissatsu] y [Sen], lanzas un desvatador corte sobre todo el escenario que daña a todos por igual. Esta habilidad tiene un porcentaje de cercenar. Daña violentamente a los enemigos afectados, mientras que a los que lo presenciaron, obtiene [Fear] y [Panic]. [20 NATURAL E IRREDUCIBLE, SOLO CON 200% DE KENKI]. Necesita cumplir las condiciones del crítico del 100% para su ejecucion.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Habilidades kenki"]]'),
('Kaeshi', 'cura', 'Es un estado que se activa mediante la carga de energía espíritual del Shokuzu. Este estado vuelve cualquier habilidad no Hissatsu, como Kaeshi, volviendo cada valor como crítico, incrementando su rango y prioridad. A camnbio, anula la regeneración y curación de SP. Dura 5 rondas. CD: 10. [1 NATURAL E INALTERABLE].', null::text, 'pendiente', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"],["Grupo","Habilidades kenki"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'shokuzu' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Ronin
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Hoja Solitaria', 'pasiva', 'Cuando el Ronin utiliza una katana, este ignora la restricción de ASPD en sus básicos, además, obtiene +1 en ASPD. [+1 cada 500 de AGI]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Posturas', 'pasiva', 'Permite aprender y dominar determinadas posturas para obtener diferentes bonificiones al masterizarlas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Postura a Postura', 'buff', 'El Ronin elige si cambia de postura al inicio de cada ronda, más no en su propio turno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Postura Defensiva', 'buff', 'En esta postura todos los ataques que recibas se reducen en un 10%. Sin embargo, aumenta en 3 turnos los efectos alterados negativos que recibas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Postura de Contraataque', 'buff', 'En esta postura utilizas la hoja de tu katana para frenar un ataque físico, para de forma consecutiva lanzar un ataque con tu cuerpo que aplica la misma cantidad de daño. Todos tus ataques en esta postura se reducen en un 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Postura de Ataque', 'buff', 'En esta postura la hoja esta desenfundada, preparado para el ataque. En esta postura impide un contraataque (recibirlo y otorgarlo).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Menguen', 'buff', '[POSTURA DE DEFENSA] Entras en un estado defensivo que anula cualquier ataque físico que recibas. A su vez, reduces en un 30% un ataque de energía, además de contar con un 10% de cortar dicho ataque. Anula cualquier efecto secundario del ataque. Tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Fukuri', 'buff', '[POSTURA DE CONTRAATAQUE] Entras en un estado de contraataque que aumenta tu dado en defensas en +2 durante 3 rondas. A su vez, triplica la potencia de un contraataque y puede aplicar [Debilitado] con 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Onigiri', 'dano', '[POSTURA DE ATAQUE] Colocas tu espada frente a su oponente y utilizando toda tu velocidad aplicas cortes con un 100% de aplicar [Sangrado Grave] hacia los afectados en una zona de 4x4. Esta habilidad puede cortar contraataques y ciertas defensas. [STR+AGI]*ASPD.', '(STR + AGI) * ASPD', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'ronin' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Chikuden
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Espada Solitaria', 'pasiva', 'El Chikuden obtiene un aumento en +2 de ASPD, VdM de +4 casillas y 50% de probabilidad de daño vampírico si esta solo en combate, al igual que un AC del 50% en HP y SP. Si esta acompañado, gana solo la mitad.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Recompensa', 'pasiva', 'Obtiene mayores recompensas por misiones y/o mazmorras.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Capacitado', 'pasiva', 'Se le hace más fácil aprender posturas, además, puede cambiar entre ellas sin penalidad. (No aplica en cambios de respiración).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Espada Veloz', 'dano', 'Lanza un veloz corte que no puede ser visto por ojos nos adaptados. Aplica un valor de daño fijo (puede disminuir/aumentar según el objetivo) que aumenta según la evolución.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Flash Slash', 'dano', 'Lanzas una arremetida veloz contra el oponente que es capaz de ignorar barreras y defensas según la circunstancia. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Calm Mind', 'buff', 'Estado de concentración que ignora durante 2 rondas estados alterados negativos. [CD: 3 Rondas]. Esta habilidad no elimina los que ya están activados.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Enlace', 'utilidad', 'Estado. Media acción. Durante este estado el Chikuden puede realizar combos encadenando posturas que conozca. Dura 3 rondas. Cuesta 10% de SP cada combo exitoso.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('División', 'dano', 'Lanza un corte que elimina la regeneración de un objetivo, además de aplicar daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Afiladura', 'buff', 'El Chikuden afila su espada para aumentar en 15% la potencia de sus ataques durante 3 rondas. Además, tras acertar ataques con [Afiladura] el objetivo recibe [Sangrado Grave]. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chaos Slice', 'dano', 'El Chikuden se mueve velozmente cerca del objetivo, despistandolo, para luego, lanzar un corte en un punto ciego que aplica el estado [Chaos] durante 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sword of War', 'dano', 'El Chikuden se concentra y se mueve velozmente en una zona de 6x6 para atacar a todos los enemigos dentro de la zona, aplicando diversos cortes y daños. Esta habilidad se utiliza como base, pues se encadena con las posturas. [14+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bow of War', 'dano', 'Lanzas flechas afiladas cual espada a los objetivos en zonas alejadas para mostrarlos, evitando que entren en [Hide].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hoja Endurecida', 'buff', 'Debido a tu gran uso de la espada, [Parry] evoluciona a [Hoja Endurecida] que permite devolver el ataque físico que recibas de aplicar bien el contragolpe.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hoja Quebrante', 'debuff', 'Lanzas corte veloces hacia el objetivo que reduce su STR. Si es lo suficientemente bajo, el objetivo no podrá sostener armas consigo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('No Mercy', 'buff', 'Estado. Esta habilidad permite atacar al HP directo. Sin embargo, no vuelve el ataque penetrante ni perforante, solo ignora cualquier tipo de desvío del daño.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Marca Limitante', 'dano', 'Lanzas un corte al objetivo que bloquea hasta su ultima habilidad usada la cantidad de energía que puede gastar durante 2 rondas. [CD: 2 rondas]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Menfugiri', 'dano', 'Utilizas un combo seguido de posturas de ataque, defensa y contraataque a tu voluntad que debes cantar. [20 NATURAL E IRREDUCIBLE].', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'chikuden' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Crusader
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Demon Bane', 'pasiva', 'Aumenta daño contra los tipo demonio en 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Protección Divina', 'pasiva', 'Aumenta tu defensa contra los demons en 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cure', 'cura', 'Curas a un objetivo de silencio, chaos, blind, berserk o curse.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Aura de defensa', 'buff', 'Reduce el daño de rango 60% pero reduce tu movilidad a la mitad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Grand Cross', 'dano', 'Ejecutas cierta acción con tu espada para crear una cruz en el suelo que causa daño holy a todo lo que esta dentro (ejecutar cierta acción debes especificar, como rezar algo, clavar y girar la espada, gritar, etc)(Const + Int)(20: es const + int + tu hp total / 2 x 1d20)(Recoil de 10% y poder curarme mientras ejecutó la skill)(CD 5 Turnos)', 'CNS + INT', 'lista', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Guardia', 'buff', 'Tienes 70% de protección ante ataques físicos. (1d100)(1d6 Turnos)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Heal', 'cura', 'Utilizas tu poder divino para para curarte o curar a un objetivo. (20% Int).', 'INT * 20%', 'lista', '{}', '[["Categoría","Activa"]]'),
('Holy Cross', 'dano', 'Manifiestas parte del poder divino en forma de una cruz que hace daño en área sobre el terreno. (Int).', 'INT', 'lista', '{}', '[["Categoría","Activa"]]'),
('Devotion', 'buff', 'Lanzas una cadena de protección que otorga algunos de tus buffos a los aliados a los que encadenes además de recibir 100% del daño de esos aliados.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shield Boomerang', 'dano', 'Lanzas tu escudo y este regresa, si impacta a un objetivo el dmg es calculado por el peso y 10% de tu str.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Reflect Shield', 'buff', 'Al evolucionar, eliges un tipo de daño y lo reflejas. (Mágico/Físico/Distancia), al obtener más nivel puedes reflejar más.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'crusader' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Paladín
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Armadura de Paladín', 'pasiva', 'Otorga al paladín un armor class de su 80% hp al iniciar el combate (esta armadura baja siempre los primeros daños que reciba y no reduce ningún daño por pasivas).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Guardia', 'pasiva', 'El paladín siempre tiene guardia levantada, otorga (+1 por cada 80 de sabiduría) bonus a las tiradas en defensas de aliados.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sentido Protector', 'pasiva', 'El paladín obtiene un bonus de resistencias por cada aliado golpeado por ronda (max 10% gana 1% por cada golpe que hayan dado a un aliado en una ronda anterior).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Reflejo', 'pasiva', 'Reflect shield puede reflejar todo tipo de ataque (Tiene sus detalles).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Divine Sense', 'utilidad', 'Permite detectar maldad/creaturas malvadas/demonios/malas intenciones/creaturas ocultas e ilusiones (+10).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Charge Stun', 'debuff', 'El paladín carga su arma o escudo y puede aturdir a un objetivo (1d6).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Armadura de Luz', 'buff', 'El paladín puede otorgar a si mismo o un aliado una armadura de luz que reduce el daño físico en 25%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aura de Luz', 'buff', 'El paladín puede otorgar a si mismo o un aliado una aura que reduce daño mágico en 20% (15% para el paladin)(no se puede acumular con armadura de luz).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Guardia de Luz', 'buff', 'El paladín puede proteger a sus aliados desplazándose frente a ellos (+10).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sacrificio', 'dano', 'El paladín recibe 30% más de daño a cambio de recibir el impacto de 1 o varios objetivos en combate.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Arma de Luz', 'dano', 'El paladín recubre su arma de luz y causa daño igual a 25% hp actual por golpe perdiendo 5% de hp por cada golpe que acerté.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Espadas de Luz', 'dano', 'Un aura de luz se coloca alrededor del paladín en forma de espadas, estas causan daño a los enemigos cercanos al paladín al iniciar su turno y otorgan arma de luz a los aliados cercanos como bono de daño (20%).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Vanguardia', 'buff', 'El paladín puede colocar un estandarte divino de luz que otorga un aumento de vel de ataque de 10% y daño mágico con cada golpe (20% del hp del paladín).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tiara Crussader', 'buff', 'Activa un aura divina que otorga un buff de 1 ronda(+1 cada 8k de hp) a sus aliados (-50% de daño recibido) (15+).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Santuario de Levi', 'dano', 'El paladín crea un área de luz mágica que causa daño a todos los enemigos dentro y cura a los aliados según su hp faltante ( cura/daña 10% del hp por cada 20%de hp faltante) (15+).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Llamado Divino', 'dano', 'El paladín realiza un llamado divino que aumenta el alcance de sus armas y les permite lanzar golpes de luz en área (15+)(-20% Vel Ataque).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Destello Divino', 'dano', 'El paladín libera un destello divino que tiene 50% de matar a un demonio o entidad malvada y a los no demonios o entidades les ciega durante 10 turnos y reciben 50% más de daño de todas las fuentes.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Defendio', 'buff', 'El paladín toma su mayor postura defensiva y aumenta su resistencia física, mágica, elemental, a distancia en 80% (Dura 3 rondas).', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Devolution', 'dano', 'El paladín lanza un rayo de luz donde convertirá todo el daño que haya recibido y lo lanza a un objetivo que es perseguido por este rayo.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'paladin' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Dark Crusader
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Indispose', 'cura', 'Sustituye a Cure. Aplica los siguientes estados: Blind, Chaos, Panic, Silence, Berserker y Fear. Uno solo de forma aleatoria.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Aura de Defensa', 'buff', 'Reduce el daño de rango en un 40%, pero tu velocidad baja en un tercio.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Demon Protection', 'buff', 'Sustituye a Demon Bane. Reduce los daños de tipo demonio en un 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Revelation Rage', 'buff', 'Sustituye a Protección Divina. Aumenta los daños hacia tipo [Holy] en un 10%.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Dark Cross', 'dano', 'Sustituye a Grand Cross. Aplica daño de oscuridad y sombra en forma de una cruz invertida. Mantiene las especificaciones y la fórmula.', null::text, 'pendiente', '{elemental,oscuridad}', '[["Categoría","Mejora"]]'),
('Guardia', 'buff', 'Reduce ataques mágicos.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Sicken', 'buff', 'Sustituye a Heal. Lanzas el estado de [Sick] hacia un objetivo que reduce la potencia de sus ataques en un 20% mediante un soft defense.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Unholy Cross', 'utilidad', 'Sustituye a Holy Cross. Solo cambia a oscuridad.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Irreligious', 'dano', 'Sustituye a Devotion. Lanzas una cadena de oscuridad sobre tus aliados para que sus futuros 3 ataques apliquen los estados de [Indispose] de forma aleatoria. También, permite compartir los buffos que desees con tus aliados, además de recibir un 80% del daño que reciban.', null::text, 'pendiente', '{}', '[["Categoría","Mejora"]]'),
('Reflect Shield', 'buff', 'Reduce los tipos de daño a (Distancia / Espiritual)', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Mente Perturbada', 'pasiva', 'Permite recibir un 15% más del daño que reciba un aliado al cual te encadenes mediante [Irreligious]. Pero aumenta el daño del mismo en 15% a sus daños finales.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Shadow Eater', 'pasiva', 'Permite consumir un porcentaje de sombras y oscuridad de otros seres para reducir el daño o aumentar el daño propio.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ira Desmedida', 'pasiva', 'Si un aliado del DC es dañado estando este presente, el DC recibe un turno extra al final de esa ronda. Solo se puede tener un turno extra de ataque.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Renegado Eclesial', 'pasiva', 'El DC recibe +2 en dados de ataque contra seres de luz o divinos, pero un -1 en sus defensas contra ellos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fell Sense', 'pasiva', 'Ignora ilusiones y permite detectar objetivos en hide. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Protector de las Sombras', 'pasiva', 'Obtienes un bonus de resistencias por cada aliado golpeado por ronda (max 10% gana 1% por cada habilidad que hayan dado a un aliado en una ronda anterior)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Guardia Vengador', 'pasiva', 'Si el ataque que recibió el aliado supera el 20% de su HP total, el DC obtiene un bono en su dado de +2 en su turno extra de ataque en [Ira Desmedida].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Darkness Recovery', 'cura', 'Curas un 10% de tu HP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Grit', 'buff', 'Mediante rezos oscuros o inversos, aumentas en un 50% la siguiente habilidad de curación que ejecutes o recibas (sirve para aumentar daños de aliados especificos a sus proximos 2 ataques). CD: 2 rondas. Se debe cantar y realizar el rezo inverso u oscuro.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Black Wall', 'utilidad', 'Se crea un muro hecho de oscuridad que permite redirigir parte del daño recibido según el dado de uso. 12+ (12-15: 10% | 16-20: 15%)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Quietus', 'dano', 'Le rezas a la oscuridad para que tu siguiente ataque o el de un amigo, si supera el dado de defensa de forma natural, recibe dos de los siguientes estados no beneficiosos con un 100%. [Chaos, Blind, Berseker, Ateo, Fear, Paralizis, Sleep, Sangrado Grave, Silence, y (Death [5% - No aumenta])] [3 rondas de CD] 15+. Se debe cantar y realizar el rezo inverso u oscuro.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Darkness Damage', 'dano', 'Utilizando el poder de la oscuridad, lanzas un golpe desgarrante sobre el objetivo a su defensa mágica o física. Se debe tirar un dado d100 para ver a cual defensa se ve afectada.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Gulamira', 'dano', 'Estado. Permite retener las armas luego de un ataque a melee e incluso desequiparlas durante una ronda, mediante un soft defense.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Santuario de Caín', 'utilidad', 'Se crea una zona de oscuridad que aplica daño a todos los objetivos por igual.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inhuman Greed', 'buff', 'El DC realiza un rezo inverso para manifestar sobre su cuerpo un poder oscuro que consume los estados (buenos y malos) de sus aliados para obtener un bonificador a sus siguientes 2 ataques exitosos durante 5 rondas. Se debe realizar el rezo inverso.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Armadura de Oscuridad', 'buff', 'Te otorgas a ti mismo o a un aliado una armadura de oscuridad que reduce en un 15% los ataques mágicos. Esta armadura se desvanece al ser atacado por ataques [Holy] o de [Luz].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aura de las Sombras', 'buff', 'Crea un aura de oscuridad donde reduce el daño espiritual en un 15% y un 20% sobre un solo aliado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desacato de Lujuria', 'debuff', 'Mediante un rezo oscuro, se crea un sello sobre un objetivo que cae en sus tentaciones más profundas que reduce las defensas del afectado en un 15% mediante un SD. 12+. Se debe realizar el rezo oscuro.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Segnities', 'dano', 'Estado que al efectuar un ataque exitoso, los dados de reacción o ataque (se debe escoger uno de los dos) se reduce en d4 durante 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Envidia Latente', 'buff', 'Permite copiar los bonos de un aliado para ti mismo, pero reduciendo su eficacia en un 50%. Además, permite aplicar [Provoke] sobre un enemigo mediante una SD (12+) para usarlo como Provoke.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Corona de Espinas', 'buff', 'Se crean sobre el DC o sus aliados, una corona de espinas hechas de oscuridad, que reducen en un 3% su HP por ronda. A cambio, reciben un buffo aleatorio en esas rondas. [Al pasar las 4 rondas, el consumo aumenta a 7%, al llegar a 7 rondas, aumenta a 10% y a si sucesivamente] +15.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dark Repulsion', 'dano', 'Cargas oscuridad en tu espada para atacar a objetivos, se puede utilizar para desviar algunos ataques de energia si el dado de defensa supera de forma natural del de ataque (Tiene sus detalles), además, gastando un 10% de SP permite que este ataque se vuelva en area.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sacrificador', 'dano', 'Permite hacer TP de un aliado para que este reciba el daño a cambio de compartirle tus defensas durante la recepción del daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rapier', 'dano', 'Lanzas estoques que pueden aplicar lo estados alterados de [Quietus] (Menos Death) además de daño y sangrado. [10+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Guardián Caído', 'dano', 'El DC hace TP delante de un objetivo para recibir el daño obtenido, pero pierde el efecto de [Ira Desmedida]. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Voluntad del Abandonado', 'dano', 'Estado que dura toda la batalla. Ignora cualquier habilidad o ataque que le de K.O de un solo golpe, sea por daño o probabilidad. Solo se puede activar una vez por combate. [14+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rito del Excomulgado', 'buff', 'Durante 2 rondas, realizas un rito único que permite convocar el poder de un demonio que te otorga sus poderes y capacidades. [17+] Se debe contar con un trato o contrato con el demonio para su invocación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inversed Cross', 'buff', 'Colocar en el escenario una cruz invertida que aumenta la velocidad y daños (magico/fisico/espiritual, se debe especificar cual) a coste del 20% de HP del DC o de un objetivo, en este caso un 35%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Darkness Resolution', 'dano', 'Un golpe que aplica un 30% del HP del DC (Pierdes esta cantidad de HP) y recuperas un 10% de HP del aliado más cercano.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Chaos Eclesia', 'debuff', 'Utilizando un rito y cantico inverso, el DC invierte el HP y SP de los objetivos, aplicando todos los estados negativos que conozca (Menos Death) durante 3 rondas, sobre 1 (+1 cada 700 de CNS) objetivos. Esta habilidad ignora cualquier capacidad negadora de estados. [1]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]'),
('Pride''s Delirium', 'buff', 'Utilizando un cántico único y especial. El DC eleva su arma al cielo, aplicando sobre la misma todas sus defensas como aumentadores de daño, dejando que sus defensas sean 0, durante 7 rondas enteras, y el siguiente ataque que reciba se vuelva de daño crítico. Tras esta acción, libera energía de sombra y oscuridad en 7 cortes potentes y devastadores que fulmina con una estocada en un punto vital (15%). Esta skill no puede ser redirigida ni desviada. [20 - Reducción máxima de 18]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'dark-crusader' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Fallen Guard
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Revenge of Blood', 'pasiva', 'Permite recuperar parte del daño inflingido hacia tu HP con tus habilidades de Fallen Guard o en las que se especifique un gasto de HP. Tus habilidades tienen un 10% de causar [Sangrado Grave].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sacrificio por poder', 'pasiva', 'El FG puede gastar un porcentaje extra más de HP (O valor númerico) para aumentar la potencia de sus habilidades de ataque o porcentajde de éxito de estados alterados.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Debo... parar', 'pasiva', 'Las habilidades que consuman tu HP natas de la clase, dejarán de hacerlo cuando caigas al 20% de tu HP total o menos. Con el efecto secundario que mermarán su potencia en un 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Vengativo', 'pasiva', 'Reduce el daño de elemento [Sombra] y [Oscuridad] en un 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Conjurador de Maldiciones', 'pasiva', 'Permite aprender y lanzar maldiciones. Se pueden usar en las habilidades mediante un rezo inverso para aplicarlos como efectos de tus habilidades, gastando una ronda de C.F.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Pecador Profáno', 'pasiva', 'Confiere menor trato y discordancias con dioses "buenos" o "benevolentes". A cambio, otorga mejor trato y relaciones con dioses considerados malvados u oscuros.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Hedor Sangriento', 'buff', 'Aumenta la prioridad de ataque contra los objetivos con el estado [Sangrado] o más que hayan sido aplicados por ti. Existe, además, un 5% de aplicar daño crítico con cada habilidas si el objetivo cumple lo antes designado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Overbrand', 'dano', 'Marcas a todos los enemigos dentro de 6 casillas hacia adelante (3x6) mediante un rezo oscuro, para luego utilizando tu sangre manchada de oscuridad, lanzes un golpe devastador a los objetivos. (El porcentaje usado refleja el daño inflijido)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Brutal Cutter', 'buff', '(Dura 3 rondas) Gastas un 5% de tu HP, imbuyendo tu arma (Espada, Guadaña/Hoz) o cualquier arma con filo para que esta incremente su tamaño, rango y potencie el daño que efectues con el arma. Utilizar la habilidad dos veces sobre una misma arma durante el tiempo activo, vuelve el efecto [Shrouded Evil Blade], que incrementa el daño contra seres de luz o holy en 20% (Aplica sobre seres que dominen el elemento). [8+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Impulso Maligno', 'dano', 'Te lanzas hacia un objetivo para lanzar un corte o golpe que drena el SP de un objetivo volviendolo incurable. Recuperas ese valor. [11+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Unfortunate Assault', 'dano', 'Lanzas un ataque hacia un enemigo que aplica sobre el mismo el efecto de [UnCast] impidiendole utilizar habilidades de casteo (Afecta incluso a habilidades autocast). [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Debour Evils', 'buff', 'Consumes un estados negativo de un aliado para potenciar tus ataques en un porcentaje determinado. El estado alterado pasa a afectarte a ti. No puedes stackear más de dos niveles del mismo estado alterado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bloody Cross', 'dano', 'Creas una cruz de sangre gastando un porcentaje de tu HP, para impactar sobre los objetivos dentro de la zona. Sobre la zona se aplica [Sangre Negra] que aplica el estado [Enfermo] sobre los que pisen la zona. Posee los mismos pasos que [Dark Cross]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Aura de Desesperación', 'debuff', 'Generas un aura a tu al rededor que afecta en cúpula (2x2). Todos los objetivos que se encuentren dentro de este rango, reducen sus defensas en -2. [15+] 3 rondas. CD: 2.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Vínculo Oscuro', 'cura', 'El FG se enlaza mediante un [SD] a un enemigo para compartir el daño. Si el objetivo es dañado, el FG, y viceversa. Aplica lo mismo para curas y estados alterados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Darkness Surge', 'dano', 'Gastas un 15% de SP para convocar a la oscuridad con formas de tus aliados para atacar en combate. Estas sombras cuentan con acciones básicas y no tienen turno propio. [15+].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Maldición Succionante', 'debuff', 'Mediante un rezo oscuro, lanzas una maldición hacia un objetivo para reducir su HP máximo en un cantidad determinada por el GM. Esta habilidad se lanza mediante un HD (18+). Las clases y razas diversifican el efecto de reducción de vitalidad. Solo se puede usar una vez por objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Brandish Breaker', 'dano', 'Lanzas un corte de oscuridad imbuida en tu espada hacia abajo o en diagonal. Luego, el ataque se replica en en línea hacia adelante (7 casillas) cortando y dañando lo que se encuentre dentro.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Filo Maligno', 'dano', 'Lanzas una pica de oscuridad (5% SP) hacia un objetivo. De impactar, ambos objetivos son atados con una cadena de oscuridad que reduce la VdM y ASPD de ambos. La habilidad pierde efecto al separar más de 10 casillas. [8+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fate Smash', 'dano', 'Lanzas dos cortes en X imbuidos de energía maligna y rastros de sangre (5% SP - 10% HP | Valor número) para afectar a un único enemigo, cortando su armadura, negando sus bonos y efectos de la misma y aplicando [Anemia] sobre él. [18+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Malediction Fall', 'dano', 'Cargas tu arma de oscuridad para asestar un golpe descendente contra el terreno, del cual se liberan cuchillas de oscuridad y sombra que se alzan hacia arriba, aplicando daño y [Sangrado] grave a todos los objetivos dentro de la zona (8x8). Si hay solo un objetivo o se canta a monobjetivo, el ataque aumenta su potencia radicalmente. [14+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Chase Sword', 'dano', 'Cantas el ataque a un objetivo, guíando tu espada hacia el objetivo en una acometidad directa que aplica daño perforante. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Burning Phantomp', 'dano', 'Conjuras el poder de la oscuridad mediante un rezo oscuro, creando un vortice de oscuridad a tu alrededor que aplica daño a los que esten dentro de la zona. Aplica [Blind-30%] y [Confuse-30%]. Si se usa con 15+, el ataque drena un porcentaje de SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blood Explosion', 'debuff', 'Mediante un rezo inverso, aplicas daño a todos los objetivos que cuenten con algún tipo de [Sangrado] que hayan recibido por parte tuya o de tu party. Al aplicar la habilidad, todos los estados de sangrado se eliminan. La potencia aumenta según el nivel o rango de sangrado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bloody Shadow', 'dano', 'Gastas un porcentaje de tu HP, para crear dos sombras tuyas que, realizan una acción conjunta utilizando c/u una habilidad tuya. La habilidad solo dura 2 rondas, luego las sombras desaparecen. Estas no cuentan con turno de ataque o defensa. [6+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Darkness and Blood', 'debuff', 'Clavas tu espadas en tu cuerpo (Sacrificando un 30% de HP incurable e inaumentable), recitando una maldición sobre tu oponente que refleje tu instinto de odio y victoria. A tu alrededor, se libera una ráfaga de sangre y oscuridad que aplican daño físico y mágico a melee que corta a los enemigos con [Desagarrante, Necrótico y Perforante]. Tras usarla, el jugador queda stuneado 2 rondas y sus defensas en 0, haciendo que cada ataque que reciba se vuelva crítico. [20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Lost Paradise', 'dano', 'El Fallen Guard canaliza durante una ronda entera, todo el poder oscuro y maldito de su ser mediante un rezo inverso y oscuro, conjurando el poder de un Dios Maligno. Este escucha su pedido, permitiendo al Fallen Guard, gastando un 50% de HP y SP, lanzas un potente ataque devastador otorgado por la deidad. Tras el ataque, los efectos negativos serán dictados por la divinidad (GM). [20-1 NATURAL E IRREDUCIBLE] El jugador decide con que dado se usa tras el primer uso.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'fallen-guard' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Gladiator
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Entrenamiento', 'pasiva', 'El Gladiador mediante su entrenamiento, sea en solitario, con ayuda o ayudando a alguien, es capaz de aprender o enseñar habilidades y capacidades más fácil. [Tiene sus detalles y requerimientos a discreción del GM]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Recompensa de victoria', 'pasiva', 'El Gladiador obtiene un bono permanente de +3 en STR, CNS y SAB por cada combate superado de forma exitosa. Combates contra objetivos de menor nivel no otorga estos bonos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Racha de victorias', 'pasiva', 'El Gladiador aumenta su HP en +100 por cada victoria en combate. Combates de menor nivel no otorga estos bonos. Incrementa el valor al evolucionar.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Entrenamiento avanzado', 'pasiva', 'El Gladiador sabe que no se puede juzgar un ataque por su portada. Cuando el Gladiador y sus evoluciones utiliza una habilidad de una/s clase/s anterior/es, aumenta el dado en +2 y la potencia del ataque y/o defensa. Solo usable en habilidades de la rama [Gladiador]. No usable para habilidades críticas ni las otorga.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Terreno estudiado', 'pasiva', 'El Gladitor reconoce el terreno en donde pelea, para evitar algún tipo de desventaja o idear un plan que le de ventaja e incluso, engañar a su oponente. Permite reconocer el terreno y los efectos del mismo. Otorga +2 en reacción contra el terreno y reduce en un 15% los efectos de terreno negativos que este reciba.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Declaración de Batalla', 'pasiva', 'El Gladiador no sufre penalizaciones por cantar y/o declarar una acción.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Inicio de la acometida', 'pasiva', 'El Gladiator obtiene un 10% en sus stats al tener su HP completo. Se elimina al perder tan solo un punto de vida.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Furor del Combate', 'buff', 'El ritmo cardíaco del Gladiador aumenta permitiendole un segundo turno de ataque en [d4].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gladiator Strike', 'dano', 'Ataque que debe ser descrito por el Gladiador y declarando el arma que use, además de, obviamente, declarar como ataca. Se puede repetir esta habilidad según el arma y/o el ASPD. Puede unir hasta un máximo de 2 habilidades a la ejecución de la misma con un [16+], pero aumenta el coste de SP. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Vociferación', 'buff', 'Permite aplicar un estado o bonificación a las habilidades utilizadas según las palabras que diga en conjunto con su ataque o defensa, la misma queda activa hasta el cambio de intención. [Intención de Pelea]: Aumenta la potencia del ataque en 15%. [Intención de Defensa]: Aumenta la efectividad de la habilidad defensiva en un 20%. [Intención de Apoyo]: Aumenta la efectividad de una habilidad de apoyo propia en un 15%. Puede aumentar la de un aliado en 15% a coste del 20% de su Stamina.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inamovible', 'buff', 'El Gladiador toma una postura defensivo para resistir con su cuerpo un ataque el cual se reduce en 30% la potencia de un ataque mágico. A su vez, se reduce a la mitad la VdM, MdC y el ASPD. Obtiene -1 en reacción. El estado solo se puede desactivar en turno de ataque. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Concentración de la Batalla', 'buff', 'Permite al Gladiator pasar hasta 1/3 de una estadística a otra (+1 estadística cada 300 en STR-AGI-DEX-CNS-INT NATURAL). El cambio de estadísticas pierde su efecto tras una ronda. Solo se puede activar una vez en combate. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Brutalidad Estratégica', 'dano', 'El Gladiador es un experto en el combate, y sabe como pulverizar a un oponente fisica y mentalmente. Carga contra un enemigo y da una cantidad de golpes precisos y potentes a su cuerpo igual a su (STR+(CNS+AGI/2))*ASPD. Esta habilidad aplica el estado [Confuse] por 2 rondas. Si el objetivo cae K.O con esta habilidad, el gladiador roba el 10% de la estadistica para si mismo durante una cantidad 5 de rondas. Si muere, obtiene un 10% de del stat más alto de forma permanente.', '(STR + CNS + AGI / 2) * ASPD', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'gladiator' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Contendiente
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Swap Arm', 'pasiva', 'Si el dado del Contendiente supera un [15+] (críticos incluídos), este puede cambiar de arma en la ejecución de una habilidad incrementando su daño y/o distancia. Se debe especificar la acción.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Racha de Victorias', 'buff', 'Reemplaza la ganancia a 1000 puntos de vida.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Recompensa de Victoria', 'buff', 'Apartir de Contendiente, ganas +1 en INT por nivel.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Pelotón', 'pasiva', 'Sí el Contendiente entra en combate con al menos dos aliados, gana 1 punto de estratega (PdE), con un máximo de 5 en Contendiente, los cuales se multiplican x100 y se agregan como un bono los 2 stats más bajos del Contendiente. No aplican monturas ni summons.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Valiente', 'pasiva', 'El Contendiente tiene Puntos de Valentía (PdV) con un máximo de 10. Estos puntos aumentan y/o disminuyen según sus acciones en cada ronda. Se puede ganar/perder hasta un máximo de 2 puntos por rondas, a discreción del GM. Estos puntos aumentan en 10% un valor que debe cantar el Contendiente al principio del combate, que luego, podrá cambiar cada 5 rondas si lo desea, estos son: Daño, defensa o curación.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Terreno Propio', 'pasiva', 'El Contendiente al conquistar un terreno, obtiene un 15% de [Armor Class] dentro de dicho terreno, además de ignorar habilidades de categoría [Desgarrante].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Victoriso', 'pasiva', 'Al derrotar a un enemigo, otorga un 5% de aumento de VdM, que se refleja en la reacción. Tiene un máximo del 25%. Tiene sus detalles según su accionar y habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Triunfo', 'pasiva', 'Ganar un combate restaura un 5% del HP y SP del Contendiente, ademas de otorgarle un 5% de robo de vida.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Intelecto sobre Fuerza', 'pasiva', 'Si logras acertar un ataque mediante estrategia, este mismo obtiene un bono del 40% de daño.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Toque de Queda', 'pasiva', 'Si algun enemigo sale de la zona conquistada del Contendiente, obtiene una quemadura que reduce en un 5% sus defensas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Carnada Valiente', 'pasiva', 'Si el Contendiente se utiliza como carnada, aumenta sus defensas en un 30%, pero baja su AGI y VdM en un 50%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Nueva Racha', 'pasiva', 'Cada vez que el Contendiente supere su racha, aumentará la ganancia de bonos a discreción del GM. A veces, ganará habilidades en vez de estadísticas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Bloqueo de Valor', 'pasiva', 'El Contendiente puede bloquear una cantidad específica de PdV, pero, esto nulifica sus bonos hasta que decida usarlos, eliminando su bloqueo. Adémas, bloquea efectos otorgados por [Miedo / Terror].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Puntos Estratégicos', 'utilidad', 'El Contendiente es capaz de intercambiar sus puntos obtenidos en bonos entre sus diferentes estadísticas (solo stats) durante 2 rondas. Tras este efecto, se eliminan. (8+ / Media acción).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mente Despejada', 'buff', 'El Contendiente gasta su turno para recuperar la mitad de sus PdE. Acción completa. (10+)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Valentía Serena', 'buff', 'El Contendiente bloquea [Valiente] con el fin de aumentar su dado de acción en +1 por 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fuerza Propia', 'dano', 'El Contendiente desata un golpe potente que elimina cualquier tipo de bonificación obtenida en el apartado de (Bonos). Sin embargo, esto aumenta la el CD de [Puntos Estratégicos] y [Mente Despejada] solo recupera un 25% de PdE.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Declaración de Zona', 'buff', 'El Contendiente reclama el terreno como su zona de combate de 5x5. Realizar esta declación con un [20] duplica las dimensiones. En esta zona, los objetivos no pueden entrar en [Hide] y los efectos negativos que reciban los enemigos incrementan en un 15% o en una ronda extra.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Relego', 'dano', 'El Contendiente lanza un potente ataque en su zona conquistada aplicando [Daño Caótico] y de tipo [Desgarrante-Físico del 15%] mediante el uso de un arma. Tras esto, el terreno desaparece y no se puede volver a aplicar [Declaración de Zona] en dicho espacio. [18+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Strike Out', 'dano', 'El Contendiente golpea puntos estrategícos del cuerpo que, además de hacer daño, bloquea regeneraciones de HP y SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Intervención Ofensiva', 'dano', 'El Contendiente sacrifica su defensa o siguiente turno de ataque, dependiendo del orden de combate, en intervenir en una acción ofensiva de un aliado, con el fin de provocar daño seguro al objetivo. Si acierta, el daño propio efectuado incrementa en un 50%; en caso de fallar, se obtiene un [MALUS] de -2 en el dado siguiente. Esta habilidad no se ve beneficiada por [Intelecto sobre Fuerza]. No requiere dado. [CD: 2 rondas].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Desvío Feroz', 'buff', 'Utilizas la fuerza de tu cuerpo para aplicarla en un desvío potente melee (SD) sobre un ataque físico melee que dejará descubierto al enemigo a recibir un ataque, esto se traduce en que recibe un -2 en reacción.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Defensa Agresiva', 'buff', 'El Contendiente se lanza a recibir el ataque de un enemigo pare defender a su aliado (la forma debe ser cantada), y, con sus habilidades de estratega, le permite realizar un dado de contraataque. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Agilidad Monstruosa', 'buff', 'Cantas el nombre de esta habilidad, gastando el 40% de Stamina, para bloquear rápidamente ataques multihit. Se puede usar como ataque.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Energía Valerosa', 'utilidad', 'El Contendiente sacrifica por el tiempo que desee en combate, la cantidad de 2 PdV para aplicar daño energético con sus armas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Valor Ardiente', 'dano', 'El Contendiente sacrifica como mínimo 7 PdV para lanzar un potente ataque de [Daño Caótico] y [Daño Radiante] descendiente o ascendente, según como se cante, que elimina [AC] y aplica [Blind]. Si se lanza sobre una zona conquistada, su daño final aumenta en x1.5 y reduce las defensas en un 10% de los enemigos. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'contendiente' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Renegado
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Revés', 'pasiva', 'Cuando tu HP es menor que la del enemigo ganas la diferencia como daño. (aumento en tasa 1 STR x 10 HP) (Limitado a 300 str max)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Instinto violento', 'pasiva', 'El Renegado no puede defenderse, solo afrontar su muerte o derrota sus turnos de defensa se vuelven turnos de ataque.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Amigos letales', 'pasiva', 'El renegado puede usar cualquier arma.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Letalidad', 'pasiva', 'Cada punto de str otorga 0.1 de daño extra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Rencor', 'pasiva', 'Al sentir odio o rencor sobre un objetivo este cambia su color a rojo y recibe mayor daño por parte del renegado. (Daño Total*1.5) Una vez por combate el renegado puede alterar sus pensamientos para ver algo que odia en un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Odio y espectáculo', 'pasiva', 'Manejando su carisma el renegado obtiene bonos por asesinatos y puede usar su bono de suerte y carisma para sus tiradas (Puede usar su Bono de Suerte y Carisma contra alguna tirada enfrentada). (+10 car y suerte cada 30 niveles)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Suerte del abandonado por el destino', 'pasiva', 'Las skills y ataques del renegado pueden acertar golpe critico (la tasa de critico se reduce según su suerte) (Cada 70 puntos se reduce en -1 al indice de critico de habilidad no definitiva).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Renegado rampage', 'pasiva', 'Todas las skills que el renegado conozca pueden usarse sin limitación de arma.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Estado caótico', 'pasiva', 'Al asestar un golpe se aplica el siguiente efecto de impacto cuando la mascara esa activa: aplica un estado alterado aleatorio. (Veneno, parálisis, sangrado, quemadura, silencio, confusión, congelación y ceguera) 1d8 para elegir.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Arma letal', 'pasiva', 'El renegado ignora la penalización de aspd de las armas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sangre alterada', 'pasiva', 'El renegado gana bonus a sus stats según la clase del enemigo al que derrote. (+30)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Juramento de venganza', 'debuff', '1 vez por pelea puedes seleccionar 1 objetivo y marcarlo con juramento, ese objetivo tendrá sus defensas reducidas contra tus ataques en su tirada en (-1 cada 450 de STR), mientras el objetivo en juramento siga vivo tu hp se duplica, marcar un objetivo con juramento cuesta 25% de tu hp y sp (Activa el estado caotico). El objetivo afectado recibe Focus (El renegado sólo puede atacar a este objetivo) y debe ser el primero en morir en combate, si este no es el caso, el renegado obtiene un malus de +50% de daño recibido.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Filo del odio', 'dano', 'El renegado carga durante una ronda donde recibe 20% más de daño después desata su odio hacia un objetivo en un corte limpio que siempre golpea crítico (Daño recibido*2) (15+)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Renegade Rush', 'dano', 'El renegado avanza en una dirección vertical (1-6 casillas) acertando golpes críticos según su aspd a los objetivos alcanzados y levantándolos por el aire para juntarlos en un punto y realizar un corte que los dispara en diferentes direcciones (Daño (Str * 2) * (aspd) + str y 1 ronda de stun). CD: 2 rondas. [20]', 'STR * 2 * ASPD + STR', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'renegado' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Avenger
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Épico', 'pasiva', 'El Vengador realiza sus acciones denotando su epicidad y maestría en el combate. (Obtiene +1 (+1 cada 150 car) en acciones detalladas) (Max 4). Queda a decisión del GM otorgar dicho bono. Además, la habilidad debe denotar como su nombre indica la epicidad, no describir detallamente la acción, para incitar el mejor uso de esta pasiva.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Acrombate', 'pasiva', 'El vengador puede realizar acciones continuas según su tirada permitiéndose realizar acrobacias y reacciones múltiples si alguno de sus ataques no impacta. Funciona por habilidades o acciones, no por hits. (Tiene sus detalles)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Venganza', 'pasiva', 'El vengador siempre realiza golpes críticos a los objetivos con 10% o menos de vida causando un 15% más de daño Critico.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Égida de Voluntad', 'pasiva', 'El vengador posee un escudo de vida falsa incurable igual a su carisma + sabiduría + [5d5*1000]. Si no se lanza como preparación, no se podrá utilizar en otro momento. Esta habilidad NO cuenta para AC, tampoco aplica para el aumento de vida mediante Juramento.', 'CHR + SAB + 5D5 * 1000', 'lista', '{}', '[["Categoría","Pasiva"]]'),
('Voluntad del Redimido', 'pasiva', 'El vengador posee un bono de carisma y sabiduría (+100 ambos). Obtiene +100 extra cada 30 niveles luego de volverse [Avenger].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Combate cercano', 'pasiva', 'El vengador obtiene un +1 en combates de cuerpo a cuerpo volviéndose más eficaz en el mismo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Inmulsión', 'pasiva', 'Cada impacto en combate otorga (sólo durante ese combate) 10 de fuerza y 10 de carisma, este bono se duplica si has cercenado alguna parte de un enemigo. (Solo se puede activar la duplicación una vez por enemigo)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Constitución lacerante', 'pasiva', 'El vengador se cura un 10% del daño recibido en cuerpo a cuerpo y un 20% del daño recibido en distancia.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Entre más grandes más duro caen', 'pasiva', 'El vengador obtiene un bono de daño de (Car + Dex) contra objetivos que posean más HP que él. (Aplica para Hits)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Asimilación', 'pasiva', 'El vengador tras derrotar un enemigo puede aprender una de sus habilidades en cuerpo a cuerpo. (Tiene sus detalles) [El jugador debe tener una participacion del 60% o más (en caso de ser pelea grupal) del combate. Es decir, ser util en algún aspecto del mismo. Y tambien golpear al menos 1 vez al adversario a derrotar]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Racha de asesinatos', 'pasiva', 'El vengador obtiene un turno extra y +1 en su tirada durante todo el combate por objetivo derrotado. (No aplica invocaciones. 4 turnos adicionales como máximo)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Juramento de Redención', 'pasiva', 'Permite cambiar (Media acción) la modalidad de la máscara al Vengador entre: Voluntad: Duplica el bono de robo de vida además de otorgar 15 pies de vel de movimiento. Sigilo: Le permite entrar en un estado de sigilo, si ataca por sorpresa agrega un 10% de probabilidad de cercenamiento. Astucia: Aumenta la probabilidad de golpe crítico (10%) así como el daño crítico en base a su sabiduría (Max 10%) (Actual 10%). Los aliados cercanos obtienen un bono: Voluntad: 15% robo de vida y vampirismo de hechizo. (15% de robo de vida en hechizos). Sigilo: Aumenta 15 pies de velocidad de movimiento. Astucia: Otorga 15% de daño crítico.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Rechazo', 'debuff', 'El vengador puede manifestar su voluntad con su arma para alejar o desarmar a un enemigo en el cuerpo a cuerpo (3 casillas máx). [13+] y se tira de nuevo para defensa.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Arma alma', 'dano', 'El vengador imbue su voluntad en su arma durante 3 rondas añadiendo su carisma como daño, sin embargo, si el arma recibe algún impacto su SP y HP se verán afectados. Esta habilidad permite golpear seres intagibles.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Voluntad alzante', 'utilidad', 'El Vengador puede realizar combates aéreos utilizando su voluntad (consumiendo 10% de sp por ronda) para elevarse. (Posee -1 en sus tiradas al estar en este estado)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desvío', 'buff', 'El vengador puede desviar ataques que se realizan a 3 o más casillas de distancia. (Si se realiza con 15+ permite redirigir los a su lanzador. Debe superar la tirada para desviar correctamente El desvío debe hacerse en una tirada natural, es decir, sin bonos de tirada por ninguna de las partes.) (Tiene sus detalles)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Filo del Aura', 'buff', 'El vengador concentra su voluntad en su arma, otorgándole un bono de rango además de causar el estado [Respeto] en los enemigos cuerpo a cuerpo durante 2 rondas. (El objetivo no aplicará el daño completo, sino solo 50% al usuario hasta que supere la tirada en la que se utilizo la habilidad)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Estocada vengativa', 'dano', 'Si un enemigo te ha causado daño, puedes realizar una teletransportacion a un lado de él y causarle una estocada que causa la mitad de tu STR. (Debe tener línea de visión y solo puede activarse en tu turno. Se consume el efecto de haber recibido daño tras su uso)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Circular de vengador', 'dano', 'El vengador gira con su espada manteniendo un eje con su voluntad en línea recta golpeando con su aspd o cercenacion según lo quiera a todos los enemigos en esa línea de 2x6.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Destino Trágico', 'buff', 'Gastas como valor fijo un 10% de HP y SP para otorgar el x2 al próximo ataque realizado, aún si este acierta o no. Se stackea si es una acción de daño crítico (Es decir, el x2 de una acción crítica, pasa a x3). Y duplica la potencia de ataques propiamente críticos. [20]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'avenger' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- En la Crónica salen las clases nuevas, no cada habilidad
delete from public.cambios where tabla in ('habilidades', 'fits') and cuando = now();
-- Lo que ha quedado
select o.nivel, o.nombre as clase, m.nombre as sale_de,
(select count(*) from public.habilidades h where h.origen_id = o.id) as habilidades,
(select count(*) from public.fits f where f.origen_id = o.id) as fits
from public.origenes o left join public.origenes m on m.id = o.padre_id
where o.slug in ('espadachin', 'knight', 'lord-knight', 'rune-knight', 'dragon-knight', 'swordsoul', 'dragoon', 'ascended-dragoon', 'white-knight', 'holy-knight', 'savior-knight', 'sky-blue-knight', 'celestial-knight', 'dark-knight', 'ark-knight', 'nightmare-knight', 'bloody-knight', 'dual-knight', 'ruler-knight', 'grand-knight', 'emperor-knight', 'samurai', 'shogun', 'rayzuke', 'susanoo', 'kakuzu', 'shokuzu', 'murasamune', 'ronin', 'chikuden', 'hashira', 'misuta', 'crusader', 'paladin', 'holy-guard', 'imperial-divino', 'dark-crusader', 'fallen-guard', 'mesias', 'gladiator', 'contendiente', 'kaiser', 'campeon', 'renegado', 'avenger', 'redimido', 'destinado', 'corrupto', 'apocalipsis', 'catastrofe')
order by o.nivel, o.nombre;
