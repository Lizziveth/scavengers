-- datos 07. Fits de las tres hojas
insert into public.fits (nombre, tipo, origen_id, stat, peso, efecto)
select d.nombre, d.tipo, o.id, d.stat, d.peso, d.efecto
from (values
('Fisicoculturismo', 'estadistica', null, 'STR', 1,
'Si un golpe físico no pasa del 5 % de tu Vida, el daño es 0 y puedes '
'contraatacar. Cargas tu peso × 2,5.'),
('Stamina', 'estadistica', null, 'STR', 1,
'No te fatigas mucho al realizar acciones y te cansas menos.'),
('Reacción natural', 'estadistica', null, 'STR', 1,
'+30 % de ataque con elementos a los que no eres afín, +10 % con los que sí.'),
('Movimiento rápido ++', 'estadistica', null, 'AGI', 1,
'Te mueves más rápido. Para reaccionar, tienen que superar tu tirada.'),
('Manos rápidas', 'estadistica', null, 'AGI', 1, '+1 de ASPD.'),
('Meditación', 'estadistica', null, 'DEX', 1,
'Calma tus emociones, además de los bonos de Concentración +.'),
('Armadura ósea', 'estadistica', null, 'CNS', 1,
'+20 % de reducción de daño físico. Puedes evitar el daño por cortes.'),
('Piel tosca', 'estadistica', null, 'CNS', 1,
'+3 % de reducción del daño mágico, elemental y espiritual.'),
('Fuerza energética', 'estadistica', null, 'INT', 1,
'+50 % de potencia en ataques mágicos, elementales y espirituales.'),
('Cambio elemental', 'estadistica', null, 'INT', 1,
'Suma el 50 % de tu elemento más alto al usar otro. Dura 3 rondas y descansa 2.'),
('Ingenio', 'estadistica', null, 'INT', 1,
'Mejora las tiradas de INT y los puzzles.'),
('Prospección', 'estadistica', null, 'LCK', 1, '+5 en las tiradas de drop.'),
('Reducción crítica', 'estadistica', null, 'LCK', 1, '[efecto del fit]'),
('Carismático', 'estadistica', null, 'CHR', 1,
'Usas el bono de carisma como un extra en tus acciones.'),
('Reliquias familiares', 'estadistica', null, 'SAB', 1,
'Afecta a los recuerdos con tu familia y su historia.'),
('Destino familiar', 'estadistica', null, 'SAB', 1,
'Da una misión o un destino especial con tu familia.'),
('Mono', 'estadistica', null, 'AGI', 2,
'Te permite hacer acrobacias más fácilmente y ser más flexible.'),
('Destreza avanzada', 'estadistica', null, 'DEX', 2,
'Aumenta el daño de una habilidad a distancia (no melee) en 30 %.'),
('Excepcional', 'estadistica', null, 'INT', 1,
'Aumenta un fit con su uso diario tras 30 niveles.'),
('Reducción de tirada crítica', 'estadistica', null, 'LCK', 1,
'Disminuye el dado para poder ejecutar una acción crítica: −1 cada 30 niveles.'),
('Stamina +', 'estadistica', null, 'STR', 1,
'Te fatigas aún menos al realizar acciones.'),
('Maratón', 'estadistica', null, 'STR', 1,
'Estás en buen estado físico incluso sin haber comido o dormido por días.'),
('Movimiento rápido', 'estadistica', null, 'AGI', 1,
'Te mueves de forma más rápida.'),
('Movimiento rápido +', 'estadistica', null, 'AGI', 1,
'La brecha entre la reacción del enemigo y tu velocidad disminuye.'),
('Concentración', 'estadistica', null, 'DEX', 1,
'Puedes concentrarte más de lo normal.'),
('Concentración +', 'estadistica', null, 'DEX', 1, 'Te concentras aún más.'),
('Destreza', 'estadistica', null, 'DEX', 1,
'Aumenta el daño de una habilidad a distancia (no melee) en 15 %.'),
('Resistir', 'estadistica', null, 'CNS', 1,
'Puedes sobrevivir a un −1 de HP y te cansas menos.'),
('Resistir +', 'estadistica', null, 'CNS', 1, 'Puedes sobrevivir a un −10 de HP.'),
('Prota', 'estadistica', null, 'CHR', 1,
'Los demás te notan más agradable. Puedes evangelizar a los malos con facilidad '
'y obtener aliados.'),
('Prota avanzado', 'estadistica', null, 'CHR', 1,
'Permite sacar un power-up eventual.'),
('Intuición', 'estadistica', null, 'SAB', 1, 'Te permite intuir la situación.'),
('Brazo derecho, tierra', 'clase', 'elementalista', null, 1,
'Aumenta la resistencia al daño fisico en 0.1% por nivel del usuario, y desde '
'el nivel 101 en adelante, pasa a 0.5 por nivel: 18% Actualemtne'),
('Brazo izquierdo, fuego', 'clase', 'elementalista', null, 1,
'Quema todo lo que toca, imunidad a freeze, capacidad de absorber el fuego.'),
('Natura Love', 'clase', 'elementalista', null, 1,
'Dos partes de tu cuerpo se consumen para ganar 2 elementos dominados. (Tierra '
'y Fuego)'),
('Armonía elemental', 'clase', 'elementalista', null, 1,
'Al usar un elemento que no es de mi afinidad cuesta 5% menos usarlo y otorga '
'un +1 con cada 50 de sabiduria base y la combinación 100 de cualquier otra '
'estadística elemental (Obtenido pq sense god de navidad) (actualmente +4) '
'[Máximo 4]'),
('Neo Natura Born', 'clase', 'elementalista', null, 1,
'Tu sp se cambia por el atributo Natural Energy.'),
('Obsidian', 'clase', 'elementalista', null, 1,
'Permite el control de lava y obsidiana Transforma las skills de roca en '
'obsidiana así como otorgar un -10% de daños recibidos'),
('Moldeamiento', 'clase', 'elementalista', null, 1,
'Te permite crear figuras y objetos varios con roca u obsidiana'),
('Sentido sísmico', 'clase', 'elementalista', null, 1,
'Otorga una visión especial mientras estés pisando el terreno [Mejorado - Puedo '
'sentir incluso con botas]'),
('Extremidad Temporal', 'clase', 'elementalista', null, 1,
'Sacrificas tu pierna derecha para obtener la capacidad de manejar el elemento '
'Tiempo (Otorgado por Nox, Semi Dios Xelor), Otorga imunidad a retiradas de '
'turno y de tirada, además de otorgar la habilidad de [Haste] Una vez por '
'combate durante 3 rondas'),
('Extremidad Gravedad', 'clase', 'elementalista', null, 1,
'La vuelve inmune al anclaje y a ser estabilizada, excepto por efecto propio.'),
('Maestría Elemental', 'clase', 'avatar', null, 1,
'Permite la maestría y armonía de todos los elementos base como si de su '
'elemento afín se tratasen. Permite la unión más sencilla de la unión de dos '
'elementos para la creación de uno aberrante. Además, permite la adaptación de '
'un elemento avanzando a su versión [NEO] [AVATAR] Requisito: tener todos los '
'stats superior a 700 y que estén iguales.'),
('Maestría en espadas', 'clase', 'dark-crusader', null, 1,
'De ello depende la comprensión en el dominio con espadas. [Desde nivel 90]'),
('Excomulgado', 'clase', 'dark-crusader', null, 1,
'El Dark Crusader al haberle fallado a la religión fue excomulgado. Revierte '
'todas las habilidades de [Crusader] a una versión oscura y corrupta. A su vez, '
'niega la entrada del personaje a lugares santos de la iglesia católica.'),
('Revelación', 'clase', 'dark-crusader', null, 1,
'El Dark Crusader es inmune a efectos CHR, manipulación y otros por parte de '
'seres santos o la iglesia. Sin embargo, recibe un 20% más de daños de ataques '
'de atributo [Holy] (El elemento "luz" en forma solitaria no tiene un aumento '
'de daño contra la clase].'),
('Camino de la Corrupción', 'clase', 'dark-crusader', null, 1,
'Permite persuadir con un +1 a las personas de tomar decisiones malvadas. [2 en '
'FG]'),
('Maestría en guadaña y hoz', 'clase', 'dark-crusader', null, 1,
'Confiere maestría en el uso del arma conocida como guadaña o el arma hoz. '
'[0.5%] por nivel. [Desde lvl 100]'),
('Vida a oscuras', 'clase', 'dark-crusader', null, 1,
'Ignora efectos basados en carisma (Miedo, Charm, Fear, etc) según tu voluntad '
'y nivel. Algunos efectos serán reducidos. Se mantiene el efecto de '
'[Revelación]. Además, aumenta [Camino de la Corrupción] en +2.'),
('Darkness Strength', 'clase', 'dark-crusader', null, 1,
'Permite utilizar espadas de dos manos en una sola a coste de aumentar en un '
'punto el coste de ASPD.'),
('Virilidad', 'raza', 'yopuka', null, 1,
'El yopuka es recio por naturaleza y un maestro en el control de su fuerza, por '
'eso, puede distribuir su fuerza para usarla en un ataque más poderoso. (es '
'decir, usar el 75% de fuerza en un hechizo, añade un 25% de su fuerza en el '
'siguiente ataque, si el siguiente decide usar también el 75%, el siguiente '
'tendrá el 50% de su fuerza aumentada etc...)'),
('Potencia', 'raza', 'yopuka', null, 1,
'Cada golpe o ataque efectivo le da al yopuka una cantidad fija de Potencia, la '
'potencia aumenta los daños infringidos en 5% (Máximo 100% de daños '
'infringidos) Al llegar al máximo de potencia, tus próximos 2 ataque tienen un '
'50% de daño aumentado. Potencia se reduce a la mitad al final de cada turno '
'del yopuka.'),
('Demostración', 'raza', 'yopuka', null, 1,
'Para un yopuka, un combate es como un espectáculo en el que ser la estrella. '
'Esto le permite ser mas poderoso contra enemigos que recién hayan entrado al '
'combate (15% mas de daños contra enemigos con el 65% de su vida o más) Además, '
'al finalizar un combo o hacer un ataque ultra poderoso tiene un 20% de '
'probabilidad de que los enemigos se asombren y le aplaudan.'),
('Intimidación', 'raza', 'yopuka', null, 1,
'Cuando el yopuka asesina o derrota a un enemigo, los demás contrincantes se '
'sienten abrumados por su poder, por lo que el primer enemigo al que el Yopuka '
'ataque después, tiene un -2 en defensas contra el durante 2 rondas.'),
('Mano a Mano', 'raza', 'yopuka', null, 1,
'Todas las skills que no utilicen un arma permiten el uso de fits que aumenten '
'el daño de los ataques básicos'),
('Combos', 'raza', 'yopuka', null, 1,
'La mayoría de hechizos del Yopuka pueden usarse con un dado pequeño a menos '
'que se indique lo contrario, cuando un golpe ha impactado, el Yopuka puede '
'tirar otra vez para encadenar otro ataque e intentar formar un combo, '
'dependiendo del aspd y la agilidad del yopuka, el enemigo puede o no '
'defenderse de los ataques posteriores, los ataques encadenados deben tener '
'consistencia, y la sucesión correcta de varias habilidades dan varios efectos '
'al Yopuka o sus aliados (solo el GM tiene conocimiento de sus efectos)El '
'yopuka puede descubrir combos fuera de combate. El yopuka puede usar 2 o más '
'ataques con un mismo dado si el dado lo permite.'),
('Guerreros sin cerebro', 'raza', 'yopuka', null, 1,
'El Yopuka no se la piensa en ningún momento, su inteligencia es limitada, por '
'lo que tiene una penalización al momento de realizar tiradas de inteligencia, '
'lógica y Puzzles. Pero tiene un bonus en todas las tiradas que tengan que ver '
'con fuerza y velocidad.'),
('Herbolaria', 'natural', null, null, 1,
'Conocimiento de las plantas y sus efectos.'),
('Orientación', 'natural', null, null, 1,
'Tienes conocimientos básicos sobre como orientarte. [ORBE]'),
('Mecánica Xelor', 'natural', null, null, 1,
'Permite la creación de relojes imbuidos capaces de retener magia y hechizos '
'xelor, tambien se pueden transformar en Sinistros e Hydrulillas sin gastar NE '
'ni dado. [Mejorable]'),
('Lenguaje demoníaco para principiantes', 'natural', null, null, 1, '120/120'),
('Bendición de Xelor', 'natural', null, null, 1,
'Puedo mejorar mecanismos de nivel sin materiales a costo de sp'),
('Bendición del dios yopuka', 'natural', null, null, 1,
'Divide la int, reduce un 30% la sab, y lo añade a str x 1.2. No se puede '
'dividir la fuerza por nada (ataques basicos pegan sin /3)'),
('Maestría de arco y flecha', 'clase', 'archer', null, 1,
'Otorga la maestría en el uso y conocimiento del arco y la flecha. +0,5 % por '
'nivel.'),
('Maestría en trampas', 'clase', 'hunter', null, 1,
'Confiere el conocimiento en el uso, identificación, creación y desactivación '
'de trampas.'),
('Quincy maestra', 'raza', 'quincy', null, 1, '[efecto del fit]'),
('Cooperación', 'natural', null, null, 1,
'Aumenta ligeramente la sensación de confianza y trabajo en equipo del jugador.'),
('Afinidad Elemental', 'natural', null, null, 1, 'Controlar Elementos.'),
('Fuerza Elemental', 'natural', null, null, 1, 'Usarlos con Potencia.'),
('Flujo Elemental', 'natural', null, null, 1, 'Para Sacar Skills.'),
('Entendimiento', 'natural', null, null, 1,
'Permite aprender cosas practicando a diario.'),
('Entendimiento del Lector', 'natural', null, null, 1,
'Permite aprender cosas leyendo.'),
('Haki del Rey', 'natural', null, null, 1,
'Es una forma rara de Haki que permite al usuario ejercer su propia fuerza de '
'voluntad sobre los demás. Otorga la percepción de ser visto como un '
'conquistador, gobernante o apto a rey. La capacidad de afectar a alguien '
'depende de que el usuario de Haki tenga una mayor fuerza de voluntad que la '
'persona contra la que se está utilizando. Cuanto mayor sea la brecha de poder '
'entre ambos, más fácilmente sucumbirá la víctima. Aquellos con una voluntad '
'más fuerte pueden resistir o incluso ignorar los efectos de este Haki. Otorga '
'todos los efectos e inmunidades de los fits anteriores (Menos los bonos de '
'tirada).'),
('Brazo Derecho (Fuego Primordial)', 'clase', 'elementalista', null, 1,
'Quema todo lo que toca. Imunidad a freeze. Capacidad de absorber el fuego.'),
('Brazo Izquierdo (Luz)', 'clase', 'elementalista', null, 1,
'Puedes moldear la luz. Inmunidad a ceguera.'),
('Pierna Izquierda (Viento)', 'clase', 'elementalista', null, 1,
'Moldear el viento. Puedes volar sin gastar SP. Eres inmune a cualquier debuff '
'que incluya decremento de velocidad.'),
('Pierna Derecha (Agua)', 'clase', 'elementalista', null, 1,
'Inmune al ahogamiento. Moldear el agua.'),
('Natura Light', 'clase', 'elementalista', null, 1,
'Reduce el Consumo del Elemento Luz al 10%.'),
('Natura Fire', 'clase', 'elementalista', null, 1,
'Reduce el Consumo del Elemento Fuego al 10%.'),
('Katana Mastery', 'clase', 'samurai', null, 1,
'Esta skill aumenta el daño mágico y físico de las skills de katana, además de '
'aumentar su resistencia a los espíritus. [10%]'),
('Avistamiento de Espíritus', 'clase', 'shogun', null, 1,
'Te permite ver a los espíritus en el lugar de forma normal. Asimismo, puedes '
'ver auras.')
) as d (nombre, tipo, origen, stat, peso, efecto)
left join public.origenes o on o.slug = d.origen;

