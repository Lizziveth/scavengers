-- Gunslinger y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('hitman', 'clase', 'Hitman', 30, 1, false, false),
('sky-pirate', 'clase', 'Sky Pirate', 60, 1, false, false),
('bandido', 'clase', 'Bandido', 100, 1, false, false),
('corsario', 'clase', 'Corsario', 150, 1, false, false),
('fatal-phantomp', 'clase', 'Fatal Phantomp', 200, 1, false, false),
('marine', 'clase', 'Marine', 100, 2, false, false),
('almirante', 'clase', 'Almirante', 150, 1, false, false),
('mafia', 'clase', 'Mafia', 60, 2, false, false),
('gangster', 'clase', 'Gangster', 100, 1, false, false),
('mafia-boss', 'clase', 'Mafia Boss', 150, 1, false, false),
('ballesta', 'clase', 'Ballesta', 30, 2, false, false),
('rebellion', 'clase', 'Rebellion', 60, 1, false, false),
('heavy-rebellion', 'clase', 'Heavy Rebellion', 100, 1, false, false),
('warlord', 'clase', 'Warlord', 150, 1, false, false),
('crimson', 'clase', 'Crimson', 100, 2, false, false),
('black-massacre', 'clase', 'Black Massacre', 150, 1, false, false),
('agente-internacional', 'clase', 'Agente Internacional', 100, 3, false, false),
('international-spy', 'clase', 'International Spy', 150, 1, false, false)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('gunslinger', null::text, null::text, 0, '{"porNivel":{"HP":12,"SP":13}}', null::text),
('hitman', 'gunslinger', null::text, 1, '{"porNivel":{"HP":300,"SP":100},"bonos":{"DEX":100,"LCK":50,"AGI":50,"STR":20,"INT":20,"CNS":20,"CHR":20,"SAB":20,"HP":1600,"SP":1000}}', null::text),
('sky-pirate', 'hitman', null::text, 1, '{}', null::text),
('bandido', 'sky-pirate', null::text, 1, '{}', null::text),
('corsario', 'bandido', null::text, 1, '{}', null::text),
('fatal-phantomp', 'gunslinger', null::text, 1, '{}', null::text),
('marine', 'sky-pirate', null::text, 2, '{}', null::text),
('almirante', 'marine', null::text, 1, '{}', null::text),
('mafia', 'hitman', null::text, 2, '{}', null::text),
('gangster', 'mafia', null::text, 1, '{}', null::text),
('mafia-boss', 'gangster', null::text, 1, '{}', null::text),
('ballesta', 'gunslinger', null::text, 2, '{"porNivel":{"HP":300,"SP":100},"bonos":{"DEX":90,"LCK":40,"AGI":40,"STR":10,"INT":10,"CNS":10,"CHR":10,"SAB":10,"HP":1500,"SP":1000}}', null::text),
('rebellion', 'ballesta', null::text, 1, '{}', null::text),
('heavy-rebellion', 'rebellion', null::text, 1, '{}', null::text),
('warlord', 'heavy-rebellion', null::text, 1, '{}', null::text),
('crimson', 'rebellion', null::text, 2, '{}', null::text),
('black-massacre', 'crimson', null::text, 1, '{}', null::text),
('agente-internacional', 'rebellion', null::text, 3, '{}', null::text),
('international-spy', 'agente-internacional', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Gunslinger
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Especialización de Disparo', 'pasiva', 'El Gunslinger puede especializarse en un tipo específico de arma de fuego para acceder a [3] habilidades exclusivas; de no elegir una opción concreta, se le asignan pistolas automáticas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('SonicBoom', 'dano', 'Ejecutas un disparo de balas sónicas que altera su efecto según el arma equipada. Fórmula: (DEX + INT + 1d10). *Pistolas automáticas: Incrementan la velocidad de disparo de la siguiente habilidad de bala. *Escopeta: Aplica el estado [Sangrado Grave]. *Escopeta Recortada: Aplica el estado [Sangrado]. *Revolver básico: Aplica únicamente el daño directo. *Sniper: Ignora por completo armaduras y reducciones defensivas. *Gatling: Aumenta en un 10% el daño del próximo ataque de disparo. *Rifle pesado: Aplica el estado [Aturdido por un turno].', 'DEX + INT + 1D10', 'lista', '{}', '[["Categoría","Activa"]]'),
('Rapid Shooter', 'dano', 'Disparas de forma ininterrumpida hasta vaciar el cargador; la cantidad de balas y la velocidad varían según el arma equipada. Fórmula: (N* de Balas X (DEX/3))+LCK', 'balas * DEX / 3 + LCK', 'lista', '{}', '[["Categoría","Activa"]]'),
('Grenade', 'dano', 'Lanzas una granada explosiva para infligir daño en un área alrededor del punto de impacto. Fórmula: (AGI + DEX).', 'AGI + DEX', 'lista', '{}', '[["Categoría","Activa"]]'),
('Recarga Rápida', 'utilidad', 'Ejecutas una maniobra ágil que permite recargar de inmediato la munición o cargadores de tus armas de fuego.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tiro Certero', 'dano', 'Realizas un disparo de alta precisión sobre un objetivo; el daño final se duplica si impacta en un punto crítico. Fórmula: (DEX + 1d6).', 'DEX + 1D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Flip Coin', 'dano', 'Infundes energía en tus monedas para hacerlas levitar, permitiendo que tus disparos reboten en ellas para alcanzar múltiples ángulos o rivales (Lvl 1-30: -10 = 1 FC / 10+ = 2 FC; Lvl 31-60: -10 = 3 FC / 10+ = 5 FC; Lvl 61-100: -10 = 5 FC / 10+ = 10 FC).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ojos de Serpiente', 'buff', 'Habilidad activa que agudiza la visión del usuario, aumentando sustancialmente su rango de ataque y otorgándole visión nocturna.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('¡Polvazo!', 'dano', 'Disparas a quemarropa con tu escopeta para infligir daño directo y empujar al enemigo. Fórmula: (DEX + 1d15).', 'DEX + 1D15', 'lista', '{}', '[["Categoría","Activa"]]'),
('Disparo Dividido', 'dano', 'Disparas la escopeta a distancia media para dispersar los perdigones y golpear una amplia zona de 9x9 casillas. Fórmula: (DEX + 1d20).', 'DEX + 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Ráfaga Total', 'dano', 'Descargas todos los cartuchos de la escopeta en un único disparo concentrado mediante munición especial, infligiendo daño masivo. Fórmula: ((DEX*2) + STR) + 1d80. [18+]', '((DEX * 2) + STR) + 1D80', 'lista', '{}', '[["Categoría","Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'gunslinger' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Hitman
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Dureza de mercenario', 'pasiva', 'El mercenario recibe una limitación de daño durante las primeras rondas del combate. [1d3] (+1 Ronda por cada 250 de dex) de 1000 (+250 por cada 250 de dex)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Utility wire', 'pasiva', 'Lanza un gancho resistente para colgarse o jalar objetivos cuyo peso no supere la mitad del peso del usuario (escalable con STR o feats). Consume media acción.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Flamethrower', 'pasiva', 'Lanzallamas integrado en los guantes que inflige daño continuo de fuego y aplica el estado de quemadura escalando con INT. Consume media acción.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Casco de Mishtios', 'pasiva', 'Casco táctico que oculta el rostro por completo, equipado con visión térmica y un radar de reconocimiento en un radio de 60 pies (4 casillas).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sentido del peligro', 'pasiva', 'Si el mercenario es atacado por sorpresa, obtiene de forma inmediata una acción de reacción gratuita para defenderse.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Solo ante el peligro', 'pasiva', 'Al luchar en desventaja numérica, obtiene +2 de ASPD, +5 casillas de movimiento, +2000 de [Armor Class] (+500 por cada 50 de DEX) y un multiplicador de x1.5 al daño basado en DEX.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Preparación', 'pasiva', 'Permite ejecutar libremente una de sus habilidades activas sin costo alguno antes de iniciar formalmente la batalla.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Tesoro', 'pasiva', 'Al completar con éxito una misión o encargo, el mercenario puede realizar una tirada especial para encontrar tesoros adicionales.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Aptitudes de caza', 'pasiva', 'Eliminar a un objetivo sin recibir daño ni ser descubierto otorga +100 de HP, +10 de DEX e INT durante el combate (máx. 1000 en DEX e INT). Fuera de combate, el bono varía y se vuelve permanente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Get Excited', 'pasiva', 'Al eliminar a un objetivo en batalla, el mercenario incrementa un 10% su velocidad de ataque y de movimiento.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Capturadora', 'pasiva', 'Despliega una red táctica para capturar vivos a sus objetivos y facilitar su transporte o entrega.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Micro misil', 'dano', 'El mercenario puede liberar una serie de misiles (3) (+1 cada 150 de dex) que causan daño y derriban a los enemigos (int/2) (1d6 para el derribo).', 'INT / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Sniping shot', 'dano', '(90 pies de distancia) (requiere estar a 60 pies del enemigo y 1 turno en concentración) (abra desventaja si es objetivo en mov) (si se canta a una parte del cuerpo tendrá penalización) (deshabilita la parte del cuerpo que golpee, en la cabeza es 0HK) Dex +1d6 cada 30 pies de distancia. (distancia aumenta +20 por cada 100 de dex)', 'DEX + extra', 'lista', '{}', '[["Categoría","Activa"]]'),
('Desesperado', 'dano', 'Dispara una ráfaga en todas direcciones que impacta 15 veces en área. Cada impacto inflige un daño de [dex/2] por hit. [15+]', 'DEX / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Marca Carmesí', 'debuff', 'El mercenario establece su objetivo a cazar, esta marca lo revela y aplica efectos especiales a algunas skills. Marca carmesí puede marcar 1 +(1 por cada 200 de int) de objetivos. (Dura 1d6 Rondas +1 por cada 200 de STR) ( Puedes poner 1 marca por turno segun tu tiradas (+1 por cada 5 en el dado) (Los objetivos a 60 pies con marca carmesi recibe 50% del daño)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rising shot', 'dano', 'Disparo táctico que aumenta su daño en +500 con cada uso consecutivo (máx. 10 acumulaciones). Se reinicia si pasan 2 rondas sin usarlo; si el objetivo posee Marca Carmesí, el incremento sube a +1000 por uso.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bouncing shot', 'dano', 'Efectúa un disparo rebotante que actúa como ataque sorpresa. Si el objetivo posee Marca Carmesí, anula cualquier penalización por apuntado y rebota hacia un segundo objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Plunder', 'dano', 'Proyectil utilitario que inflige daño o aplica un efecto especial según la zona impactada.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Plunder Heart', 'debuff', 'No causa daño; impresiona al objetivo y le aplica el estado alterado [Charm].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Plunder Coin', 'dano', 'Disparo directo a las manos que inflige un daño de [DEX/4] y despoja oro al objetivo.', 'DEX / 4', 'lista', '{}', '[["Categoría","Activa"]]'),
('Plunder Head', 'dano', 'Impacto a la cabeza que causa daño crítico o posee probabilidad de desarmar el casco (si el objetivo conserva el casco, el daño se anula).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Plunder Leg', 'debuff', 'Disparo a las extremidades inferiores que prescinde del daño para inmovilizar al objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Plunder Arm', 'dano', 'Disparo a los brazos con probabilidad de desarmar la herramienta o arma, infligiendo siempre 1500 de daño fijo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Barrage', 'dano', 'Descarga simultánea y masiva con todo el arsenal sobre un único objetivo, calculando el daño según las armas utilizadas en la secuencia declarada. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'hitman' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Sky Pirate
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Pirata del cielo', 'pasiva', 'El pirata del cielo obtiene un bono directo de +100 puntos a cada uno de sus atributos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Carismatico', 'pasiva', 'Como acción bonus pasiva, el pirata puede redistribuir a voluntad el 50% de sus atributos antes de realizar un disparo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Experto en vuelo', 'pasiva', 'Otorga un bono de movimiento de +15 pies y un +2 en la reacción defensiva (exclusivo para evasiones o defensas mientras permanezca en su modo cielo).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cielizacion', 'pasiva', 'Permite desplazarse libremente por el aire a cambio de una reducción de -150 puntos dividida entre 4 atributos. En este modo cielo, todas las tiradas reciben un bono de +2.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Municion especial', 'pasiva', 'Sacrificar 200 de oro permite al pirata del cielo fabricar la munición especial requerida para sus habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Disiparo', 'cura', 'Disparo que posee un 30% de probabilidad de remover cualquier estado alterado de un objetivo, y elimina estados alterados normales al 100% (sujeto a discreción del GM). [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Artidisparo', 'utilidad', 'El pirata del cielo puede intercambiar instantáneamente su posición con la de un objetivo utilizando una bala encantada.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Extradisparo', 'utilidad', 'Estado acumulativo que permite cargar cualquier habilidad cuyo nombre termine en "-aro" para lanzarla al inicio de la siguiente ronda a objetivos cercanos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Agiparo', 'buff', 'Disparo que incrementa la velocidad de movimiento y de ataque de un objetivo (+50 de AGI por cada 200 de AGI del pirata).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Suerparo', 'buff', 'Disparo mágico que provoca que el siguiente impacto sea un golpe crítico sobre un enemigo, u otorga a un aliado un 100% de probabilidad crítica por una vez (límite: 1 vez cada 5 turnos enemigos o 10 turnos aliados). [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fuerparo', 'buff', 'Disparo mágico que incrementa la fuerza de un aliado (+50 por cada 200 de STR del pirata) o merva la fuerza de un enemigo en la misma proporción.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sabisparo', 'buff', 'Permite a un aliado repetir su acción 2 veces en un solo turno, u obliga a un enemigo a perder el acceso a una de sus habilidades durante 5 turnos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Constiparo', 'buff', 'Otorga un bono de armadura a un aliado (+1000 por cada 200 de CNS del pirata) o reduce la efectividad de las curaciones de un enemigo en un 40% durante 4 turnos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dexparo', 'buff', 'Aumenta la precisión y el alcance de un aliado (+1 al +50 por cada 200 de DEX del pirata), o reduce el alcance enemigo en -1 por cada 150 de DEX que el pirata posea por encima de la del objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Intparo', 'buff', 'Aumenta el poder mágico de un aliado o aplica el estado [Silencio] sobre un objetivo durante 3 turnos (+50 por cada 200 de INT del pirata).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Orosipador', 'utilidad', 'Disparo especial que roba dinero directamente del objetivo según la tirada efectuada (100% = 100 / 90% = 200 / 80% = 300 / 70% = 400 / 60% = 500 / 50% = 650 / 40% = 780 / 30% = 1000 / 20% = 2500 / 10% = 3500).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Petrifiparo', 'dano', 'Disparo mágico que posee un 25% de probabilidad de petrificar al objetivo. [15+] (requiere tirada extra defensiva del rival).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Atrudiparo', 'debuff', 'Disparo que posee un 30% de probabilidad de aturdir a un objetivo durante 5 turnos. [15+] (requiere tirada extra defensiva del rival).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ateisparo', 'debuff', 'Provoca el estado [Ateísmo] durante 4 turnos con un 10% de probabilidad. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Teisparo', 'debuff', 'Provoca el estado [Teísta] durante 4 turnos con un 10% de probabilidad. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bersparo', 'debuff', 'Provoca el estado [Berserk] durante 2 rondas con un 20% de probabilidad. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cobardparo', 'debuff', 'Provoca el estado [Gallina/Cobarde] durante 5 turnos con un 20% de probabilidad. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Stoparo', 'debuff', 'Provoca el estado [Deshabilitado] durante 1 turno con un 40% de probabilidad. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Piragresor', 'dano', 'Hace que todos los disparos mágicos inflijan daño equivalente al 50% de la estadística más alta del pirata durante 1 ronda (+1 objetivo extra por cada 600 puntos de estadísticas REALES). [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Piraesencia', 'buff', 'Entra en un estado activo por 1 ronda (+1 ronda extra por cada 1200 puntos de estadísticas REALES) que duplica las probabilidades porcentuales de los estados de las habilidades "-paro" y fija las tiradas de estas al valor sacado en esta activación. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Potluck', 'dano', 'Tras realizar 5 disparos mágicos en el primer turno se crean círculos mágicos que rebotan los disparos mágicos del pirata, durante su segundo turno se descarga una aleatoria cantidad (1d20) de disparos que rebotan en todo el campo de batalla activando cualquiera de sus skills en aliados o enemigos. [20] (Misma regla de arriba para efectos)', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Moon Trigger', 'dano', 'Tras ejecutar 10 disparos mágicos en el primer turno, la luz nocturna crea círculos mágicos que potencian los proyectiles para infligir daño equivalente al atributo más alto del pirata multiplicado por 4 por cada impacto. En el segundo turno, descarga 2d20 disparos sobre los enemigos seleccionados. [CRÍTICO ESPECIAL - 20 NATURAL DE NOCHE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'sky-pirate' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Bandido
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Cazarecompensas', 'pasiva', 'Incrementa de forma considerable las ganancias de dinero y recursos al completar misiones con éxito o ejecutar saqueos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Bastardo Inteligente', 'pasiva', 'Otorga capacidades avanzadas de sigilo y mejora la articulación de mentiras (incluye dado para recordarlas; no recordarlas puede derivar en consecuencias severas).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('¿Y tú me querías cazar?', 'pasiva', 'Al derrotar a un cazarrecompensas u oficial, otorga prioridad absoluta al saquearlo y concede bonificadores de HP o estadísticas acordes a la victoria.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('¡Quiero valer más!', 'pasiva', 'Al aumentar la recompensa por tu cabeza, se incrementan de forma permanente tus estadísticas e influencia en el bajo mundo (reducir la recompensa aplica un efecto negativo inverso).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Coin or Bullet', 'pasiva', 'Permite utilizar monedas como munición para incrementar el daño base de los disparos según la denominación o tipo de cambio empleado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Amistad Criminal', 'pasiva', 'Otorga una bonificación en tiradas de resonancia o interacción al relacionarse con individuos ajenos a la ley con los que se hayan cometido fechorías previamente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Contra la Ley', 'pasiva', 'Aplica un penalizador de -1 en defensas contra agentes de la ley, pero otorga un bono de +2 en tiradas ofensivas al combatir contra ellos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Mente Adaptada', 'pasiva', 'Permite que los cortes ejecutados con el Sable Pistola apliquen los efectos mágicos de la clase Sky Pirate si el sello está configurado correctamente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lector de Sellos', 'pasiva', 'Confiere la capacidad de leer, interpretar y descifrar la estructura de sellos mágicos específicos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Keen Edge', 'dano', 'Lanza un corte en trayectoria de "Z" utilizando el Sable Pistola y remata la secuencia asestando un disparo directo al objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('No Mercy!', 'buff', 'Aumenta en un 20% el daño infligido al objetivo declarado; si un tercero fuera de tu equipo golpea al objetivo, el aumento se anula y tu daño se reduce en un 10%. No dar el golpe de gracia reduce el bono a un 10% en su siguiente uso. [10+ Acc. Completa]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Brutal Shell', 'dano', 'Ejecuta un corte en "X" que aplica [Sangrado Grave] al 100% y cancela cualquier habilidad enemiga de tipo barrera. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Camouflage', 'buff', 'Ingresa al estado [Hide]; mientras permanezca en él, reduce el daño infligido en un 10%, pero incrementa en un 50% la probabilidad de aplicar un parry con el Sable Pistola. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rich Slice', 'dano', 'Asesta un corte con probabilidad del 30% de aplicar [Parálisis] y remata con un disparo que inflige daño e impacta al objetivo haciéndolo retroceder 5 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Royal Hate', 'debuff', 'Aplica un disparo mediante sello mágico sobre un objetivo o el usuario para forzarlo a ser el nuevo blanco principal de los ataques enemigos; el daño del rival hacia ese blanco incrementa de forma pasiva por cada turno activo. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Release Unroyal Hate', 'utilidad', 'Cancela de forma inmediata los efectos y la fijación de amenaza provocados por la habilidad [Royal Hate]. [6+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lighting Shot', 'dano', 'Asestas un corte ascendente con el filo de la hoja mientras descargas simultáneamente todo el cargador del arma para infligir daño masivo. [10+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Danger Zone', 'dano', '(Requiere Flip Coin / Extra Coin) Ejecuta disparos rebotantes que, al impactar en el objetivo, desencadenan cortes adicionales que causan una cantidad fija de daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Extra Coin', 'dano', 'Permite activar monedas especiales que logran rebotar los disparos incluso tras haber impactado contra un objetivo, a cambio del doble de costo que una Flip Coin estándar. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Coin Fling', 'dano', 'Lanza 5 monedas en ráfaga como proyectiles infligiendo daño igual a la DEX por moneda; un segundo impacto en el mismo objetivo aplica [Bancarrota], lo que permite robar dinero pasivamente según el daño recibido.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Solid Barrel', 'buff', 'Crea un muro de balas mágicas a través del sello del arma al disparar continuamente, reduciendo el daño de habilidades físicas o inutilizando proyectiles a distancia.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Burst Strike', 'dano', 'Ejecuta un corte envuelto en fuego utilizando la pólvora de las balas para infligir gran cantidad de daño; con una tirada de [15+], realiza disparos instantáneos que impiden la reacción enemiga.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Nebula', 'buff', 'Cancela el estado de [Cielización] y cualquier alteración propia de estadísticas para reducir en un 20% todo el daño entrante.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Demon Slaughter', 'dano', 'Gira cortando en un área de 2x2 con la hoja del arma para luego dar un salto y ejecutar un disparo en área de 5x5 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Aurora', 'dano', 'Consume el turno para grabar un sello en el arma, permitiendo que en los próximos 4 disparos se fusione una habilidad de disparo con un conjuro mágico conocido. [10+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Whirlwind Shoot', 'dano', 'Gira en espiral realizando disparos continuos a su alrededor; esta habilidad permite transmitir y aplicar los efectos de la clase [Sky Pirate].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bandisparo', 'buff', 'Efectúa un disparo especial que otorga a un aliado el efecto deseado de la rama [Sky Pirate].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sonic Break', 'dano', 'Dispara a un punto crítico para abrir una herida profunda y remata de inmediato con un corte violento que expande el corte e incrementa el daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Accel Rough', 'dano', 'Dispara un proyectil potente que impulsa al usuario hacia el objetivo hasta entrar en rango cuerpo a cuerpo; si se ejecuta con [15+], concede un dado de ataque adicional.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Gnashinf Fang', 'dano', 'Realiza disparos sucesivos que, al impactar, liberan cortes profundos aplicando [Sangrado Grave] y un 30% de probabilidad de infligir [Fear]. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Savage Claw', 'dano', 'Clava la hoja del Sable Pistola en el objetivo y descarga la totalidad del cargador en su interior para provocar un impacto crítico obligatorio; impone 2 rondas de enfriamiento en habilidades de disparo. [11+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Wicked Talon', 'buff', 'Despliega un vórtice continuo de cortes y disparos alrededor del usuario que brinda protección contra el daño entrante mientras lo inflige a alta velocidad a los rivales cercanos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shoot Shock', 'dano', 'Carga la punta del Sable Pistola para liberar un proyectil concentrado que inflige daño de tipo perforante en el objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Heart of Joker', 'buff', 'Dispara a un aliado para reducir su daño infligido en un 20%, a cambio de otorgarle un 25% de reducción contra todo daño mágico recibido.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fated Circle', 'dano', 'Graba sellos en el terreno hacia los cuales redirige una serie de disparos que estallan al contacto, infligiendo daño masivo y alterando el entorno. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blasting Zone', 'dano', 'Ejecuta una ráfaga de cortes a la velocidad de un disparo rápido, reduciendo la eficiencia y movilidad dentro de la zona afectada.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Eye Gouge', 'dano', 'Lanza disparos potenciados por sello mágico que, al impactar, proyectan cortes de la hoja que anclan firmemente al objetivo en el terreno.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Heart of Stone', 'debuff', 'Efectúa un disparo que reduce la Inteligencia o la Fuerza del afectado, incrementando en la misma proporción la estadística opuesta del objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Jugular Rip', 'dano', 'Ejecuta un corte descendente con voltereta imbuido en un sello que aplica de forma automática una [Crimson Mark], la cual duplica el daño de la siguiente habilidad utilizada.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Abdomen Tear', 'dano', 'Lanza un doble corte cruzado de lado a lado donde cada trayectoria acompaña un disparo que inflige un 10% de daño de tipo desgarrante físico.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bloodfest', 'dano', 'Crea un sello mágico para proyectar una habilidad de disparo que se replica y multiplica mediante cortes e impactos directos; con una tirada de [17+], afecta en un área de 5x5 casillas. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Double Down', 'buff', 'Gigantifica los sellos del arma provocando que durante 6 rondas toda habilidad de Sable Pistola o fuego obtenga sus efectos, aumente su daño, rompa barreras/regeneraciones e impacte directo al HP enemigo. Al declarar la versión de ataque, ejecuta dos disparos aéreos seguidos de cortes rápidos que generan una explosión masiva asegurada al conectar. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Thief''s Mentality', 'utilidad', 'A través de un sello mágico, permite al usuario intercambiar y transferir libremente un máximo de 5 habilidades (Feats, Pasivas o Activas) con sus aliados durante todo el combate; el efecto se anula si el sello es destruido (límite de un uso por aliado). [CRÍTICO INVERSO - 1 NATURAL E INALTERABLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'bandido' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Marine
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Disparo Predictor', 'pasiva', 'Si el enemigo objetivo ya se encuentra marcado, todos los ataques del Marine ignoran las probabilidades de evasión y ganan precisión absoluta.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Autoridad de Sal', 'pasiva', 'Al utilizar 3 habilidades consecutivas sobre el mismo enemigo, lo marca de forma automática y permite recuperar 1 punto de Código de Rango.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Mother Light', 'pasiva', 'Cada ataque radiante exitoso acumula una marca de luz en el objetivo; al juntar 3 marcas, el enemigo sufre una explosión luminosa adicional equivalente al 30% del daño base de la habilidad activadora.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Código de Rango', 'pasiva', 'Recurso de combate con un máximo de 5 puntos (máx. 1 por ronda) ganado mediante acciones tácticas. Acumular los 5 stacks permite liberar la habilidad crítica sin necesidad de tirar dado. Gana: *Usa una habilidad de [Marine] de soporte o control de forma exitosa. *Bloquea o resiste un ataque enemigo mientras se encuentra volando. *Asiste a un aliado aplicándole protección o desventaja al enemigo. *Gana 1 punto pasivamente cada 3 rondas si esta activo en batalla.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerza Militar', 'buff', 'El Marine imbuye su cuerpo en magia para aumentar su velocidad de ataque en un 15% y desplegar un sello mágico de refuerzo que incrementa las defensas de los aliados cercanos en un área de 3x3 durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sell Shot', 'dano', 'Ejecuta un disparo mágico que inflige daño radiante sobre un objetivo, contando con un 25% de probabilidad de reducir las defensas mágicas del enemigo durante 2 rondas.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Muro Celeste', 'buff', 'Disparo mágico que erige una muralla protectora capaz de absorber el 50% del próximo ataque mágico entrante, calculando la absorción en base al último daño recibido por el Marine.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Light Burst', 'dano', 'Detona la totalidad de las marcas de luz acumuladas en los objetivos, infligiendo daño a distancia mediante una explosión cuyo daño se incrementa en un 10% por cada marca consumida.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Iluminous Wave', 'dano', 'Disparo en cono que aplica daño radiante a los objetivos y les aplique [Blind] durante 3 rondas.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Justice Shot', 'dano', 'El Marine libera tres disparos rápidos consecutivos en las direcciones que prefiera, si el enemigo se encuentra marcado por el Marine, obtiene [Silencio] durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Code 7 - Intervención', 'dano', 'Consume 3 puntos de [Código de Rango] y activa un bombardeo mágico desde el cielo que aplica [Daño Radiante] en un área de 9x9.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Code 5 - Seguridad', 'buff', 'Realiza un disparo mágico sobre una zona de 4x4 en la cuál los aliados reciben una reducción del 15% de cualquier daño entrante, además obtienen +1 en dados de SD contra estados, además los enemigos obtienen -2 en reacción. Dura 3 rondas. Gasta 3 puntos de Código de Rango. [+13]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Code 1 - Persecución', 'dano', 'Disparo mágico que persigue al objetivo y lo encadena mágicamente, aplicandole [Anclado]. Además aplica [Rompescudo]. Gasta 1 punto de Código de Rango. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Code 0 - Juicio', 'debuff', 'Realizas un único disparo cargado mediante el sello mágico de tu arma, que aplica daño perforante, además, el objetivo recibe [Sangrado Grave] y [Ceguera]. Gasta 2 puntos de Código de Rango. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Code 3 - Restricción', 'debuff', 'Dispara un sello mágico que se expande y forma un círculo de control, este reduce enormemente su movilidad dejandolos indefensos, si el enemigo tiene una marca de luz, recibe [Stun] por 3 turnos. Coste de 2 puntos de Código de Rango.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Code 4 - Explosión', 'dano', 'Generas una granada mágica mediante un sello mágico, el cuál explota en 4x4, aplica [Blind] y elimina regeneraciones. Cuesta 1 punto de Rango.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Code 6 - Interior', 'debuff', 'Marca un área (2x2) que actúa como una baliza mágica. Todos los enemigos que entren o estén dentro reciben 10% más daño mágico y pierden velocidad de movimiento. Los aliados dentro tienen +15% en sus defensas mágicas. Gasta 2 puntos de Código de Rango.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Code 2 - Eliminación', 'debuff', 'Gasta 4 puntos de Código de Rango. Realiza un sello mágico que anula cualquier cambio de estadística o estados alterados (se debe escoger) y sella dicha habilidad/cambio durante un tiempo determinado. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bravura de Altamar', 'buff', 'Obtienes +2 en evasión de proyectiles y ataques mágicos. Además se reducen a la mitad los efectos/tiempo de habilidades que impidan tu accionar. CD: 3 rondas. Durante 3 rondas. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sello de Leviathan', 'debuff', 'Invocas un antiguo sello que simboliza la ley del océano profundo. Puedes colocarlo en cualquier casilla del campo visible. Cuando un enemigo entra, el sello se activa y lo atrapa con una prisión líquida, durante su estancia es incapaz de moverse y recibe daño radiante igual a la INT del Marine.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Navalier', 'cura', 'Si un aliado cercano (5 casillas) esta por ser dado K.O, puedes lanzar un disparo mágico que consumira el daño excedente, dejando al aliado a 1 de HP tras el resto del daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Eco de Voz', 'buff', 'Gritas una orden de élite mientras disparas al aire. Todos tus aliados en un radio de 5 casillas ganan +2 en defensas y +1 en ataque durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chainfire Purge', 'dano', 'Descargas una ráfaga de disparos mágicos hacia un solo enemigo. Cada impacto aplica una marca de daño mágico acumulativo (radiante). Si el objetivo ya posee un estado alterado, el daño final de la habilidad se duplica, si tiene escudo, aplica un 20% del daño real al daño ya proporcionado. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Skyline', 'dano', 'Apuntas al cielo y lanzas un disparo mágico que invoca un sello aéreo que marca un área de 3x3. Durante 2 rondas, cualquier enemigo que entre o esté dentro del área recibe daño radiante igual a tu INT+HP y tiene su velocidad de movimiento reducida un 25%.', 'INT + HP', 'lista', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Rage Wave', 'dano', 'Dispara una ráfaga que genera una lanza de agua encantada a presión en línea recta (5 casillas); aumenta su daño si el objetivo no está pisando el suelo y lo empuja 4 casillas hacia atrás.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sea Represion', 'dano', 'Detona una bala en el aire para invocar un remolino de sellos marinos que caen como lluvia radiante, infligiendo daño masivo en un área de 6x6 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Skyflare', 'dano', 'Dispara una bala mágica que rebota entre enemigos cercanos de forma consecutiva, logrando golpear hasta a 4 objetivos dentro de un radio de 4x4 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ancla Forza', 'buff', 'Clava un sello en el suelo para inmovilizar enemigos por 1 ronda y otorgar a los aliados a 2 casillas resistencia contra empujes y controles. Si se ejecuta en el aire, sus efectos se duplican.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Orden de Marin', 'debuff', 'Otorga una orden de duelo 1v1 o reduce la precisión del enemigo contra cualquier objetivo que no seas tú por 2 rondas. Si el enemigo te ataca, le devuelve una porción de daño como daño radiante pasivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sea Step', 'utilidad', 'Permite al Marine deslizarse rápidamente sobre una corriente mágica marina, desplazándose hasta 7 casillas en línea recta.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Justice''s Typhoon', 'dano', 'Marca al objetivo con el "Sello del Juicio" (+20% de daño radiante recibido y sin curaciones externas por 1 ronda). Tras la ronda, dispara un doble impacto en cruz que atraviesa defensas/escudos; si el rival tiene menos del 35% de HP, el daño aumenta un 50%. Posee un 70% de probabilidad de aplicar [Stun] y remover regeneraciones. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Símbolo de la Honra Naval', 'buff', 'Activa el emblema de Marine para proyectar un aura de inspiración durante 2 rondas; el usuario y sus aliados a 3 casillas o menos obtienen +15% de defensa física y mágica, +15% de evasión e inmunidad absoluta a la reducción de estadísticas. [CRÍTICO INVERSO - 1 NATURAL E INALTERABLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'marine' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Mafia
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Unlimited Bullets', 'pasiva', 'Al contar con un suministro constante del mismo tipo de pistolas, el Mafia no requiere gastar acciones de recarga, simplemente desechando y reemplazando el arma al vaciarse.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Balas Efectivas', 'pasiva', 'Todos los disparos de bala que impacten con éxito aplican de forma aleatoria uno de los siguientes efectos secundarios: Knock Back, Retroceso o Sangrado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Victoria en Mancha', 'pasiva', 'Al ganar un combate contra una pandilla o grupo criminal enemigo, el Mafia obtiene el doble de dinero e incentivos especiales.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Mafioso', 'pasiva', 'Pertenecer activamente a la Mafia te otorga refugios, contactos y personas a las cuales recurrir para apoyo logístico o estratégico. [Efectos según rol/contexto]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Arsenal Bombil', 'pasiva', 'Cada vez que el Mafia utiliza una habilidad de bomba, puede replicar su efecto hasta un total de 5 veces consecutivas (contando el uso inicial) sin coste de acción extra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Escala en Organización', 'buff', 'Promocionar de rango dentro de la jerarquía de la Mafia concede distintos bonos permanentes y recompensas dictadas por la narrativa.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Crossmore', 'dano', 'Utilizando el mosquete, ejecutas un disparo en cono que afecta a los enemigos cercanos; la potencia del daño aumenta entre más cerca se encuentren los objetivos del usuario.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('G-35L', 'dano', 'Bomba lumínica que inflige daño e impone el estado [Electric Shock], causando daño continuo de elemento rayo equivalente a tu estadística de [DEX] durante 1 ronda.', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"]]'),
('Sneak Cut', 'dano', 'Tras dejar de estar oculto u sin haber sido objetivo de un ataque durante 2 rondas como mínimo, el Mafia utiliza sus habilidades cuerpo a cuerpo para golpear al enemigo con golpes físicos o mediante su arma blanca que aplica [Sangrado Grave].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Disrespect', 'dano', 'Acción de counter/parry que permite evadir una habilidad cuerpo a cuerpo y reaccionar con una habilidad de disparo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Kobra Shot', 'dano', 'Disparo de energía que requiere 1 ronda de carga para ser liberado; inflige [Daño Desgarrante] de tipo elemental, mágico o físico según se declare al disparar. No se acumula.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Mina Ligera', 'dano', 'Permite colocar minas explosivas ocultas en el campo de batalla. Habilita además la opción de adaptar y plantar granadas o bombas convencionales como minas de presión.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('G-18C', 'dano', 'Bomba congelante que inflige daño e impone el estado [Extreme Coldness], reduciendo la velocidad de movimiento y el tiempo de reacción de los objetivos por 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Freezing Bullet', 'dano', 'Munición helada que inflige daño elemental extra, aplica [Extreme Coldness] y drena de forma continua la estadística de [SAB] de la víctima en cada turno durante 2 rondas. No se acumula.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blazing Bullet', 'dano', 'Munición ígnea que inflige daño elemental extra, aplica [Burn VI] y drena de forma continua la estadística de [CHR] de la víctima en cada turno durante 2 rondas. No se acumula.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Venomous Bullet', 'dano', 'Munición tóxica que inflige daño elemental extra, aplica [Poison VI] y drena de forma continua la estadística de [LCK] de la víctima en cada turno durante 2 rondas. No se acumula.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bomb Storm', 'dano', 'Solicita una bomba especial a una zona de 6x6; la detonación electromagnética inflige [Daño Caótico] y bloquea el uso o equipamiento de armas metálicas o de elemento rayo por 2 rondas. [16+]', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"]]'),
('Neil Sniping', 'buff', 'Entras en modo [Francotirador] con un rifle Sniper; te vuelve inmune a estados alterados (existentes o nuevos), pero te impide defenderte. Cada impacto aplica el estado [Quebrado] en la zona o extremidad afectada por 2 rondas. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Photobomb', 'dano', 'Disparo que genera una onda electromagnética en un área de 5x5; inflige daño, atrae a los enemigos al centro y los deja [Anclados]. Si afecta a objetivos voladores, los derriba infligiéndoles daño por caída.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Piercing Bullet', 'dano', 'Disparo lineal de gran alcance que consume un 10% de SP para infligir daño perforante que atraviesa todo a su paso e incrementa el daño base en un 80%. Incompatible con ataques multihit. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Phantom Chaser', 'dano', 'Disparo rápido ejecutado mientras te deslizas velozmente por el terreno hacia un objetivo para rematarlo de inmediato con un ataque cuerpo a cuerpo usando un arma blanca.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bomba Retardante', 'dano', 'Permite manipular el detonador de una bomba para retrasar su explosión, fingiendo que la carga está desactivada o vacía para estallar como trampa en el momento óptimo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ghost Gunner', 'utilidad', 'Permite ingresar al estado [Invisible], reduciendo a la mitad los penalizadores habituales aplicados a la [AGI] y a la velocidad de movimiento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('G-96', 'dano', 'Bomba expansiva de gran potencia que inflige daño masivo y aplica retroceso a los impactados. Disipa los efectos de terreno en un área de 2x2 transformándola en [Tierra Olvidada] por 2 rondas antes de restaurarla.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('D-Day', 'dano', 'Desatas una lluvia de balas y cargas explosivas sobre una zona de 10x10 que afecta únicamente a los enemigos. Los objetivos que posean una [Marca Carmesí] reciben el doble de daño y sufren el estado [Debilitado]. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'mafia' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Gangster
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Sombra Mortal', 'pasiva', 'Permite ocultarse en las sombras en cualquier punto del terreno. Mientras se permanezca en [Hide], los enemigos que intenten atacar al Gangster sufren un 30% de probabilidad de fallar la acción.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Maestría en Tácticas Rápidas', 'pasiva', 'Al recibir daño, otorga un 20% de reducción de daño general por 3 turnos, permitiendo reaccionar para huir o contraatacar de inmediato ejecutando una habilidad activa.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Golpe Final', 'pasiva', 'Otorga un bono del 50% de daño adicional en todas las habilidades del Gangster cuando el objetivo se encuentre por debajo del 30% de sus puntos de salud.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Influencia Mafia', 'pasiva', 'Permite solicitar la asistencia de un aliado mafioso gastando oro (1 vez por combate), el cual ejecuta un ataque de área de elemento fuego en una zona de 3x3.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Disparo Mortal', 'dano', 'Asestas un disparo a quemarropa que atraviesa al objetivo, infligiendo gran daño físico y reduciendo la defensa general del enemigo en un 30% durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Mina de Oro', 'dano', 'Mina táctica que estalla al contacto enemigo en el campo; inflige daño de tipo caótico y aplica de forma garantizada el estado [Veneno IV] durante 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Despertar de la Mafia', 'buff', 'Aumenta temporalmente el rango de ataque y la potencia de fuego de tu arsenal. Si se ejecuta con un dado de [18+], permite duplicar los efectos críticos de la pasiva [Disparo Letal] por 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shootdown', 'dano', 'Efectúa un disparo cargado que causa daño letal y aplica una vulnerabilidad que provoca que el objetivo reciba un 40% de daño extra de fuentes físicas por 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Slow Venom', 'dano', 'Despliega una granada que genera una detonación en un área de 5x5; inflige daño en área y merva la velocidad de movimiento de todos los enemigos afectados por 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Balacera', 'dano', 'Consume un 15% de tu SP máximo para descargar una ráfaga masiva en todas direcciones, infligiendo daño a los enemigos cercanos y reduciendo su defensa un 25% por 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Disparo Aterrado', 'dano', 'Ráfaga lineal de 7 casillas que causa daño físico a los enemigos en trayectoria y cuenta con un 20% de probabilidad de aplicar el estado deshabilitado sobre los impactados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('One Shot', 'dano', 'Apunta con un rifle de francotirador a larga distancia para infligir gran daño físico de alta precisión; cuenta con un 25% de probabilidad de ignorar la defensa del objetivo. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bala de Desintegración', 'dano', 'Dispara un proyectil impregnado de energía desintegradora que destruye de forma instantánea cualquier escudo protector y barrera mágica del rival.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Corte Imparable', 'dano', 'Tajo ejecutado con una hoja especial diseñada para desintegrar escudos y armaduras, atravesando las defensas enemigas sin esfuerzo alguno.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cuerda de Control', 'debuff', 'Lanzas una red o cuerda pesada para atrapar e inmovilizar a un objetivo durante 1 ronda, anulando sus posibilidades de resistencia frente a los ataques aliados.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lluvia de Plomo', 'debuff', 'Desata un diluvio de proyectiles en una amplia zona del terreno para ralentizar a los enemigos presentes y mermar severamente su movilidad general.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bala Desgarrante', 'dano', 'Gastas una cantidad de oro para fabricar y disparar munición especial penetrante y perforante de alto impacto.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fear Shot', 'dano', 'Efectúa un disparo masivo o impacto veloz que libera ondas de choque por el aire, desorientando y aturdiendo a los enemigos cercanos para dejarlos vulnerables.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fast Flash', 'debuff', 'El Gangster se desliza velozmente entre los rivales asestando ataques de arma blanca a su paso y paralizando de forma momentánea a todos los atrapados en el área.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('One by One', 'dano', 'Ejecuta un ataque rápido sobre un único enemigo infligiéndole daño físico moderado e incrementando la probabilidad de crítico propia en un 25% por 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Phantom Hit', 'dano', 'Ataque de daga que causa daño físico y posee un 25% de probabilidad de desarmar al rival (pierde el arma temporalmente); aplica además [Sangrado II] por 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Mortal Slice', 'dano', 'Tajo horizontal veloz que causa daño físico en un área de 3x3 metros; los enemigos impactados tienen un 30% de probabilidad de recibir el estado [Inútil] por 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Finta Mortal', 'dano', 'Maniobra evasiva seguida de un estocada rápida con puñal; si el golpe conecta, el daño se duplica y posee un 50% de probabilidad de causar [Desconcertado].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sweet Venom', 'dano', 'Imbuye el arsenal con una toxina mortal; los impactos causan daño continuo por 3 rondas y reducen la defensa del objetivo en un 20% durante dicha duración.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dosis Letal', 'dano', 'Lanzas un frasco tóxico que cubre una zona de 5x5 metros durante 2 rondas, causando daño en área a los que la crucen y reduciendo sus tiradas de dados en -2 por 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Antídoto Instantáneo', 'cura', 'Aplica un antídoto especializado que elimina cualquier veneno activo en ti o un aliado, restaurando un 10% de salud e incrementando la resistencia al veneno un 50% por 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Toxina del Terror', 'debuff', 'Aplica una toxina que reduce la vida máxima del objetivo en un 20% durante 3 rondas; posee un 20% de probabilidad de mermar drásticamente la capacidad de curación de la víctima.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Red de Venenos', 'debuff', 'Gastas oro para acceder a un preparado tóxico especial; durante 2 turnos, la efectividad de tus venenos sube un 50%, añade daño y reduce el HP máximo enemigo un 25% por veneno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sicario de la Mafia', 'buff', 'Al caer por debajo del 20% de HP, entras en un estado de invulnerabilidad por 2 turnos donde duplicas tu daño y tus habilidades en área afectan al 100% de los objetivos. [CRÍTICO INVERSO]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]'),
('Silence Death', 'dano', 'Desde el sigilo, embistes a un blanco infligiendo 150% de daño físico (+30% si tiene menos de 50% de HP). Aplica [Sangrado Mortal] (15% de HP máx. por ronda por 4 rondas) y [Veneno Mortal] por 3 rondas. Si el rival está envenenado y tiene menos de 20% de HP, posee 50% de probabilidad de Muerte Instantánea (de fallar, queda congelado 1 ronda). [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'gangster' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Ballesta
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Gunner Fever', 'pasiva', 'Aumenta tu velocidad de movimiento y tu velocidad de disparo con armas pesadas cuando un enemigo cae derrotado en batalla. Multiplicadores progresivos: (x1.5, x2, etc.).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ballesta Élite', 'pasiva', 'Otorga un tipo de armadura y resistencia especial que te inmuniza por completo a los efectos negativos de tus propias habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lanzagranadas', 'pasiva', 'Te permite utilizar un lanzagranadas especializado para extender el rango de alcance de todas tus habilidades de granada en +3 casillas extra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('C4 Boomer', 'dano', 'Lanzas una carga explosiva C4 hacia el objetivo para provocar una detonación potente. Fórmula: (DEX + AGI + (CONS / 2)).', 'DEX + AGI + (CNS / 2)', 'lista', '{}', '[["Categoría","Activa"]]'),
('Boomburst Zooka', 'dano', 'Liberas una onda expansiva de sonido que acompaña de forma inmediata a un ataque que ejecutes con bazooka. Fórmula: ((DEX * 2) + (INT *2)).', '(DEX * 2) + (INT * 2)', 'lista', '{}', '[["Categoría","Activa"]]'),
('Calibre 68', 'dano', 'Despliegas un rifle de francotirador pesado de largo alcance para efectuar un disparo con munición calibre 68. Fórmula: (DEX + (Dado* 100)); el multiplicador escala según la evolución.', 'DEX + dado * 100', 'lista', '{}', '[["Categoría","Activa"]]'),
('Gatling Server', 'dano', 'Te permite vaciar el cargador completo de una metralleta Gatling de forma extremadamente rápida contra un enemigo (30 disparos). Fórmula: ((3d6 *25) + 0), repitiendo la ráfaga por cada valor de 4 o más.', '3D6 * 25', 'lista', '{}', '[["Categoría","Activa"]]'),
('Semtex', 'dano', 'Colocas una granada adhesiva Semtex en cualquier superficie u objetivo para detonarla turnos después a voluntad. Fórmula: ((INT + DEX) / 2).', '(INT + DEX) / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Granada lumínica', 'debuff', 'Lanzas una granada de destello que provoca el estado de ceguera a los enemigos en el área durante 1d3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Granada de Gas', 'debuff', 'Lanzas una granada química para envenenar a los enemigos atrapados dentro del área de impacto durante 1d3 rondas (escalable con INT).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mortero', 'dano', 'Lanzas una bola de energía concentrada que actúa a modo de mortero en una gran área del mapa; requiere ser armado previamente durante 3 rondas antes de su disparo. Fórmula: ((DEX*5) *10), sumando +1 impacto adicional por cada 300 puntos de DEX. [CRÍTICO - 20 NATURAL]', '(DEX * 5) * 10', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'ballesta' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Rebellion
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Ambición de la Muerte', 'pasiva', 'Te permite crear y materializar una cantidad de monedas especiales (flip coins) equivalente a la capacidad de balas de tu arma pesada equipada, consumiendo oro para su fabricación.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Desesperado', 'dano', 'Liberas el seguro de tus metralletas Gatling para descargarlas en una ráfaga masiva y unidireccional en un área a tu alrededor (60 disparos). Fórmula: ((8d6 *25) + 0), repitiendo la secuencia por cada valor de 4 o más.', '8D6 * 25', 'lista', '{}', '[["Categoría","Activa"]]'),
('Spiral Masivo', 'dano', 'Das una pirueta maniobrando un rifle pesado para hacer colisionar 2 proyectiles que salen disparados en dos direcciones opuestas (ej. izquierda y derecha), penetrando la armadura enemiga. Fórmula: ((DEX *2) + CON + (AGI / 2)).', '(DEX * 2) + CNS + (AGI / 2)', 'lista', '{}', '[["Categoría","Activa"]]'),
('Banishing Buster', 'dano', 'Al equipar una escopeta o escopeta recortada, tu siguiente disparo disipará y eliminará ciertos buffs o estados beneficiosos del objetivo impactado. Fórmula: ((DEX *2) + 1d10).', '(DEX * 2) + 1D10', 'lista', '{}', '[["Categoría","Activa"]]'),
('Flicker', 'dano', 'Cargas un tanque de gas comprimido para accionar y proyectar un lanzallamas de medio alcance sobre los enemigos frente a ti. Fórmula: (DEX + (INT*2)).', 'DEX + (INT * 2)', 'lista', '{}', '[["Categoría","Activa"]]'),
('Shatter Storm', 'dano', 'Habilidad exclusiva de rifle o Sniper que permite apuntar con precisión para destruir uno de los equipos o armamentos equipados del objetivo. Fórmula: ((DEX*2) + 1d10).', '(DEX * 2) + 1D10', 'lista', '{}', '[["Categoría","Activa"]]'),
('Quick Draw Shot', 'dano', 'Habilidad de contraataque que permite efectuar un cambio veloz a otra arma pesada para ejecutar un disparo de respuesta inmediato con la nueva arma seleccionada.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Crimson Mark', 'dano', 'Tras impactar con éxito una habilidad, permite dejar una marca mística sobre la víctima; al ser detonada posteriormente por un ataque de tipo explosivo, inflige un daño extra equivalente a la habilidad que colocó la marca.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Double Tap', 'buff', 'Habilidad de potenciación que replica cada disparo ejecutado con armas pesadas, consumiendo una cantidad proporcional de SP por cada proyectil duplicado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tempest Shock', 'dano', 'Utilizas un cañón especial para disparar un proyectil de plasma (usable a quemarropa sin dañarte) que genera una esfera concentrada para retener a los enemigos y detonar en daño caótico. Puede causar K.O. directo (10%), además de aplicar [Stun] (30% prob. / 1d6) y [Silencio] (30% prob. / 1d6). Fórmula: (DEX*3). [18+]', 'DEX * 3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Fallen Angel', 'utilidad', 'Te permite ejecutar un deslizamiento veloz (dash) para posicionarte directamente en medio de la formación enemiga y activar de forma automática la habilidad [Gatling Server] o [Desesperado].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rebellion Fest', 'dano', 'Consumes 50% del HP y SP total del usuario para cambiar de forma extrema cada una de las armas pesadas disparando 10 veces hasta vaciar el cartucho con cada una. [Fórmula: ((Número de armas x la Destreza x Agilidad)*10 cartuchos) entre el Lvl de los enemigos]. (Requiere: 2 [20s])', 'armas * DEX * AGI * 10 / nivel_enemigo', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'rebellion' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Heavy Rebellion
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Declaración de Guerra', 'pasiva', 'Permite ejercer tu autoridad táctica para declarar la guerra de manera oficial a una facción o negociar e intentar el cese de hostilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Versatilidad Bélica', 'pasiva', 'Tu experiencia en combate bélico te permite ejecutar acciones de clase como medias acciones (no aplica para habilidades de armamento pesado ni ataques críticos).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Autoridad en Guerra', 'pasiva', 'Otorga un rango elevado en la jerarquía militar para asesorar en estrategias de combate y concede +1 en dados de diplomacia (+1 extra por cada 300 puntos en AGI-DEX-STR).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Platinum Alter', 'pasiva', 'Equipar munición de atributo Holy activa un [Kyrie Eleison] de 10 impactos que absorbe daños de hasta un 20% de tu HP total. Cambiar de arma reinicia el efecto e impone un CD de 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('P.F.I', 'pasiva', 'Al tener un arma de fuego equipada, aumenta tu rango de ataque pasivo en +10 casillas (según los detalles de cada habilidad en área) e incrementa tus defensas mágicas en un 10%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Explosivo Poderoso', 'pasiva', 'Incrementa en un 20% la potencia de daño y el área de efectividad de todas las habilidades de tipo granada o explosivo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Armadura Templada', 'pasiva', 'Otorga una armadura bendecida que reduce en un 15% todo el daño recibido proveniente de fuentes de tipo [Holy] o [Luz].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Voluntad Infranqueable', 'pasiva', 'Enfrentar a las fuerzas enemigas en combate aumenta de forma pasiva y continua las estadísticas de STR, DEX y CNS de todos tus aliados en el campo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Pérdida con Ganancia', 'buff', 'Permite reducir voluntariamente la potencia de tus ataques de fuego en un 40% para imbuir tus disparos con la propiedad [Perforante] (se activa o desactiva al inicio del turno).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Heavy Defense', 'buff', 'Aumenta tus defensas otorgándote una [AC] equivalente al 25% de tu HP máximo. Si tu vida cae a 0 o valores negativos mientras la barrera siga activa, no caerás en estado K.O.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Postura Erguida', 'buff', 'Adoptas una postura fija que impide todo desplazamiento al disparar a cambio de un +20% de daño; moverse aplica -2 en dados defensivos, pero permanecer 1 ronda estático otorga [KnockBack] (100%) al siguiente golpe.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Crazy Bombardier', 'dano', 'Realiza una serie de ataque con o sin arma que por cada punto de ASPD se liberan 5 bombas hacia el objetivo. El usuario escoge que tipo de bombas son usadas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Extra Coin', 'dano', 'Permite activar monedas Flip Coin especiales que logran rebotar los proyectiles tras haber impactado contra un objetivo, con un costo del doble de una FC convencional. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rich''s Coin', 'dano', 'Genera monedas místicas Flip Coin que garantizan que el proyectil rebotado siempre impacte en el objetivo seleccionado; su costo equivale al doble de una [Extra Coin].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bullet Coin', 'utilidad', 'Transforma dinero en munición viva que puede ser cargada o descargada en una ráfaga violenta contra el objetivo (fórmula: 1 moneda = 1 punto de daño).', 'monedas', 'lista', '{}', '[["Categoría","Activa"]]'),
('Cracker', 'dano', 'Efectúa un disparo de precisión dirigido hacia una moneda que sale proyectada para golpear al objetivo, contando con la capacidad de aplicar [Stun] por 2 turnos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Tracking', 'buff', 'Concentras tu puntería durante un mínimo de 2 turnos para potenciar tu siguiente ataque; se puede activar en cualquier turno aliado como acción en cadena (incompatible con turnos enemigos).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('QuiebraFuerza', 'debuff', 'Disparo dirigido a las extremidades para desarmar al objetivo anulando sus bonos/habilidades de arma o reducir su potencia en un 25%, aplicando además [Sangrado Grave]. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Wounding Shot', 'dano', 'Disparo de contención que remueve estados de [Barrera] y [Reflect], contando con un 30% de probabilidad de anular [Regeneraciones]. De no existir dichos buffs, aplica daño y el estado [Slow]. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Crowd Control Shot', 'dano', 'Dispara una ráfaga pesada de energía con cañón en un área de 2x10 casillas que inflige daño y aplica un efecto de [Knock Back] que repele a los objetivos 10 casillas. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ground Drift', 'dano', 'Utilizas una moneda falsa o explosiva oculta que puede ser plantada en el suelo o camuflada como Flip Coin para sorprender e impactar al objetivo inadvertido.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Slug Shot', 'dano', 'Disparo de escopeta de proyectil pesado (casteo: 1 turno fijo + 1d10 variable); reduce su precisión en -20% cada 3 casillas a partir de la tercera. Aplica [Stun] (90%). Fórmula PVP: (DEX × 4) + 1d20 por cada 50 de calibre.', 'DEX * 4 + extra', 'lista', '{}', '[["Categoría","Activa"]]'),
('Dragon Tail', 'dano', 'Lanza una ráfaga de misiles teledirigidos hacia todos los enemigos marcados con [Crimson Mark], provocando una detonación de (INT + (DEX × 3) + 4d20) en una zona de 2x2 en cada objetivo. [13+]', 'INT + (DEX * 3) + 4D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Full Blast', 'dano', 'Empuñas 3 armas pesadas de tu elección para descargar una habilidad de cada una de forma simultánea, fusionándolas en un ataque devastador con rango y potencia potenciados. CD: 6 rondas. [18+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Eternal Chain', 'buff', 'Sacrificas tu turno de acción principal para otorgar de forma garantizada el estado beneficioso [Combo] a todos los miembros de tu equipo durante una ronda entera.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Howling Mine', 'dano', 'Plantas una mina pegajosa que permanece oculta en el mapa y se detona automáticamente al activar las habilidades [Flicker], [Fire Rain] o cualquier técnica de arma pesada en un área de 3x3.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fire Rain', 'dano', 'Descargas tus metralletas Gatling sin seguro proyectando una ráfaga en cono de 2x15 casillas que inflige daño físico masivo junto a un daño elemental adicional de tipo [Fuego].', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Binding Trap', 'dano', 'Trampa explosiva en área de 2x2 que inflige daño y aplica el estado [Slow]. Si se activa en cadena con [Flicker], [Fire Rain] o un arma pesada, añade daño suplementario.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Anti-Person Blast', 'dano', 'Disparo táctico de escopeta que inflige daño y reduce las defensas del objetivo en función de su raza o categoría (los seres de tipo máquina solo sufren el daño base). [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hit Barrel', 'dano', 'Ignora por completo la velocidad de ataque (ASPD) para vaciar el cargador completo de un arma pesada en un instante, añadiendo daño elemental de [Rayo] y [Fuego]. CD: 3 rondas. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cool Flick', 'dano', 'Sustituye el tanque de [Flicker] por uno de nitrógeno condensado; al accionarse, dispara una ráfaga de hielo que inflige daño y posee un 20% de probabilidad de aplicar [Frozen] (requiere alternar tanques para volver a fuego).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Grenade Fragment', 'buff', 'Imbuye una granada con [Pólvora Elemental] para otorgarle un atributo de tu elección (Agua, Fuego, Tierra, Viento, Sombra o Holy), o utiliza su efecto secundario para disipar el elemento de un objetivo. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Night Watch Strike', 'dano', 'Bajo [Postura Erguida], lanzas ráfagas fugaces a tu alrededor. Con Gatling, ignoras la defensa física e infliges 7 impactos; con Escopeta, ignoras la defensa mágica, asestas 5 golpes y el ataque se vuelve mágico a distancia. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Only One Bullet', 'dano', 'Bajo [Postura Erguida], disparas un proyectil único. Con Pistola, ignoras la defensa física y aplicas [Sangrado Grave], [Parálisis] y [Anclado]; con Rifle, sumas el índice crítico de tu rival al tuyo para calcular el daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Spiral Shooting', 'dano', 'Bajo [Postura Erguida], ejecutas un disparo de alta rotación con daño [Desgarrante]. Con Lanzagranadas, duplica el número de impactos; con Rifle, aplica los estados [Stun] y [Anclado] por 1 turno y 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Night Watch Delirium', 'debuff', 'Bajo [Postura Erguida], ejecutas ráfagas sobre un objetivo haciéndolo retroceder 5 casillas. Con Pistola, asestas 4 golpes con 100% de [Sangrado Perforante]; con Gatling, infliges 6 impactos consecutivos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Viper Shower', 'dano', 'Libera una ráfaga de balazos que al ser activados explotan como si de un bombardeo se tratasen causando mucho daño. ((DEX)*2+AGI))*ASPD', '(DEX * 2 + AGI) * ASPD', 'lista', '{}', '[["Categoría","Activa"]]'),
('Wild Fire', 'dano', 'Bajo [Postura Erguida], disparas al suelo para generar una onda expansiva en área. La versión de Escopeta inflige x1.5 más daño en una zona angosta; la de Lanzagranadas cubre una zona mucho más amplia.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dust Canon', 'dano', 'Utilizas un cañón pesado a corta distancia para liberar una salva rápida de proyectiles a rango melee, reduciendo de forma directa el poder de ataque de los enemigos impactados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Basic Grenade', 'dano', 'Lanzas una granada de fragmentación que causa una detonación en área e impone los estados [Anticura] o [Antiregen] sobre los afectados durante 3 rondas consecutivas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fuego Encadenado', 'dano', 'Despliegas 3 bombas hacia un objetivo que detonan en secuencia de [Combo] tras recibir el primer impacto, expandiendo sus explosiones progresivamente en áreas de 5x5, 8x8 y finalmente 10x10. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Grenade Dropping', 'dano', 'Lanzas un contenedor de granadas al suelo que dispersa múltiples cargas explosivas en una amplia zona de 15x15 casillas, detonando de forma repetida y aleatoria en el terreno. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Photon Mark', 'debuff', 'Aplica este estado mediante tirada de [SD] a un enemigo golpeado previamente por un explosivo, forzando a que tus siguientes 2 habilidades de bomba se vuelvan teledirigidas hacia él. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Auto Firing-Launcher', 'dano', 'Estado activo por 3 rondas que permite ejecutar de forma automática [Basic Grenade] o [Grenade Dropping] cada vez que realices un ataque físico que no sea a distancia. CD: 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hidden Coin', 'dano', 'Cargas una moneda con energía mística que, al usarse para redirigir un disparo, extiende su alcance e impregna la habilidad con un 50% de probabilidad de añadir daño elemental (Agua, Fuego, Viento, Tierra, Sombra o Holy).', null::text, 'pendiente', '{elemental,agua}', '[["Categoría","Activa"]]'),
('Mission Bombard', 'dano', 'Lanzas una bomba de gran calibre sobre una zona masiva de 10x10 casillas para luego detonar una microcarga comprimida que dispersa esquirlas y proyectiles en todas direcciones, infligiendo [Daño Contundente] en el área. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'heavy-rebellion' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Crimson
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Gula Sangrienta', 'pasiva', 'El Crimson recupera HP o SP al beber o estar en contacto con sangre recuperando un porcentaje según la cantidad o el objetivo. Si la sangre es un aliado recupera un porcentaje reducido -33%, de ser un mob, una recuperación normal mayor a la de aliado, pero de ser un enemigo o personaje con el que se encuentra peleando (puede negar lo de aliado) recupera un 33% más. Otorga resistencia a enfermedades o defectos por sangre. (STR/2) Funciona mediante las cargas de sangre.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Rojo Confraterno', 'pasiva', 'Permite utilizar la sangre derramada en combate para activar los efectos de [Arsenal Sangriento]. Al ser sangre ajena, cada carga manifiesta un atributo o efecto secundario determinado por la clase y raza del oponente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Objetivo Eliminado', 'pasiva', 'Al derrotar a un objetivo en batalla, obtienes una cura instantánea del 15% de tu vitalidad y un incremento directo en tus estadísticas de SAB y CHR. Si el enemigo sufre muerte definitiva, la curación se transforma en una regeneración por turno y el bono pasa a ser permanente (+20).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sentido de Guerra', 'pasiva', 'Detecta a los enemigos que se encuentren en sigilo gracias a la percepción adquirida en combate, permitiéndote además realizar ataques y maniobras defensivas de espaldas sin penalizador de posición.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Arsenal Reforzado', 'pasiva', 'Sacrificas el 10% de tu HP o SP en un arma específica para potenciar sus ataques y habilidades (+1d12 al daño); al declararse sobre habilidades de tipo explosivo, el bono se aplica a todas de forma simultánea.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Guerrero Temible', 'pasiva', 'Todas las habilidades con la denominación "Bloody" obtienen un 20% de probabilidad de destruir escudos, disipar estados beneficiosos y cancelar regeneraciones activas en el rival.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Chaotic Blood', 'pasiva', 'Al conectar un impacto sobre un objetivo, obtienes aleatoriamente: reducción de daño contra ese oponente (15% base + 2% por cada 250 puntos combinados de AGI y DEX) o la absorción de sus estados beneficiosos (15% base + 2% por cada 250 puntos combinados de AGI y DEX).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Objetivo a Eliminar', 'pasiva', 'Designa a un oponente específico como objetivo prioritario, incrementando tu daño contra él en un multiplicador de x1.2 y alterando tu concentración hacia su eliminación (límite de 1 uso por combate).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Adaptación Bélica', 'pasiva', 'Confiere la capacidad de emplear cualquier habilidad aprendida utilizando las armas exclusivas de tu clase sin sufrir penalizaciones; anula además la reducción de velocidad de ataque (ASPD) al usar únicamente dicho arsenal.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Caótico', 'pasiva', 'Incrementa en +1 las tiradas de tus habilidades de ataque (+1 extra por cada 350 puntos de CHR), elevando el bono a +2 al declarar abiertamente la intención de ejecutar a un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Devorador de Sangre', 'pasiva', 'Consumir tu propia sangre incrementa tu daño en un 5% por dosis (hasta un máx. de 15% / 30% consumo total de HP); consumir sangre enemiga otorga un bono de +2 en tiradas defensivas contra sus ataques.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Asesino de Guerra', 'pasiva', 'Asestar un golpe certero a un enemigo que se encuentre por debajo del 10% de sus puntos de salud otorga un 25% de probabilidad de ejecutarlo instantáneamente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Versatilidad Bélica', 'pasiva', 'Tu experiencia táctica en combate te permite ejecutar habilidades de clase consumiendo únicamente media acción (CD de 1 ronda; no aplica para habilidades pesadas o críticas).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Autoridad en Guerra', 'pasiva', 'Te permite ejercer la autoridad conferida por tu rango bélico para declarar el inicio formal de un estado de guerra. Otorga un alto rango en la jerarquía militar para dirigir estrategias y concede un bono de +1 en dados de diplomacia (+1 extra por cada 300 puntos combinados en AGI, DEX y STR).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Multi Head Shot', 'pasiva', 'Al asestar un impacto crítico sobre un oponente, obtienes un 20% de probabilidad de acertar automáticamente en un punto vital del objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Declaración de Guerra', 'pasiva', 'Si en el primer turno de combate declaras tu intención explícita de matar a un enemigo, este sufrirá una reducción permanente en la potencia y eficacia de sus ataques lanzados contra ti.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Armadura de Sangre', 'buff', 'Otorga una barrera protectora [Armor Class] dividida entre tus barras de HP y SP equivalente al 10% por cada carga de sangre consumida para su activación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Maniac Slaughter', 'dano', 'Ejecuta una secuencia ráfaga de ataques donde, por cada punto de velocidad de ataque (ASPD) que poseas, se dispara un proyectil adicional con tu arma de fuego activa para generar acumulación de cargas de sangre.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sangrado Absoluto', 'debuff', 'Todos tus ataques aplican el estado [Sangrado] ignorando inmunidades, pasivas o equipos. Dañar a un objetivo desangrado eleva el nivel del estado; al alcanzar el nivel 5, aplica [Anémico] y reduce un 10% las resistencias físicas y mágicas del rival (dura 5 rondas; cada 2 niveles añade +1 ronda).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sangre Diferente', 'buff', 'Permite consumir cargas de sangre o sangre derramada para sustituir el daño de tus habilidades por efectos tácticos directos que remueven armadura, estadísticas, energía o vitalidad a discreción del GM.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chain Snatch', 'dano', 'Giras la cadena en un área de 2x2 para infligir daño e impactar al objetivo con un empuje de 2 casillas hacia atrás. No aplica el daño base de la habilidad, pero transfiere el estado de sangrado de forma directa.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Double Gunhawk', 'dano', 'Arrojas tus revólveres para que giren en trayectoria teledirigida hacia un objetivo (rango de 2 a 6 casillas), asestando 1 impacto de daño basado en tu DEX por cada 2 casillas recorridas tanto de ida como al retornar a tus manos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Moving Shot', 'dano', 'Ingresas a un estado de concentración táctica donde realizas disparos continuos ignorando el daño recibido y obteniendo inmunidad absoluta ante cualquier estado alterado que restrinja tu accionar.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Gun Guard', 'buff', 'Poseer una pistola o cañón activo otorga una reducción fija del 10% del daño entrante. Permite además realizar un contraataque con un 40% de probabilidad usando el dado del atacante (el contraataque sube a 100% si el golpe es por la espalda).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gun Dance', 'dano', 'Se libera una ráfaga de disparo al rededor del Crimson 8x8 con que aplican [Stun] 30% y [Fear] 40% a los objetivos. [(DEX*4)+(AGI*2)+(STR)] [15+]', '(DEX * 4) + (AGI * 2) + STR', 'lista', '{}', '[["Categoría","Activa"]]'),
('Chain Powder', 'buff', 'Potencia la efectividad de la siguiente habilidad de disparo que conecte con éxito, añadiendo el valor total de tu estadística de AGI como daño directo al impacto final.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bloody Carnival', 'dano', 'Utilizas el filo de la Pistola Cadena para lanzar cortes precisos y profundos a los enemigos que estén delante tuyo. [15+] Se usa a melee. El daño es igual a STR + DEX/2 + 1D20.', 'STR + DEX / 2 + 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Western Fire', 'dano', 'Disparo único y veloz que tiene prioridad. Sirve como media acción y reacción. DEX+AGI.', 'DEX + AGI', 'lista', '{}', '[["Categoría","Activa"]]'),
('Bloody Spike', 'dano', 'Giras mientras utilizas la Pistola Cadena para cortar a los enemigos, para luego elevarlos, seguir cortando y finalizar con un impacto hacia el suelo. Se puede usar desde el aire. DEX+STR+3D12 (15+)', 'DEX + STR + 3D12', 'lista', '{}', '[["Categoría","Activa"]]'),
('Bloody Roar', 'dano', 'Balancea la hoja de la cadena y luego arrójala para golpear al enemigo que tienes delante. Esta habilidad se puede cargar antes de terminar una ronda. Cuanto más tiempo cargues, más tiempo balancearás la espada de la cadena aumentando el daño, pero la distancia a la que la lances disminuirá. Tiene una distancia base de 4 cuadros, cada turno se reduce un cuadro de distancia. daño igual a DEX+1D12+(1D12*Turnos cargado)', 'DEX + 1D12 + 1D12 * turnos', 'lista', '{}', '[["Categoría","Activa"]]'),
('Bloody Chain', 'dano', 'Lanzas el filo de la Pistola Cadena hacia un oponente para anclarte a su cuerpo y desplazarte velozmente hacia su posición en media acción para conectar un ataque posterior.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Kill Point', 'debuff', 'Engancha a múltiples objetivos con las cadenas para reducir sus defensas físicas y mágicas en un 10%, otorgándoles además un 10% de vulnerabilidad de daño extra durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Frenzy Blood', 'debuff', 'Ingresas al estado [Frenzy] con una duración determinada por la cantidad de enemigos que sufran actualmente los estados [Sangrado], [Bloody Lion] o [Anémico] (cada 2 niveles de sangrado añaden +1 ronda de duración).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chain Viper', 'dano', 'Disparas una cadena mística que enlaza hasta a 3 objetivos simultáneamente, provocando que todos los enlazados compartan el 10% de todo el daño y las curaciones que reciban.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blood Bullet', 'dano', 'Disparas una ráfaga de proyectiles que te restaura un 10% del daño infligido. Si la víctima sufre de [Sangrado], [Bloody Lion] o [Anémico], la cura sube al 30% a costa de disipar dichos estados del rival. [8+ D. Básico / 12+ D. Medio / 15+ D. Grande]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rushing Dance', 'dano', 'Avanzas girando violentamente mientras blandes tus cadenas para infligir daño masivo a todos los enemigos presentes en un área de 5x5 casillas. Fórmula: (DEX + AGI + STR + 1d12).', 'DEX + AGI + STR + 1D12', 'lista', '{}', '[["Categoría","Activa"]]'),
('Chain Bloody Punishment', 'dano', 'Lanza múltiples hojas de cadena que atan a los enemigos dentro del alcance para atraerlos, luego golpea con un fuerte golpe de corte. Tiene una distancia máxima de 4 casillas. (STR+D12)*ASPD', '(STR + 1D12) * ASPD', 'lista', '{}', '[["Categoría","Activa"]]'),
('Extra Coin', 'dano', 'Permite activar monedas Flip Coin especiales que rebotan los disparos tras haber impactado contra un objetivo, requiriendo el doble del costo de una FC convencional. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Coin Fling', 'dano', 'Lanzas 5 monedas en ráfaga como disparos (daño = DEX por moneda); conectar un segundo impacto aplica [Bancarrota], robando dinero de forma pasiva según el daño que sufra la víctima.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rich''s Coin', 'dano', 'Genera monedas Flip Coin especiales que garantizan que el proyectil rebotado siempre impacte en el objetivo seleccionado, costando el doble de una [Extra Coin].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Viper Snare', 'dano', 'Lanzas tu cadena a una distancia máxima de 4 casillas para atrapar a un objetivo; al capturarlo, la cadena se satura de sangre y estalla. Fórmula: DEX+CHR+SAB+1D12', 'DEX + CHR + SAB + 1D12', 'lista', '{}', '[["Categoría","Activa"]]'),
('Crimson Breaker', 'debuff', 'Consumes como mínimo 1 carga de sangre para disparar un proyectil comprimido que destruye y cancela de forma directa canalizaciones, casteos o sellos mágicos enemigos (no causa daño).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blood, Chain and Bullets', 'debuff', 'Proyectas la Pistola Cadena aplicando [Stun] (80% prob.) para luego cercenar al rival e ignorar barreras con un disparo penetrante que te otorga 10 cargas de sangre, drena un 40% de la energía enemiga, aplica [Incurable X] por 3 rondas (+1 ronda por cada 250 de CHR+SAB) y disipa de forma permanente escudos, AC, reducciones y buffs. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Bloody Wrath', 'buff', 'Consumes toda la sangre disponible para entrar en [Bloodthirsty Berserker]: pierdes defensas, reducciones, buffs y la capacidad de defenderte a cambio de ganar un bono de +3 en tiradas de dado (máx. +6, +1 extra por cada 180 en stats base), +250% de daño, +35% de índice crítico, multiplicador crítico x3, daño que ignora barreras/escudos, inmunidad total a debuffs, +200% de velocidad de movimiento/disparo y uso exclusivo de habilidades de la rama. Permanece activo hasta caer K.O. [CRÍTICO INVERSO - 1 NATURAL E INALTERABLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'crimson' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('gunslinger', 'Maestría en armas de fuego', 'Maestría en armas de fuego', null::text, 'Tienes la capacidad de dominar cualquier tipo de arma de fuego, otorgando un bono del 0.5% de daño adicional por nivel.'),
('gunslinger', 'Maestría en ambas manos', 'Maestría en ambas manos', null::text, 'Eres ambidiestro, lo que te permite manejar armas con ambas manos con total soltura y otorga un incremento del 0.5% de daño por nivel.'),
('hitman', 'Ingenio', 'Ingenio', null::text, 'El mercenario cuenta con un cinturón de 10 slots para equipar, adaptar y utilizar cualquier objeto o herramienta como gadget en combate.'),
('sky-pirate', 'Sky Pirate', 'Sky Pirate', null::text, 'Permite colocar un sello mágico a tus armas de fuego para ejecutar tus habilidades; este sello te obedece de forma exclusiva.'),
('bandido', 'Piloto', 'Piloto', null::text, 'Posee conocimientos avanzados para operar y conducir diversos medios de transporte marítimos, aéreos y terrestres.'),
('bandido', 'Bandido Todo Terreno', 'Bandido Todo Terreno', null::text, 'Reduce a la mitad los penalizadores al combatir en diferentes terrenos; su experiencia en combate y adaptabilidad le permiten anular algunos por completo.'),
('bandido', 'Ladrón Famoso', 'Ladrón Famoso', null::text, 'Otorga respeto de compañeros del gremio delictivo y un bono de +2 en dados de CHR para obtener información; sin embargo, aplica un penalizador de -2 de CHR ante autoridades de la ley.'),
('bandido', 'Maestría en Sable Pistola', 'Maestría en Sable Pistola', null::text, 'Otorga dominio técnico y un incremento del 0.5% al daño ejercido con el Sable Pistola, actualizándose según el nivel de clase del Bandido.'),
('marine', 'Honor del Cielo', 'Honor del Cielo', null::text, 'Recibe un 20% menos de daño mágico proveniente de enemigos corruptos, oscuros, malvados o que tengan estados alterados negativos activos. Permite evadir con un 15% ciertos ataques mágicos mientras se vuela y reduce un 10% el daño físico recibido en este estado.'),
('marine', 'Redención Criminal', 'Redención Criminal', null::text, 'Gana un 20% de resistencia a debuffs y efectos de estado que afecten a las estadísticas de defensa cuando el usuario se encuentra por debajo del 50% de su salud máxima.'),
('marine', 'Comandante Naval', 'Comandante Naval', null::text, 'Al infligir daño, altera el terreno en un área de 3x3 dejando un campo de energía que reduce en un 10% el daño recibido por los aliados en la zona durante 3 rondas. Otorga además conocimientos sobre navegación marítima.'),
('marine', 'Corazón de Acero', 'Corazón de Acero', null::text, 'El Marine recibe un bono de regeneración de salud de 5% de su HP cada vez que inflige daño. Este bono de regeneración se duplica al 10% si la habilidad utilizada afecta a más de un objetivo a la vez.'),
('mafia', 'Dominio en Armas Blancas', 'Dominio en Armas Blancas', null::text, 'Confiere el conocimiento para emplear armas blancas sin sufrir penalizaciones por falta de uso, aunque prescinde de la bonificación de daño por nivel de las mismas.'),
('mafia', 'Maestría en Mosquete', 'Maestría en Mosquete', null::text, 'Otorga maestría técnica y precisión avanzada en el manejo de mosquetes.'),
('mafia', 'Maestría en Bombas/Granada', 'Maestría en Bombas/Granada', null::text, 'Otorga maestría técnica, alcance y manipulación experta en el uso de bombas y granadas.'),
('mafia', 'Mafioso', 'Mafioso', null::text, 'Al pertenecer a la Mafia, tu alineación se fija en nivel [Amarillo] impidiendo que baje a Verde/Blanco. Te vuelve una figura temida por ciertos grupos, pudiendo utilizar dicha reputación a tu favor.'),
('gangster', 'Dentro de la Mafia', 'Dentro de la Mafia', null::text, 'Todos los aliados de la party o miembros de la mafia cercanos al Gangster reciben un incremento del 10% tanto en su daño infligido como en sus resistencias defensivas en combate.'),
('gangster', 'Dominio de Armas Pesadas', 'Dominio de Armas Pesadas', null::text, 'Confiere la capacidad de operar y maniobrar armas de fuego de gran calibre con una precisión drásticamente incrementada y libre de penalizadores.'),
('gangster', 'Disparo Letal', 'Disparo Letal', null::text, 'Aumenta en un 20% la probabilidad de asestar impactos críticos con armas de fuego. Los críticos con estas armas poseen un 50% de probabilidad de infligir el estado [Hemorragia] por 2 rondas.'),
('ballesta', 'Maestría en explosivos', 'Maestría en explosivos', null::text, 'Tienes la capacidad de utilizar cualquier tipo de explosivo, otorgando un incremento del 0.5% de daño por nivel.'),
('ballesta', 'Maestría en armas pesadas', 'Maestría en armas pesadas', null::text, 'Tienes la capacidad de utilizar todos los tipos de armas pesadas, otorgando un incremento del 0.5% de daño por nivel.'),
('ballesta', 'Manejo total de armas de fuego', 'Manejo total de armas de fuego', null::text, 'Conoces y sabes cómo utilizar con soltura cualquier arma de fuego existente.'),
('ballesta', 'Ballesta élite', 'Ballesta élite', null::text, 'Disminuye en un 25% el daño sufrido por habilidades físicas, aumentando dicha reducción en un 5% adicional por cada 10 niveles.'),
('rebellion', 'Baúl de la élite', 'Baúl de la élite', null::text, 'Posees una carreta de transporte completamente indestructible diseñada para almacenar de forma exclusiva las armas pesadas pertenecientes a tu clase.'),
('rebellion', 'Élite Pesado', 'Élite Pesado', null::text, 'Te permite realizar un cambio de arma pesada de manera sumamente rápida en pleno combate, reduciendo o eliminando las restricciones de maniobra.'),
('rebellion', 'Dexter Spark', 'Dexter Spark', '700 de DEX', 'Se desbloquea con 700 de DEX. Al golpear con un ataque de [Dex], hay un 10% de aumentar la [Dex] en 200 durante 1d5 turnos propios.'),
('heavy-rebellion', 'Beneficios del Salvador', 'Beneficios del Salvador', null::text, 'Al salvar un lugar o a sus habitantes con tus habilidades, recibes un bono de +2 en CHR ante ellos, ganando su absoluta confianza y respaldo en la mayoría de los escenarios.'),
('heavy-rebellion', 'Pistolas Económicas', 'Pistolas Económicas', null::text, 'Otorga conocimiento técnico para operar cualquier arma de fuego y concede un descuento especial permanente en tiendas y herrerías como reconocimiento a tus hazañas.'),
('heavy-rebellion', 'Fuerza Acerada', 'Fuerza Acerada', '700 de STR', 'Se desbloquea con 700 de STR. Permite comenzar el combate con [POSTURA ERGIDA] o de activar la habilidad [FLIP COIN]. Además, ignora cualquier lentitud por cargar armas pesadas debido a tu constitución física.'),
('crimson', 'Arsenal Sangriento', 'Arsenal Sangriento', null::text, 'Sacrificas el 5% de tus puntos de HP o SP para bañar tus armas en sangre y otorgarles atributos especiales (Mágica, AntiMágica o Explosiva). Al combinarse con [Rojo Confraterno], los atributos se expanden a: Perforante, Erradicante, Elemental, Contundente, Desgarrante, Necrótico y Radiante.'),
('crimson', 'Maestría de Pistola Cadena', 'Maestría de Pistola Cadena', null::text, 'Otorga maestría técnica en el manejo de la Pistola Cadena, armas de fuego y cadenas. No otorga bono directo de daño por nivel, pero concede un incremento de +1 en la tirada de dados de acción (+1 adicional por cada 100 puntos de CHR base, máx. +4).'),
('crimson', 'Pistola Cadena', 'Pistola Cadena', null::text, 'Permite fusionar cualquier arma de fuego de tipo pistola con una cadena para confeccionar la Pistola Cadena, incorporando un filo tipo espada capaz de asestar cortes y aplicar de forma directa el estado alterado [Sangrado].'),
('crimson', 'Mentalidad Carmesí', 'Mentalidad Carmesí', null::text, 'La fijación con la destrucción fortalece la mente del usuario, haciendo que reciba un 20% menos de daño proveniente de fuentes espirituales o psíquicas; sin embargo, si no posee suficiente voluntad, su daño contra dichas entidades se reduce en un 30%.'),
('crimson', 'Precio Justo', 'Precio Justo', null::text, 'Al derrotar a un enemigo, cobras automáticamente la recompensa de dinero estipulada por su cabeza (si se desconoce el monto exacto, se determina mediante una tirada de suerte).'),
('crimson', 'Elemento Sangre', 'Elemento Sangre', null::text, 'Desbloquea el elemento sangre, otorgando un porcentaje base de [Robo de Vitalidad] (5% base + 1% extra por cada 500 puntos de DEX total) y la capacidad de manipular la sangre para acumular cargas utilizables en tus habilidades.'),
('crimson', 'Swif Assassin', 'Swif Assassin', '700 de AGI', 'Se desbloquea con 700 de AGI. El Crimson ha desarrollado un sentido de la velocidad único que evita que lo tomen por sorpresa, e incluso, tiene la capacidad de cancelar efectos de preparaciones en sus objetivos.')
) as d (slug, nombre, suelto, requisito, efecto)
join public.origenes o on o.slug = d.slug and o.tipo = 'clase'
where not exists (select 1 from public.fits f
where f.origen_id = o.id and lower(f.nombre) in (lower(d.suelto), lower(d.nombre)))
on conflict (nombre) do nothing;

-- En la Crónica salen las clases nuevas, no cada habilidad
delete from public.cambios where tabla in ('habilidades', 'fits') and cuando = now();
-- Lo que ha quedado
select o.nivel, o.nombre as clase, m.nombre as sale_de,
(select count(*) from public.habilidades h where h.origen_id = o.id) as habilidades,
(select count(*) from public.fits f where f.origen_id = o.id) as fits
from public.origenes o left join public.origenes m on m.id = o.padre_id
where o.slug in ('gunslinger', 'hitman', 'sky-pirate', 'bandido', 'corsario', 'fatal-phantomp', 'marine', 'almirante', 'mafia', 'gangster', 'mafia-boss', 'ballesta', 'rebellion', 'heavy-rebellion', 'warlord', 'crimson', 'black-massacre', 'agente-internacional', 'international-spy')
order by o.nivel, o.nombre;
