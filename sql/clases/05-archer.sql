-- Archer y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('hunter', 'clase', 'Hunter', 30, 1, false, false),
('sniper', 'clase', 'Sniper', 60, 1, false, false),
('ranger', 'clase', 'Ranger', 100, 1, false, false),
('windhawk', 'clase', 'WindHawk', 150, 1, false, false),
('trapper', 'clase', 'Trapper', 100, 2, false, false),
('trickster', 'clase', 'Trickster', 150, 1, false, false),
('beaster', 'clase', 'Beaster', 60, 2, false, false),
('beast-master', 'clase', 'Beast Master', 100, 1, false, false),
('beast-ruler', 'clase', 'Beast Ruler', 150, 1, false, false),
('combat-ranger', 'clase', 'Combat Ranger', 30, 2, false, false),
('marksman', 'clase', 'Marksman', 60, 1, false, false),
('wind-sneaker', 'clase', 'Wind Sneaker', 100, 1, false, false),
('anemos', 'clase', 'Anemos', 150, 1, false, false),
('sentinel', 'clase', 'Sentinel', 100, 2, false, false),
('pathfinder', 'clase', 'Pathfinder', 150, 1, false, false)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('archer', null::text, null::text, 0, '{"porNivel":{"HP":12,"SP":13}}', null::text),
('hunter', 'archer', null::text, 1, '{"porNivel":{"HP":250,"SP":90},"bonos":{"STR":50,"DEX":180,"AGI":100,"INT":50,"LCK":30,"HP":1500,"SP":900}}', null::text),
('sniper', 'hunter', null::text, 1, '{}', null::text),
('ranger', 'sniper', null::text, 1, '{}', null::text),
('windhawk', 'ranger', null::text, 1, '{}', null::text),
('trapper', 'sniper', null::text, 2, '{}', null::text),
('trickster', 'trapper', null::text, 1, '{}', null::text),
('beaster', 'hunter', null::text, 2, '{}', null::text),
('beast-master', 'beaster', null::text, 1, '{}', null::text),
('beast-ruler', 'beast-master', null::text, 1, '{}', null::text),
('combat-ranger', 'archer', null::text, 2, '{}', null::text),
('marksman', 'combat-ranger', null::text, 1, '{}', null::text),
('wind-sneaker', 'marksman', null::text, 1, '{}', null::text),
('anemos', 'wind-sneaker', null::text, 1, '{}', null::text),
('sentinel', 'marksman', null::text, 2, '{}', null::text),
('pathfinder', 'sentinel', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Archer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Flecha cargada', 'dano', 'Dispara una flecha que aleja a los rivales sin causarles daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ojo de halcón', 'buff', 'Aumenta la visión y rango del impacto durante el resto del combate.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Concentración', 'dano', 'Una vez es activado, la velocidad de ataque aumenta considerablemente. Se consume con el ataque proximo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Doble flecha', 'dano', 'Proyectas en el campo 2 saetas que son enviadas a la velocidad de la luz. Daño = DEX + 2D10', 'DEX + 2D10', 'lista', '{}', '[["Categoría","Activa"]]'),
('Aim', 'dano', 'Conforme más tiempo se mantenga la cuerda del arco tenso, más lejos y firme se enviará la flecha. 1d6 adicional por ronda cargada.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Tiro certero', 'dano', 'Emite a través del turno una flecha hacia el adversario en una trayectoria que es prácticamente imposible de fallar.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'archer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Hunter
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Beast Bane', 'pasiva', 'Aumenta el daño inflingido con mascotas. (50%)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Falcon', 'pasiva', 'El hunter tiene afinidad con su halcón que le permite usar skills exclusivas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Asalto de Bestias', 'pasiva', 'Aumenta el daño del hunter (+100 DEX cada 30 niveles) cuando esta cerca de sus mascotas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ataque de Bestia', 'dano', 'Se combina el poder del halcón y del hunter para atacar con una poderosa flecha. F = STR + DEX + 1D20', 'STR + DEX + 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Phantasmatic arrow', 'dano', 'Ataca con una flecha fantasma que empuja a los enemigos. No consume flechas. F = INT', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Arrow Chain', 'dano', 'Dispara una flecha con cadena. F = DEX + Peso de la cadena.', 'DEX + cadena', 'lista', '{}', '[["Categoría","Activa"]]'),
('Arrow Sword', 'dano', 'dispara una navaja en vez de una flecha. = DEX + AGI + 1D20', 'DEX + AGI + 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Spring', 'utilidad', 'Hace que el halcón mueva una trampa camuflageada.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Impacto de Halcón', 'dano', 'El halcón se lanza a atacar a objetivos en área 2x2 y puede cegar (30%). F= DEX + LCK + DAÑO CRIT', 'DEX + LCK + critico', 'lista', '{}', '[["Categoría","Activa"]]'),
('Remover Trampa', 'utilidad', 'Remueves trampas que detecte alguna mascota.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Detector', 'utilidad', 'Envía una mascota para buscar trampas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desplazadora', 'utilidad', 'Coloca una trampa que al ser activada desplaza a su víctima hacia donde apunte de 1 a 5 casillas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mina', 'dano', 'Coloca una mina camuflada en el terreno. F = STR + INT + 3D20', 'STR + INT + 3D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Trampa para Osos', 'debuff', 'Camuflagea una trampa para osos en el terreno que inmoviliza al objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Trampa Eléctrica', 'utilidad', 'Coloca una trampa que drena el SP de su víctima igual al daño que causa. F = INT + SAB.', 'INT + SAB', 'lista', '{}', '[["Categoría","Activa"]]'),
('Sandman', 'debuff', 'Trampa camuflageada que duerme (50%) a sus víctimas en un área de 5x5.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Flasher', 'debuff', 'Trampa camuflageada que ciega (50%) a sus víctimas en un área de 5x5.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Congeladora', 'debuff', 'Trampa camuflageada que congela (50%) a sus víctimas en un área de 5x5.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blaster', 'dano', 'Trampa que explota y causa daño en área 1 turno después de su lanzamiento. F = STR + INT + 1D20', 'STR + INT + 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Claymore', 'dano', 'Trampa que se activa a la distancia o cuando se pisa / golpea, ignora las defensas y causa daño perforante en un área 5x5. F = STR + INT + 3D20', 'STR + INT + 3D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Coordinación Cazador Bestia', 'buff', 'Se crea una resonancia entre alguna de sus mascotas y otorga visión compartida además de un aumento de daño de rango del 100% para usuario y mascota.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'hunter' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Sniper
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Energía del Bosque', 'pasiva', 'El Sniper puede recargar su energía más rápido en entornos boscosos, además, obtiene un dado de [Hide] al inicio de cada combate en estos entornos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Steel Crow', 'pasiva', 'El daño efectuado por el Halcón del Sniper aumenta su daño en 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Jungle Heart', 'pasiva', 'Cada ataque exitoso que realice le otorgará +1 al contado de [Jungle Heart], al llegar a 5, 10 y 15 el siguiente ataque exitoso tendrá un efecto secundario. Si se obtiene con el crítico [Vision of Falcon] se duplican los puntos ganados y se aumenta el valor a 20 puntos como máximo solo durante la duración del crítico. 5: Aumenta su potencia en 15%. 10: Se obtiene [Robo de Vida] en dicha habilidad equivalente al 40% del daño producido. 15: El ataque obtiene la categoría [Desgarrante] en físico. 20: El daño se vuelve [Penetrante].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Grito del Bosque', 'pasiva', 'Como acción sin dado ni turno, el Sniper puede realizar un grito que adelanta o retrase el turno de su Halcón en combate.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Hidden Trap', 'utilidad', 'Gastas un 2% de SP para camuflajear trampas haciendolas invisibles de los oponentes.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ankle Share', 'debuff', 'Creas una trampa que al activar aplica el estado [Stop] en el oponente durante 1 ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blitz Beat', 'dano', 'Ordenas a tu Halcón lanzar un golpe el picada que hace daño en área de 3x3, esta habilidad hace que los enemigos retrocedan 2 casillas (+1 cada 150 de DEX).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Detect', 'utilidad', 'Ordenas a tu Halcón que vuelve por el terreno para detectar a objetivos en [Hide] y revelarlos. Bloqueando dicho estado durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shock Drain', 'debuff', 'Creas una trampa que al ser activada drena SP y anula durante 2 rondas regeneraciones de SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Beast Rage', 'dano', 'El Sniper lanza flechas a gran velocidad, que son seguidas por su Halcón, realizando un doble impacto entre Sniper y mascota que realiza mucho daño a los enemigos afectados. Esta habilidad obtiene un bono de x1.5 contra seres en estado [Berserker/Confuse] y seres de clasificación [Insecto/Planta].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Wind Walker', 'buff', 'Aumenta drásticamente la AGI del jugador y su equipo en en 15%. Además, el Sniper obtiene +2 en tiradas de movimiento y esquiva, durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Vector Arrow', 'dano', 'Estado que se debe activar por habilidad. Esta habilidad permite direccionar flechas e incluso un ataque completo de este tipo. Consume SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Falcon Assault', 'dano', 'Ordenas a tu Halcón realizar un ataque que daña con categoría penetrante a un objetivo tomando la INT y DEX del Sniper como daño base.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Focus Arrow', 'dano', 'Habilidad que requiere mínimo 5 turnos (de personajes, no aplican estados como frenzy, haste o pets) en el cual se concentra para realizar un único ataque al enemigo que siempre realiza un golpe crítico a una alta velocidad de impacto. Mientras más turnos se completen, aumentará dicho daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Target On', 'dano', 'Realizas un disparo rápido al objetivo que lo marca. Haciendo que los siguientes 3 rondas de ataques básicos de flechas y habilidades de primera clase se dirigan automaticamente al objetivo. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Strafe', 'dano', 'Lanzas una única flecha en aire que se segmenta al caer realizando daño en coño a los enemigos, marcando el terreno, impidiendo que este pueda ser pisado durante 2 rondas. Solo el Sniper y su mascota puede entrar a este terreno durante las 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rainstorm', 'dano', 'Lanzas rápidamente flechas hacia el aíre, abarcando daño en una zona de 5x5 que hace mucho daño a los afectados. Esta habilidad aplica el estado [Sangrado Grave]. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Take Aim', 'buff', 'Durante 2 rondas, incrementa el porcentaje de daño crítico de su equipo en 20%. CD: 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Leghold Trap', 'utilidad', 'Usas una trampa que retrasa durante esa ronda o la siguiente el turno de acción de un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mercy of Hunter', 'dano', 'Este ataque jamas puede dar K.O a un objetivo, permitiéndole al Sniper actuar según vea conveniente. Esta habilidad cambia su daño entre el nivel del objetivo y Sniper.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Flecha Dividida', 'dano', 'Segun el ASPD del Sniper, este disparará dicha cantidad de flechas, que hasta llegar al/los objetivos, estas se dividirán doblando la cantidad original, aplicando mucho daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Vision of Falcon', 'buff', 'Aumentas tu rango de ataque en +5 casillas o +2x2 en zona. Además, incrementas durante 4 rondas tu DEX y AGI en 40%, además tu porcentaje de daño crítico aumenta en 30%. (20 NATURAL / reducible hasta 17)', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'sniper' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Ranger
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Main Ranger', 'pasiva', 'Incrementa el daño y defensas del Ranger frente a ciertos tipos de monstruos y jefes: brutos, animal, insecto y planta.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Wolf Mastery', 'pasiva', 'Aumenta el daño realizado con su [Lobo]. A su vez, permite su montura utilizando sus habilidades con naturalidad. Además, incrementa los efectos de sus habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Trap Research', 'pasiva', 'Incrementa el daño realizado por habilidades de trampa en un 20% y sus efectos también.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Animal Rage', 'pasiva', 'Incrementa el daño en un 10% hasta un 50% por veces consecutivas de ataque de las mascotas sin fallo. Además, obtienen la posibilidad del 20% de aplicar [Sangrado Grave] con cada aumento.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Posición Estratégica', 'pasiva', 'Si el Ranger no se mueve durante un turno, su siguiente habilidad realizada obtiene un aumento en su velocidad de impacto sobre el objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Letalidad Oculta', 'pasiva', 'Aumenta el daño del Ranger in un 15% si el objetivo no lo esta apuntando o se encuentra en [Camouflage].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Speed Arm', 'pasiva', 'Si el Ranger alcanza cierto umbral de AGI (750) y ASPD (8), sus ataques básicos tienen 10% de hacer un disparo doble por flecha usada.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Tracking Shot', 'debuff', 'El Ranger dispara una flecha especial que "marca" al enemigo y aumenta la probabilidad de que sea alcanzado por ataques de aliados o de las mascotas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aimed Bolt', 'dano', 'Realiza un único disparo cargado durante 4 turnos (no aplican turnos extras ni pets) hacia un objetivo. Si un objetivo se encuentra inmobil o incapaz de moverse, el daño se duplica, eliminando el estado alterado si lo tuviese. Además, el daño de la hablidad incrementa o se reduce según el tamaño del objetivo. Siendo el tamaño neutro el tamaño del propio Ranger.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Arrow Storm', 'dano', 'Libera una diluvio de flechas rápidas que caen sobre una zona determinada de 7x7 haciendo mucho daño. Además, esta habilidad saca de [Hide] y marca a los enemigos, ignorando la precisión de la siguiente habilidad del Ranger. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Camouflage', 'buff', 'Entra en un semi estado de [Hide] incrementando tu ATK y STR durante la duración hasta salir del propio estado, además si se usa con [15+] incrementa el porcentaje de crítico en un 15%, sin embargo, reduce la defensa en un 15%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('No Limits', 'buff', 'Un estado que aumenta exageradamente el rango del Ranger durante 2 rondas. CD: 4 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fear Breeze', 'dano', 'Al activar esta habilidad, el Ranger lanza de forma pasiva con un [25%] más flechas según su ASPD adicionando daño extra a sus habilidades.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ranger Call', 'utilidad', 'El Ranger realiza un llamado que invoca o llama a sus mascotas, pudiendo elegir si ambas o solo una de ellas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Keen Nose', 'utilidad', 'Revelas unas de tus trampas, permitiendo utilizar una habilidad de mascota en adición.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Warg Dash', 'utilidad', 'Das la orden a tu lobo de desplazarse rápidamente en una dirección, mediante una corrida o un salto violent.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Warg Strike', 'dano', 'Le ordenas a tu lobo avalanzarse sobre el objetivo rápida y violentamente sobre el objetivo aplicando daño, haciendo que este caiga al suelo y sea incapaz de desplazarse mientras esta siendo atacado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Warg Bite', 'dano', 'Tú lobo lanza un feroz mordisco que aplica [Inmobilizado] sobre el objetivo afectado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Electrick Shock', 'debuff', 'Electrocutas una trampa o una flecha para aplicarle [Inmobilizado] a un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Changer Trap', 'utilidad', 'Permite cambiar el atributo del monstruo a uno de los siguientes elementos: fuego, agua, viento y tierra; en una zona de 5x5.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Detonate', 'dano', 'Explota una trampa en una zona de 7x7, aplicando daño y el efecto propio de la trampa.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Critical Shot', 'dano', 'El Ranger realiza un disparo con precisión mortal que tiene una probabilidad del 25% de ser un crítico garantizado. Si la habilidad es exitosa, el siguiente ataque del Ranger aumenta su daño en un 20% durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rapid Barrage', 'dano', 'Lanza una serie de flechas de rápido movimiento en una línea recta hacia varios enemigos, causando daño moderado a cada uno de ellos. Esta habilidad se vuelve más efectiva cuando el Ranger está en [Camouflage].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Wind Cutter', 'dano', 'Una habilidad elemental en la que el Ranger dispara una flecha cargada con viento que golpea a todos los enemigos en una zona de 3x3, con un 15% de probabilidad de aplicar [Aturdimiento] por 1 ronda. La habilidad puede aumentar en daño si el objetivo está marcado por el halcón.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hawk Shoot', 'buff', 'El halcón realiza un disparo certero desde lo alto con sus plumas, aumentando su daño en un 30% y asegurando que el siguiente ataque del Ranger tenga un 50% de probabilidad de crítico. [18+] Además de CD: de 4 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Howl of Warg', 'buff', 'El lobo emite un aullido poderoso que aumenta la velocidad de ataque de todos los aliados cercanos en un área de 3x3 por 2 turnos, además de otorgarles un 10% de resistencia adicional a los efectos de aturdimiento y control de masas. Esta habilidad no afecta al Ranger.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Warg Mark', 'dano', 'El lobo marca a un enemigo, haciendo que el siguiente ataque del Ranger inflija [25%] más daño. El marcado dura 2 turnos. Si el objetivo marcado es eliminado, la habilidad puede ser reutilizada inmediatamente.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Voley Arrow', 'dano', 'Lanza una serie de flechas rápidas hacia un enemigo, causando daño en 3 impactos rápidos. Cada impacto tiene una probabilidad del 15% de aplicar [Sangrado V] que causa daño adicional durante 2 turnos. El daño aumenta según la AGI del Ranger. Si no se aplica Sangrado en el primer impacto, el daño total de la habilidad aumenta en un 25% por cada impacto fallido.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Piercing Strife', 'dano', 'Dispara una flecha con tal fuerza que atraviesa a los enemigos en línea recta. Esta flecha causa daño a todos los enemigos en su camino (hasta un máximo de 3 enemigos) y reduce su defensa en un 20% durante 2 rondas. Además rompe defensas y escudos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ranger''s Eye', 'dano', 'El Ranger se enfoca intensamente en su objetivo, haciendo que el siguiente disparo sea mucho más preciso y potenciado. El ataque realizado en el siguiente turno ignora la evasión del objetivo y tiene un 20% más de daño. CD: 3 Rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Nature''s Boon', 'cura', 'El Ranger sacrifica un [15%] de su SP para aplicar una zona de curación natural para sus mascotas y el mismo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Devastating Shot', 'dano', 'El Ranger carga una flecha cargada con una enorme cantidad de energía, disparándola con una fuerza increíble. Este disparo aplica [Sangrado VII] e [Inmobilizado] al objetivo por 2 rondas. Y tiene un 50% de aplicar [Stun] por 1 ronda entera. Además atraviesa múltiples enemigos. El daño de esta habilidad se multiplica por x3 contra monstruos grandes y jefes. [20 NATURAL E IRREDUCIBLE].', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Ranger''s Soul', 'buff', 'El Ranger se envuelve en un velo de velocidad y agilidad. Aumenta su evasión y velocidad de ataque en +20% durante 4 rondas. Además, por cada ataque que falle, obtiene un 10% de aumento adicional en evasión por el resto de la habilidad. CD: 2 Veces por combate. [1 NATURAL E INALTERABLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'ranger' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Beaster
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Conocedor de la Fauna', 'pasiva', 'El Beaster ya tiene un conocimiento básico o supocisión de la crituatura con la que va a pelear, esta misma debe clasificar como (Animal/Monstruo/Bestia) para que funcione.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Grito del Bosque', 'pasiva', 'Como acción sin dado ni turno, el Sniper puede realizar un grito que adelanta o retrase el turno de sus mascotas en combate.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerza Unida', 'pasiva', 'Todos los bonos que reciba el Beaster se replican en sus mascotas en un 50%. Menos los turnos extras. Aumenta los daño de las bestias en 15%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Beast Over', 'pasiva', 'El Beaster tras haber lanzado su dado, hace que su mascota lo tome sin afectar el propio turno de la misma.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Bestia Añadida', 'pasiva', 'Se agrega una habilidad al Beaster por cada nueva mascota que obtenga. Además, aumenta en 5% su probabilidad de daño crítico en sus bestias, con un máximo del 35%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Second Service', 'pasiva', 'Las mascotas tienen un 30% de probabilidad de volver a realizar sus ataques en el mismo turno.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Beast Trap', 'buff', 'Consumiendo una de sus trampas, el Beaster le otorga dicho efecto al siguiente ataque básico u habilidad exitosa de su mascota.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chill Out', 'cura', 'El Beaster entra en un estado de calma, purificando su cuerpo de algunos estados alterados. (Posion, Confuse, Chaos, Bleed y Berserker).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Jungle Heal', 'cura', 'Creas un remedio natural que se utiliza para curar o eliminar algun estado alterado de tus mascotas, aliados o en ti mismo. La misma tiene diversos materiales a necesitar según lo que se quiera hacer. Aumentar la categoría de los ingredientes aumenta su eficacia. Cura: +1 Planta | +1 Agua | +1 Hierba Roja. (Cura 15% del HP), Cura SP: +1 Planta | +1 Agua | +1 Hierba Azul. (Cura 10% del SP), EStado: +1 Planta | +1 Agua | +1 Aditamento del estado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('¡Ven aquí!', 'utilidad', 'Permite aplicar un TP a la mascota del Beaster a un máximo de 5 casillas de lejanía del mismo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Force of the Beaster', 'buff', 'El Beaster aumenta la fuerza de sus mascotas, haciendo que sus ataques reduzcan la VdM de sus enemigos durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Heavy Rain', 'dano', 'Ordenas a tu mascota atacar al/los objetivos, mientras tanto, tu lanzas una flecha que se dispersa al caer en área de 4x4 haciendo mucho daño. [15+] Esta habilidad según el ataque de la mascota, tendrá un efecto secundario, además de [Sangrado Grave] por las flechas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hungry Beast', 'buff', 'Aplicas [Robo de Vida] durante 3 rondas a tu mascota del 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Traspaso de Malenergia', 'cura', 'El Beaster absorbe los estados alterados de sus mascotas reduciendo el malus a la mitad. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Side By Side', 'dano', 'Cada ataque del Beaster, aplicará un daño básico de una de sus mascotas y viceversa. Estado de 3 rondas and CD de 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Beast Mirror', 'utilidad', 'El Beaster hace una ilusión falsa sobre una de sus mascotas, dando la ilusión de que existen 2 Beaster en combate, le permite utilizar sus habilidades con una reducción del 50%. Se puede hacer en viceversa El estado dura 2 rondas. CD: 3 rondas. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blazing Show', 'dano', 'A tu al rededor disparas rápidamente flechas en todas las direcciones mientras que tu mascota te apoya con uno de sus ataques reduciendo la reacción del oponente. Aplica daño [Caótico] y si es critico, es [Desgarrante] en físico. [18+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Alpha Force', 'buff', 'Gastas un 30% de SP [Incurable] durante 4 rondas, para activar el estado [Alpha] en tus mascotas, lo cual aumentará drásticamente todos las estadísticas (+50%) y daños (+30%). Además de obtener +2 en sus dados durante 3 rondas. Este estado les otorga una nueva apariencia y atributo. [20 NATURAL E IRREDUCIBLE)', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'beaster' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Combat Ranger
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Paso Suave', 'pasiva', 'Si el Combat Archer cuenta con una flecha especial, este puede sacrificar la flecha para imbuir su cuerpo con el efecto de la flecha. El efecto desaparece tras realizar una acción concreta u ofensiva.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Concentración de Arquero', 'pasiva', 'El Combat Archer ha desarrollado sus sentidos y mejora su movimiento y reacción a corto-mediano rango de distancia.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Doble Salto', 'pasiva', 'El Combat Ranger tiene la capacidad de realizar un doble salto.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Flecha Extraviada', 'dano', 'Mediante una finta de un flechazo cercano, lanzas golpes al objetivo que hace retroceder 2 casillas al afectado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Asalto de Impacto', 'dano', 'Te acercas velozmente hacia un objetivo para realizar diversos golpes y finiquitar el ataque con un flechazo a una zona del cuerpo que aplica [Debilitado].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dive Kick', 'dano', 'Utilizando tus piernas, lanzas diversas patadas a un objetivo acompañado de flechazos con tu ballesta. La cantidad de flechas se ve afectado por tu ASPD.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Back Strike', 'dano', 'Estado de counter. Si recibes un ataque por la espalda, tienes un 100% de probabilidad de realizar un contrataque con tu cuerpo o ballesta, en otras situaciones, solo un 30%. Dura 3 rondas. CD: 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Low Kick', 'dano', 'Cargas durante como mínimo 3 turnos en tu cuerpo una patada que al terminar la carga, se abalanza sobre un objetivo para dar un potente ataque. En este ataque se puede cargar la energía que posea el usuario y los efectos de flecha.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Tornilladora', 'dano', 'En vez de lanzar flechas con tu arma, lo haces con tu cuerpo. Dependiendo de como sea lanzada la flecha, puedes aplicar un efecto diferente: [Fear, Paralasis, Quemadura, Congelado, Sangrado y Anclado]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Spinning Blow', 'dano', 'Lanzas un ataque con una extremidad con mucha fuerza asemejando a la punta de una flecha que penetra escudos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Crescent Arrow', 'dano', 'Lanzas una flecha cargada que al impactar, genera un combo de ataque similares a puñetazos y patadas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fallen Forest', 'dano', 'Al caer o al estar en el suelo, el Combat Ranger gira a gran velocidad para atacar o desviar ciertos proyectiles.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Archer Strike', 'dano', 'Lanzas golpes utilizando la punta de la flecha para aplicar [Sangrado].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rising Falcon', 'dano', 'Realizas un voltetera que te envía al aire, allí, expulsas de tu cuerpo energía y flechas en cono hacia los enemigos para aplicar daño y efectos según la energía usada junto a las flechas.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'combat-ranger' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Marksman
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Empowered Arrows', 'pasiva', 'Aumenta la potencia de los ataques con flecha según su uso. Cada 2 ataques exitosos aumenta la potencia de la siguiente habilidad de flecha en un 10%. El aumento se pierde al fallar dos ataques de flecha.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Resistencia Agresiva', 'pasiva', 'Al atacar se crea una barrera que reduce un determinado porcentaje del daño a recibir. Esta barrera se elimina al recibir un impacto u habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Pirueta Evasiva', 'pasiva', 'Al ser atacado y fallar la defensa, el Marksman tiene la capacidad de evadir ciertos tipos de ataque mediante una pirueta o reducir un tercio del daño. De 8 a 15 solo se reduce un tercio el daño, de 16 a 20 se evade el ataque. No aplican bonificadores de dado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Covering Fire', 'dano', 'Dispara flechas mientras saltas hacia atrás. Durante esta habilidad, si un objetivo te golpea, obtienes un dado de contraataque, además de ser incapaz de ser tumbado o anclado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bolt Burst', 'dano', 'Lanzas flechas en todas las direcciones para dañar a la mayor cantidad de enemigos posibles.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Vector Arrow', 'dano', 'Estado activable que permite modificar la curvatura y direccion de las flechas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Critical Boost', 'buff', 'Estado que aumenta en un 30% la posibilidad de golpe crítico durante 3 rondas. CD: 5 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Adaptación del Ambiente', 'utilidad', 'El Marksman entra en un estado de [Hide] que le permite estar oculto de sus oponentes. Durante este [Hide] su velocidad no se ve reducida y sigue las restricciones del resto de [Hide] base.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blink Mark', 'utilidad', 'Marcas el lugar donde te encuentras actualmente. Usa la habilidad nuevamente para regresar a ese lugar al instante. La marca se consume una vez teleporteado de nuevo. Esta marca puede ser anulada de diferentes formas. Puedes realizar esta marca en aliados y para aliados. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rain Blow', 'dano', 'Lanzas tus flechas a gran velocidad sobre un oponente que al ser dañado, recuperas un 20% del daño realizado a tu HP o SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Marksman Ship', 'buff', 'Estado. Ignoras la mitad de armadura o escudo que tenga el enemigo. El estado se coloca sobre el enemigo. Durante 5 rondas. CD: 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Snipe Shot', 'dano', 'Cargas cuidadosamente un ataque de flecha para disparar a un enemigo que tiene un 20% de ser [Perforante]. Además, que hace retroceder al objetivo en 5 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bolt Surpus', 'buff', 'Incrementa la cantidad de golpes de flecha x2 en cada ataque de este tipo realizado a coste de un 5% de tu SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sharp Eyes', 'utilidad', 'Durante 2 rondas, puedes observar los puntos débiles de tus oponentes para aplicar más daño. Además con [16+] puedes compartir esta vista a tu party durante 1 ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ilusion Step', 'dano', 'Creas una copia de ti gastando un 20% de tu SP para engañar a tus oponentes. Esta copia solo hace la mitad del daño que harías normalmente y su ASPD también se ve reducido en esta regla. Al ser atacado, la copia desaparece. [13+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Flecha Ilusoria', 'dano', 'Generas una flecha especial gastando un 10% de tu HP para dispararla sobre un objetivo u zona (4x4) para crear una ilusión sobre los afectados que los junta y reduce en -4 sus dados de defensa contra ti. Si un objetivo víctima de este estado te ataca, obtienes un +1 en defensa y un dado de contrataque. Dura 3 rondas. [18+]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'marksman' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Sentinel
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Soul Arrow', 'pasiva', 'Permite materializar flechas utilizando tu energía para dispararlas gastando un 0.5% de tu SP por flecha. Además, puedes crear una [Flecha Alma] gastando un 5% de tu SP, esta flecha ignora defensas, escudos y armaduras, aplicando daño verdadero, además de ser más resistentes que otras flechas. La energía gastada para esta flecha no se recupera en acciones simples.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Hacedor de Trampas', 'pasiva', 'Tienes la capacidad de crear y colocar trampas en el escenario. Obtienes al inicio de cada combate la capacidad de colocar trampas en el escenario. [10+: 1 trampa, 14+: 2 trampas, 17: 3 trampas, 20: 4 trampas].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Reckless Prey', 'pasiva', 'Cada ataque exitoso del Sentinel, reduce un 5% la capacidad evasiva del objetivo. No aplica para basicos, solo habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Flechas Malditas', 'pasiva', 'Permite la capacidad de utilizar maldiciones e imbuirlas en tus flechas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Assault', 'pasiva', 'Permite el uso de habilidades tipo asalto. Las cuales se ejecutan en estado de [Hide] utilizando el arco y flecha para realizar diferentes movimientos y efectos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cardinal Torrent', 'debuff', 'Permite marcar los puntos cardinales del cuerpo para aplicar estados alterados según los puntos dañados.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Painkiller', 'cura', 'Gastas un % de tu SP para eliminar estados alterados negativos que poseas. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Soul d'' Mark', 'dano', 'Al haber impactado un ataque, creas una marca sobre ese objetivo mediante un [Soft Defense]. Esta marca hace que cualquier daño que reciba el objetivo aplique a su alma y/o espíritu. 4 rondas. CD: 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('No Presence', 'buff', 'Ocultas tu presencia y entras en un estado mejorado de [Hide] que te permite atacar en este estado a cambio de gastar un 15% de SP por ronda. No cuenta como habilidad de ocultación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Guided Arrow', 'dano', 'Utilizas tu [Soul Arrow] que persiguen al objetivo hasta impactarlo. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Deluge Assault', 'dano', 'Ataca a los enemigos cercanos con tu arco, luego suelta una [Soul Arrow] para atacar a los enemigos en un rango más amplio. Al acertar aumenta el alcance de la [Soul Arrow].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Curseweaver', 'debuff', 'Condensas la bendición del Bosque Profundo para aplicar las maldiciones en forma de flecha, sin aplicar daño, mas si los efectos de la misma.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Burst Assault', 'dano', 'Ataca a los enemigos cercanos con tu arco, luego suelta una [Soul Arrow] para atacar a los enemigos en un rango más amplio. Centras la potencia en el ataque con arco para asestar un potente golpe a corta distancia que siempre es crítico.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Torrent Assault', 'dano', 'Ataca a los enemigos cercanos con tu arco, luego suelta una [Soul Arrow] para atacar a los enemigos en un rango más amplio. Imbuye el arco con el poder de infligir la maldición debilitante a los enemigos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ancient Astra', 'buff', 'Se conjura la bendición del bosque profundo para obtener el poder del [Ancient Astra] que mejora las habilidad otorgando los efectos [Deluge - Burst - Torrent] a las habilidades de flecha (No críticos desde Marksman en adelante). Además, sí se carga el estado con un [20] se libera un aluvión de [Soul Arrows] malditas que dañan a los oponentes en un 8x8. Dura 5 rondas. CD: 3 rondas. [15+]. - Deluge: Aumentan los hits por habilidad. - Burst: Aumenta la potencia y rango, aplicando daño [Desgarrante], pero consume flechas extras. - Torrent: Permite la capacidad de encadenar habilidades de flecha básica.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Paso de las Sombras', 'utilidad', 'Mediante un [Hard Defense] te mueves rápidamente para realizar una acción, dejando una imagen residual que actua como "copia". [18+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Guard Breaker', 'debuff', 'El Sentinel se deshace de todas sus [Soul Arrow] de un mínimo de 5, para reducir a 0% todas las defensas de un objetivo y vuelves el siguiente ataque hacia el objetivo en un daño crítico y verdadero. Además, hasta efectuar el daño, el Sentinel pierde la capacidad de crear nuevas [Soul Arrow] así como de realizar acciones críticas, a su vez, la defensas durante la habilidad bajan a la mitad e impide ser protegido. [1 Natural sin reducción de dado]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]'),
('Disidia Paranormal', 'buff', 'El Sentinel gasta el 50% de su SP para entrar en un estado fantasmagorico en el cual a todos sus daños se les agrega el tipo Espiritual/Psiquico/Necrotico según lo decida el Sentinel; se debe especificar el tipo de daño al inicio de cada ronda, además, ignora escudos y defensas. Durante este estado, el Sentinel es inmune a habilidades de categoría físico. Puedes realizar durante la duración como acción pasiva, la acción de poseer a un objetivo y controlarlo en una tirada Soft Defense. Duración de 6 rondas. Durante el tiempo de uso, el alma del Sentinel se liga a la del objetivo controlado. [20 Natural e Irreducible]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'sentinel' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('archer', 'Maestría de Arco y Flecha', 'Maestría de Arco y Flecha', null::text, 'Otorga la maestría en el uso y conocimiento del arco y la flecha. Además, brinda el bono del [0.5%] por nivel.'),
('hunter', 'Maestría en trampas', 'Maestría en trampas', null::text, 'Confiere el conocimiento en el uso, identificación , creación y desactivación de trampas.'),
('sniper', 'Maestría en Ballesta (Sniper)', 'Maestría en Ballesta', null::text, 'Otorga maestría en este tipo de arma. Además aumenta en [0.5] el daño de nivel.'),
('sniper', 'Afinidad con Animales', 'Afinidad con Animales', null::text, 'Los animales no te detectan como un peligro. Además, eres capaz de entender a los animales y monstruos del bosque.'),
('ranger', 'Instinto del Depredador', 'Instinto del Depredador', null::text, 'El Ranger detecta la presencia de enemigos en un radio extendido. Aumenta la precisión contra enemigos ocultos o en estado evasivo en un 30%. Además, le permite reaccionar antes a emboscadas o ataques sorpresa.'),
('ranger', 'Sincronía Natural', 'Sincronía Natural', null::text, 'Cuando el Ranger ataca, sus mascotas obtiene un 20% de daño adicional en su siguiente ataque básico o habilidad si ataca al mismo objetivo. Cuando el Ranger está en Camouflage, las mascotas ganan un 30% más de daño adicional.'),
('ranger', 'Cazador de Guerra', 'Cazador de Guerra', null::text, 'El estar en batalla contra multiples objetivos, incrementa sus daños en un 20%.'),
('beaster', 'Afinidad con Monstruos', 'Afinidad con Monstruos', null::text, 'Los animales ahora podrán seguirte. Los monstruos no te atacaran institivamente al inicio. Además, eres capaz de entender a los animales y monstruos del bosque.'),
('beaster', 'Domesticador', 'Domesticador', null::text, 'Permite domesticar a los animales, bestias y monstruos, incluso, a las personas con un bono de dado de CHR igual a +2.'),
('beaster', 'Boticario', 'Boticario', null::text, 'Confiere conocimientos sobre medicamentos en general y cierto grado de enfermería. Permite crear medicina natural.'),
('combat-ranger', 'Maestría en Combate Cercano', 'Maestría en Combate Cercano', null::text, '0.5 a puño / patada limpia.'),
('combat-ranger', 'Maestría en Ballesta (Combat Ranger)', 'Maestría en Ballesta', null::text, '0.5 en el daño de ballesta.'),
('combat-ranger', 'Acrobata', 'Acrobata', null::text, 'Aumenta tus tiradas de flexibilidad y en actos de acrobacia. Reduce el daño que se obtenga por caída.'),
('combat-ranger', 'Escala', 'Escala', null::text, 'Tu personaje sabe como escalar y obtiene beneficio en su tirada sobre esta acción.'),
('marksman', 'Sigilo +', 'Sigilo +', null::text, 'Aumenta bastante tu capacidad de sigilo.'),
('marksman', 'Botín', 'Botín', null::text, 'El Marksman al finalizar cada combate, obtiene dinero por derrotar a un objetivo. Asimismo, puede cobrar recompensar de manera automatica.'),
('sentinel', 'Bendecido del Bosque Profundo', 'Bendecido del Bosque Profundo', null::text, 'Mediante este ritual el Sentinel es capaz de adherirse a las sombras y mejorar su escondite. Además, debido a su bendición, obtiene una mejora de +2 en ataque y defensa en entornos naturales. Así como la capacidad de hablar con animales e ignorar dados negativos de carisma con razas del bosque. A su vez, tu velocidad obtiene una mejora considerable en entornos boscosos, oscuros o naturales.'),
('sentinel', 'Ojos del Más Allá', 'Ojos del Más Allá', null::text, 'Tus ojos ahora perciben de forma completa aquello que la vista común no es capaz de percibir. Puedes ver espíritus, auras, almas y ciertas intenciones malignas.')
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
where o.slug in ('archer', 'hunter', 'sniper', 'ranger', 'windhawk', 'trapper', 'trickster', 'beaster', 'beast-master', 'beast-ruler', 'combat-ranger', 'marksman', 'wind-sneaker', 'anemos', 'sentinel', 'pathfinder')
order by o.nivel, o.nombre;
