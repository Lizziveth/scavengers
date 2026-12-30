-- datos 05. Lo que añade la hoja de King Edevane
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Rock Blast', 'dano', 'Básicas',
'Lanzas grandes peñascos de roca a un enemigo. (Dmg: Tu Str Total)', null, false),
('Rock Armor', 'buff', 'Básicas',
'Armadura de roca que aumenta mucho tu defensa física pero reduce tu velocidad '
'en un 50%.',
null, false),
('Natura Love', 'pasiva', 'Natura',
'Dos partes de tu cuerpo se consumen para ganar 2 elementos dominados. (Fuego y '
'Luz)',
null, false),
('Vanish', 'dano', 'Natura',
'(18+) Hasta (2+1 por cada 300 de Int) de veces por día puedes lanzar un rayo '
'de luz que desvanece lo que toca. (No puede desvanecer a otros enemigos a '
'menos que se cante con la intención de matar y o purificar)(Cuando un enemigo '
'es golpeando, recibe disable (no puede realizar skills ni acciones completas) '
'durante 1d6 turnos y recibe 15% de hp como daño)(20% de Sp)',
null, false),
('Light Shield', 'buff', 'Natura',
'Puedes crear escudos de luz para protegerte o redirigir cualquier tipo de luz. '
'(Como si fuera una lupa)(5% por Escudo en Campo)',
null, false),
('Neo Natura Force', 'pasiva', 'Neo Natura',
'Gastas el 25% de energía natural en caso de no contar con el elemento '
'necesario para tus skills, en caso de tenerlo este costo se reduce a 5%.',
null, false),
('Neo Natura Born', 'pasiva', 'Neo Natura',
'Tu sp se cambia por el atributo Natural Energy.', null, false),
('Neo Firelight', 'pasiva', 'Neo Natura',
'Cada vez que subes de nivel el daño de tus dos elementos principales va a '
'aumentar según tu nivel. (Tu nivel x 15 a tus daños de luz y fuego)(Se suma '
'como bono de daño extra)',
null, false),
('Neo Light', 'pasiva', 'Neo Natura', 'Eres inmune a estados alterados.', null,
false),
('Natural Canon', 'debuff', 'Neo Natura',
'Disparas un canon de energía tomando la energía natural alrededor tuyo. (Dmg: '
'los elementos tomados + tu Status de elemento mas alto)(+5 1 elemento, +10 2 '
'elementos, +15 3 elementos)(No cuesta NE si los elementos no están corruptos)',
null, false),
('Neo Spark', 'utilidad', 'Neo Natura',
'Lanzas un flash de luz que elimina todos los buff y debuff del objetivo. '
'(Requiere 15 de Tirada o Mas)',
null, false),
('Iluminación', 'buff', 'Neo Natura',
'Al tocar a un objetivo duplicas su energía pero se va reduciendo rápidamente '
'un 20% por cada turno que pasa dura una ronda y no cuenta (Frenzy, Haste, '
'similiares ni dados de pets o summons). (Requiere 12+)',
null, false),
('Purificación Corporal', 'buff', 'Neo Natura',
'Canalizas la energía del elemento aberrante, cargando con este tu cuerpo, '
'negando o inmunizando por 2 rondas, cualquier estado negativo/debuffo que sea '
'recibido o se posea. [13+]',
null, false),
('Purificación al Alma', 'buff', 'Neo Natura',
'Canaliza la energía dele elemento al interior del usuario u objetivo. Para '
'negar o inmunizar cualquier estado estado positivo/buffo que se posea. [15+] '
'SD en caso de objetivo',
null, false),
('Fuerza Pura', 'buff', 'Neo Natura',
'Activas este estado, para aumentar el daño (10%) y/o efectividad de de las '
'habilidades del portador durante 3 rondas. A las habilidades se les agrega la '
'posibilidad de aplicar con 30% [Purificación Corporal] o [Purificación del '
'Alma]. [18+]',
null, false),
('Pureza Mental', 'utilidad', 'Neo Natura',
'Lanzas un rayo de luz hacia un objetivo para que este entre en un estado de '
'paz y calma, contemplando la pureza de la vida, impidiendo que este ataque '
'durante 2 rondas. [12+]',
null, false),
('Pureza', 'buff', 'Neo Natura',
'Fusionas ambos elementos (Luz y Fuego) obteniendo un buff/estado que durante 6 '
'rondas tus skill de cualquier elemento no van a tener costo y cada vez que '
'lanzas una skill se va a duplicar. (Skill Mágica de Categoría Aberrante: '
'Juntas tus elementos de Neo Desire para crear uno nuevo)(Requiere 20 de Tirada '
'o Mas)(Critico)',
null, true),
('Transformación Ancestral', 'debuff', 'Neo Natura',
'Canalización de 5 rondas (20 natural irreducible) Libera el poder del espíritu '
'ancestral. (Reducido a 3 rondas gracias al dofus)',
null, true),
('Transformación Ancestral (Forma Hibrida)', 'debuff', 'Neo Natura',
'Canalización de 4 rondas (20 natural irreducible) Libera el poder del espíritu '
'ancestral. (Reducido a 1 ronda gracias al dofus)',
null, true),
('Adaptación Atmosférica', 'pasiva', 'Avatar',
'Permite adaptarse a la atmosfera del ambiente en el que se encuentre.', null,
false),
('Swirl', 'utilidad', 'Avatar',
'Permite mover a un objetivo en el campo de batalla.', null, false),
('Viento Elíseos', 'utilidad', 'Avatar',
'Permite levantar mediante viento a los compañeros para que estos no toquen el '
'suelo.',
null, false),
('Wind Sky', 'dano', 'Avatar',
'Libera una pequeña ráfaga de viento que causa daño igual a la [AGI] del '
'elementalista.',
null, false),
('Impulso del Viento', 'buff', 'Avatar',
'Permite otorgar [Bendición del Viento] a un aliado a costa del SP del '
'elementalista.',
null, false),
('Water Shot', 'dano', 'Avatar',
'Realiza un disparo de agua que daña al objetivo. (D20+Sab)', null, false),
('Water Veil', 'cura', 'Avatar',
'Utilizas el agua de tu extremidad para curar HP propio o aliado. SAB+(STAT '
'MAYOR>*2)',
null, false),
('Oleada', 'utilidad', 'Avatar',
'Lanzas una ola de agua para empujar a los enemigos.', null, false),
('Inundación', 'utilidad', 'Avatar',
'Lanzas una ola que daña con fuerza a los enemigos.', null, false),
('Llovizna', 'dano', 'Avatar',
'Lanzas agua en el campo de batalla para disminuir el daño de fuego en un 40% y '
'generar una pequeña llovizna.',
null, false),
('Torbellino', 'utilidad', 'Avatar',
'Creas un torbellino sobre un enemigo que le va restando vida en cada turno.',
null, false),
('Burbuja', 'cura', 'Avatar',
'Creas una burbuja de agua que cura algunos estado alterados y un poco de HP y '
'SP. Se puede usar para respirar bajo el agua, de uso prolongado en aliados, '
'cuesta un % de SP del Elementalista. (Debilitacion, Scorching, Cansancio)',
null, false),
('Drown Touch', 'utilidad', 'Avatar',
'Generas una burbuja de agua ahoga al rival durante 5 turnos. Si no escapa de '
'la habilidad, se ahogara.',
null, false),
('Negación Terrenal', 'utilidad', 'Avatar',
'Permite al elementalista ignorar cualquier efecto de terreno que tenga el '
'campo sobre sí. Habilidades en área no cuentan.',
null, false),
('Pressure Manipulation', 'buff', 'Avatar',
'Permite aumentar la presión atmosférica para dificultad para respirar. [15+] '
'[5 Niveles - Pies] Lvl 1: 1-15 / 30-45 / 45-60 / Te manda al suelo / Aumenta '
'la dificultad de respiración. Se mide por pies.',
null, false),
('Oxidación', 'buff', 'Avatar',
'Permite con un 10%, romper el equipo de un objetivo. Esto aumenta con '
'[Pressure Manipulation] en 5% por nivel.',
null, false),
('Weather Ball', 'buff', 'Avatar',
'Lanza una esfera que según el tipo de clima, cambia sus propiedades y '
'potencia. En clima caluroso, aplica un aumento de daño de fuego; en clima '
'gélidos, un aumento de nieve; en lluvia, de agua, en tormenta de arena, de '
'tierra, y en tiempos de viento, aumenta su daño. (Aumento de 20%)',
null, false),
('Propulsión', 'utilidad', 'Avatar', 'Permite la propulsión tuya o de un aliado.',
null, false),
('Spiral Sphere', 'dano', 'Avatar',
'Concentras una gran cantidad de viento durante dos turnos y disparas una gran '
'esfera espiral que se abalanza hacia el enemigo a gran velocidad, al chocar '
'con algo, hace daño masivo y se expande a una zona de 3x3 haciendo un bonus de '
'daño de 30% del total al SP. [AGI + DEX]*1d10',
null, false),
('Hidro Cañón', 'dano', 'Avatar',
'Lanzas un potente chorro de agua a presión a un enemigo que hace muchísimo '
'daño.',
null, true),
('Thyphoon', 'dano', 'Avatar',
'Permite crear fuertes tornados (2) [+1 cada 300 de AGI] en el campo de batalla '
'que al colisionar unos con otros, desata un potente tifón que hace un daño '
'descomunal a todos los afectados por igual. - Aberrante Vapor:',
null, true),
('Vapor', 'pasiva', 'Avatar',
'Al juntar sus extremidades de fuego y agua, crea el elemento aberrante [Vapor] '
'el cual, permite aumentar la temperatura con vapor a un cuerpo, para generar '
'energía o fuerza. Que puede ser SP, HP, INT, DEX o STR en forma de vapor. '
'Además, de poder cambiar o traspasar el calor.',
null, false),
('Geiser', 'pasiva', 'Avatar',
'Permite generar un geiser de vapor en el campo de batalla.', null, false),
('Saturación', 'debuff', 'Avatar',
'Permite extraer humedad de un cuerpo que toque para generar vapor, '
'sobresaturando su calor.',
null, false),
('Sobrecalentamiento', 'buff', 'Avatar',
'Calienta el cuerpo del usuario en cada turno, cada vez que se usa [Saturación] '
'y consta con 3 niveles. Cada nivel aumenta la eficacia de la convención de '
'vapor a energía. Cada nivel la eficacia del traspaso y el uso de habilidades '
'de vapor. Lvl 1: en 20%. Lvl 2: 40%. Lvl 3: 60%. El estado se pierde si no se '
'usa [Saturación en 2 rondas]',
null, false),
('Vapor Condensado', 'cura', 'Avatar',
'Permite utilizar tu vapor en una nube dentro de un área determinada dejando '
'caer una lluvia de calor latente que aplica Quemadura, Escaldado, haciendo que '
'no puedan regenerar HP ni SP por 3 rondas, además de aplicar daño igual a la '
'cantidad de vapor utilizada para la condensación (SP) + 3d20. (Aumenta el Area '
'en 1x1 cada 5% de sp gastado)(Area maxima: 8x8)',
null, false),
('Steam Eruption', 'dano', 'Avatar',
'Lanza un potente chorro de agua hirviente que genera humo, además de aplicar '
'daño y quemaduras de segundo grado con 20%. [SAB+INT] + 1d15 + (SP si se '
'decide gastar como vapor)* la cantidad de [Geysers] activos en combate. '
'[Máximo 5]',
null, true),
('Lagrima Centelleante', 'cura', 'Adicionales',
'(Luz) Hechizo de luz que lanza una esfera de luz sobre el objetivo en forma de '
'gota que al caer causa daño igual a int+dex+str/2+2000 por cada 20% de vida '
'faltante del enemigo y cura 10% del daño causado.',
null, false),
('Viento Navaja', 'buff', 'Adicionales',
'(Aire) Corte de aire muy filoso que causa daño de perforación (Ignora '
'armadura)(Status de viento+1d12) puede cortar estructuras o armas.',
null, false),
('Tormenta Invernal', 'debuff', 'Adicionales',
'(Hielo) Tormenta de hielo en área que puede causar congelación. (Frozen -5 a '
'las tiradas)(30%)(Status de hielo+1d12)',
null, false),
('Cryo Walk', 'debuff', 'Adicionales',
'Tras activar esta habilidad, el jugador deja un camino congelado con su '
'caminar/correr. Si alguien pisa el camino recibe [Escarchado].',
null, false),
('Brisa', 'dano', 'Adicionales',
'Liberas viento sobre un objetivo que permite posicionarlo o moverlo sin causar '
'daño o efecto. (Máximo 3 casillas desde su posición original)',
null, false),
('Tornado de Viento y Fuego', 'utilidad', 'Adicionales',
'(Int+Agi)x1d6 (Si cae 1 se vuelve 3)', null, false),
('Dragon Elemental Gigante', 'utilidad', 'Adicionales', '(Int+Elemento Usado)',
null, false),
('Dragon Bielemental', 'utilidad', 'Adicionales',
'(Elemento Usado+Elemento Usado)x4', null, false),
('Mirror Light', 'buff', 'Adicionales',
'Creas un light shield frente a ti apuntando hacia otro que creas en el cielo '
'sobre el objetivo y creas otro unos metros mas arriba del objetivo para '
'reflejar/potenciar y lanzas un rayo de luz al primer light shield para '
'potenciar/concentrar la luz hacia el hacia el segundo light shield '
'redirigiéndola hacia el tercero para concentrarla/redirigirla aun mas según la '
'situación. (Carisma+5% de tu int por escudo+3d20)(+1d20 por cada rayo de luz '
'extra)',
null, false),
('Windrill Breaker', 'dano', 'Adicionales',
'Utilizas lazos de viento y viento cortante para formar un taladro de viento '
'cortante. [AGI* turnos de carga del jugador]*Lazos usados [Max 10](Aplica Daño '
'Perforante)',
null, true),
('Falsk Vitalitet', 'cura', 'Adicionales',
'Utilizando este raro elemento, lanzas una cura falsa a un objetivo, curando '
'una cierta cantidad de daño, pera luego de 1 turno, esta cura se niege, y se '
'aplique como daño hacia el objetivo. [13+]',
null, false),
('Sana Herid', 'utilidad', 'Adicionales',
'Utilizas el elemento Wakfu para aliviar dolencias y dolores del cuerpo. (No '
'estados alterados)(fatiga, cansancio, hambre, etc.)(Tiene sus detalles de '
'cuanto)',
null, false),
('Essensen of Light', 'debuff', 'Adicionales',
'Condensas frente a ti una carga de elemento luz, que se lanza hacia un '
'objetivo [Flecha-Lanza] o algun objeto con punta, que al impactar con un '
'objetivo, puede negar o reducir la eficacia de un estado positivo que posea.',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'elementalista';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Spiritual Power', 'pasiva', null,
'Esta skill te permite almacenar espíritus dentro de tus katanas, cada skill '
'consume [15%] de SP y recuperas [5%] de SP cuando no usas una skill de katana. '
'- [Ahora] Cada skill consume [5%] si utiliza al espíritu mayor cuesta [20%]. '
'Si no usas espíritus de rama recuperas un [10%]',
null, false),
('Spirit Blade', 'dano', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, causando que una espada fantasma (invisible ante la vista) se '
'presente para desenvolver cortes cometidos a un objetivo. [Daño: 1500 + Buffo]',
null, false),
('Binding Darkness', 'dano', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, enviando una ola de espíritus oscuros aulladores que someten al '
'objetivo. [Daño: (Str + Int)/2]',
null, false),
('Verse of Oblivion', 'cura', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, enviando susurros y lamentos de muertos que drenan la energía del '
'objetivo. [Recupera el daño, daño de Spirit Blade]',
null, false),
('Rain Of Wisdom', 'utilidad', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, provocando una lluvia de lágrimas de almas celestiales que recobran '
'el HP del objetivo. [INT+AGI/2+d6]',
null, false),
('Cloud Sea Curse', 'utilidad', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, liberando un fantasma de niebla translúcida que restaura estados '
'anormales (Sleep, Deep sleep, Posion, Heridas graves, Sangrado, Curse, Stune, '
'Stone, Theist/Creyente) y ocasiona el defecto [Sangrado] en enemigos.',
null, false),
('Purifying Breeze', 'buff', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, del cual otorga +Def. y +Def. Mág. mediante el uso de ebullición en '
'la fuerza vital. [Escala con Str Natural * 5](Duracion: 3 Rondas)',
null, false),
('Doomed Aspirations', 'dano', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, de éste surge un vórtice vacío de oscuridad y luz que provoca los '
'estados 50% [Confusión] y 30% de [Infierno] en los objetivos del área. '
'[13+](Confusion: 50% de atacarte a ti mismo x 2 rondas)',
null, false),
('Sanguine Blossom', 'dano', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, donde se reproduce un limbo que consume estragos a través de la ira; '
'pierdes -10% de HP a cambio de sangrados en el objetivo (causa 50% del daño '
'realizado). [Requiere tirada +15]. Fórmula especial: [(STR + INT + 1d6) / 2]',
null, false),
('Ethernal Embrace', 'cura', null,
'Técnica que permite el desenlace del espíritu que yace en la katana del '
'usuario, otorgando curación física y mayor agilidad. [Otorga "Haste": Que '
'duplica los turnos ofensivos y defensivos.] [Cura: (STR)+1d6] [Dura 2 rondas] '
'[15+] [CD: 2 rondas]',
null, false),
('Raging Inferno', 'dano', null,
'Una técnica que libera el espíritu en la katana del usuario, que persigue a '
'los vivos como una banda de llama azul, esta flama tiene una fórmula especial '
'al ser tu critico. Debes impactar físicamente (Hacer daño espiritual en '
'general) a un enemigo por un corte espiritual antes, permite sellar espíritus '
'en tus espadas. [Su fórmula es Int + Fue + Agi + Sab + 6d6]',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'samurai';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Espíritu mayor', 'pasiva', null,
'El Shogun obtiene un espíritu mayor que puede manifestar para usar sus skills. '
'El espíritu tiene HP y SP la combinación de stats del usuario.',
null, false),
('Prosgre', 'pasiva', null,
'El Shogun obtiene 1 punto de status por cada alma obtenida que se suma '
'directamente a alguno de sus 3 status más bajos.',
null, false),
('Apnema Espiritual', 'pasiva', null,
'El shogun alimenta a su espíritu mayor con almas menores aumentan su hp total '
'en 1 y la de su espíritu en 2 por alma. Cada 10 niveles aumenta '
'exponencialmente. [60: 1 y 2/// 70: 5 y 10/// 80: 50 y 100/// 90: 150 y 300// '
'100: 300 y 600/// 110: 300+...]',
null, false),
('Resonancia Espíritu - Usuario', 'pasiva', null,
'Al obtener una tirada igual al espíritu mayor se puede generar esta resonancia '
'para combinarse y desbloquear el hechizo Resonancia total.',
null, false),
('Espiritualismo', 'pasiva', null,
'Cuando el shogun obtiene almas puede almacenarlas para obtener puntos '
'espirituales [5 puntos por alma] que puede utilizar para aumentar de forma '
'falsa sus estadísticas. Los puntos de recuperan fuera de combate.',
null, false),
('Tolerancia espiritual', 'pasiva', null,
'El shogun obtiene una armadura espiritual que le otorga su espíritu mayor. '
'[50% de HP y SP falso para el Shogun] [100% de HP y SP para el espíritu]',
null, false),
('Manifestación', 'utilidad', null,
'El shogun puede manifestar a su espíritu para que lo acompañe en la batalla. '
'Puede usar tus habilidades. [15+]',
null, false),
('Sharim', 'dano', null,
'El shogun puede manifestar una parte de su poder espiritual con sus aliados '
'otorgándoles bonus a su resistencias o a sus daños en 10%. [+1% por cada 1000 '
'puntos de stats]',
null, false),
('Resonancia total 5+', 'buff', null,
'El espíritu mayor se manifiesta físicamente alrededor del shogun y le otorga '
'su poder al 100% transformándose en una armadura espiritual que varía según el '
'espíritu utilizado.',
null, false),
('Shogun Court', 'debuff', null,
'Realizas un corte manifestando tu poder espiritual que reduce el SP de los '
'enemigos impactados. [STR+4D6]. El SP cortado equivale al 5% que es incurable, '
'además de irrenegerable durante 4 rondas. Se puede stakcear hasta un máximo '
'del 30%, pero no se reinicia el contador de rondas.',
null, false),
('Spiritual Charge', 'utilidad', null,
'El shogun sacrifica su turno para recargar sus puntos espirituales y obtiene '
'un -5 en su siguiente tirada.',
null, false),
('Soul Pact', 'buff', null,
'El shogun liga su alma a un compañero otorgándole 50% de una de sus '
'estadísticas a costo de su turno. [15+] Solo se activa durante esa ronda '
'completa. Al gastar un 20% puede ceder hasta un máximo de 70%. Si gasta un 30% '
'puede hacerlo con 3 estadísticas. No se puede otorgar stats falsos. Además, al '
'declarar utilizar el efecto del 30% se aplica un CD del mismo durante 4 rondas.',
null, false),
('Rugid', 'cura', null,
'El shogun manifiesta parte del poder de su espíritu mayor lanzando un aura a '
'su alrededor que otorga regeneración de 30% de HP o SP a sus aliados durante 1 '
'turno. Es el jugador quien elige si a un aliado o enemigo, causa daño igual a '
'su [INT x 1d20 a los enemigos].',
null, false),
('Blessid', 'utilidad', null,
'El shogun manifiesta parte del poder de su espíritu mayor anulando el turno de '
'1 objetivo u otorgándole una acción instantánea [15+] En caso enemigo, se '
'adjunta a un SD.',
null, false),
('Brahma', 'dano', null,
'Manifiestas el poder de tu espíritu mayor creando una onda espiritual que '
'empuja a los enemigos utilizando tu fuerza como daño. Puedes empujar aliados. '
'Aplica x2 a enemigos espirituales.',
null, false),
('Retractism', 'debuff', null,
'El Shogun manifiesta el poder de su espíritu mayor atrayendo a todos los '
'objetivos en la zona y anclándolos durante 3 turnos además, recibes una '
'reducción del 30% de cualquier daño recibido (en tu turno de defensa de esa '
'ronda). Los objetivos anclados no pueden utilizar habilidades de '
'desplazamiento. [10+]',
null, false),
('Empactum Ran', 'utilidad', null,
'El Shogun manifiesta el poder de su espíritu mayor calmando las malas '
'intenciones y guardándolas en un alma vacía que puede utilizar en otra ronda '
'como un bonus de +3 a una tirada suya o de un aliado. [8+]',
null, false),
('Kumaris', 'utilidad', null,
'El shogun manifiesta el poder de su espíritu mayor adaptando una de las skills '
'de sus aliados acomodándola en un alma vacía para después liberarla de forma '
'potenciada en un 80%. [15+] [Se puede usar como preparación] Tras liberarse se '
'toma un CD de 3 rondas.',
null, false),
('Diss''harma', 'utilidad', null,
'Manifestando el poder de su espíritu mayor el Shogun puede revelar las trampas '
'y a los enemigos escondidos revelando su alma y otorgándoles un -5 durante 2 '
'turnos.',
null, false),
('Enfrantis', 'dano', null,
'El espíritu del Shogun se manifiesta atacando directamente con un rayo de '
'energía espiritual utilizando su hp como daño. Te resta el hp usado. [15+]',
null, false),
('Coperatim', 'dano', null,
'El shogun manifiesta el poder de su espíritu mayor otorgándoselo a un aliado '
'para que este manifieste sus skills durante 2 rondas. Si la skill consume '
'algo, se te gastará a ti. Si recibe daño, el daño va al Shogun. No puedes usar '
'skill que requieran de tu espíritu mayor en ese tiempo. [15+]',
null, false),
('Meditación', 'cura', null,
'El Shogun puede consumir la mitad de sus puntos de alma para recuperar 20% de '
'SP.',
null, false),
('Sabiduría', 'dano', null,
'El shogun puede utilizar su espíritu mayor para crear una marca de debilidad '
'en un objetivo causando 100% de daño extra de la próxima fuente de daño. [15+]',
null, false),
('Esperanza', 'cura', null,
'Cuando el Shogun está por debajo del 10% de su HP o SP puede ocultar a su '
'espíritu mayor durante x rondas para curarse. [10% por ronda] [Tiene un 50% de '
'fallo]',
null, false),
('Magnaminidad', 'buff', null,
'El Shogun puede aumentar durante 5 rondas sus tiradas en +5 sacrificando 30% '
'de HP y SP.',
null, false),
('Voluntad Espiritual', 'utilidad', null,
'El Shogun puede manifestar a su espíritu mayor para obtener defensas '
'elementales en un 20%.',
null, false),
('Purezi', 'debuff', null,
'El Shogun puede manifestar su poder espiritual para purificar los estados '
'alterados de sus aliados [Sangrado, Maldición, Cristalización, Cansancio, '
'Anclado, Debilitación, Escarchado, Pollo, Sapo, Teísta y Ateo].',
null, false),
('Espejismo', 'dano', null,
'El Shogun puede manifestar a su espíritu mayor para realizar un espejismo de '
'un rival, el Shogun toma su forma durante 5 rondas usando sus habilidades y '
'objetos en una forma espiritual. [Se puede cancelar cuando quiera, el daño es '
'la mitad de la unión de los 2 stats más bajos del Shogun] [18+]',
null, false),
('Juicio espiritual', 'utilidad', null,
'El Shogun desafía a un objetivo a una pelea espiritual y ambos pasan al plano '
'espiritual donde el espíritu del shogun se manifiesta y empieza el combate en '
'un 1 vs 1 que dura 5 rondas, si el Shogun derrota al enemigo, obtiene la mitad '
'de sus características durante 5 rondas.',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'shogun';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Lenguaje de Hada', 'utilidad', null, 'Sabes hablar el idioma Feerico.', null,
false),
('Caracteristica Ferica', 'pasiva', null,
'Un sonido relajante se emite alrededor de ti (aura de 1x1) +10 carisma.', null,
false),
('Druidcraft', 'debuff', null,
'Susurrando a los espíritus de la naturaleza, creas uno de los siguientes '
'efectos dentro del alcance: 1.- Creas un pequeño e inofensivo efecto sensorial '
'que predice cuál será el clima en tu ubicación durante las próximas 24 horas. '
'El efecto puede manifestarse como un orbe dorado para cielos despejados, una '
'nube para lluvia, copos de nieve que caen para nieve, etc. Este efecto '
'persiste durante 1 ronda. 2.- Instantáneamente haces florecer una flor, abrir '
'una vaina de semilla o florecer un capullo de hoja. 3.- Creas un efecto '
'sensorial instantáneo e inofensivo, como hojas que caen, una ráfaga de viento, '
'el sonido de un animal pequeño o el leve olor a mofeta. El efecto debe caber '
'en un cubo 2x2 4.- Instantáneamente enciendes o apagas una vela, una antorcha '
'o una pequeña fogata.',
null, false),
('Fuego Ferico', 'debuff', null,
'Cada objeto en un area de 6x6 pies dentro del alcance está delineado con luz '
'azul, verde o violeta (a su elección). (1 vez x dia)(Duracion 3 rondas) - '
'Cualquier criatura en el área cuando se lanza el conjuro también se destaca en '
'la luz si falla una tirada de Defensa (soft defense) Mientras dura, los '
'objetos y las criaturas afectadas arrojan una luz tenue en un radio de 1x1 '
'pies. - Cualquier Ataque contra un objetivo afectado por la luz se realiza con '
'ventaja (tiras 2 veces y tomas el dado mas alto)',
null, false),
('Agrandar/Reducir', 'buff', null,
'Haces que una criatura o un objeto que puedas ver dentro del alcance se haga '
'más grande o más pequeño durante la duración. Elige una criatura o un objeto '
'que no se use ni se transporte. Si el objetivo no está dispuesto, puede hacer '
'una tirada de Defensa. Si tiene éxito, el hechizo no tiene efecto. Si el '
'objetivo es una criatura, todo lo que viste y lleva cambia de tamaño con él. '
'Si cae KO una criatura afectada vuelve a su tamaño normal de inmediato. (1 vez '
'x dia)(Soft Defense)(Duracion: Hasta que caiga KO) - Agrandar: El tamaño del '
'objetivo se duplica en todas las dimensiones y su peso se multiplica por ocho. '
'Este crecimiento aumenta su tamaño en una categoría, de Mediano a Grande, por '
'ejemplo. Si no hay suficiente espacio para que el objetivo duplique su tamaño, '
'la criatura u objeto alcanza el tamaño máximo posible en el espacio '
'disponible. Hasta que finalice el conjuro, el objetivo también tiene ventaja '
'en las tiradas de Fuerza y en las tiradas de defensa. Las armas del objetivo '
'también crecen para coincidir con su nuevo tamaño. Mientras estas armas se '
'amplían, el ataque del objetivo con ellas inflige 1d20 de daño adicional tanto '
'con ataques como con skill. (Ventaja en tiradas de fuerza y defensa: tiras 2 '
'veces tomas el mas alto) - Reducir: El tamaño del objetivo se reduce a la '
'mitad en todas las dimensiones y su peso se reduce a una octava parte de lo '
'normal. Esta reducción disminuye su tamaño en una categoría, de Mediano a '
'Pequeño, por ejemplo. Hasta que finalice el conjuro, el objetivo también tiene '
'desventaja en las tiradas de Fuerza y en las tiradas de defensa. Las armas del '
'objetivo también se encogen para coincidir con su nuevo tamaño. Mientras estas '
'armas se reducen, los ataques del objetivo con ellas infligen 1d20 menos de '
'daño (esto no puede reducir el daño por debajo de 1). (Desventaja en tiradas '
'de fuerza y defensa: tiras 2 veces tomas el mas bajo)',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'hada';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Dofus Purpura', 'utilidad', null,
'Gracias al poder del dofus el fuego de Ignemikhal pasa a Fuego Primordial.',
null, false),
('Ignemikhal', 'pasiva', null, 'Duplica los stats del usuario.', null, false),
('Purificación', 'pasiva', null,
'Al entrar en el estado de canalización y tras la transformación este recibe '
'purificación cada ronda liberando cualquier estado alterado en el usuario y '
'sus alrededores. (Area: 3x3)',
null, false),
('Ignemikhal Spirit', 'pasiva', null,
'El espíritu del legendario dragón Ignemikhal aumenta la vida y sp del usuario '
'en función a su int y su Fuerza. (+4000 hp cada 400 de int, +7000 sp cada 400 '
'de str tras la transformación)',
null, false),
('Aura Ígnea', 'pasiva', null,
'El espíritu otorga un aura ígnea de Fuego Primordial que quema todo su '
'alrededor. (Int como damage)(Area 2x2)(Por influencia del dofus purpura el '
'daño aumenta a [INT+SAB+STR])',
null, false),
('Transformación Completa', 'debuff', null,
'20 natural irreducible (canalización de 1 ronda) El Elementalista se '
'transforma durante 10 rondas en el dragón legendario Ignemikhal.',
null, true),
('Dragon Ignemikhal', 'pasiva', null,
'Lanza purificación y restauración al hp y sp del usuario. Además recibe una '
'reducción del 100% de daño mágico (tiene sus detalles) y un aumento de daño a '
'sus skills de fuego y luz de un 100%.',
null, false),
('Purpurina', 'pasiva', null,
'El dragón Ignemikhal Tras recibir un daño a distancia aumenta sus daños de '
'forma infinita. (2% por impacto a distancia Max -)',
null, false),
('Flama Ingemikhalica', 'cura', null,
'El dragón lanza una potente flama de 4x4 que causa el estado Vanish (declara '
'intención) además de 100% de anti-curación. (Por influencia del dofus purpura '
'aumenta su zona de 4x4 a 8x8) ((INT * 3)+(Valor de Luz * 3))+STR+DEX',
null, false),
('Flama purificadora', 'utilidad', null,
'El Dragon Ignemikhal puede usar esto en aliados y enemigos, lanza purificación '
'en los aliados o dispell en los enemigos.',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'ignemikhal';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Modo Senjin (Cuchillas)', 'dano', null,
'En esta forma, Sanctuketsu desarrolla unas cuchillas que sobresalen por todo '
'su cuerpo. También desarrolla dos cuchillas más largas en cada mano y pies que '
'sirven para atacar de forma directa.',
null, false),
('Oceanic Rush', 'dano', null,
'Te lanzas a gran velocidad pasando todos tus status a agilidad golpeando con '
'tus navajas y cortando al enemigo desde diversos ángulos. (Requiere +18 en '
'Tirada)(Dmg:Status x2)',
null, false),
('Rainbow Canon', 'debuff', null, '(Dmg:Status x10)(Critico Irreducible)', null,
true),
('Rainbow Glade', 'buff', null,
'(Dmg:Status x2)(Requiere todos tus buffos activos)(Aplica Daño Perforante, '
'Contundente y Desgarrador)(Critico Irreducible)(Desgarrador: 20%) - Tercera '
'Forma: Absorbe estadisticas segun el elemento con el que pegues. Da 1500 de '
'mdef y 2000 de def. En cualquier momento puedes aumentar por ronda 1 de tus '
'stats en 200. Puedes consumir el aumento de alguna de tus estadisticas para '
'ganarlo como armadura o para usarlo como potenciacion en ataques. (Cada 400 de '
'stats usados en armadura se multiplica x10) Las cuchillas generadas ahora son '
'extendibles.',
null, true),
('Dominacion Absoluta', 'debuff', null,
'Sanctuketsu es capaz de dominar todas las fribras vivas de combate en el area, '
'pudiendo dominar asi otras prendas basadas en Fibras Vivas como las Prendas '
'Divinas, neutralizando sus poderes y transformaciones y dejando a sus usuarios '
'físicamente paralizados. - Cuarta Forma (Forma Definitiva): - Quinta Forma '
'(Forma de Control Completo)(Forma Corrompida):',
null, true)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'sanctuketsu';


