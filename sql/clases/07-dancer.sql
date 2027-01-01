-- Dancer y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('singer-dancer', 'clase', 'Singer (Dancer)', 30, 1, false, false),
('gypsy', 'clase', 'Gypsy', 60, 1, false, false),
('wanderer', 'clase', 'Wanderer', 100, 1, false, false),
('trouvere', 'clase', 'Trouvere', 150, 1, false, false),
('idol-dancer', 'clase', 'Idol (Dancer)', 60, 2, false, false),
('primadona', 'clase', 'Primadona', 100, 1, false, false),
('magic-girl', 'clase', 'Magic Girl', 150, 1, false, false),
('blade-dancer', 'clase', 'Blade Dancer', 30, 2, false, false),
('lady-mister-blade', 'clase', 'Lady / Mister Blade', 60, 1, false, false),
('elite-dancer', 'clase', 'Elite Dancer', 100, 1, false, false),
('queen-king', 'clase', 'Queen / King', 150, 1, false, false),
('shadow-dancer', 'clase', 'Shadow Dancer', 60, 2, false, false),
('dusk-dancer', 'clase', 'Dusk Dancer', 100, 1, false, false),
('phantom-dancer', 'clase', 'Phantom Dancer', 150, 1, false, false)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('dancer', null::text, null::text, 0, '{"porNivel":{"HP":12,"SP":13}}', null::text),
('singer-dancer', 'dancer', null::text, 1, '{"porNivel":{"HP":190,"SP":210},"bonos":{"DEX":50,"INT":80,"CNS":40,"CHR":50,"LCK":10,"SAB":20,"HP":1800,"SP":1500}}', null::text),
('gypsy', 'singer-dancer', null::text, 1, '{}', null::text),
('wanderer', 'gypsy', null::text, 1, '{}', null::text),
('trouvere', 'wanderer', null::text, 1, '{}', null::text),
('idol-dancer', 'singer-dancer', null::text, 2, '{}', null::text),
('primadona', 'idol-dancer', null::text, 1, '{}', null::text),
('magic-girl', 'primadona', null::text, 1, '{}', null::text),
('blade-dancer', 'dancer', null::text, 2, '{"porNivel":{"HP":220,"SP":150},"bonos":{"STR":90,"AGI":80,"DEX":50,"INT":20,"CNS":50,"CHR":30,"LCK":10,"HP":2000,"SP":1300}}', null::text),
('lady-mister-blade', 'blade-dancer', null::text, 1, '{}', null::text),
('elite-dancer', 'lady-mister-blade', null::text, 1, '{}', null::text),
('queen-king', 'elite-dancer', null::text, 1, '{}', null::text),
('shadow-dancer', 'blade-dancer', null::text, 2, '{}', null::text),
('dusk-dancer', 'shadow-dancer', null::text, 1, '{}', null::text),
('phantom-dancer', 'dusk-dancer', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Dancer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Lecciones de Baile', 'pasiva', 'Aumenta [AGI] y la cantidad de bailes a aprender. (0.5 puntos por nivel) Las canciones requieren de una canción o melodía en específico. Cambiar de danza termina este efecto.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Furor del bailarín', 'pasiva', 'Los efectos de las danzas duran mientras el bailarín ejecute la misma, al terminar, los efectos también lo harán.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fan Slap', 'dano', 'Lanzas un golpe fuerte con tu abanico que retrocede una casilla.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Danza de las Flores', 'buff', 'Conjura un aura de flores que pueden proteger de golpes físico, así como, dificultar la visión. Resistencia de (int + agi + sab + 20% sp) Costo 20% de sp.', 'INT + AGI + SAB + SP * 20%', 'lista', '{}', '[["Categoría","Activa"]]'),
('Danza Energizante', 'buff', 'Danza mágica que aumenta el SP y energía de los aliados. 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Danza de Guerra', 'buff', 'Danza que aumenta el [STR] de los aliados. [INT + Agi 1d3]', 'INT + AGI + 1D3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Danza Arcana', 'buff', 'Danza que aumenta la [INT] de los aliados [INT + Dex 1d3]', 'INT + DEX + 1D3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Danza de Día', 'buff', 'Reduce el daño recibido físico en los aliados. [INT + CONST 1d6] > Al Evolucionar se reduce en 10% + FORMULA', 'INT + CNS + 1D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Danza Nocturna', 'buff', 'Reduce el daño de mágico físicos en los aliados. [INT + SAB + 1d6] > Al Evolucionar se reduce en 20% + FORMULA', 'INT + SAB + 1D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Charm', 'debuff', 'Encanta a un objetivo y lo enamora por un par de turnos hasta que recibe daño durante el encanto el objetivo no puede atacar a la dancer y recibe 20% más de daño. Se utiliza el valor de CHR del Dancer, dependiendo de la diferencia del CHR entre jugadores o de ciertos extra, se puede obtener un bono, reducción, éxito rotundo u fallo rotundo de la habilidad. Depende, además, de los gustos del objetivo en la mayoría de los casos. [15+] (SOFT DEFENSE)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Danza Agresiva', 'dano', 'Realizas una danza corta en sucesión utilizando patadas o movimientos rápidos de los brazos. [STR + 2D6 + AGI]', 'STR + 2D6 + AGI', 'lista', '{}', '[["Categoría","Activa"]]'),
('Danza de Gravedad', 'debuff', 'Conjura una danza que acumula gravedad a su alrededor sometiendo a todo lo que este en un área de 2x2 alrededor del usuario, si el objetivo tiene constitución menor a la int del usuario este es insta-ko (Natural ambos), si resiste el impacto los afectados recibirán los estados: Anclado, Debilidad y Gravedad. [20 NATURAL]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'dancer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Singer (Dancer)
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Músicalidad Mejorada', 'pasiva', 'Potencia las fórmulas anteriores de: Canción de Defensa, Son de Guerra, Sonata de Magorium, Canción de Curación y Silbido de Hienas. Encore aumenta a +1 ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Adaptación a las circunstancias', 'pasiva', 'Permite que al termina una canción, resquicios sonoros de la misma se mantegan en el campo de batalla por 2 rondas más. [No se pueden stackear más de dos canciones a la vez usando esta pasiva]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lullaby', 'debuff', 'Canción de cuna en área que duerme o deja somnoliento a los enemigos afectados. [+13]. Puede ser Single Target de ser cantando.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Musical Strike', 'debuff', 'Gran impacto de sonido que puede provocar [Stun] a un oponente con 25%. [INT*2 + CHR] Esta habilidad no se puede usar en área.', 'INT * 2 + CHR', 'lista', '{}', '[["Categoría","Activa"]]'),
('Precius Voice', 'buff', 'Mediante un canto hermoso, emites un estado beneficioso a tu equipo de forma aleatoria (Haste, Revitalia, Carga, Guardia, Hide y Emoción). CD: 2 Rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Slow Grace', 'buff', 'Emites un canto triste y nostálgico que reduce la potencia de los ataques recibidos en una zona de 5x5 en un 30% y el ASPD en -2.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lucky Bluff', 'buff', 'Aumenta la probabilidad de realizar un daño crítico en un 25%, además, aumenta el daño de estas habilidades en un 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Uva de Lilith', 'buff', 'Esta canción aumenta en un 25% el HP del equipo de la Singer, además de aumentar en +100 el valor de daño/utilidad más fuerte de sus compañeros (+50 cada 150 de INT). Esta canción solo se puede usar una vez en combate.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hip Shaker', 'debuff', 'Mediante esta movediza sinfonía todos los ataques enemigos gastan mayor energía, aplicando [Cansado] a los enemigos que gasten más de la cuenta. La Singer pierde un 15% de su SP cada ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Whirlwhind', 'debuff', 'Giras grácilmente tu abánico con fuerza mediante un pestañeo carismatico, creando un torbellino que aplica [Confuse] sobre el objetivo con 60%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gracia de Hera', 'dano', 'Emites un canto precioso que envuelve de una energía de sonora que anula un hit. No bloquea de habilidades espírituales. Además, recibir un impacto de una habilidad de sonido anula los velos. C. de Velos: 10. (+1 cada 200 de INT O CHR). CD: 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Alma Eurea', 'buff', 'Realizas una danza musicalizada con tu voz, permitiendo anular habilidades de tipo espiritual y necrótico. Además, se puede aplicar sobre aliados mediante una marca en sus cuerpos al cantar la habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Crítico Propio', 'utilidad', 'Se crea con una danza única + canción.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'singer-dancer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Gypsy
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Sonata de Libertad', 'pasiva', 'Ignora la penalidad de movimiento de la Gypsy al momento de realizar alguna canción o baile.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Artista Completo', 'pasiva', 'Permite crear nuevas danzas y canciones que otorgaran diversos efectos en su duración. [2] (+1 cada 200 en INT/DEX - 100 en CHR NAT).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ronda de Aplausos', 'pasiva', 'Al terminar una danza, se escuchan aplausos que incrementan una barra del Gypsy (GM mide eficiencia). Cada 10% aplica un efecto a canciones/bailes por 2 rondas (salvo 50% y 100%): 10% (+20% efectividad); 20% (+10% stats Gypsy); 30% (+rango); 40% (reducción 30% daño físico/mágico/espiritual); 50% (regen 20% HP/SP); 60% (armadura 30% HP Gypsy); 70% (dado extra de Heartbeat Furor); 80% (Rompebrazo/Rompeespíritu/AntiNatura/Antimagia); 90% (efecto Penetrante/Inquitable); 100% (Acción crítica).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Danza Equipada', 'pasiva', 'Al realizar una danza con un arma / artilugio extra, dependiendo de la barra de [Ronda de Aplausos], se le brinda un efecto propio a la misma, pudiendo ser mejora de daño u algo más.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('¿Magia?', 'pasiva', 'Otorga conocimientos sobre la magia y su uso sencillo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Canto de Sirena', 'debuff', 'Realizas una hermosa entonación similar al de los aclamadas sirenas, para cancelar durante 2 rondas los casteos de los enemigos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sheltering Bliss', 'buff', 'Se crea una zona de 5x5 en la cual nadie puede entrar o salir, pero que no bloquea habilidades de daño. Si se realiza en conjunto con un [CLOWN] los efectos mejoran y se dan nuevos. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Zona de Hermode', 'debuff', 'Creas una zona delimitada de música que cancela los cambios de estadística positivos de enemigos y aliados. Solo ignora los dados por el estado [Berserker]. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Back Walkover', 'buff', 'Mediante una danza ágil y enigmática, te permite liberarte o reducir el daño recibido de ciertas habilidades y posicionarte al rededor del escenario.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Heartbeat Furor', 'buff', 'Ejecutas una danza que aumenta tu ritmo cardíaco, otorgandote un turno extra de acción (ataque o defensa) durante 3 rondas. Si se usa con [15+], se lo otorgas a tu equipo durante 1 rondas. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Strip n'' Move', 'debuff', 'Mediante un [SD] eres capaz de desprender una parte del equipamiento de tus rivales durante 2 rondas, impidiendo su equipamiento y siendo capaz de recogerlo. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Santitem Dance', 'cura', 'Realiza una danza hermosa que cura el HP y SP de los aliados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Pureza Sínfonica', 'cura', 'Emites un cantar puro y libre, que elimina estados alterados negativos y contadores.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Scream or Wink', 'debuff', 'Puedes emitir un grito tan agudo que deja con [Sordera] al oponente y reduce en -3 sus dados ante ataques mágicos o de distancia. Si das un guiño mediante [SD] (+1 por CHR, +1 cada 200 CHR NAT/MAX +3), reduce en -3 sus dados ante ataques físicos o melee. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Precious One', 'dano', 'Emites una danza coqueta hacia un único objetivo, para hacer que su próximo daño/cura sea crítico. Si se decide continuar con esta danza, se pierde un 30% de SP por ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fan Dance', 'dano', 'Realizas una danza ágil con la ayuda de tu abanico, pudiendo usarlo para hacer mover a los enemigos en 3 casillas en cualquier dirección [SD], o realizar un golpe de elemento viento.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Whipe Lessons', 'dano', 'Un agitado baile que hace sonar el campo de batalla con los látigos que ejecuta a los enemigos al rededor en una zona de 5x5.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Simply Gleeming', 'debuff', 'Generas un aura a tu alrededor, en el cual, si un objetivo es presa de tus encantos, eres capaz de hacer que este reciba tu daño o darle ciertas ordenes en batalla/fuera de batalla mediante un dado de control.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ego Trip', 'buff', 'Incrementa tus siguentes tiradas de [CHR] o incrementa en un [30%] tu estadística de [CHR]. Consume la acción completa.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Come Hither', 'debuff', 'Al estar en un rango de 5 casillas de un objetivo, puedes intentar utilizar su látigo para apresar a un objetivo y reducirlo mediante una tirada de reacción. Si el objetivo esta con efectos de [CHR] se dejará atrapar. Si hay un enemigo escondido, se revelerá y no podrá esconderse por 4 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Frighterin Taunt', 'debuff', 'Realizas un dado de [CHR] sobre un objetivo; al ganarlo, este recibe [Fear] durante 2 rondas. Cada ataque realizado al afectado aumenta una ronda más su estado (máximo 5 rondas).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Out my Love', 'debuff', 'Mediante una danza aplicar un debuffo a los enemigos mediante un dado de [CHR] (Reducción de defensas, Paralizado, Stun, Congelado, Burn, Sleep, Berserker o Charm). A los enemigos bajo tus encantos se les aumenta la duración y dureza de los estados alterados.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('As One', 'buff', 'Te sincronizas a la perfección junto a un miembro de tu party (solo se cambia si cae K.O), con el cuál al entender su ritmo, puedes mejorar los efectos y potencia de sus habilidades mediante tus bailes y viceversa. [18+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tarot of Fate', 'utilidad', 'Baraja una carta del tarot aleatoria con efectos por 5 rondas: 1 The Fool (Drenaje SP enemigo al actuar/recibir golpes); 2The Magician (+25% daño mágico equipo); 3 The High Priestess (Anula/previene buffs enemigos); 4 The Chariot (RompeArma a aliado); 5 The Strenght (+25% daño físico equipo); 6 The Lovers (Charm a objetivo con ventaja +2); 7 Wheel of Fortune (Activa 2 cartas); 8 The Hanged Man (Silencio/Stone/Stop/Frozen/Paralizado); 9 The Temperance (Desconcertado vía SD con ventaja +2 por 2 rondas); 10 The Devil (-10% HP enemigo incurable); 11 The Death (Veneno VIII/Maldición/Doom); 12 The Tower (+30% ambas defensas); 13 The Star (Anula/previene debuffs aliados); 14 The Sun (-30% ATK/MATK/defensas enemigos).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'gypsy' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Idol (Dancer)
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Furor', 'pasiva', 'El Idol cuenta con una barra de [Furor] que se incrementa en cada ronda entre un 5% al 10% según sus acciones (Las cuales quedan a discreción del GM), estos números tambien pueden ser reducidos si se considera una acción fallida/negativa. Cada 20% de esta barra, brinda un efecto extra/mejorado a la canción a usar, haciendo que la barra se gaste (No se gasta con [Interpretación], al llegar al 100%, te brinda un dado crítico o una mejora importante a una habilidad/acción a usar.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Diva Flight', 'pasiva', 'Puedes volar por medio del poder del espectáculo. Con este poder, eres capaz de crear objetos para volar o plataformas mágicas que te sostengan en el aire a costo de SP.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Influencer', 'pasiva', 'Eres capaz de influir en tu audiencia lo que puede otorgarle bonos a cualquier de tus estadísticas según la cantidad de fans que poseas. Estos bonos se pueden volver negativos dependiendo de tu relación con ellos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('On Live', 'pasiva', 'Al realizar una presentación en vivo, la energía de tus fans, hace que tus habilidades obtengan nuevos y diversos efectos. A su vez, incrementa tu [CHR] en +5 por cada fan presente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Interpretacion', 'pasiva', 'Te otorga [VdM] y bonos de [DEX] según tu nivel de [Furor]. Además, evoluciona los FITs de [Canto/Baile]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Flash Move', 'utilidad', 'Mediante la energía de interpretación, se crean clones de 2 (+1 cada Rango de Fiel Fan) de tus fans más fieles. Los cuales intercederán por ti y permite intercambiar posiciones con ellos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sweet Love Song', 'buff', 'Interpreta una canción que otorga una curación a todos sus aliados ademas de curar un de sus estados negativos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Improvisación', 'utilidad', 'Esta habilidad le permite al Idol realizar interpretaciones incluso si una de sus previas interpretaciones fue interrumpida o les falta algún recurso. Permite la invensión de bailes y canciones. Funciona como dispell a lo que quiera interrumpir tu presentación/interpretación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Idol Hit', 'dano', 'Lanzas una bola de energía con tus látigos/abanicos. El daño y elemento de la bola de energía depende del mayor bono recibido por tus pasivas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Twerking', 'buff', 'Esta habilidad reduce la barra de [Furor] en un 20%, a cambio de potenciar en un 50% la siguiente habilidad que uses.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Destreza de Idol', 'buff', 'Esta habilidad otorga [HIT/Presición] a todos los aliados. Requiere de un instrumento de viento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('¡Cree en mí!', 'buff', 'El Idol usa su energía para brindar [STR/ATTACK-INT/M.ATK] a sus aliados a coste de SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Control de Masas', 'utilidad', 'Controlas a tu fandom para cambiar el efecto de algunas de tus habilidades, así como manipular la energía de interpretación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fanservice', 'buff', 'Realizas una danza sensual que aumenta el SP/Energía máxima de tus aliados y les otorga un bono/efecto a sus 2 siguientes habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Follow Me', 'buff', 'Brindas el estado [Provoke] a los enemigos o brindas una orden a tus Fandom que cumplirán en batalla.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Idol Dress', 'utilidad', 'El Idol cuenta con un traje especial para cada presentación, este canta esta habilidad para invocarlo, brindandole efectos según la tématica del "concierto".', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Grito de Fanaticada', 'cura', 'Tus fans lanzan una barra de apoyo y aliento, que cura al Idol y retira algunos estados alterados/contadores.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Notice Me', 'buff', 'El Idol es capaz de usar el SP de su fanaticada para sus habilidades. CD: 5 RONDAS.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Holo-Live!', 'buff', 'El Idol activa un dispositivo que realiza un [En Vivo] de su situación actual, recibiendo mejoras con el pasar de la presentación. Si el dispositivo es roto o se deja de transmitir, los bonos se pierden.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('¿Es para mí?', 'utilidad', 'Mediante un [SD] eres capaz de robar un buffo/estado beneficioso a un aliado/enemigo mediante tu carisma.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Heart Explosion', 'debuff', 'Realizas un canto y baile que derrite el corazon de tus oponentes, aplicando daño y el estado [Sangrado Grave].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Heart Shot', 'dano', 'Juntas tus manos creando un corazón, que al usar la energía de interpretación, se libera un rayo en forma de corazón que hace daño a los enemigos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Slap by Me', 'dano', 'Lanzas una potente bofetada que aplica retroceso de 4 casilla y el estado [Knock Back].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Whip n'' Love', 'dano', 'Lanzas rápido latigazos con el fin de atar o atacar a los enemigos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'idol-dancer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Blade Dancer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Adaptación para el combate', 'pasiva', 'Resquicios del hermoso baile del dancer quedan grabados en los ojos de sus aliados durante una ronda extra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Movilidad Mejorada', 'pasiva', 'Potencia las fórmulas anteriores (Menos Charm y Danza Agresiva). (se añade 2d6 a las formulas) (aumenta en 15 pies la movilidad).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Danza Encadenada', 'pasiva', 'Permite continuar una danza a modo de combo. Cascade > Reverse Cascade [15+], Fountain > Blade Shower [15+], Windmill > Rising Windmill [15+].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Danza Evasiva', 'buff', 'El Blade Dancer se concentra en intentar no recibir el daño completo de una habilidad física. Durante la duracion de la habilidad puede tirar con ventaja sobre defensa a ataques fisicos recibidos. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chirrido', 'debuff', 'El Blade Dancer golpea el arma con su cuerpo o entre ellos para emitir un chirrido molesto reduce las defensas de los oponentes en un 10% durante 2 rondas. [Soft Defense]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cascade', 'dano', 'El Blade dancer utiliza su arma para liberar un ataque cortante descente al enemigo. (INT + 3D6)', 'INT + 3D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Fountain', 'dano', 'El Blade dancer lanza su arma para golpear al enemigo, de forma continua se lanza sobre este para golpearlo y recuperar su arma. (STR + AGI)', 'STR + AGI', 'lista', '{}', '[["Categoría","Activa"]]'),
('Windmill', 'dano', 'El Blade dancer realiza un giro desenfundando su arma que al atacar a un objetivo este recibe daño y el estado [Sangrado] (STR + 2D6)', 'STR + 2D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Reverse Cascade', 'dano', 'El Blade dancer utiliza su arma para liberar un ataque ascendente al enemigo. (STR + 3D6)', 'STR + 3D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Blade Shower', 'dano', 'El Blade dancer comienza una danza con su arma mientras se mueve para dañar y cortar a su oponente (1x1 alrededor del blade dancer resiciben STR + AGI + INT + 1D6).', 'STR + AGI + INT + 1D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Rising Windmill', 'dano', 'El Blade dancer termina su giro liberando un torbellino de viento hacia un objetivo junto su arma para dañarlo y provocar un levantamiento. (Hard Defense) (STR + 3D6)', 'STR + 3D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Standar Step', 'dano', 'El Blade Dancer escoge como quiere empezar su danza mediante diversos pasos activos durante 2 turnos (Pirueta: +2 a danzas ofensivas; Jete: +3D6 al daño de la skill; Entrechat: siguientes dos dados de defensa en +2; Emboite: aplica [Confuse] con 35% en tu siguiente ataque). Tras cada combo o ataque, el paso se cambia automáticamente sin requerir acción.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Saber Dance', 'dano', 'El bailarín utiliza su cuerpo y arma para realizar un único corte en un objetivo que hace mucho daño. Recuperas la mitad del daño producido. Aplica [Sangrado Grave] con 30%. (STR + AGI + 2D6)', 'STR + AGI + 2D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('En Avant', 'dano', 'Lanza sus armas al suelo en finta para atacar al oponente con su propio cuerpo. (STR) (+1 al próximo ataque y -2 a la defensa del afectado).', 'STR', 'lista', '{}', '[["Categoría","Activa"]]'),
('Shield Samba', 'dano', 'Realizas una danza donde reduces el daño de recibido de tu party a coste de bajar el tuyo [20%] durante 3 rondas. [15+] [CD 2 R.]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blade Dancing', 'dano', 'El usuario comienza una danza con sus armas que impactara siempre golpes criticos en un area de 2x2 cada turno. Las danzas no podran ser interrumpidas ni canceladas, sus efectos se acumularán aunque falle el ataque y no tendrán consumo de SP. (5T + 1 por cada 700 de agi + str) [20 NATURAL]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'blade-dancer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Lady / Mister Blade
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Filo Mortal', 'pasiva', 'Todos los ataques de armas que posean filo que realices, aplicaran [Sangrado II] como mínimo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Dinamic Dancer', 'pasiva', 'Reduce el dado de los combos a [10+]. Además, permite desbloquear combos de 3 danzas. Estos últimos piden [15+] para su ejecución.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Desenlace Majestuoso', 'pasiva', 'Confiere un efecto o agregado al daño tras ejecutar exitosamente un combo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Danza Encadenada Mejorada', 'pasiva', 'Se agregan nuevos combos: Bloomshower > Bloodshower; Tilana > Starfall Dance; Cascade > Windmill > Bloodshower; Casade > Fountain > Starfall Dance; Windmill > Fountain > Fountainfall.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Devilment', 'buff', 'Afila el arma que tienes, aumentando los daños en un 20%, además de la probabilidad de golpe crítico en otro 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Filo Corporal', 'buff', 'Entras en un estado, en el cuál, te mueves a tan rápida velocidad que, incluso sin portar arma, eres capaz de realizar cortes sobre los enemigos, con [Sangrado III] durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aligerar', 'buff', 'El LB se mentaliza, mejorando su [AGI] en un 25%, mejorando su VdM y ASPD.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ritmo Cardíaco', 'dano', 'El LB es se emociona, haciendo que su corazón bombe más rápido la sangre, obteniendo un segundo dado de ataque durante 3 rondas fijas. [Acción completa]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Llave Afilada', 'dano', 'El LB realiza agilmente un salta o barrida hacia un enemigo, para aplicarle una llave debido a su gran agilidad y fuerza, haciendo que sus armas choquen con el oponente, aplicando [Daño Perforante] cada turno de retención.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Afiladura', 'dano', 'El LB realiza un giro rápido cubriendose con el filo de sus armas. Esto se puede usar como ataque a gran velocidad, asimilando a un taladro o como defense contra algunos ataques.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Mortem Capriccio', 'dano', 'Lanzas un [SD] de (Charm) sobre un oponente, creando una zona de 1v1. Mantiene los efectos y funcionamiento de otras habilidades similares. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Giro Sprit', 'dano', 'El LB al estar a punto de ser atacado con proyectiles, es capaz de girar evadiendo el daño de ser posible o puede intentar redireccionar dichos proyectiles mediante el movimiento de su cuerpo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hurricane Blade', 'dano', 'Das un giro para potenciar el lanzamiento de tus armas, haciendo que estas cortes y dañen al objetivo, para posteriormente regresar hacia ti, realizando el daño una segunda vez.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fluorish', 'debuff', 'Permite al LB reducir en un 5% hasta un máximo del 30% la defensa física de los enemigos con la ejecución exitosa de cada danza, durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Saber Step', 'buff', 'Aumenta el daño físico del LB en un 15% a cambio de reducir su defensa mágica en un 15%. Esta es una danza.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ultidacia Move', 'dano', 'El LB se mueve a gran velocidad en una zona de 5x5 para atacar a los enemigos haciendoles un daño fijo con sus golpes/cortes, marcandolos, haciendo que su proxima habilidad tenga un +1 en su dado contra los marcados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bloomshower', 'dano', 'Grácilmente liberas tus armas que rápidamente giran cortando y dañando en una zona de 4x4 a tu al rededor. Tiene un 20% de aplicar [Confuse].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bloodshower', 'dano', 'Utilizas ambas armas ya en tus brazos para realizar un giro de cortes más potentes en una zona de 5x5 que empuja a los enemigos 3 casillas. A los enemigos con sangrado, les aplica [Sangrado Grave].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Tilana', 'debuff', 'Aplicas un rápido dash hacia un oponente para comenzar a golpearlo con tus piernas, con fuertes golpes que tiene un 20% de reducir la defensa física del enemigo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Starfall Dance', 'debuff', 'Giras utilizando tus manos como eje, moviendo tus armas a tus piernas, ejecutando una rápida ráfaga de cortes y golpes hacia un único objetivo que le aplica [Debilitado] durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fountainfall', 'dano', 'El LB lanza su arma hacia el objetivo haciendo que esta gire aún en contacto con el objetivo haciendo daño constante durante la habilidad, aplicando [Sangrado Grave] y [Herido de Gravedad]. Finalizando con un golpe certero que lo tumba en el suelo, recuperando sus armas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dance of the Saber', 'buff', 'Gastando un 30% de tu HP de forma [Incurable] durante 5 rondas, canalizas tu energía vital para potenciar tanto tu cuerpo como tus armas, realizando un movimiento hermoso y ágil que aplica [Charm] (deben superar un 15+) para obtener reacción, para liberar una sucesión rápida de cortes y golpes en cadena que dejan al objetivo en [Weak V], además de [Sangrado Grave], además de [Silenciado] durante 3 rondas. [20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'lady-mister-blade' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Shadow Dancer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Bailarin del Ocaso', 'pasiva', 'Es capaz de aplicar a sus danzas conocidas el elemento [Sombra] para agregar un bono, efecto o daño adicional. Requiere una tirada de preparación donde el SD especifica cuál de las 3 opciones desea agregar. No afecta a danzas de Shadow Dancer en adelante, solo a previas o aparte.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Descanso en las sombras', 'pasiva', 'Cuando el Shadow Dancer entra en una sombra para defenderse o recuperase, comienza a recuperar su energía (No HP) en un 10% por turno, perdiendo su capacidad de acción. Máximo 3 rondas consecutivas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sombra Latente', 'pasiva', 'Pese a esconderse en las sombras, el SD aún es targeteable en combate. Recibe 15% extra de daño si es impactado en este estado y las curas recibidas se reducen un 30%, pero agrega un 20% sobre el daño que recibe un enemigo si se encuentra en su sombra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Shadow Sneak', 'dano', 'Ataque con alto índice de prioridad donde utilizas una sombra para atacar a tu oponente con un daño fijo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Shadow Dance', 'dano', 'Realizas una danza donde utilizas tu cuerpo u arma como medio, imbuida del elemento [Sombra] para atacar al objetivo. El jugador debe especificar cómo ejecuta la danza.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Night Shade', 'dano', 'Ataque a distancia donde una sombra realiza un daño fijo equivalente al 15% del SP del Shadow Dancer sobre la energía del oponente. Aplica el estado [Inregenerable]. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bola Sombra', 'dano', 'Generas una esfera de [Sombra] que se lanza a un objetivo para hacer daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sombra de Malicia', 'debuff', 'Utilizas el poder de una [Sombra] para reducir una estadística del rival con un valor fijo. No se puede volver a aplicar sobre el mismo objetivo, y la usada ya no se podrá usar más para ningún fin.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Omnious Wind', 'dano', 'Utilizas el movimiento de tus abanicos para lanzar una ráfaga de viento más elemento sombra que hace daño a distancia y área. Tiene un 10% de incrementar tu [VdM] y daños en [20%] durante 5 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rabiar', 'debuff', 'Conjurando el poder de las sombras y una danza precisa sobre un enemigo, impide que este use su última habilidad o el efecto de la misma durante 3 rondas. [14+ Efecto || 16+ Habilidad] [Soft Defense]. CD: 3 rondas sobre el objetivo tras pasar el efecto.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spectral Thief', 'buff', 'Rápidamente entras en la sombra de tu oponente; tras 2 turnos, apareces enrollando tus brazos sobre tu objetivo, robando un buffo/estado que posea y volviendo a tu posición original.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shadow Force', 'dano', 'El usuario se esconde durante un número determinado de turnos (sin llegar a una ronda, cantado al usar la habilidad) para luego ejecutar un potente ataque de [Sombra]. Si recibe daño o un movimiento de apoyo, la potencia se reduce un 30%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Last Hex', 'dano', 'El usuario utiliza dos sombras como mínimo en combate para aplicar un daño fijo al HP del oponente.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rage Dance', 'buff', 'Estado que aumenta la potencia de los ataques del jugador o de un aliado en un 5% por cada ataque recibido (máximo 60%). Activable una vez por combate y se debe especificar el objetivo. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ruination', 'dano', 'Utilizas tus armas para lanzar una danza rápida, cambiando entre el escenario y las sombras, aplicando varios cortes y daño constante. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dagger of Shadow', 'dano', 'Imbuyes tu arma del elemento [Sombra], pudiendo extender el filo de tu arma al bailar, aplicando más daño y mayor distancia de ataque.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dark Performance', 'dano', 'Creas un clon del elemento sombra que te ayuda en tus acciones de danza y pelea. (+1 clon cada 250 de CNS/AGI - 100 CHR natural). Tienen 1/3 de tu HP total y realizan el 20% de tu daño normal.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Nocte of Desesperatio', 'dano', 'El Shadow Dancer comienza a bailar imbuendo su cuerpo y arma con las sombras, ocultándose en ellas durante un turno para llevar a sus objetivos (+1 cada 300 de INT/CNS/AGI) a una zona única. Al terminar la danza, ataca con las sombras según desee, infligiendo daño físico, daño fijo a la energía, el estado [Blind] y un 20% de probabilidad de aplicar [Fear].', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'shadow-dancer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Dusk Dancer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Tarde a Noche', 'pasiva', 'Si el Dusk Dancer enlaza con éxito 2 o más habilidades de danza durante 3 rondas consecutivas, entra en un estado especial, donde sus habilidades ganan un 20% más de efectividad y el uso de Sombras Resonantes no consume carga. Este efecto termina si interrumpe su danza o falla una habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ecos del Pasado', 'pasiva', 'Cuando el Dusk Dancer cae por debajo del 50% de su energía o HP, sus sombras comienzan a actuar con voluntad propia. Durante este estado, las Sombras Resonantes pueden actuar solas una vez por ronda, replicando una habilidad usada previamente con menor eficacia (50%). Este efecto dura mientras permanezca por debajo del umbral.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Delirio Nocturno', 'pasiva', 'Cada vez que usas una habilidad que implique movimiento o desplazamiento (ya sea de danza o sombra), generas una imagen ilusoria que permanece en tu posición anterior. Esta imagen tiene un 50% de probabilidad de recibir en tu lugar un ataque de un enemigo que no tenga contacto visual directo contigo. Solo puede haber una activa a la vez. Dura hasta el inicio de tu siguiente turno.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Tacto Vacío', 'pasiva', 'Cada vez que aplicas un debuff o efecto negativo con una habilidad de danza, el objetivo pierde 1d4 de su CHR y SAB por 2 rondas. Si la misma unidad ya tenía una sombra activa bajo sus pies (o una Sombras Resonante), el efecto se duplica. Este efecto puede convertir a unidades resistentes en más vulnerables a ilusiones y habilidades de control.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fragmentado', 'pasiva', 'Cuando un enemigo se encuentre en un rango de 3 casillas de ti, y tú realices una habilidad de danza con effecto visual (como sombras danzantes, ráfagas, clones), existe un 25% de probabilidad de que olvide su acción siguiente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Luz Fugaz', 'pasiva', 'Mientras estés en combate y haya al menos una Sombra Resonante en el campo, obtienes un bono de +2 a todas las tiradas contra enemigos que te estén observando directamente. Si el enemigo te pierde de vista (por ocultarte, moverte, usar un clon, etc.), este bono aumenta a +4. No se usa para críticos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lamento Nocturno', 'debuff', 'El Dusk Dancer realiza una danza circular, extendiendo líneas de sombras desde su cuerpo hacia los enemigos en un radio de 5x5 y queda marcado por [Sombra Resonante] bajo sus pies por 3 rondas. Si ya había una [SR] se crea una explosión oscura del 20% de la habilidad usada. Aplica [Lento] durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sombra Lejana', 'utilidad', 'El Dusk Dancer invoca una versión distorsionada de sí mismo desde una Sombra Resonante. Este clon se mueve hacia un objetivo y ejecuta una versión reflejada de su última danza usada. Los enemigos afectados se ven afectados con [Desconcertado] bajo un SD de 14+. Si el clon explota, aplica [Flash Oscuro].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Descenso', 'buff', 'Seleciona una zona de 5x5, la cual se recubre de oscuridad, reduciendo las defensas en -2 y su reacción durante 4 rondas. Además, el daño incrementa cada ronda de ataque efectivo sobre la zona.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Paz Oscura', 'utilidad', 'El Dusk Dancer detiene su danza y se funde con la sombra más cercana (sea ambiental o una Sombra Resonante), entrando en el estado [Hide] por un máximo de 2 rondas o hasta que ataque. Durante ese tiempo, no puede ser objetivo de habilidades que no tengan área total o detección mágica. Al salir de hide, aplica [Silencio] con un SD de [14+].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Paseo por las Sombras', 'utilidad', 'El DD es capaz de intercambiar posiciones con su [SR] dentro del campo de batalla.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Twilight Run', 'dano', 'El Dusk Dancer realiza una serie de pasos fugaces imposibles de seguir con la vista, cortando a múltiples enemigos a distancia media utilizando cortes de oscuridad. Si alguno de ellos está en contacto con una Sombra Resonante, recibe +20% daño adicional.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Abánico Negro', 'dano', 'Lanzas una estela de cuchillas sombrías en forma de abanico frente a ti (cono 3x4), que corta todo a su paso. Los enemigos dañados reciben [Sangrado Grave] y -15% en acertar habilidades. Se crea una sombra resonante al final del cono.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Vals Perpetuo', 'dano', 'El Dusk Dancer inicia una danza de 2 turnos. Si no es interrumpido, ejecuta un golpe final devastador que daña a todos los enemigos en un área 7x7. Este golpe se realiza desde el centro de todas las Sombras Resonantes activas, si están dentro del área. Si una Sombra Resonante está debajo de un enemigo al momento de estallar, este recibe [Silencio] por 2 rondas. Si la danza se interrumpe, el usuario puede optar por usar la energía restante para lanzar un ataque reducido (50%) en línea recta. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Daga Opuesta', 'dano', 'El Dusk Dancer lanza una daga danzada hacia atrás (o hacia su sombra anterior), y esta luego regresa cortando en línea recta hacia el objetivo. Si el enemigo es alcanzado por ambas trayectorias (ida y vuelta), uno de los golpes cuenta como crítico automáticamente. Se crea una línea oscura que sirve como conductor.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Noche Aprisionante', 'debuff', 'Mediante el conjuro de una danza macabra, se hace la noche en el escenario con el poder de la oscuridad y la sombra, negando efectos de visión y reduciendo reacción durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sombras Cortadas', 'dano', 'Permite moverse hasta 30 pies danzando. Durante el desplazamiento, cada 10 pies puedes realizar un ataque sombra que se ejecuta desde tu posición original o un clon oscuro si está activo. Si hay un clon oscuro, puede replicar el último golpe (20% de daño total). Puedes terminar la habilidad generando una Sombra Resonante en el punto final.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Lágrimas Negras', 'debuff', 'El usuario ejecuta una danza giratoria en un área de 2x2, cada giro infunde sufrimiento físico y emocional. Si un enemigo posee un estado negativo activo, este recibe +25% de daño. Al finalizar, los enemigos afectados deben tirar [Voluntad] o sufrir [Desesperación] (reducción de 1D6 al daño por 2 turnos).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lost Name', 'dano', 'El Dusk Dancer revela un fragmento de su danza maldita, proyectando daño en el alma de su enemigo, siendo este daño psíquico. Si el daño supera el 10% del HP del objetivo, este ve su daño bloqueado por una limitante.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Susurro Prohibido', 'debuff', 'El Dusk Dancer pronuncia una secuencia de palabras de la Lengua Muerta que no se debe oír. Aquellos que lo escuchan reciben penalizaciones. Se debe tirar contra [Voluntad]. Si fallan, pierden 2D6 en su próxima acción ofensiva o defensiva. Un enemigo afectado deja una sombra maldita en su lugar si es derrotado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lost Walk', 'buff', 'Durante 1 ronda, cada movimiento deja una ilusión detrás de ti. El primer ataque que reciba el Dusk Dancer falla automáticamente si la ilusión está entre el enemigo y tú.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ephimeral Shadow', 'utilidad', 'El Dusk Dancer entra en el estado de [Inmersión], ocultándose completamente al fundirse con una sombra. Mientras esté inmerso, no puede ser objetivo directo de habilidades o ataques, salvo área. Puede mantenerse hasta 2 rondas. Al salir, puede ejecutar una danza sin consumir acción. Crea una Sombra Resonante Permanente en el punto de salida.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dark Last Requiem', 'dano', 'Mediante una sucesión de pasos tétricos, el DD comienza a recitar la Lengua Muerta mientras danza en espiral creciente, emitiendo sílabas y movimientos que no deberían coexistir, haciendo que los enemigos no solo sean dañados, sino que también sean nombrados. Reciben daño de elemento oscuridad, psíquico y sombra. Al ser nombrados y dañados, se genera una sombra resonante, ignorando el máximo, además, estos enemigos son silenciados y se elimina su acción de batalla. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{elemental,oscuridad}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Lost Rebirth', 'dano', 'Solo activable si el DD se encuentra en Hide o en las sombras. Al ser dañado en estas situaciones, el DD hace explotar su cuerpo en sombra y oscuridad que hace daño y tiñe el escenario de oscuridad, haciendo que el enemigo sea incapaz de tarjetear al DD. Puede usar las manchas de la explosión para hacer TP. Además, se eliminan estados alterados negativos así como reducciones. [1 NATURAL E INALTERABLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'dusk-dancer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('dancer', 'Danza', 'Danza', null::text, 'Permite conocimientos básicos sobre la danza. Desbloquea el fit Performance.'),
('dancer', 'Performance', 'Performance', null::text, 'Cada que se utiliza una danza se entra en una canalización constante dura el turno en que se activa la danza, tras finalizar su turno la danza se vuelve una skill pasiva que drena sp por turno activo.'),
('dancer', 'Maestría en Abanico', 'Maestría en Abanico', null::text, 'Confiere el conocimiento del uso del Abánico y su 0.5%.'),
('singer-dancer', 'Lecciones de Música (Singer, Dancer)', 'Lecciones de Música', null::text, 'Confiere conocimientos de música que permiten habilidades de música y mejoran las danzas.'),
('singer-dancer', 'Dominio en Daga y Látigo', 'Dominio en Daga y Látigo', null::text, 'Permite usar estas armas sin penalidad pero sin otorgar el bono.'),
('gypsy', 'Atracción Despampanante', 'Atracción Despampanante', null::text, 'Eres increiblemente seductor/atraíble hacia cualquier persona del género que sea, aumentando de esta forma tus dados de [CHR] y de (Charm) en +2. Incluso para varias razas no humanoides.'),
('gypsy', 'Bailarín Nato', 'Bailarín Nato', null::text, 'Puedes cantar e interpretar cualquier paso o nota que decidas, solo desafinando por voluntad propia.'),
('gypsy', 'Acróbatico', 'Acróbatico', null::text, ''),
('gypsy', 'Tarotista', 'Tarotista', null::text, 'Permite el conocimiento y uso de las cartas del tarot.'),
('idol-dancer', 'Idol (Idol, Dancer)', 'Idol', null::text, 'Eres basante conocid@ por tus fans y algunas otras personas. Puedes usar este beneficioso de diferentes formas según te conozcan.'),
('idol-dancer', 'Corazón Mentiroso (Idol, Dancer)', 'Corazón Mentiroso', null::text, 'Tienes una fuerte mentalidad y corazón. Obtienes +1 en dados de ataques/estados mentales que recibas y +2 en mentiras que realices.'),
('blade-dancer', 'Maestría en Daga', 'Maestría en Daga', null::text, 'Se toma como si fuera desde nivel 1. 0.5 al daño con esta arma por nivel. Ademas permite la posibilidad de maniobras con el arma.'),
('blade-dancer', 'Maestría en Espada', 'Maestría en Espada', null::text, 'Se toma como si fuera desde nivel 1. 0.5 al daño con esta arma por nivel. Ademas permite la posibilidad de maniobras con el arma.'),
('blade-dancer', 'Danza Segmentada', 'Danza Segmentada', null::text, 'El Blade Dancer al utilizar las habilidades de danza, es capaz de frenar en seco en su danza una vez por ronda para atacar. Obtiene un dado extra que solo puede usar para atacar al estar danzando una habilidad. Si la habilidad falla, pierde el efecto del baile.'),
('blade-dancer', 'Filo Danzante', 'Filo Danzante', null::text, 'Mejora su agilidad (+0.2 por cada 1 de str) y flexibilidad.'),
('blade-dancer', 'Danza de Fuerza Media', 'Danza de Fuerza Media', null::text, 'Confiere mejores conocimientos sobre el baile. Ademas aumenta la potencia de las danzas (se añade 10% de la str a la formula de las skills de danza).'),
('lady-mister-blade', 'Acrobático', 'Acrobático', null::text, ''),
('lady-mister-blade', 'Dance of Blade', 'Dance of Blade', null::text, 'Te vuelves inmune al daño por caída, al igual que al estado [Knock Back], [Gravity] y [Enraizado].'),
('lady-mister-blade', 'Danza Mortífera', 'Danza Mortífera', null::text, 'Se añade un 30% del STR a la fórmula de las danzas del Lady Blade.'),
('shadow-dancer', 'Poder de las Sombras', 'Poder de las Sombras', null::text, 'Confiere el elemento [Sombra].'),
('dusk-dancer', 'Sombras Resonantes', 'Sombras Resonantes', null::text, 'Al ejecutar habilidades de danza con elemento sombra u oscuridad, el Dusk Dancer genera fragmentos llamados Sombras Resonantes. Estas pueden almacenarse (máx. 5) y luego gastarse para potenciar habilidades, aplicar efectos secundarios o alterar el entorno con manifestaciones sombrías.'),
('dusk-dancer', 'Estela del Crepúsculo', 'Estela del Crepúsculo', null::text, 'Al estar danzando, el Dusk Dancer deja tras de sí una sombra desplazada que puede imitar sus movimientos con 1 ronda de retraso. Esto le permite ejecutar ataques dobles, activar efectos de área desfasados o cubrirse retroactivamente. Se puede mantener solo una estela activa a la vez.'),
('dusk-dancer', 'Lengua Danzante', 'Lengua Danzante', null::text, 'El Dusk Dancer ha internalizado un idioma olvidado que solo puede expresarse a través del movimiento. Puede imbuir sus danzas con palabras de sombra que afectan directamente el alma del objetivo, permitiéndole aplicar efectos que atraviesan inmunidades convencionales o esquivan defensa mágica con tiradas especiales. Además, permite agregar un fragmento de Lengua Muerta a otra danza, potenciando la habilidad afectada.'),
('dusk-dancer', 'Crepúsculo Carmesí', 'Crepúsculo Carmesí', null::text, 'Cada vez que un enemigo es dañado por una habilidad del DD se le marca con un [Rastro del Alba], esto hace que los daños del DD aumenten en un 20% contra dicho objetivo. Esta marca dura 2 rondas y se puede reactivar si el objetivo es dañado mediante el aumento de [Sombra Resonante]. Además, si el objetivo preso de esta marca cae K.O, se le propaga al más cercano en un área de 3x3, aumentando el daño en un 10% cada traspaso.')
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
where o.slug in ('dancer', 'singer-dancer', 'gypsy', 'wanderer', 'trouvere', 'idol-dancer', 'primadona', 'magic-girl', 'blade-dancer', 'lady-mister-blade', 'elite-dancer', 'queen-king', 'shadow-dancer', 'dusk-dancer', 'phantom-dancer')
order by o.nivel, o.nombre;
