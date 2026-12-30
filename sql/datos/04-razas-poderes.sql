-- datos 04. Xelor, Yopuka, Ifrit, Dynara y los brazaletes. Del Excel de Katherine
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Ralentización', 'dano', null,
'Reduces la tirada de 1 objetivo en -2( 2 + 1 por cada 300 de SAB)(Daño la Sab '
'/ 2) (Elemento agua)',
'SAB / 2', false),
('Rueda Dentada', 'dano', null,
'Invoca una rueda dentada que infringe daño a su al rededor (2 casillas) cuando '
'es teletransportada. (Agi)',
null, false),
('Aguja', 'dano', null,
'Lanzas una aguja destructora hacia un objetivo (Stat mas alto + 1d6) si el '
'ataque remata al objetivo, obtienes otro turno(Elemental Fuego)',
'MAYOR + 1D6', false),
('Sonar de las campanas', 'dano', null,
'Te aplicas el estado desfase, te permite atravesar objetivos y objetos. A los '
'aliados les aumentas +1 a su tirada +1 adicional por cada 400 de sabiduria. A '
'los enemigos le infringes (AGI / 2)',
'AGI / 2', false),
('Suspensión', 'dano', null,
'Suspende al objetivo en el aire, y es golpeado varias veces (13+). [INT * 1d4] '
'(Sigue al objetivo)',
'INT × 1D4', false),
('Distorsión', 'buff', null,
'Cada ataque que lances durante las siguientes 12 rondas (2 + 1 cada 200 de '
'INT) infringe (INT+STR)/2 como daño adicional',
null, false),
('Devoción', 'buff', null,
'Aumentas en +3 tus siguientes 3 tiradas (Acción completa)', null, false),
('Borroso', 'debuff', null,
'En una zona 2x2 reduces las tiradas en -2 de los enemigos y la zona queda '
'marcada con "Aceleración" al inicio del turno del Xelor Cualquier objetivo '
'encima de la zona de aceleración recibirá un +2 en sus tiradas (la zona dura 1 '
'ronda desde el inicio del próximo turno del Xelor después de lanzar Borroso)',
null, false),
('Engranaje', 'utilidad', null,
'Intercambia de posición con una invocación del xelor: sinistro, rueda dentada '
'e, incluso, esfera se ven afectados. Tras el intercambio de posición, la '
'invocación se destruye. Lanzado a un objetivo, lo transporta simétricamente '
'con respecto al xelor. (3 casillas alcance)',
null, false),
('Esfera de Xelor', 'utilidad', null,
'Uno de los mecanismos insignia del Xelor. Invoca una esfera que permite '
'desplazarse a 15 pies al rededor de ella por un costo de 10% de la sp. el '
'tamaño de la esfera aumenta 15 pies cada 30 niveles. A nivel 30, la esfera '
'invocara ahora glifos de hora, darán una bonificación según el tipo de hora en '
'el que estés: Hora Impar: +2 a tus tiradas Hora Par: Tus daños se aumentan un '
'15%',
null, false),
('Péndulo', 'utilidad', null,
'Un reloj de pared que guarda hechizos por ti: En turno Tic: Puedes guardar un '
'hechizo en el péndulo para usarlo después En turno Tac: Genera un estado de '
'armadura a todos los aliados cerca al péndulo (Agilidad)',
null, false),
('Sinistro', 'utilidad', null,
'Un mecanismo con apariencia de Búho, tiene un área de 4x4, todos los aliados '
'en ese área reciben un +3 a sus tiradas (1+1 cada 250 de sabiduría) [Máximo '
'+3, no se stackean los sinistros]',
null, false),
('Hydruilla', 'utilidad', null,
'Un pequeño reloj flotante que recuerda los hechizos lanzados cerca a esta, '
'cada hechizo carga a las hydruillas con un -1, máximo 5. Cuando la hydruilla '
'cambia de lugar con un objetivo enemigo, este pierde tirada equivalente a '
'todas las cargas que tenga.',
null, false),
('Des-Sincronización', 'utilidad', null,
'Si es turno Tic, lo cambia a turno Tac. Si es turno Tac, lo cambia a turno '
'Tic. (5 rondas de cooldown) (no gasta dado si es la primer acción del Xelor)',
null, false),
('Rebobinación', 'utilidad', null,
'Envías a un enemigo a la posición donde inició su turno anterior y es '
'inmovilizado / anclado. Soft Defense',
null, false),
('Distorsión Temporal', 'utilidad', null,
'Creas un glifo, sobre ti o un objetivo, y otro en otra casilla (6 casillas de '
'alcance), cuando alguien que este sobre un glifo realiza una acción, se '
'teleporta al otro glifo.',
null, false),
('Hora Punta', 'utilidad', null,
'El objetivo es teletransportado de dos a 5 casillas hacia atrás. (Soft Defense)',
null, false),
('Paradoja', 'utilidad', null,
'Teletransporta simétricamente a los objetivos en la zona del hechizo, con '
'respecto a la casilla seleccionada. Se produce un intercambio de posición '
'entre los objetivos si estos están opuestos simétricamente.',
null, false),
('Simetría', 'utilidad', null,
'Este hechizo permite al xelor teletransportarse simétricamente con respecto a '
'su objetivo. Si la casilla de llegada está ocupada por un obstáculo, el xelor '
'cambia de posición con este.',
null, false),
('Tic, Tac', 'pasiva', null,
'Los Xelor, fanáticos de los relojes se llevan sus manecillas al combate, cada '
'ronda en la que el Xelor este en combate, se divide entre Tic y Tac Tic (RONDA '
'IMPAR): Haces 25% mas de daño (1 mas por cada 150 de Sabiduría) Tac (RONDA '
'PAR): Aumenta las retiradas de dado en +1 y quita 25% de daños (1 más por cada '
'150 de Sabiduría)',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'xelor';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Jabs', 'dano', null, '2 pinchazos con tus puños hacia el enemigo (STR+AGI / 2)',
'(STR + AGI) / 2', false),
('Concentración', 'dano', null,
'Con tus 2 manos golpeas ambos lados de la cabeza del adversario (STR)', null,
false),
('Ráfaga', 'dano', null, 'Varios golpes leves (STR+AGI / 2)', '(STR + AGI) / 2',
false),
('Uppercut', 'dano', null,
'Un poderoso golpe hacia el mentón del oponente (STR+AGI)', 'STR', false),
('Bofetada', 'dano', null,
'Con tu palma dominante atacas a la cara del enemigo (STR)', null, false),
('Super Puño', 'dano', null,
'Un puño aún más poderoso con tu otra mano ( DAÑO DE PUÑO + STR*2+AGI) Impactar '
'efectivamente habilita el uso de Super Puño Yopuka en tu otro turno hasta que '
'decidas usarlo',
null, false),
('Super Puño Yopuka', 'dano', null,
'Después de impactar Puño y Super Puño, Yopuka te da una fracción de su fuerza '
'para que acabes con tu oponente (3 Veces daño de Super puño * tu aspd(mínimo 2)',
null, false),
('Sacudida', 'dano', null,
'Pisoteas el suelo y generas una sacudida al suelo a tu al rededor haciendo '
'daño y puedes hacer caer a los enemigos (60% de derribo)(STR + CNS*2)',
null, false),
('Postura Defensiva', 'buff', null,
'El yopuka adopta una postura defensiva, otorgándole un +3 en sus siguientes 2 '
'tiradas de defensa y reduciendo los daños físicos un 35% durante 2 rondas (4 '
'rondas de cooldown)',
null, false),
('Estandarte de valentía', 'buff', null,
'Plantas tu fiel espada en el suelo y empiezas una batalla mano a mano, no '
'puedes usar habilidades que usen espada, aumentas tu daño un 15% y desbloqueas '
'el uso de Puño y Carga (con sus variantes) (dura hasta que decidas agarrar la '
'espada o esta sea destruida, movida del lugar)',
null, false),
('Focus / Focalización', 'buff', null,
'Juras acabar a un enemigo que esté frente a ti, intimidándolo (-2 a defensas '
'contra ti, se acumulan con más reducciones)y haciendo que su velocidad sea '
'reducida un 50% durante 2 rondas (3 rondas de cooldown) [Hard Defense]',
null, false),
('Fricción', 'buff', null,
'Duplica tu aspd durante la ronda y la siguiente, cuando el efecto termine, '
'fija tu aspd a 1 por 5 rondas.',
null, false),
('Grito de batalla', 'buff', null,
'Aumentas la potencia de ataque de tus aliados (+20% de daños a los aliados y '
'al yopuka) durante 1 ronda (2 rondas de cooldown)',
null, false),
('Cabezazo', 'buff', null,
'El Yopuka es un experto en usar la cabeza, impactar efectivamente puede '
'desestabilizar al oponente. Daño (STR + CNS) El cabezazo puede usarse '
'infinitas veces en un mismo turno siempre y cuando su dado lo permita, el '
'enemigo puede defenderse de cada cabezazo. El daño de los cabezasos aumenta un '
'10% cada impacto. Después de 3 cabezazos efectivos, Los siguientes empiezan a '
'aumentar un 30% el daño cada uno y el enemigo queda desorientado al igual que '
'el Yopuka. Al acertar 5 cabezazos, los consiguientes hacen un 50% de daño '
'aumentado y tienen un 10% de aplastar la cabeza del rival que aumenta 5% con '
'cada golpe consecutivo (tiene sus detalles). (Matar a un enemigo a cabezazos '
'duplica el efecto de intimidación)',
null, false),
('Espada Divina', 'buff', null,
'Invocas una espada que cae al suelo haciendo daño en zona de cruz y aumentando '
'los daños de los aliados en la zona en un 15% por 1 ronda. DAÑO '
'(INT+STR)(Ataque mágico)',
null, false),
('Espada del juicio', 'buff', null,
'Cuestionas a un objetivo lanzas tu espada al aire y la imbuyes con tu espíritu '
'de la justicia para que lo castigue (probabilidad 50% de ser declarado '
'culpable) Si es inocente: (DAÑO tus 2 stats mas altos +STR+INT) si es '
'culpable, le haces el doble de daño y aumentas tus daños en un 25% contra el '
'por 2 rondas (Debes cantar de que le acusas, un mismo enemigo no puede ser '
'acusado de lo mismo 2 veces durante el combate)( 3 rondas de cooldown)(Ataque '
'mágico)',
null, false),
('La Espada Yopuka', 'buff', null,
'Yopuka favorece tu batalla, por lo que hace caer una pequeña imagen de su '
'espada sobre tí, haciendo daño a tu al rededor y aumentando tu fuerza(STAT) un '
'50% Para este ataque (STR*2+CONS + 1D20)',
null, false),
('Carga Furiosa', 'buff', null,
'Lo mismo que carga, pero el daño es duplicado y la probabilidad de hacer caer '
'al enemigo es del 40%.',
null, false),
('Cénit', 'buff', null,
'Desdoblas tu espada en varios fragmentos que atacan a todos los enemigos '
'durante 3 Rondas (STR + AGI * 1D6 por cada enemigo en combate) Al finalizar el '
'efecto, tu espada queda debilitada (No se puede usar ni otorga stats) durante '
'8 rondas, por lo que el efecto de estandarte de valentía se activa '
'automáticamente.',
null, false),
('Borrasca', 'debuff', null,
'Un pisotón hacia el oponente que le infringe daño y reduce la velocidad de '
'movimiento del enemigo (STR)',
null, false),
('Salto', 'utilidad', null,
'Concentras fuerza en tus piernas y das un fuerte salto, los enemigos con los '
'que quedes en contacto reciben un 20% más de daño de ti en la siguiente ronda '
'(2 rondas de cooldown)',
null, false),
('Soplido', 'utilidad', null,
'Usas la fuerza de tus pulmones y sueltas un fuerte soplido que empuja a la '
'mayoría de enemigos de 1 a 2 casillas.',
null, false),
('Fractura', 'utilidad', null,
'Empuñas tu espada y embistes hacia el frente, cortando todo a tu paso: '
'(AGI+STR+1D10 POR OBJETIVO IMPACTADO)',
null, false),
('Puño', 'utilidad', null,
'Concentras toda tu fuerza en tu puño dominante y lo impactas en el estomago '
'del enemigo (STR+AGI + 25%), si impacta efectivamente, en tu otro turno puedes '
'usar Puño y encadenarlo con Super Puño. Si no usas super puño en tu siguiente '
'ataque, se bloquea la habilidad nuevamente.',
null, false),
('Carga', 'utilidad', null,
'Cargas hacia el oponente usando tu mayor arma, la cabeza, impactar '
'efectivamente habilita Carga Furiosa (STR+AGI+(constitución/2)), 20% de '
'probabilidad de hacer caer al enemigo, si esto sucede, puedes usar cabezazo en '
'el mismo turno. si no usas carga furiosa en tu otro turno, se bloquea la '
'habilidad nuevamente.',
null, false),
('Ira del yopuka', 'utilidad', null,
'Yopuka, quien siempre ve las batallas de sus discípulos, bendice tu espada y '
'tu cuerpo para desatar una explosión gigante que afecta a los enemigos al '
'rededor tuyo ((La suma de todos tus stats(menos inteligencia) + STR y AGI *2 + '
'1D20 POR CADA ENEIGMO AFECTADO) * CADA PUNTO DE ASPD QUE TENGAS)',
null, false),
('Presión', 'cura', null,
'Cortas al enemigo con tu espada y le aplicas un 25% de reducción a sus curas '
'(STR+AGI)',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'yopuka';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Pulse Strike', 'dano', null,
'Ifrit puede lanzar un pulso con toda su fuerza que inflinge (str + int +20% hp '
'del ifrit)',
'STR + INT + HPMAX × 20 %', false),
('Ifrit Volcano', 'dano', null,
'IFRIT ACUMULA TODAS SUS ZONAS DE LAVA EN UN SOLO VOLCAN DE 6X6 ESA ZONA '
'RECIBIRA DANO IRREDUCIBLE IGUAL A (STR + INT * ZONAS DE LAVA)[Balance nivel '
'100: Área 10x10 y aplica quemadura graves con 100%, ignorando habilidades '
'negatorias de estados alterados o habilidades con el mismo fin, dura 5 rondas '
'la quemadura quita CNS*5 del objetivo cada ronda]',
'(STR + INT) × zonas', true),
('Meteor Rain', 'dano', null,
'Cuando Ifrit esta en el campo en su forma completa se lanzan Meteor storm '
'alrededor de el causando (int por meteorito impactado (se lanza 1d10 si esta '
'cerca del ifrit en caso de que le impacten) poseen 10% de aturdir por meteoro '
'impactado)',
'INT × meteoros', false),
('Transformación completa', 'buff', null,
'Canalizacion de 2 rondas (20 irreducible). Libera el poder del demonio '
'transformandose en IFRIT durante 8 rondas',
null, false),
('Aura de Ifrit', 'buff', null,
'Ifrit recibe 35% menos dano de cualquier fuente excepto ataques elementales de '
'agua y divinos, de estos recibe 200% extra. Además de recibir un 75% menos de '
'daño de ataques [Dark] y [Maldito]',
null, false),
('Fireblend', 'utilidad', null,
'Ifrit posee la fireblend una espada de la manifestacion el permafuego y '
'permatierra, una espada de obsidiana ardiente de doble filo la cual vuelve '
'dano perforante cualquier daño de fuego al cambiar de lado de filo a tierra, '
'esta transforma el dano causado en armadura (50%)',
null, false),
('Infernal slaves', 'utilidad', null,
'Ifrit puede invocar (un max de 2 de cada tipo) familiares Kassa y '
'salamander(kassa posee 50% de fuerza en sus stats vida y sp mientras que '
'salamnder toma la int) Estos pueden lanzar fire path, meteor storm, erupcion '
'(en el terreno crea zona de magma de 2x2).',
null, false),
('Ifrit', 'pasiva', null,
'Duplica los daños realizados del usuario, triplica aquellos de fuego, tierra y '
'sus derivados.',
null, false),
('Flame Lord', 'pasiva', null,
'Ifrit recibe un aumento de (50% de fuerza e int) Ademas de no tener limite de '
'armadura',
null, false),
('Despertar demoníaco', 'pasiva', null,
'El Ifrit al entrar en cualquier tipo de canalizacion lanza terremotos a su '
'alrededor lanzando la skill [Erupcion] y [Earthquake sin el stun] cada ronda, '
'ademas de crear zonas de magma y obsidiana alrededor de su zona de '
'canalizacion.',
null, false),
('Resonancia de Ifrit', 'pasiva', null,
'Tras recibir un impacto el ifrit lanzara un ataque de permafuego/tierra como '
'un counter con un 70% de prob de ocurrir (Reemplaza Nature''s Wrath]',
null, false),
('Terror tectónico', 'pasiva', null,
'Los ataques de ifrit causan terremotos donde impacten creando caminos de lava '
'y obsidiana en la zona de impacto ademas de volver todos sus ataques en area y '
'aumentar (10% de hp) como daño irreducible.',
null, false),
('Teleport', 'pasiva', null,
'Ifrit esta estabilizado y enraizado de forma permanente solo puede '
'teletransportarse en sus zonas de lava.',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'ifrit';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Rayo temporal', 'dano', null,
'Mediante un balanceo de la espadaguja, se activa una teleportación simétrica '
'entre los aliados y enemigos con respecto a la portadora como centro. A los '
'enemigos con telefrag, se les vuelve vulnerables hacia la portadora de la '
'aguja, quien les puede hacer 50% de daño aumentado (Teleporta simétricamente a '
'aliados o enemigos con respecto a mi, a los enemigos con telefrag se vuelven '
'vulnerables a mi, recibiendo un 50% de daño aumentado.)',
null, false),
('Kaotisk Bøjning', 'dano', null,
'(Solo Usable tras Chaos Recive) Dynara es capaz de absorber un ataque enemigo '
'para curarse (El valor de cura no excede al HP NATURAL de Katherine), '
'bloqueando (Chaos Recive) y fijando ese valor como HP máximo por todo el '
'combate. [Solo una vez] [18+ NATURAL E IRREDUCIBLE]',
null, false),
('Llamado de la fab''hugruta', 'dano', null,
'Abre un portal en sus manos que invoca una pequeña cantidad de fab huritus que '
'se pegan a un enemigo haciendo daño y explotando al morir.',
null, false),
('Trap Slidbane', 'dano', null,
'Al caminar, Dynara, marca sus pasos en el terreno de combate, permitiendo '
'marcar (Por una ronda completa) los lugares por los que estuvo, dejando '
'rastros de su [Elemento Caos], haciendo que todo aquel que pise esa zona al '
'estar activa la habilidad, se vea afectado por su elemento, reduciendo sus '
'estadísticas.',
null, false),
('Flare Fab''hurita', 'dano', null,
'Dynara condensa en sus manos y arma una llama única que usaba cuando tenía '
'todo su poder, este condensa el poder del fuego y la oscuridad de su universo, '
'uniendolo a su elemento caos, potenciando y otorgando una de las antiguas '
'habilidades originales de la fab''hurita. Esta llama se lanza hacia un único '
'enemigo para hacer que pierda cualquier bono no propio del personaje (Equipo, '
'bonos de clase, etc) durante 3 rondas completas. [18+] Solo una vez por '
'objetivo, esta habilidad cuenta con un 10% de eliminar dicho objeto en caso de '
'ser una llama más potente que el material del mismo.',
null, false),
('Shushu''s Vortex', 'dano', null,
'Dynara pone sus manos en cruz y se abre un vortice y salen una cantidad insana '
'de fab huritus menores para defender y estorbar.',
null, false),
('Guardatiempo', 'buff', null,
'Cuando aumente una tirada o reduzca tirada o cuando haga un desplazamiento a '
'un enemigo o aliado con habilidad xelor acumulo una porción de stat para el '
'siguiente daño =10% de int',
null, false),
('Escudo temporal', 'buff', null,
'Se crea un escudo a partir de la aguja, tranferible a un aliado. Si el '
'portador del escudo sufre algún daño durante ese turno, teleporta al atacante '
'y al portador aleatoriamente, ambos quedan con el estado telefrag. Se puede '
'usar en defensas. ( Estado activable a mi o a un aliado (skills de aguja) si '
'sufre daños durante ese turno, ambos se teleportan y reciben telefrag. Se '
'puede utilizar de reacción (defensas))',
null, false),
('Chaos Receive', 'buff', null,
'Dynara absorbe impacto de el daño que llegase a recibir, si la skill llega a '
'dejarle en menos de 1 de hp Dynara se queda en 1 hp y recibe el daño como '
'estadisticas (Se reparten equitativamente)',
null, false),
('Ulykke Fab''hurita', 'buff', null,
'Dynara crea una armadura de [Fuego] y [Oscuridad] de su dimensión, que le '
'permite aplicar daño extra (x1.2) a los seres de atributo [Holy] o de [Luz]. '
'[15+]',
null, false),
('Robo del tiempo', 'debuff', null,
'Eliminas el turno del objetivo (10 rondas de cooldown) - Lanzado con 25+: '
'Obtienes un turno extra inmediatamente despues. (Debe ser un +5 adicional al '
'20 natural)',
null, false),
('Negativt Snit', 'debuff', null,
'Lanzas un corte en forma de X hacia un objetivo para reducir sus estadísticas '
'durante un número determinado de rondas, o al ser lanzado con [15+] ser capaz '
'de intercambiar dos de ellas. [Tiene sus detalles de funcionamiento] [Algunas '
'veces se podrá entre todas las estadísticas y otra veces, solo entre '
'(STR-DEX-AGI-CNS-INT) y (LCK-CHR-SAB)].',
null, false),
('Aguja del Guardatiempos', 'pasiva', null,
'Contiene el espíritu de Dynara, un fab''huritu del elemento caos que puede ser '
'llamado al combate cantando su command spell. Tiene 2 slots Se puede invocar '
'la aguja con media acción, hace daño de tu stat mas alto, arma progresiva, '
'cada 10 niveles la aguja de 50 de STR y de INT y un hechizo mientras esté '
'invocada, Nivel 60: sube 1 nivel por cada 2 niveles del usuario.',
null, false),
('Telefrag', 'pasiva', null,
'Atacar o Defender con la aguja me teleporta simetricamente, y aplica el estado '
'telefrag (sea aliado o enemigo) (puedo elegir no hacer daño)',
null, false),
('Aspecto del búho', 'pasiva', null,
'La gracia de Xelor, brindada a la aguja por las plegarias de su creador, '
'favorece a su portador. Por cada enemigo derrotado, recibes +3 a tu sabiduría. '
'Adicionalmente obtienes un +2 en tiradas de Intelecto / Puzzles. (El buho, la '
'forma primitiva del Dios Xelor, Animal representativo de la sabiduría, '
'favorece a sus discipulos que han demostrado gran intelecto y manejo de su '
'raza. Por cada enemigo derrotado con la raza activa [Tiene sus detalles], '
'recibes +3 a tu sabiduría. Adicionalmente obtienes un +2 en tiradas de '
'Intelecto / Puzzles.)',
null, false),
('Indre Kaos', 'pasiva', null,
'Cada ataque que sea recibido por quien posee a Dynara; Caos Original de la '
'Fab''hugruta, perdera una parte de las estadísticas necesarias para completar '
'la potencia del ataque, reduciendo su potencia. [Tiene sus detalles según el '
'GM y la Habilidad]',
null, false),
('Latent Flamme', 'pasiva', null,
'Permite encender el arma que posea a Dynara, aplicando daño extra de [Fuego - '
'Oscuridad] a los ataques realizados con el mismo. La potencia y nivel de los '
'elementos se mejoran según la disposición del PJ.',
null, false),
('Myndighed Fab''hurita', 'pasiva', null,
'Al obtener parte del que alguna vez fue el poder original de Dynara, obtienes '
'la capacidad de dominar y regir a los fab''huritos de nivel bajo, así como a '
'algunos demonios inferiores a tu rango o nivel. [Tiene sus detalles]. El otro '
'efecto, es que reduce en un 25% cualquier ataque que sea [Perforante] y 25%, '
'aquellos que sean [Desgarrantes] e ignora por completo el efecto de '
'[Desgarrante Elemental]',
null, false),
('Iniciativa', 'pasiva', null, 'Dynara siempre inicia primero en los combates.',
null, false),
('Fabhuritus Disorder', 'pasiva', null,
'Dynara obtiene un bono de tirada (+2) sobre el control contra su portadora, '
'Katherine.',
null, false),
('Elemento caos', 'pasiva', null,
'Concentra energia fabhurita haciendo que sus ataques reduzcan las estadisticas '
'de los enemigos a los que impacta',
null, false),
('Kaotisk Bersærker', 'pasiva', null,
'Dynara puede activar y desactivar a voluntad el estado [Berserker] sobre ella '
'misma. El estado le permite utilizar todas sus habilidades (Dynara), '
'incluyendo las de elemento [Fuego] y [Oscuridad] que conozca Katherine.',
null, false),
('Brændende Hår', 'pasiva', null,
'El cabello de Dynara se enciende en un fuego nacido de la Fab''hugruta, esta '
'llama calienta y derrite los ataques de elemento [NEO-Agua] hacia abajo (Puede '
'mejorar según la disposición de Katherine) y aplica el consumo de almas de '
'forma pasiva al estar cerca de ella. La hace inmune a estados como [Piedra, '
'Sapo, Gallina, Cerdo, Fear, Ateo, Creyente, Frozen, Escarchado, Scorching, '
'Quemadura, Veneno e Iluminación].',
null, false),
('Dæmonisk Frygt', 'pasiva', null,
'Al estar a rango melee de Dynara, esta puede reducir con un 20% de '
'probabilidad, por ronda o acción del enemigo en la situación anteriomente '
'dicha, una estadística para mermar su poder.',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'dynara';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Hora 1, legado relojero', 'buff', null,
'Usando los conocimientos sobre mecánica y relojería, permite evolucionar a un '
'mecanismo a su siguiente versión, aumentando sus efectos y resistencias.',
null, false),
('Hora 2, cuenta atrás', 'dano', null,
'A un enemigo le aplico el estado Kontatrás, cuando es aplicado le da un -4 a '
'su siguiente tirada(4+1 cada 200 de Sabiduría) (se lanza de nuevo, tirada de '
'defensa), además, cada golpe recibido le retira -X (1 + 1 cada 250 de '
'sabiduría) el estado dura 1d10 rondas.',
null, false),
('Hora 3, ingenieria inversa', 'utilidad', null,
'Copia un mecanismo o aparato tecnológico y aprendo su funcionamiento, pudiendo '
'recrearlos en el mismo combate por un costo de sp o fuera de este con los '
'materiales.',
null, false),
('Hora 4, aspecto del buho', 'utilidad', null,
'Me permite saber la cantidad de sabiduría de todos los personajes en combate, '
'sumando la mitad de la suma total a mi propia sabiduría mientras no cambie de '
'hora.',
null, false),
('Hora 5, desfase', 'buff', null,
'Me aplico el estado desfase, me permite atravesar objetivos y objetos. A los '
'aliados les aumentas 1 a su tirada (+1 adicional por cada 200 de sabiduría). A '
'los enemigos le infringes (INT+SAB) y -1 a la tirada cada 250 de sab.',
null, false),
('Hora 6, chrono stasis', 'debuff', null,
'Al objetivo lo congelo en el tiempo hasta que se use otra hora o hasta que se '
'libere (tirada de defensa, se debe superar).',
null, false),
('Hora 7, remanente', 'utilidad', null,
'Desdoblo mi cuerpo creando una variante mía de otra linea temporal, esta '
'variante la controlo con un 10% de sp por ronda y contiene todos los hechizos '
'de raza y permite el manejo de los elementos, más no tiene los hechizos de '
'clase. El remanente dura hasta que sea asesinado, hasta que cambie de hora, '
'hasta que decida desinvocarlo o hasta que me quede con menos del 25% de sp.',
null, false),
('Hora 8, pendultimatum', 'utilidad', null,
'A un objetivo, durante 2 rondas + 1 cada 300 de sabiduría, lo teleporto '
'aleatoriamente cada turno entre todas las casillas que haya recorrido en el '
'combate, intercambia posiciones si hay otro objeto o personaje en la casilla '
'teleportada',
null, false),
('Hora 9, throwback', 'utilidad', null,
'A un objetivo, le retrocedo el tiempo a una version pasada de si mismo, le '
'reduzco X niveles (1 cada 50 de sabiduría) mientras la hora esté activa. (se '
'tira de nuevo para salvación)',
null, false),
('Hora 10, repito', 'dano', null,
'Selecciono a un objetivo que haya sufrido daños en el combate, y ese daño es '
'aplicado a todos los enemigos.',
null, false),
('Hora 11, aura temporal', 'utilidad', null,
'Activo un aura a mi alrededor que ralentiza en buena medida a los enemigos y '
'acelera a mis aliados. dura 3 rondas + 1 cada 250 de sabiduría + 1d6.',
null, false),
('Hora 12, one more time', 'utilidad', null,
'Aplico a un aliado o a mi un estado, si caigo k.o me permite retroceder hacia '
'su versión del inicio de ronda y se me desaplican todo tipo de estados '
'positivos como negativos. Puede usarse en aliados que ya han caído k.o.',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'brazaletes-kinker';


