-- dl Espadachín al Fallen Guard Salen de Katherine
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Slash', 'dano', 'Swordman', 'Efectúas un corte fuerte con la hoja de tu espada.',
'STR + 1D6', false),
('Bash', 'dano', 'Swordman',
'El usuario lleva a cabo un golpe con el mango de mencionada arma.', 'STR + 1D6',
false),
('Magnum Break', 'dano', 'Swordman',
'Liberas una onda de fuego que se expande al objetivo clavando tu espada en la '
'superficie.',
'INT + 1D6', false),
('Bowling Bash', 'dano', 'Swordman',
'Cargas tu mano y preparas un corte parecido al slash que crea una ráfaga de '
'cortes alrededor del enemigo impactado. [3d6 en área].',
'STR + 3D6', false),
('Guardia', 'buff', 'Swordman',
'Otorga la disposición de colocarte en una posición defensiva para evitar '
'ataques sorpresa.',
null, false),
('Parry', 'buff', 'Swordman',
'Permite bloquear ataques físicos con la hoja de tu espada.', null, false),
('Endure', 'buff', 'Swordman',
'Estado en el cual el usuario se vuelve más resistente, así reduciendo un % del '
'daño obtenido; además de posibilitar la movilidad mientras se es atacado.',
null, false),
('HP Recovery', 'cura', 'Swordman',
'Permite recuperar una cierta cantidad de HP por turnos.', null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'espadachin';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Dark Cross', 'dano', 'Crusader',
'Aplica daño de oscuridad y sombra en forma de una cruz invertida. Debes '
'ejecutar una acción (ejecutar cierta acción debes especificar, como rezar '
'algo, clavar y girar la espada, gritar, etc)(Const + Int)(20: es const + int + '
'tu hp total / 2 x 1d20)(Recoil de 10% y poder curarme mientras ejecutó la '
'skill)(CD 5 Turnos)',
'CNS + INT', false),
('Unholy Cross', 'dano', 'Crusader',
'Se crea una cruz invertida de oscuridad en el escenario que hace daño en zona '
'a todos los afectads [INT].',
'INT', false),
('Shield Boomerang', 'dano', 'Crusader',
'Lanzas tu escudo y este regresa, si impacta a un objetivo el dmg es calculado '
'por el peso y 10% de tu str.',
'peso + STR × 10 %', false),
('Aura de defensa', 'buff', 'Crusader',
'Reduce el daño de rango en un 40%, pero tu velocidad baja en un tercio.', null,
false),
('Guardia mágica', 'buff', 'Crusader',
'Tienes 70% de protección ante ataques mágicos. (1d100)(1d6 Turnos)', null, false),
('Irreligious', 'buff', 'Crusader',
'Lanzas una cadena de oscuridad sobre tus aliados para que sus futuros 3 '
'ataques apliquen los estados de [Indispose] de forma aleatoria. También, '
'permite compartir los buffos que desees con tus aliados, además de recibir un '
'80% del daño que reciban.',
null, false),
('Reflect shield', 'buff', 'Crusader',
'Acá eliges un tipo de daño y lo refleja. (Distancia/Espiritual)(Mientras más '
'lvl puedes reflejar más)',
null, false),
('Indispose', 'debuff', 'Crusader',
'Aplica los siguientes estados: Blind, Chaos, Panic, Silence, Berserker y Fear. '
'Uno solo de forma aleatoria.',
null, false),
('Sicken', 'debuff', 'Crusader',
'Lanzas el estado de [Sick] hacia un objetivo que reduce la potencia de sus '
'ataques en un 20% mediante un soft defense.',
null, false),
('Demon Protection', 'pasiva', 'Crusader',
'Reduce los daños de tipo demonio en un 30%.', null, false),
('Revelation Rage', 'pasiva', 'Crusader',
'Aumenta los daños hacia tipo [Holy] en un 10%.', null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'crusader';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Darkness Damage', 'dano', 'Dark Crusader',
'Utilizando el poder de la oscuridad, lanzas un golpe desgarrante sobre el '
'objetivo a su defensa mágica o física. Se debe tirar un dado d100 para ver a '
'cual defensa se ve afectada.',
'STR + INT + dados', false),
('Santuario de Caín', 'dano', 'Dark Crusader',
'Se crea una zona de oscuridad que aplica daño a todos los objetivos por igual.',
'INT × 2 + dados', false),
('Dark Repulsion', 'dano', 'Dark Crusader',
'Cargas oscuridad en tu espada para atacar a objetivos, se puede utilizar para '
'desviar algunos ataques de energia si el dado de defensa supera de forma '
'natural del de ataque (Tiene sus detalles), además, gastando un 10% de SP '
'permite que este ataque se vuelva en area.',
'INT × 2', false),
('Rapier', 'dano', 'Dark Crusader',
'Lanzas estoques que pueden aplicar lo estados alterados de [Quietus] (Menos '
'Death) además de daño y sangrado. [10+]',
'(INT + CNS) × ASPD / 2', false),
('Darkness Resolution', 'dano', 'Dark Crusader',
'Un golpe que aplica un 30% del HP del DC (Pierdes esta cantidad de HP) y '
'recuperas un 10% de HP del aliado más cercano.',
null, false),
('Pride''s Delirium', 'dano', 'Dark Crusader',
'Utilizando un cántico único y especial. El DC eleva su arma al cielo, '
'aplicando sobre la misma todas sus defensas como aumentadores de daño, dejando '
'que sus defensas sean 0, durante 7 rondas enteras, y el siguiente ataque que '
'reciba se vuelva de daño crítico. Tras esta acción, libera energía de sombra y '
'oscuridad en 7 cortes potentes y devastadores que fulmina con una estocada en '
'un punto vital (15%). Esta skill no puede ser redirigida ni desviada. [20 - '
'Reducción máxima de 18]',
'(CNS × 3 + (STR + DEX) × cortes) × golpes', true),
('Grit', 'buff', 'Dark Crusader',
'Mediante rezos oscuros o inversos, aumentas en un 50% la siguiente habilidad '
'de curación que ejecutes o recibas (sirve para aumentar daños de aliados '
'especificos a sus proximos 2 ataques). CD: 2 rondas. Se debe cantar y realizar '
'el rezo inverso u oscuro.',
null, false),
('Black Wall', 'buff', 'Dark Crusader',
'Se crea un muro hecho de oscuridad que permite redirigir parte del daño '
'recibido según el dado de uso. 12+ (12-15: 10% | 16-20: 15%)',
null, false),
('Gulamira', 'buff', 'Dark Crusader',
'Estado. Permite retener las armas luego de un ataque a melee e incluso '
'desequiparlas durante una ronda, mediante un soft defense.',
null, false),
('Inhuman Greed', 'buff', 'Dark Crusader',
'El DC realiza un rezo inverso para manifestar sobre su cuerpo un poder oscuro '
'que consume los estados (buenos y malos) de sus aliados para obtener un '
'bonificador a sus siguientes 2 ataques exitosos durante 5 rondas. Se debe '
'realizar el rezo inverso',
null, false),
('Armadura de Oscuridad', 'buff', 'Dark Crusader',
'Te otorgas a ti mismo o a un aliado una armadura de oscuridad que reduce en un '
'15% los ataques mágicos. Esta armadura se desvanece al ser atacado por ataques '
'[Holy] o de [Luz].',
null, false),
('Aura de las Sombras', 'buff', 'Dark Crusader',
'Crea un aura de oscuridad donde reduce el daño espiritual en un 15% y un 20% '
'sobre un solo aliado.',
null, false),
('Envidia Latente', 'buff', 'Dark Crusader',
'Permite copiar los bonos de un aliado para ti mismo, pero reduciendo su '
'eficacia en un 50%. Además, permite aplicar [Provoke] sobre un enemigo '
'mediante una SD (12+) para usarlo como Provoke.',
null, false),
('Corona de Espinas', 'buff', 'Dark Crusader',
'Se crean sobre el DC o sus aliados, una corona de espinas hechas de oscuridad, '
'que reducen en un 3% su HP por ronda. A cambio, reciben un buffo aleatorio en '
'esas rondas. [Al pasar las 4 rondas, el consumo aumenta a 7%, al llegar a 7 '
'rondas, aumenta a 10% y a si sucesivamente] +15.',
null, false),
('Voluntad del Abandonado', 'buff', 'Dark Crusader',
'Estado que dura toda la batalla. Ignora cualquier habilidad o ataque que le de '
'K.O de un solo golpe, sea por daño o probabilidad. Solo se puede activar una '
'vez por combate. [14+]',
null, false),
('Rito del Excomulgado', 'buff', 'Dark Crusader',
'Durante 2 rondas, realizas un rito único que permite convocar el poder de un '
'demonio que te otorga sus poderes y capacidades. [17+] Se debe contar con un '
'trato o contrato con el demonio para su invocación.',
null, false),
('Inversed Cross', 'buff', 'Dark Crusader',
'Colocar en el escenario una cruz invertida que aumenta la velocidad y daños '
'(magico/fisico/espiritual, se debe especificar cual) a coste del 20% de HP del '
'DC o de un objetivo, en este caso un 35%.',
null, false),
('Quietus', 'debuff', 'Dark Crusader',
'Le rezas a la oscuridad para que tu siguiente ataque o el de un amigo, si '
'supera el dado de defensa de forma natural, recibe dos de los siguientes '
'estados no beneficiosos con un 100%. [Chaos, Blind, Berseker, Ateo, Fear, '
'Paralizis, Sleep, Sangrado Grave, Silence, y (Death [5% - No aumenta])] [3 '
'rondas de CD] 15+. Se debe cantar y realizar el rezo inverso u oscuro.',
null, false),
('Desacato de Lujuria', 'debuff', 'Dark Crusader',
'Mediante un rezo oscuro, se crea un sello sobre un objetivo que cae en sus '
'tentaciones más profundas que reduce las defensas del afectado en un 15% '
'mediante un SD. 12+. Se debe realizar el rezo oscuro',
null, false),
('Segnities', 'debuff', 'Dark Crusader',
'Estado que al efectuar un ataque exitoso, los dados de reacción o ataque (se '
'debe escoger uno de los dos) se reduce en d4 durante 3 rondas.',
null, false),
('Chaos Eclesia', 'debuff', 'Dark Crusader',
'Utilizando un rito y cantico inverso, el DC invierte el HP y SP de los '
'objetivos, aplicando todos los estados negativos que conozca (Menos Death) '
'durante 3 rondas, sobre 1 (+1 cada 700 de CNS) objetivos. Esta habilidad '
'ignora cualquier capacidad negadora de estados. [1]',
null, true),
('Sacrificador', 'utilidad', 'Dark Crusader',
'Permite hacer TP de un aliado para que este reciba el daño a cambio de '
'compartirle tus defensas durante la recepción del daño.',
null, false),
('Guardián Caído', 'utilidad', 'Dark Crusader',
'El DC hace TP delante de un objetivo para recibir el daño obtenido, pero '
'pierde el efecto de [Ira Desmedida]. [12+]',
null, false),
('Darkness Recovery', 'cura', 'Dark Crusader', 'Curas un 10% de tu HP.',
'HPMAX × 10 %', false),
('Mente Perturbada', 'pasiva', 'Dark Crusader',
'Permite recibir un 15% más del daño que reciba un aliado al cual te encadenes '
'mediante [Irreligious]. Pero aumenta el daño del mismo en 15% a sus daños '
'finales.',
null, false),
('Shadow Eater', 'pasiva', 'Dark Crusader',
'Permite consumir un porcentaje de sombras y oscuridad de otros seres para '
'reducir el daño o aumentar el daño propio.',
null, false),
('Ira Desmedida', 'pasiva', 'Dark Crusader',
'Si un aliado del DC es dañado estando este presente, el DC recibe un turno '
'extra al final de esa ronda. Solo se puede tener un turno extra de ataque.',
null, false),
('Renegado Eclesial', 'pasiva', 'Dark Crusader',
'El DC recibe +2 en dados de ataque contra seres de luz o divinos, pero un -1 '
'en sus defensas contra ellos.',
null, false),
('Fell Sense', 'pasiva', 'Dark Crusader',
'Ignora ilusiones y permite detectar objetivos en hide. [Tiene sus detalles]',
null, false),
('Protector de las Sombras', 'pasiva', 'Dark Crusader',
'Obtienes un bonus de resistencias por cada aliado golpeado por ronda (max 10% '
'gana 1% por cada habilidad que hayan dado a un aliado en una ronda anterior)',
null, false),
('Guardia Vengador', 'pasiva', 'Dark Crusader',
'Si el ataque que recibió el aliado supera el 20% de su HP total, el DC obtiene '
'un bono en su dado de +2 en su turno extra de ataque en [Ira Desmedida].',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'dark-crusader';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Overbrand', 'dano', 'Fallen Guard',
'Marcas a todos los enemigos dentro de 6 casillas hacia adelante (3x6) mediante '
'un rezo oscuro, para luego utilizando tu sangre manchada de oscuridad, lanzes '
'un golpe devastador a los objetivos. (El porcentaje usado refleja el daño '
'inflijido)',
'STR + CNS + sacrificio + dados', false),
('Impulso Maligno', 'dano', 'Fallen Guard',
'Te lanzas hacia un objetivo para lanzar un corte o golpe que drena el SP de un '
'objetivo volviendolo incurable. Recuperas ese valor. [11+]',
'CNS', false),
('Bloody Cross', 'dano', 'Fallen Guard',
'Creas una cruz de sangre gastando un porcentaje de tu HP, para impactar sobre '
'los objetivos dentro de la zona. Sobre la zona se aplica [Sangre Negra] que '
'aplica el estado [Enfermo] sobre los que pisen la zona. Posee los mismos pasos '
'que [Dark Cross]',
null, false),
('Brandish Breaker', 'dano', 'Fallen Guard',
'Lanzas un corte de oscuridad imbuida en tu espada hacia abajo o en diagonal. '
'Luego, el ataque se replica en en línea hacia adelante (7 casillas) cortando y '
'dañando lo que se encuentre dentro.',
'(DEX + CHR) × golpes', false),
('Fate Smash', 'dano', 'Fallen Guard',
'Lanzas dos cortes en X imbuidos de energía maligna y rastros de sangre (5% SP '
'- 10% HP | Valor número) para afectar a un único enemigo, cortando su '
'armadura, negando sus bonos y efectos de la misma y aplicando [Anemia] sobre '
'él. [18+]',
null, false),
('Malediction Fall', 'dano', 'Fallen Guard',
'Cargas tu arma de oscuridad para asestar un golpe descendente contra el '
'terreno, del cual se liberan cuchillas de oscuridad y sombra que se alzan '
'hacia arriba, aplicando daño y [Sangrado] grave a todos los objetivos dentro '
'de la zona (8x8). Si hay solo un objetivo o se canta a monobjetivo, el ataque '
'aumenta su potencia radicalmente. [14+]',
'CNS × 3 + dados', false),
('Chase Sword', 'dano', 'Fallen Guard',
'Cantas el ataque a un objetivo, guíando tu espada hacia el objetivo en una '
'acometidad directa que aplica daño perforante. [15+]:',
'(STR + AGI) × 3', false),
('Burning Phantom', 'dano', 'Fallen Guard',
'Conjuras el poder de la oscuridad mediante un rezo oscuro, creando un vortice '
'de oscuridad a tu alrededor que aplica daño a los que esten dentro de la zona. '
'Aplica [Blind-30%] y [Confuse-30%]. Si se usa con 15+, el ataque drena un '
'porcentaje de SP.',
'SAB × 2 + CNS + dados', false),
('Blood Explosion', 'dano', 'Fallen Guard',
'Mediante un rezo inverso, aplicas daño a todos los objetivos que cuenten con '
'algún tipo de [Sangrado] que hayan recibido por parte tuya o de tu party. Al '
'aplicar la habilidad, todos los estados de sangrado se eliminan. La potencia '
'aumenta según el nivel o rango de sangrado.',
'(CNS + INT) × 2 × (1 + leves × 10 % + graves × 20 %)', false),
('Darkness and Blood', 'dano', 'Fallen Guard',
'Clavas tu espadas en tu cuerpo (Sacrificando un 30% de HP incurable e '
'inaumentable), recitando una maldición sobre tu oponente que refleje tu '
'instinto de odio y victoria. A tu alrededor, se libera una ráfaga de sangre y '
'oscuridad que aplican daño físico y mágico a melee que corta a los enemigos '
'con [Desagarrante, Necrótico y Perforante]. Tras usarla, el jugador queda '
'stuneado 2 rondas y sus defensas en 0, haciendo que cada ataque que reciba se '
'vuelva crítico. [20 NATURAL E IRREDUCIBLE]',
'HPMAX × 60 % + INT + SAB + CHR + STR × 2', true),
('Lost Paradise', 'dano', 'Fallen Guard',
'El Fallen Guard canaliza durante una ronda entera, todo el poder oscuro y '
'maldito de su ser mediante un rezo inverso y oscuro, conjurando el poder de un '
'Dios Maligno. Este escucha su pedido, permitiendo al Fallen Guard, gastando un '
'50% de HP y SP, lanzas un potente ataque devastador otorgado por la deidad. '
'Tras el ataque, los efectos negativos serán dictados por la divinidad (GM). '
'[20-1 NATURAL E IRREDUCIBLE] El jugador decide con que dado se usa tras el '
'primer uso.',
null, true),
('Brutal Cutter', 'buff', 'Fallen Guard',
'(Dura 3 rondas) Gastas un 5% de tu HP, imbuyendo tu arma (Espada, Guadaña/Hoz) '
'o cualquier arma con filo para que esta incremente su tamaño, rango y potencie '
'el daño que efectues con el arma. Utilizar la habilidad dos veces sobre una '
'misma arma durante el tiempo activo, vuelve el efecto [Shrouded Evil Blade], '
'que incrementa el daño contra seres de luz o holy en 20% (Aplica sobre seres '
'que dominen el elemento). [8+]',
null, false),
('Debour Evils', 'buff', 'Fallen Guard',
'Consumes un estados negativo de un aliado para potenciar tus ataques en un '
'porcentaje determinado. El estado alterado pasa a afectarte a ti. No puedes '
'stackear más de dos niveles del mismo estado alterado.',
null, false),
('Darkness Surge', 'buff', 'Fallen Guard',
'Gastas un 15% de SP para convocar a la oscuridad con formas de tus aliados '
'para atacar en combate. Estas sombras cuentan con acciones básicas y no tienen '
'turno propio. [15+].',
null, false),
('Shade Illusion', 'buff', 'Fallen Guard',
'Creas una ilusión oscura que reduce los siguientes dos daños entrantes hacia '
'ti en 30%. Pero reduce tus dos próximos daños en 50%. [12+]',
null, false),
('Hedor Sangriento', 'debuff', 'Fallen Guard',
'Aumenta la prioridad de ataque contra los objetivos con el estado [Sangrado] o '
'más que hayan sido aplicados por ti. Existe, además, un 5% de aplicar daño '
'crítico con cada habilidas si el objetivo cumple lo antes designado.',
null, false),
('Unfortunate Assault', 'debuff', 'Fallen Guard',
'Lanzas un ataque hacia un enemigo que aplica sobre el mismo el efecto de '
'[UnCast] impidiendole utilizar habilidades de casteo (Afecta incluso a '
'habilidades autocast). [12+]',
null, false),
('Aura de Desesperación', 'debuff', 'Fallen Guard',
'Generas un aura a tu al rededor que afecta en cúpula (2x2). Todos los '
'objetivos que se encuentren dentro de este rango, reducen sus defensas en -2. '
'[15+] 3 rondas. CD: 2.',
null, false),
('Vínculo Oscuro', 'debuff', 'Fallen Guard',
'El FG se enlaza mediante un [SD] a un enemigo para compartir el daño. Si el '
'objetivo es dañado, el FG, y viceversa. Aplica lo mismo para curas y estados '
'alterados.',
null, false),
('Maldición Succionante', 'debuff', 'Fallen Guard',
'Mediante un rezo oscuro, lanzas una maldición hacia un objetivo para reducir '
'su HP máximo en un cantidad determinada por el GM. Esta habilidad se lanza '
'mediante un HD (18+). Las clases y razas diversifican el efecto de reducción '
'de vitalidad. Solo se puede usar una vez por objetivo.',
null, false),
('Injection Stigma', 'debuff', 'Fallen Guard',
'Gastando un 10% de SP, generas a tu alrededor pequeñas espadas de oscuridad '
'que al infringir o recibir daño melee, impactan al oponente con un daño fijo '
'[8+]. Si se usa con 13+, el jugador se lanza sobre el objetivo para activar la '
'habilidad, clavando dichas espadas causando [Sangrado Oscuro] que drena el HP '
'directo hacia el HP del jugador.',
null, false),
('Filo Maligno', 'debuff', 'Fallen Guard',
'Lanzas una pica de oscuridad (5% SP) hacia un objetivo. De impactar, ambos '
'objetivos son atados con una cadena de oscuridad que reduce la VdM y ASPD de '
'ambos. La habilidad pierde efecto al separar más de 10 casillas. [8+]',
null, false),
('Bloody Shadow', 'utilidad', 'Fallen Guard',
'Gastas un porcentaje de tu HP, para crear dos sombras tuyas que, realizan una '
'acción conjunta utilizando c/u una habilidad tuya. La habilidad solo dura 2 '
'rondas, luego las sombras desaparecen. Estas no cuentan con turno de ataque o '
'defensa. [6+]',
null, false),
('Revenge of Blood', 'pasiva', 'Fallen Guard',
'Permite recuperar parte del daño inflingido hacia tu HP con tus habilidades de '
'Fallen Guard o en las que se especifique un gasto de HP. Tus habilidades '
'tienen un 10% de causar [Sangrado Grave].',
null, false),
('Sacrificio por poder', 'pasiva', 'Fallen Guard',
'El FG puede gastar un porcentaje extra más de HP (O valor númerico) para '
'aumentar la potencia de sus habilidades de ataque o porcentajde de éxito de '
'estados alterados.',
null, false),
('Debo... parar', 'pasiva', 'Fallen Guard',
'Las habilidades que consuman tu HP natas de la clase, dejarán de hacerlo '
'cuando caigas al 20% de tu HP total o menos. Con el efecto secundario que '
'mermarán su potencia en un 30%.',
null, false),
('Vengativo', 'pasiva', 'Fallen Guard',
'Reduce el daño de elemento [Sombra] y [Oscuridad] en un 20%.', null, false),
('Conjurador de Maldiciones', 'pasiva', 'Fallen Guard',
'Permite aprender y lanzar maldiciones. Se pueden usar en las habilidades '
'mediante un rezo inverso para aplicarlos como efectos de tus habilidades, '
'gastando una ronda de C.F.',
null, false),
('Pecador profano', 'pasiva', 'Fallen Guard',
'Confiere menor trato y discordancias con dioses "buenos" o "benevolentes". A '
'cambio, otorga mejor trato y relaciones con dioses considerados malvados u '
'oscuros.',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'fallen-guard';

