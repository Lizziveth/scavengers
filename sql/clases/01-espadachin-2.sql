-- Swordman y sus evoluciones, parte 2 de 2. Se puede ejecutar más de una vez
-- Redimido
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Resiliencia', 'pasiva', 'Al sufrir un ataque o estado alterado el usuario obtiene un bono de tirada contra esa acción (+1). Con skills de daño se reduce el daño (10%) y con skills de estados se reduce el porcentaje de existo de esta (15%).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Emancipación', 'pasiva', 'El redimido obtiene una liberación, pues tiene autonomía para eleguir el tipo de sus daños, permite hacer que sus daños pasen de físicos a mágicos y viceversa.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Iugum Dimitere', 'pasiva', 'Contra adversarios de un nivel mayor el Redimido obtiene bonos que aumenta Destreza, Constitución, Agilidad, Suerte y Sabiduria en +200. Y le otorga un +10% de daño adicional. (No puede ser otorgado mediante R.A.)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Camino', 'pasiva', 'El redimido debe continuar su camino de redención, si cumple con su pauta de camino, una de las tres versiones sube de nivel (Máx 5). Cada nivel aplica bonificaciones. Seguir el camino (FTW): El Redimido se provoca un reto que escoge él mismo como preparación (Si no lo hace, el GM lo puede hacer, siempre y cuando sea justo). Por cada ronda en la que se logre cumplir el reto otorga un aumento de SAB y CAR de +20 además de curar 2% de HP por nivel (Cada nivel se acumula). Se stackea al no cumplir el reto. Al nivel 5 llega a camino encontrado, lo que le otorga un escudo que lo protege de la siguiente habilidad que le impacte. (CD: 2 turnos, si se vuelve a llegar a nivel 5, se recupera el escudo). Llevar a alguien al camino (LSTW): Los aliados pueden entrar al reto del Redimido, si el/los aliados cumplen el reto recibe un 10% de STR e INT del Redimido. Desviarse del camino (SFTW): Si el Redimido no cumple su reto propuesto, aumenta el contador de Desviarse del camino y recibe un 10% de daño extra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Liberación', 'cura', 'El Redimido manifiesta su voluntad y otorga la liberación de un estado alterado que pueda obstaculizar su acción. (Tiene sus detalles) [8+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Reencuentro', 'buff', 'El Redimido se teletransporta para recibir el daño de un aliado, recibiendo un 10% más de daño. Si la distancia supera las 12 casillas, el daño incrementa a un 20%. Esta habilidad abarca todo el escenario.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Redimėre Corpus', 'buff', 'El usuario sacrifica una cierta cantidad de HP y SP a un aliado. Otorga el doble de lo que sacrificó. No puede sacrificar ni su AC ni Armadura, solo su vitalidad. Egida de Voluntad si aplica para este caso.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Redimiré Abilys', 'buff', 'El usuario sacrifica 5 activas como pasivas, para repartirlas entre sus aliados. Si esta solo, obtiene un escudo que lo protege de 5 hits. Puede aplicar el estado sobre sí mismo. (No puede otorgarse a si mismo)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Magicis Emptio', 'buff', 'El Redimido sacrifica un % de STR para obtener la mitad del porcentaje como resistencia mágica.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Confractus Catena', 'buff', 'El Redimido rompe sus límites para otorgarse a si mismo +2 aspd y +500 de INT a cambio de desactivar su regeneración de HP y SP y obtener incurable lvl 10. Dura 3 rondas, CD: 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Manumisión', 'dano', 'El Redimido busca la liberación de sus enemigos causando daño perforante, pero aplicando un -30% de potencia a los mismos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Atrium', 'dano', 'El Redimido lanza un corte manifestando su voluntad que causa INT o STR + (Alguna otra estadistica). Dependiendo de la estadistica, ataca a la defensa especifica utilizando el sufijo de esta. [CD: 2 rondas] (10% SP)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Atrium: AGI', 'dano', 'Mutihit (Mitad del ASPD).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Atrium: DEX', 'dano', 'Distancia y proyectil.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Atrium: CNST', 'buff', 'El daño lo transforma en armadura.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Atrium: LCK', 'dano', 'El daño se vuelve crítico.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Atrium: CHAR', 'buff', 'Remueve armadura o estados de protección.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Atrium: SAB', 'dano', 'Hace daño espiritual.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sphaera', 'utilidad', 'Manifiesta su voluntad en forma de esfera alrededor de si mismo o de un objetivo y que aplica un efecto segun la estadistica que aplique utilizando el sufijo del mismo. (10% SP. Area de 3X3 rango alrededor del usuario para la habilidad en objetivos. Duración: 3 rondas.)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sphaera: STR', 'buff', 'Crea un campo de fuerza que bloquea ataques fisicos. (Tiene sus detalles)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sphaera: AGI', 'buff', 'Aumenta o reduce el asdp en 1. Se comparan las agilidades. (Tiene sus detalles)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sphaera: DEX', 'dano', 'Hace que el próximo ataque que tenga como objetivo a la esfera sea 50% más fuerte o eficaz.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sphaera: CONS', 'buff', 'Otorga robo de vida o aplica (Quemadura de voluntad) por 3 rondas pierda o recupere HP. El enemigo recibe incurable de nivel 3 (-30%).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sphaera: INT', 'buff', 'Crea un campo de fuerza mágica que bloquea ataques mágicos. (Tiene sus detalles)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sphaera: LCK', 'buff', 'Utilizado en un aliado otorga 30% de probabilidad de critico. En enemigo le reduce el daño critico en 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sphaera: CHR', 'utilidad', 'Intercambia el mayor status con el menor.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sphaera: SAB', 'cura', 'Sobre ti o un aliado aplica una cura igual a la SAB + Otra estadistica (Menos INT o STR). En enemigos aplica el daño de SAB+ STR o INT. (2x2) (Cura critica 16+)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Catena', 'debuff', 'Sobre un objetivo y la estadistica tiene un efecto diferente. Le sirve como una cadena de voluntad. (10% SP. Área de 1x5 o 5x1 Duración: 3 rondas)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Catena: STR', 'dano', 'Hace daño físico al HP del objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Catena: AGI', 'dano', 'Se vuelve daño físico que rebota sobre un objetivo cercano (aliado o enemigo).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Catena: DEX', 'debuff', 'Reduce el rango del afectado de la siguiente habilidad en zona que tire. No se stackea.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Catena: CONS', 'debuff', 'Ancla y estabiliza al afectado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Catena: INT', 'dano', 'Causa daño mágico al SP o energía que use.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Catena: LCK', 'buff', 'Aumenta el daño critico en aliados un 20% y reduce la probabilidad de críticos en enemigos un 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Catena: CHR', 'debuff', 'Reduce las tiradas de defensa en -1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Catena: SAB', 'buff', 'Aplica disable a una skill del enemigo durante 1 ronda. En aliados aumenta las estadísticas en 5%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Redimėre Vita', 'buff', 'El Redimido sacrifica su vida y otorga 99% de HP y SP para, eliminar cualquier estado alterado negativo y debuff que posea dicho objetivo (Aliado o Enemigo). Además, le otorga el estado de [Follow the Way] en caso de que el Redimido lo posea. Tras esto, el jugador recibe Incurable de 10 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'redimido' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Corrupto
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Juramento de Odio', 'utilidad', 'Sustituye a Juramento de la Venganza. Cambio de nombre.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Payment Death', 'pasiva', 'Robas una habilidad de un objetivo al que hayas asesinado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cáotico', 'pasiva', 'El Corrupto siempre busca el caos tanto fuera como dentro del combate. Obtiene un +2 cuando declara un asesinato hacia un único objetivo [+1 cada 250 de CHR]. En caso de no realizar el asesinato, obtendrá un malus fuera de combate.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Devorador de Sangre', 'pasiva', 'Si el Corrupto bebe su propia sangre, aumenta su daño en 5% según la cantidad de sangre consumida [20% Max], si consume sangre del enemigo, reduce en -1 las defensas de este último. Aplica también en tiradas SD y HD.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Quebrador', 'pasiva', 'Existe la probabilidad de que rompas el cuerpo de tus enemigos, al hacerlo tu fuerza e inteligencia aumentan en +10 de forma permanente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Asesino Convicto', 'pasiva', 'Si termines con la vida de alguien, obtienes un porcentaje de su estadística más alta.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Voluntad Indeseable', 'pasiva', 'Muchas personas optan por fingir hasta obtener lo que quieren, el Corrupto es uno de ellos. Obtienes una [Armor Class] igual al 25% de tu HP y SP.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Presa Fácil', 'pasiva', 'Permite elegir el estado de otorgado por [Estado Caótico], pero este debe rotar.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Aniquilador', 'pasiva', 'Si aciertas un golpe contra un objetivo que esta por debajo del 10%, existe una chance de asesinarlo. No aplica contra jefes. Esta habilidad hace que en caso de ser quien baje a 0 la vida del objetivo, le apliques [Death] no [K.O].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sin Salida', 'pasiva', 'El Corrupto ha optado por un camino sanguinario y cruel, este pierde cualquier capacidad de defensa, pero obtiene +1 en sus ataques defensivos. El Corrupto se niega a huir de cualquier ataque que reciba a menos que sea capaz de ver que será derrotado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sentenciado', 'pasiva', 'Ya no hay vuelta atrás, el camino de la muerte ha sido tu elección. Si en tu primer turno, cantas la intención de matar a un objetivo, este reducirá la eficacia o potencia de sus ataques contra ti.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('A la Deriva', 'pasiva', 'Si el Corrupto cae por debajo del 10% de su HP (Aplica vida negativa) entra en el estado [BERSERKER] atacando violentamente y aumentado sus daños en un 50%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Futuro Truncado', 'pasiva', 'La esperanza de un futuro se pierde ante tus ojos. Al atacar a un objetivo dos veces, le aplicas una marca que aplica que el siguiente ataque que le realices le aplique [Incurable] solo por ese valor de daño.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sangría', 'pasiva', 'El Corrupto recupera 10% del daño efectuado hacia un oponente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Daño Mental', 'pasiva', 'Tu mentalidad se comienza a deteriorar, por ende eres propenso a sufrir daños mentales o alucinaciones, sin embargo, en este estado, tu [AGI] se incrementa exponencialmente y aumenta tu porcentaje de [Cercenar] o [Romper] el cuerpo de tus enemigos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Vanidoso', 'pasiva', 'El Corrupto obtiene pocas habilidades físicas de clase, debido a que prefiere atacar e idear violentas habilidades sobre la marcha. Permite aprender habilidades propias al entrenarlas con mayor facilidad que otras clases.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Voto Caótico', 'pasiva', 'Permite cambiar la ignorar la penalidad de Juramento de Odio, además de cambiar la modalidad y la capacadidad de retirar la máscara del Corrupto entre: Perfil Sombra: Al usarla, obtienes de forma pasiva la capacidad de aplicar [Fear] sobre un enemigo al atacarlo. Cada vez el indice de éxito de [Fear] ira disminuyendo en función a los aciertos. Con [Fear], aplicas un x1.5 de daño extra. Perfil Carmesí: Incrementas la potencia de tus reacciones "defensivas", permitiendo reflejar parte del daño ocasionado en caso de recibir daño. Perfil Muerte: Niega los efectos de [Estado Caótico] a cambio de incrementar la potencia de tus ataques volviendolos críticos. Este bonificador no aplica en habilidades originalmente críticas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Incrustación', 'buff', 'Permite que el ataque te acierte, pero reflejas el 50% del ataque hacia el ejecutor. [Tiene sus detalles según el tipo de enemigo]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Karma', 'dano', 'Estado. El sufrir un daño, tienes una acción gratis para atacar a quién te hirió. Durante 4 rondas. CD: 3. [15+] Tiene un máximo de 3 turnos para gastarse.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Zona Corrupta', 'dano', 'Impactas un golpe contra el suelo que genera una zona de color negro que reduce los stats de todos aquellos que se encuentren dentro, incluyendote. Abarca un área de 6x6 [+1 cada 50 de LCK natural]. Se reducen 150 puntos de estadística en [STR - DEX - AGI - CNS - INT] y 50 en [LCK - CHR - SAB]. Este valor incrementa según el nivel del Corrupto. Lvl 60: 150 | 50. Lvl 90: 200 | 50. Lvl 100: 300 | 70. Lvl 110: 350 | 80. Lvl 120: 400 | 90. Lvl 130: 500 | 100', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Miedo Perseverante', 'dano', 'Lanzas un ataque con tu arma que al impactar aplica el estado [Pavor], que reduce el daño que aplique el objetivo en un 15%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Elección Necesaria', 'buff', 'Consideras que es hora de dejarte de juegos. Decides utilizar solo un tipo de arma (Melee o Dist), perdiendo los bonos otorgados [Cercanía Lejana] y [Chaotic Duo], pero aumentan tus daños en un 50% durante 4 rondas. Si cambias de arma o atacas con el arma contraria durante ese lapso, la potencia del ataque disminuye en un 80%. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shoot and Dance', 'dano', 'Utilizas tu arma a distancia para lanzar rápidos ataques hacia varios oponentes, finalizando con un violento corte con tu arma melee que hace retroceder a los objetivos afectados, además de quitar el estado [Anclado].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Confuse Masquerade', 'debuff', 'Utilizando el poder de la máscara, lanzas una ilusión a un oponente para confundir su sentido de cercanía o lejanía. Es SD. 14+. Dura 2 rondas. CD: 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Masquerade Vision', 'buff', 'Permite que de tener puesta la máscara y sin quebrarse, obtengas [Visión Noctura], además de reducir la penalidad de ataques por la espalda. (Tiene sus detalles).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Caos Liberado', 'dano', 'Te lanzas violentamente sobre una zona para liberar ráfagas de ataques correspondientes a tu ASPD actual que vuelve el lugar impactado [Zona Muerta]. Además, la habilidad tiene un 20% de aplicar [Stun] durante una ronda completa. [20 NATURAL]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Destino Trágico', 'buff', 'El Corrupto consume HP (20%) para aumentar el daño de su siguiente acción ocasionando un golpe critico. (*2 al daño total). [1 NATURAL E INALTERABLE].', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'corrupto' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Apocálipsis
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Camino Desviado', 'pasiva', 'Nadie manda al Apocalipsis, solo el mismo. En caso de ignorar cualquier orden dada hacia tu persona, recibes un aumento del 30% a los ataques que recibas, sin embargo, aumenta el efecto de [Sangría] a 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Vida Desdichada', 'pasiva', 'Debido a su poca predisposición a defenderse, el Apocalipsis es más propenso a recibir estados alterados negativos con más facilidad y mayor potencia (Tiene sus detalles). Al recibirlo, obtiene +1 en sus dados de acción.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Desventaja oportuna', 'pasiva', 'Al entrar en combate contra oponentes con mayor nivel, aumenta su HP en un porcentaje determinado que equivale al 20% de su HP base.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Corrupción', 'pasiva', 'Puedes influir en las personas negativamente con un bono de tiradas igual a +2. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Bastardo Veloz', 'pasiva', 'Al asesinar o dejar caer K.O tú a un objetivo, obtienes prioridad al momento de optar por arrebatarle sus objetos o recursos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Mente Hostil', 'pasiva', 'Estas tan perturbado mentalmente que es difícil que te controlen mentalmente, siendo de los pocos estados alterados de lo que eres casi inmune, para bien o para mal.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Enemistad Profunda', 'pasiva', 'Realmente no confías en nadie que no seas tú, ni en tu propia sombra. Los estados beneficiosos, buffos o curas que reciban se ven mermados debido a tu propia percepción negativa de tus aliados en un 30% en caso porcentual y 2 rondas o turnos en caso numérico.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Racha de asesinatos', 'pasiva', 'Obtienes un turno extra y +1 en su tirada durante todo el combate por objetivo derrotado. (No aplica invocaciones. 4 turnos adicionales como máximo). No se stackea con Karma. Si se obtiene [Racha de Asesinatos] se bloquea [Karma].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Haunting Masquerade', 'utilidad', 'Permite controlar a personas rotas o K.O utilizando tu máscara. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Apatía Absoluta', 'utilidad', 'Manifiestas la apatía que hay en tu ser para contrarrestar ciertas habilidades de [Voluntad]. Tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Unholy Mask', 'buff', 'Al aplicar la máscara sobre un objetivo que tengas subyugado, eres capaz de arrebatarle una habilidad o conocimiento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fuerza Apatica', 'dano', 'El Apocalipsis busca la muerte de sus enemigos causando daño perforante, pero aplicando un -40% de potencia a los mismos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Unfriend Persona', 'debuff', 'Utilizas el poder de tu máscara para arrebatarle los estados beneficiosos y buffos a tus aliados. Los estados beneficiosos reducen su duración.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Robo Premeditado', 'utilidad', 'Gastas tu acción para aprender un ataque (en caso de que tengas los medios para ejecutarlo) de un aliado y poder usarlo solo durante el combate.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chaotic Slice', 'dano', 'Te abalanzas sobre los oponentes para atacarlos con violencia y asestar golpes potentes que pueden aplicar con (10%) en un punto vital, para hacer x1.5 más de daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Macellare', 'dano', 'Utilizas todas tus armas, en conjunto con tu vitalidad para lanzar un ataque a melee o distancia que aplica un daño definitivo de vida a coste de la tuya en aréa o sobre un objetivo. (10x10). (20 NATURAL E IRREDUCIBLE) El Apocalipsis cae K.O durante 3 rondas (Esto no puede ser negado) y en caso de ser revivido, puede hacerlo con un máximo del 60% de su HP, siendo el 40% [INCURABLE].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('La vida solo es una', 'debuff', 'Reduces todas tus defensas y reducciones a 0, para negar 3 habilidades en combate de tus oponentes. [Tiene sus detalles] [1 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'apocalipsis' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('lord-knight', 'Energía Liberada', 'Energía Liberada', '700 de STR', 'Se desbloquea con 700 de STR. El Lord Knight al utilizar sus espadas para atacar, si realiza un ataque exitoso, puede tirar un d100 con 40% de probabilidad, se agregar un 25% de daño mágico como daño extra, siempre que sea un ataque de categoría física o melee.'),
('white-knight', 'Sellos Ilimitados (White Knight)', 'Sellos Ilimitados', '700 de INT', 'Se desbloquea con 700 de INT. Permite usar los sellos en el terreno o superficies (5 casillas con linea de visión) Se puede colocar en objetos aliados o enemigos para romperse, en objetos aliados, tiene un 10% de probabilidad de romperse, los sellos se activan al contacto o con acción media.'),
('dark-knight', 'Sellos Ilimitados (Dark Knight)', 'Sellos Ilimitados', '700 de INT', 'Se desbloquea con 700 de INT. Permite usar los sellos en el terreno o superficies (5 casillas con linea de visión) Se puede colocar en objetos aliados o enemigos para romperse, en objetos aliados, tiene un 10% de probabilidad de romperse, los sellos se activan al contacto o con acción media.'),
('dual-knight', 'Dual Wield (Dual Knight)', 'Dual Wield', null::text, 'Es la habilidad que tienes para usar 1 espada en cada mano.'),
('ruler-knight', 'Espada Doble', 'Espada Doble', '700 de STR', 'Se desbloquea con 700 de STR. Cada vez que el Ruler utilice únicamente una espada para atacar, esta tendrá como daño extra un 15% físico debido a su poder.'),
('grand-knight', 'Aura de Comando', 'Aura de Comando', null::text, 'Mientras el Grand Knight esté en el campo, los aliados cercanos (3x3) ganan 10% de su HP NATURAL como armadura. Además, si el GK es el de mayor CHR del grupo, este bono se duplica.'),
('grand-knight', 'Fortaleza de Titán', 'Fortaleza de Titán', null::text, 'Por cada 10% de HP perdido, los daños del GK obtienen un 20% de daño extra.'),
('grand-knight', 'Heraldo sin Corona', 'Heraldo sin Corona', null::text, 'Ganas ventaja diplomática automática con personajes nobles, soldados o líderes de otras regiones. En combate, cuando inicias una acción de defensa o inspiración, tus aliados ganan +10% de defensa mágica/física por 1 ronda.'),
('samurai', 'Avistamiento de espíritus', 'Avistamiento de espíritus', null::text, 'Te permite ver a los espíritus en el lugar de forma normal. Asimismo, puedes ver auras.'),
('shogun', 'Manifestación Continua (Shogun)', 'Manifestación Continua', '700 de INT', 'Se desbloquea con 700 de INT. Puedes invocar y usar las habilidades que requieran de ellos con una reducción de -2 del dado normal.'),
('shogun', 'Sucesión', 'Sucesión', '100 de SAB', 'Se desbloquea con 100 de SAB. Permite al manifestar y utilizar una habilidad o capacidad con la que cuente alguno de sus espíritus.'),
('kakuzu', 'Manifestación Continua (Kakuzu)', 'Manifestación Continua', '700 de INT', 'Se desbloquea con 700 de INT. Puedes invocar y usar las habilidades que requieran de ellos con una reducción de -2 del dado normal.'),
('kakuzu', 'Punzada Espiritual', 'Punzada Espiritual', '100 de SAB', 'Se desbloquea con 100 de SAB. Obtienes un dado extra en cada ronda, con el cual solo, si superas un 15+, podrás observar un punto débil del alma del objetivo, donde el daño aumenta en x1.1. Esta posición cambia cada ronda.'),
('shokuzu', 'Avisador de Katanas', 'Avisador de Katanas', null::text, 'El Shokuzu tiene la capacidad de dominar y masterirar cualquier tipo de katanas, incluyendo sus restricciones y requerimientos. Tiene sus detalles.'),
('shokuzu', 'Alma de Samurai', 'Alma de Samurai', null::text, 'El Shokuzu impregna parte de su alma en su katana, evitado su robo, y demás. Además, permite enlazar y realizar diversos usos a futuro mediante esta técnica.'),
('ronin', 'Maestría de Katana', 'Maestría de Katana', null::text, 'Aumenta los daños que se utilicen con el arma Katana. [+0.5% por nivel]'),
('ronin', 'Movimiento Medio', 'Movimiento Medio', null::text, 'Aumenta la velocidad y capacidad de llegada a una casilla. (+3 casilla)'),
('ronin', 'Juramento Solitario', 'Juramento Solitario', null::text, 'El Ronin no posee desventaja o repercusiones al abanadonar una misión. Pero dificulta futuras recompensas de misiones.'),
('ronin', 'Dominio de Arco y flecha', 'Dominio de Arco y flecha', null::text, 'Permite el uso de arco y flecha sin penalización de dado.'),
('chikuden', 'Manos Delictivas', 'Manos Delictivas', null::text, 'El Chikuden tiene manos habilidosas para el mal vivir, obtiene +2 en: Pickpocket, robo, etc.'),
('chikuden', 'Delincuente', 'Delincuente', null::text, 'El Chikuden al tener un precio por su cabeza, es alguien que es buscado por las autoridades, por ende, recibe un -1 en sus defensas contra ellos, sin embargo, obtiene +1 en sus dados de ataque.'),
('chikuden', 'Maestría en Arco y Flecha', 'Maestría en Arco y Flecha', null::text, 'Otorga el dominia en el arte del uso del arco y flecha, además de un [0.5%] de daño extra por nivel. Aplicando desde el nivel 30.'),
('chikuden', 'Flash Slice', 'Flash Slice', '700 de AGI', 'Se desbloquea con 700 de AGI. En caso de desventaja u empate del dado ofensivo, contra el dado defensivo de un objetivo, el Chikuden obtiene +1 en eficacia y reacción.'),
('crusader', 'Fortaleza Andante', 'Fortaleza Andante', '700 de CNS', 'Se desbloquea con 700 de CNS. (Skills que no superen el 3% [+1% x 250 de Const] de tu HP como daño no te afectan, recibes solamente el daño sobrante de él porcentaje).'),
('paladin', 'Reorganización', 'Reorganización', '700 de INT', 'Se desbloquea con 700 de INT. Puedes pasar la mitad de tus puntos de int a uno de tus 3 status más bajo.'),
('dark-crusader', 'Excomulgado (Dark Crusader)', 'Excomulgado', null::text, 'El Dark Crusader al haberle fallado a la religión fue excomulgado. Revierte todas las habilidades de [Crusader] a una versión oscura y corrupta. A su vez, niega la entrada del personaje a lugares santos de la iglesia católica.'),
('dark-crusader', 'Revelación', 'Revelación', null::text, 'El Dark Crusader es inmune a efectos CHR, manipulación y otros por parte de seres santos o la iglesia. Sin embargo, recibe un 20% más de daños de ataques de atributo [Holy] (El elemento "luz" en forma solitaria no tiene un aumento de daño contra la clase].'),
('dark-crusader', 'Camino de la Corrupción', 'Camino de la Corrupción', null::text, 'Permite persuadir con un +1 a las personas de tomar decisiones malvadas.'),
('fallen-guard', 'Maestría en Guadaña/Hoz', 'Maestría en Guadaña/Hoz', null::text, 'Confiere maestría en el uso del arma conocida como guadaña o el arma hoz. [0.5%] por nivel.'),
('fallen-guard', 'Vida a oscuras', 'Vida a oscuras', null::text, 'Ignora efectos basados en carisma (Miedo, Charm, Fear, etc) según tu voluntad y nivel. Algunos efectos serán reducidos. Se mantiene el efecto de [Revelación]. Además, aumenta [Camino de la Corrupción] en +2.'),
('fallen-guard', 'Darkness Strenght', 'Darkness Strenght', null::text, 'Permite utilizar espadas de dos manos en una sola a coste de aumentar en un punto el coste de ASPD.'),
('gladiator', 'Maestro de las Armas', 'Maestro de las Armas', null::text, 'El Gladiador no obtiene penalización en la utilización de otros tipos de arma.'),
('gladiator', 'Stamina', 'Stamina', null::text, 'La energía del Gladiador pasa a ser la Stamina [100%].'),
('gladiator', 'Atleta', 'Atleta', null::text, 'Tienes un cuerpo atletico y se te dan bien las actividades físicas, reduciendo un poco la fatiga al realizarlos.'),
('contendiente', 'Speed Arm', 'Speed Arm', null::text, 'El Contendiente elimina efectos negativos de ASPD en las armas que porte y/o utilice. Sin embargo, no afecta a la cantidad de armas a usar, ni la necesidad de brazos de uso.'),
('contendiente', 'Estratega (Contendiente)', 'Estratega', null::text, 'El Contendiente puede realizar una acción de preparación que afecte al terreno.'),
('renegado', 'Alteración', 'Alteración', null::text, 'Por un costo de HP aliada o propia, el renegado entra en su modo alteración, consumiendo sangre suya o de sus enemigos para potenciar sus habilidades (0.5% de daño por cada 1% de hp sacrificada para el próximo ataque).'),
('avenger', 'Estilo', 'Estilo', null::text, 'El vengador posee un estilo propio de combate (Cuerpo a Cuerpo). (Permite que acciones detalladas que se toman como acciones simples). Postura de combate: Extiende el cuerpo en un ángulo de 45 grados, con el pie izquierdo delante del derecho. Esta posición te proporciona una base firme de apoyo desde la cual atacar. También te proporcionará apoyo contra los movimientos de tu oponente y hará que le resulte más difícil derribarte. Finta: El usuario realiza a medias una acción para luego detenerse y hacer algo distinto, esto lo hace en plan de distraer o desviar la atención de su oponente por un momento. Movimientos de combate: El usuario es capaz de realizar volteretas, fintas, vueltas, medias vueltas, saltos, ataques desde diversos ángulos, entre otras cosas.'),
('avenger', 'Artista de la espada', 'Artista de la espada', null::text, 'Estilo de combate que permite manifestar tu voluntad de diversas formas en el combate cuerpo a cuerpo.'),
('avenger', 'Voluntad', 'Voluntad', null::text, 'El vengador posee una fuerte convicción en su misión y su propósito lo cual le otorga un bonus (según carisma) en tiradas de voluntad.'),
('avenger', 'Bladedancer', 'Bladedancer', null::text, 'El vengador puede realizar esquivos utilizando armas con filo. Otorga un bono a esquivos en 1 y es solo usable cuando esta usando un arma con filo. Si la tiene equipada y no la esta usando, no cuenta.'),
('avenger', 'Convicción', 'Convicción', null::text, 'Tras lograr una tranquilidad y establecer un objetivo y una misión el vengador se vuelve resistente a los efectos de ilusión y daño mental. Pasa a ser reducida/inútil si la ilusión supera el poder o comprensión del Avenger. Además, otorga +1 a dados en momentos de apoyo del Avenger a otro personaje o NPC (Solo para acciones o conversaciones). A su vez, otorga +1000 de SP por cada misión superada bajo su convicción al aceptarla sin ver truncada sus decisiones.'),
('avenger', 'Precisión Brutal (Avenger)', 'Precisión Brutal', '700 de AGI', 'Se desbloquea con 700 de AGI. El vengador puede modificar su ASPD hasta su estado base por cada 1 de ASPD transformada obtiene un 5% de cercenar (Maximo 60%) una parte del objetivo al que golpee. (Tiene sus detalles)'),
('avenger', 'Constitucion Convicta', 'Constitucion Convicta', '700 de CNS', 'Se desbloquea con 700 de CNS. Al iniciar el combate el vengador recibe el 80% de su STR como HP.'),
('redimido', 'Redimido', 'Redimido', null::text, 'Tras cumplir su misión, el Redimido obtiene una armadura (Resistencia fisica) que aumenta en +1 por nivel. Aplica con el nivel actual.'),
('corrupto', 'Máscara de la Corrupción', 'Máscara de la Corrupción', null::text, 'Permite que el Corrupto siga en batalla aún si su HP cae en negativo o sufre heridas graves siempre que su máscara este intacta y siendo usada.'),
('corrupto', 'Miedo Latente', 'Miedo Latente', null::text, 'Permite comenzar un combate con un dado de preparación para aplicar [Fear] sobre un enemigo.'),
('corrupto', 'Precisión Brutal (Corrupto)', 'Precisión Brutal', '700 de AGI', 'Se desbloquea con 700 de AGI. El vengador puede modificar su ASPD hasta su estado base por cada 1 de ASPD transformada obtiene un 5% de cercenar (Maximo 60%) una parte del objetivo al que golpee. (Tiene sus detalles)'),
('corrupto', 'Carnicero Violento', 'Carnicero Violento', '700 de CNS', 'Se desbloquea con 700 de CNS. Al dar K.O a un objetivo, el corrupto gana [Armadura] equivalente al 10% del HP de dicho objetivo. Se puede stackear hasta dos veces.'),
('apocalipsis', 'Destructor Tiranico', 'Destructor Tiranico', null::text, 'Al entrar en una ciudad, las alertas rojas te detectan y pasas a ser declarado como un peligro debido a tus acciones pasadas. Aumenta el bono de aplicar [Fear], [Intimidate] o [Terror] sobre los npcs de estos lugares. [Tiene sus detalles]')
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
where o.slug in ('espadachin', 'knight', 'lord-knight', 'rune-knight', 'dragon-knight', 'swordsoul', 'dragoon', 'ascended-dragoon', 'white-knight', 'holy-knight', 'savior-knight', 'sky-blue-knight', 'celestial-knight', 'dark-knight', 'ark-knight', 'nightmare-knight', 'bloody-knight', 'dual-knight', 'ruler-knight', 'grand-knight', 'emperor-knight', 'samurai', 'shogun', 'rayzuke', 'susanoo', 'kakuzu', 'shokuzu', 'murasamune', 'ronin', 'chikuden', 'hashira', 'misuta', 'crusader', 'paladin', 'holy-guard', 'imperial-divino', 'dark-crusader', 'fallen-guard', 'mesias', 'gladiator', 'contendiente', 'kaiser', 'campeon', 'renegado', 'avenger', 'redimido', 'destinado', 'corrupto', 'apocalipsis', 'catastrofe')
order by o.nivel, o.nombre;
