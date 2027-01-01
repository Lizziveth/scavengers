-- Striker y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('fighter', 'clase', 'Fighter', 30, 1, false, false),
('fister', 'clase', 'Fister', 60, 1, false, false),
('fightlander', 'clase', 'Fightlander', 100, 1, false, false),
('king-of-fighter', 'clase', 'King of Fighter', 150, 1, false, false),
('world-breaker', 'clase', 'World Breaker', 200, 1, false, false),
('berserker', 'clase', 'Berserker', 60, 2, false, false),
('brumak', 'clase', 'Brumak', 100, 1, false, false),
('patriarch-matriarch', 'clase', 'Patriarch / Matriarch', 150, 1, false, false),
('monk-striker', 'clase', 'Monk (Striker)', 30, 2, false, false),
('champion-striker', 'clase', 'Champion (Striker)', 60, 1, false, false),
('sura-striker', 'clase', 'Sura (Striker)', 100, 1, false, false),
('inquisidor-striker', 'clase', 'Inquisidor (Striker)', 150, 1, false, false),
('geomancer', 'clase', 'Geomancer', 60, 2, false, false),
('gaiancer', 'clase', 'Gaiancer', 100, 1, false, false),
('terraformer', 'clase', 'Terraformer', 150, 1, false, false),
('monje-del-monasterio', 'clase', 'Monje del Monasterio', 60, 3, false, true),
('harmonic', 'clase', 'Harmonic', 120, 1, false, true),
('bluhen', 'clase', 'Bluhen', 170, 1, false, true)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('striker', null::text, null::text, 0, '{"porNivel":{"HP":15,"SP":10}}', null::text),
('fighter', 'striker', null::text, 1, '{"porNivel":{"HP":210,"SP":100},"bonos":{"STR":130,"AGI":90,"CNS":30,"DEX":50,"LCK":20,"HP":1500,"SP":1000}}', null::text),
('fister', 'fighter', null::text, 1, '{"porNivel":{"HP":320,"SP":180},"bonos":{"STR":100,"AGI":100,"DEX":75,"CNS":100,"INT":20,"HP":2200,"SP":1800}}', null::text),
('fightlander', 'fister', null::text, 1, '{}', null::text),
('king-of-fighter', 'fightlander', null::text, 1, '{}', null::text),
('world-breaker', 'striker', null::text, 1, '{}', null::text),
('berserker', 'fighter', null::text, 2, '{"porNivel":{"HP":350,"SP":100},"bonos":{"STR":50,"AGI":60,"CNS":120,"LCK":10,"CHR":10,"SAB":10,"INT":-30,"HP":2500,"SP":1000}}', null::text),
('brumak', 'berserker', null::text, 1, '{}', null::text),
('patriarch-matriarch', 'brumak', null::text, 1, '{}', null::text),
('monk-striker', 'striker', null::text, 2, '{"porNivel":{"HP":180,"SP":130},"bonos":{"STR":90,"AGI":50,"CNS":60,"DEX":20,"INT":90,"SAB":20,"HP":1900,"SP":2000}}', null::text),
('champion-striker', 'monk-striker', null::text, 1, '{}', null::text),
('sura-striker', 'champion-striker', null::text, 1, '{}', null::text),
('inquisidor-striker', 'sura-striker', null::text, 1, '{}', null::text),
('geomancer', 'monk-striker', null::text, 2, '{}', null::text),
('gaiancer', 'geomancer', null::text, 1, '{}', null::text),
('terraformer', 'gaiancer', null::text, 1, '{}', null::text),
('monje-del-monasterio', 'monk-striker', null::text, 3, '{}', null::text),
('harmonic', 'monje-del-monasterio', null::text, 1, '{}', null::text),
('bluhen', 'harmonic', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Striker
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Counter', 'dano', 'Recibe un ataque físico del enemigo, más el mismo lo realiza hacia el oponente con doble de daño. 10+', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Tumble', 'debuff', 'Barrida.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Frenezy', 'buff', 'El corazón del usuario se acelera permitiéndose otro turno. (1d6)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rod', 'debuff', 'Agarre hacia el enemigo aprisionándolo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Kick', 'dano', 'Ataque básico. Skill Ofensiva.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bash', 'dano', 'Golpe fuerte contra el oponente.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Magnum Break', 'dano', 'Onda de fuego que se eleva gracias al impulso del puño por parte del usuario contra el suelo, el mismo es dirigido hacia el adversario. Luego, al evolucionar, este baja su dado a 15+ y deja de ser crítico. 3d6 + int', '3D6 + INT', 'lista', '{}', '[["Categoría","Crítico y Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'striker' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Fighter
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Combos', 'pasiva', 'Pasiva que habilita el uso de combos de skills físicas. * Combo básico: Tormenta -> Cielo - Romperocas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Kick', 'dano', 'Haces una patada contundente que puede ser cantada (osea dirigida a una parte especial, puede aumentar su tirada según la parte cantada)(Str+agi)', 'STR + AGI', 'lista', '{}', '[["Categoría","Activa"]]'),
('Tumbling', 'debuff', 'Realizas un derribo para deslizar o derribar a un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Strike Back', 'dano', 'Lanza un golpe que tiene un 30% de aplicar [Knock Back]. Además, se puede cambiar este efecto para que siempre haga retroceder al enemigo un maximo de 3 casillas (+1 cada 200 de STR).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sucesión', 'dano', 'Permite realizar una sucesión rapida equivalente al ASPD iniciado con un puñetazo y finalizando con una patada o viceversa. Al cantarse la acción completa y ser exitosa, se reduce en un 15% el siguiente daño físico recibido debido a la postura.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Mental', 'buff', 'Ignoras fatiga y penalizaciones.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Furia', 'buff', 'Aumentas tu STR pero tu INT disminuye. (d5) (Aumenta el ataque en 30% y disminuye Int en 30%)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sky Uppercut', 'dano', 'Lanzas un gancho alto para elevar a un objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Combo Tormenta', 'dano', 'Ráfaga de impactos a un objetivo que habilita otro combo con una tirada de 10+ (Tu str/2 * tu ASPD)', 'STR / 2 * ASPD', 'lista', '{}', '[["Categoría","Activa"]]'),
('Combo Cielo', 'buff', 'Empieza con una patada al aire y un salto con mas patadas para elevar al objetivo con una tirada de 10+ habilita el Combo Romprrocas. (Tu Str * tu aspd)', 'STR * ASPD', 'lista', '{}', '[["Categoría","Activa"]]'),
('Combo Romperocas', 'dano', 'Ráfaga de impactos que crea un grieta en el suelo , requiere al objetivo en el aire. Si se completa el combo y se tira un 10 o + permitirá usar una última skill fisica para triplicar el daño (Triplica el daño de los 2 combos anteriores)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Patada de hacha', 'dano', 'Levantas de forma alta tu pierna para dar una patada desde arriba (STR +1d12). Tiene la capacidad de cortar alguna extremidad del enemigo en 90% o de dejar la zona inhabilitada durante 3 rondas. [20 NATURAL]', 'STR + 1D12', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'fighter' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Fister
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Punch and Kick', 'pasiva', 'El Fister es capaz de utilizar las habilidades de sus patadas en sus puñetazos y viceversa. Además, el juntarlos en un combo mejora los efectos de estos, siendo capaz de stackearlos o crear nuevos efectos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Wicked Blow', 'dano', 'Lanzas un único puñetazo que aplica un daño aberrante hacia un enemigo siendo crítico siempre. Si el ataque no impacta, el Fister recibirá el daño por la fuerza empleada.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Surging Strike', 'dano', 'Lanzas muchos golpes consecutivos de poco daño hacia puntos vitales del enemigo, aplicando el estado [Debilitado], que aumenta en daño recibido en un 30%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Close Combat', 'dano', 'Te abalanzas sobre los enemigos para soltar una ráfaga de golpes hacia un objetivo, sin embargo, reduce tus defensas en un 20% durante 2 turnos, es posible stackearlo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Corpulencia', 'buff', 'Aumentas tus defensas y tu ataque físico. [+20% por 5 rondas. No se stackea] [CD:3 rondas]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Focus Strike', 'dano', 'Concentras tu puño o pie durante un máximo de 5 rondas, aumentando tu daño progresivamente en 50%. Si te mueves o te desconcentras se cancela la habilidad. [STR+1D12]', 'STR + 1D12', 'lista', '{}', '[["Categoría","Activa"]]'),
('High Jump Kick', 'dano', 'Das un salto gigante para sobre un enemigo generando mucho daño y [Sangrado Grave], si la patada es bloqueada o falla se pierde en 20% de HP. Aplica [Daño Caótico].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dizzy Punch', 'dano', 'Lanzas una secuencia de golpe consecutivas sobre un enemigo que lo deja [Confundido].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fire Fist', 'dano', 'Lanza un golpe de mucha energía concentrada en sus puños que aplica [Quemadura].', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Ice Fist', 'dano', 'Lanzas un golpe hacia una zona específica que reduce la velocidad de movimiento.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Electro Fist', 'dano', 'Lanzas un golpe veloz que al impactar aplica el estado de [Stun].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bullet Punch', 'dano', 'Un golpe muy rápido que tiene prioridad de impacto. [AGI+1D6]', 'AGI + 1D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Drain Punch', 'dano', 'Un golpe que drena y absorbe la vida del impactado. [STR+1D12] [Vida: La mitad del daño.]', 'STR + 1D12', 'lista', '{}', '[["Categoría","Activa"]]'),
('Meteor Smash', 'dano', 'Un golpe que drena y absorbe la energía del impactado. [STR+1D12] [energía: La mitad del daño.]', 'STR + 1D12', 'lista', '{}', '[["Categoría","Activa"]]'),
('Golpe de Aumento', 'dano', 'Cada vez que impacta aumenta en un 10% la fuerza del Fister. Es stackeable. [75% de STR como daño]', 'STR * 75%', 'lista', '{}', '[["Categoría","Activa"]]'),
('Letal Assault', 'dano', 'Te lanzas sobre un enemigo usando todas tus extremidades para golpearlo de forma fuerte y violenta, tras terminar, le aplicas una llave para asfixiarlo y dejarlo en K.O o matarlo. [Solo debajo del 10%]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'fister' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Berserker
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Berserker', 'pasiva', 'El razonamiento del Berserker se basa en golpear y aplastar, por lo que, la INT no puede superar los 100 puntos, y cada punto sobre 100 se vuelve +0.5 de STR. Se tiene penalidad ante tiradas de INT que sean muy complejas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('No vales la pena', 'pasiva', 'El Berserker puede decidir cuanta fuerza usar en sus ataques según que tan fuerte considere a su enemigo. If el enemigo te ha hecho 80% de tu HP como daño tu STR aumenta en +300 por todo lo que quede del combate y se usa siempre el valor máximo sin perder salud.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerza bruta', 'pasiva', 'Cuando el Berserker usa mas del 50% de su fuerza este pierde 5% de HP por golpe.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Pasión de batalla', 'pasiva', 'El Berserker al defender, si ya sabe cuanto daño le hace un ataque (aproximadamente), este puede decidir prepararse para defenderse con un ataque y obtienes +2. Si no sabes cuanto daño podría recibir, se puede usar la pasiva, pero no se obtiene +2, solo la preparación.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Berserker Rage', 'buff', 'Cuando el HP del Berserker baja del 5% (incluso en 0) entra en un estado de [Furia] donde atacara todo lo que le haya hecho daño, duplicando su STR y su HP por el resto del combate, así como su agilidad durante 2d3 (+1 por cada 180 de STR) rondas. Al caer en esta "segunda vida" se ignora la perdida de vida de [Fuerza Bruta].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lanzamiento Brutal', 'dano', 'Siempre pega crítico. Tomas a un enemigo y lo lanzas para que se estrelle con algo. (STR + CNS + 2d10). Si se lanza con -14 la fórmula cambia a (STR + AGI + 1d6), mantiene el valor crítico.', 'STR + CNS + 2D10', 'lista', '{}', '[["Categoría","Activa"]]'),
('Berserk Wave', 'dano', 'Golpea fuerte en una dirección causando daño melee a distancia con una onda de aire. (STR + AGI)/2', '(STR + AGI) / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Estampada Terrenal', 'buff', 'El Berserk pisa fuerte en su alrededor para remover estados del suelo, trampas y volverlo un [Terreno difícil]. Aquellos que el Berserker no considere como aliados (Puede cantarlo para no incluir aliados) empeora su movilidad en el terreno reduciendo su dado en el mismo en un -1, además que agregar un porcentaje de fallo al aplicar estados en el suelo o trampas. Esta habilidad no hace daño y tiene un 25% de aplicar [Derribo]. Aplicar esta habilidad más de una vez, no incrementara la reducción del dado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Viking Provoke', 'debuff', 'El Berserker hace un ademán orgulloso que hiere el orgullo del objetivo mediante un [SD], haciendo que este se centre en el Berserker. Esta mofa reduce las defensas del objetivo en un 15% durante 2 rondas para los ataques del Berserker. Al usarse con [17+] se puede aplicar a varios enemigos, haciendo que el daño que recibe el Berserker por esta habilidad, se pueda guardar y usar como daño extra en otra habilidad (Que se debe cantar).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mortal Goring', 'dano', 'El Berserker lanza un potente cabezazo al enemigo para aplicarle [Confuse] con 30%. Al ser usado de forma correcta, se puede asegurar un 100%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Berserker Bash', 'dano', '[+10] Golpe potente a melee que infringe STR + HP que quiera gastar el Berserker.', 'STR + sacrificado', 'lista', '{}', '[["Categoría","Activa"]]'),
('Kong Impact', 'dano', 'Si un enemigo es derribado, el Berserker puede atacar machacando con sus brazos. El daño es STR + 2d10 repitiendo por cada 4+, hasta un máximo de 5 golpes. Se puede utilizar también sin la condición, pero el dado se reduce a 1d8 y tiene 3 golpes como máximo.', 'STR + 2D10', 'lista', '{}', '[["Categoría","Activa"]]'),
('Berserk Impact', 'dano', 'El Berserker puede atravesar magias llenándose de energía con su fuerza recibiendo daño extra (30%) pero impactando tras atravesar la magia/energía. Por ejemplo, si te tiran Mammonite puedes atravesarlo y meterle un madrazo. Si la habilidad es crítica, se reduce el daño total de la habilidad recibida en un 50%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Grito de berserker', 'dano', 'Lanza un grito de guerra que aumenta tu siguiente daño en 1d20. Se aplican los multiplicadores de evolución. Se puede acumular, obviamente, se gasta al hacer el siguiente daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Meteor Rush', 'dano', 'Carga con fuerza bruta sobre su enemigo con una ráfaga de golpes (la cantidad de golpes se mide cada 50 de agilidad, el daño es la STR con bonos x la cantidad de golpes + 1d4 por cada 20% del hp faltante del objetivo). Tiene un 10% de aplicar [Debilitado] [20]', 'STR * golpes + extra', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'berserker' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Brumak
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Brumak', 'pasiva', 'El Brumak ha mejorado sus capacidades intelectuales liberándose de la penalidad de tiradas de alta inteligencia, pero con algunos estragos que aún se conservan.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Honor de Brumak', 'pasiva', 'El Brumak ahora respeta a todos sus adversarios por igual, aceptando un combate en cualquier condición que le brinde emoción. Al pactar una especie de combate espécifico o condición de victoria, este recibe bonificaciones permanentes al ganar.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Orgullo', 'pasiva', 'Cuando el Brumak es retado a un duelo y este acepta, obtiene un incremento de 5% en STR y AGI por objetivo (máximo del 20%). Si es solo un objetivo, queda el valor en 10%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Poder Controlado', 'pasiva', 'Aumenta el rango de los ataques del Brumak en +2 casillas [+1 por cada 200 de STR NATURAL]. Además, permite guardar los puntos de HP perdidos por [Fuerza Bruta] y/o otras habilidades como valor fijo y agregarlo a habilidades como daño extra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Rip and Tear', 'pasiva', 'Al atacar dos veces como mínimo a un objetivo, reduce la eficacia de sus curaciones en 10% (Máx 50%). Además, reduce también la potencia de sus ataques 5% (Máx 20%).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Brutalismo', 'pasiva', 'Permite recibir y atacar con las manos desnudas armas con filo o punta sin recibir daño u cortes. Tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Death by Brumak', 'pasiva', 'Al asesinar a un objetivo, el Brumak obtiene como bono permanente la ¼ parte de las 2 estadísticas más altas del oponente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Belic Hunter', 'pasiva', 'Permite el dominio más rápido de armas. Las armas bélicas obtienen una mejora en su daño.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerte Pisada', 'pasiva', 'Permite romper ciertos efectos del terreno con la fuerza del Brumak, asimismo, permite elevarse para combates aéreos. *Berserker Rage ahora también duplica la característica de ATK.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Damage Increase', 'pasiva', 'Cada ataque exitoso aumenta en +50 el ATK y STR del Brumak hasta un máximo de 1000 por combate de forma temporal.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Inner Stronger', 'pasiva', 'Permite romper o desviar un ataque mágico o de energía con 30%. Además, permite imbuir energía a los golpes del Brumak. También, permite romper sellos mágicos debido a la fuerza física.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('¡Blah, Blah, Blah!', 'pasiva', 'El Brumak obtiene ventaja frente a combate con seres mágicos en +1, asimismo, obtiene prioridad de ataque al ser atacado mediante una habilidad con casteo (Sea insta o no).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerza del Dolor', 'buff', 'Estado que permite que al recibir un ataque, puedas agregar un 25% de ese daño como extra al siguiente ataque exitoso que realizes. No se stackea. [10+] Al reaccionar con un contraataque, el valor aumenta al 35%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Postura del Titán', 'buff', 'Estado que elimina momentanteamente cualquier efecto alterado negativo que se reciba por parte del oponente, además de resistir el 30% de diferentes tipos de ataque. Además, si se usa con 15+, al recibir daño y contar con aliados cerca (3x3) le traspasas la mitad del daño o viceversa según sea cantado. 5 rondas. CD: 3.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Devasrmenta', 'dano', 'Ataque que permite atravesar barreras y escudos del oponente mediante la fuerza física para aplicar mucho daño. O en su caso, reducir su eficiencia.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blow Strike', 'dano', 'Ataque único que al impactar aplica [Incurable] sobre el enemigo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Violent Grip', 'cura', 'Permite ejecutar un agarre al enemigo que al ser apretado con mucha fuerza elimina regeneraciones y estados alterados positivos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fatal Thirst', 'dano', 'Es un potente ataque de [Daño Caótico] que aumenta su daño en área según la cantidad de enemigos en la zona debido al fervor de la batalla del Brumak.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Charge Damage', 'buff', 'Permite cargar un ataque durante mínimo una ronda para aumentar su potencia y eficacia (30%) de su siguiente ataque éxitoso. Máx 5 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rampage Strike', 'dano', 'Lanzas un potente ataque que aplica [Stun] sobre un enemigo, durante 3 turnos fijos. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Confuse Blow', 'dano', 'Lanzas un golpe a la cabeza del objetivo para aplicar [Confuse] durante 4 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Big Rampage', 'dano', 'Estado. Lanzas un potente ataque que puede romper armadura, armas y huesos con un 30%. 5 rondas. CD: 2. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Puertas del Dolor', 'buff', 'Permite abrir las 8 puertas del dolor para desprender y utilizar con mejor potencia tus ataques, además de otorgar mayor velocidad. (1-3: 10 | 4-5: 14 | 6-7: 17+ | 8: No requiere dado pero causaría la muerte en el peor de los casos).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('One Hit Over', 'dano', 'Lanzas un solo ataque de tu cuerpo que es equivalente a varios ataques dados como si fueran por ASPD.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Death Wish', 'dano', 'Estado que aplica daño crítico sobre cualquier habilidad de ataque del Brumak a cambio de recibir 50% más de daño de cualquier fuente. 4 rondas. CD: 3.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Brumak Eye', 'buff', 'Aumenta la eficiencia de movilidad y técnica para aplicar un golpe certero como siguiente acción. CD: 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Obstrucción', 'dano', 'Una vez por ronda, el Brumak sacrifica el 50% de su daño de su siguiente ataque para desviar o provocar que una habilidad física o de energía impacte sobre sí o sus aliados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Belic Blow', 'dano', 'Utilizas tu arma bélica para desatar un potente ataque sobre los enemigos que elimina sus estados beneficiosos. Se aplica ASPD.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Destrozo', 'dano', 'Utilizando el arma bélica golpeas, rompes, desgarras y machacas todo aquello que esté por delante. Sirve como defense de ataques.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Deliberación Energética', 'buff', 'Utilizando la energía de tu cuerpo, extiendes el rango de tu arma para aplicar daño en zona que devasta a los oponentes. Sirve para atacar a seres fantasmagóricos y/o espíritus.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ragnarok', 'buff', 'El Brumak se coloca todos sus estados y estos duplican su duración (No pueden ser eliminados). Además lanza un único golpe que no puede ser bloqueado que aplica DAÑO VERDADERO sobre aquellos que se vean afectados. Aquellos que reciban el ataque, pierden todos los estados beneficiosos, además de quebrar sus huesos y romper sus armaduras y/o equipos. Se aplica también para el escenario. (20 NATURAL E IRREDUCIBLE)', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Slaught Breaker', 'debuff', 'Concentras energía en tu arma para liberar el verdadero poder de la misma, aplicando rompe todo sobre los afectados. Además de aplicar [Stun] (40%) y [Sangrado X] sobre los afectados. El resto de efectos dependen del arma bélica utilizada. [18+ NATURAL]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'brumak' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Monk (Striker)
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Lifefont', 'pasiva', 'Estado que le permite recuperar hp mientras se mueve al monk. [CONS]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Recuperacion del Aura', 'pasiva', 'El monk al caer al 10% de su hp puede recuperarse totalmente. Tras activarse, esta habilidad tiene un CD de 20 Rondas.(20%)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Contraenergía', 'dano', 'Al recibir un impacto, el Monk realiza un contragolpe utilizando energía espiritual que aplica un daño fijo irreducible. (5000) El daño aumenta según el estadio evolutivo del Monk.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cyclone', 'dano', 'Concentra energia en sus pies para mantener un equilibrio perfecto y hacer un movivmiento rotatorio golpeando a todos los enemigos alrededor. (10+) (STR+ 1d20)(Area de 1 alrededor)', 'STR + 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Pummel', 'dano', 'Rafaga de golpes que puede causar debilitacion. (10+)(STR * 1d4)', 'STR * 1D4', 'lista', '{}', '[["Categoría","Activa"]]'),
('AuraBlast', 'dano', 'Con la carga espiritual el monk lanza su aura en forma de cañon para atacar a distancia. (10+)(INT + STR + 1d20 daño espiritual)', 'INT + STR + 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('ShockWave', 'dano', 'El monk concentra energia mistica/espiritual en sus manos y envia una onda de choque en una linea recta. (10+)(INT + SAB + STR en linea recta)(Max rango 10 casillas)', 'INT + SAB + STR', 'lista', '{}', '[["Categoría","Activa"]]'),
('Puño Secreto', 'dano', 'el monk carga su mano con energia mistica golpeando un punto crítico del objetivo marcándolo con Destino (10%). (10+) (Doom 3 Rondas)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Chakra', 'debuff', 'El monk se concentra y recarga su vitalidad y energia espiritual, los aliados y enemigos a su lado tambien pueden recibir este beneficio.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Purificacion', 'cura', 'el monk con energia espiritual puede remover: Stone, Blind, Confuse, Silence, Berserk, Toad, Poison, Sleep, Immobilize, Disable.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Revive', 'cura', 'Con un impacto en su aura puede revivir a un aliado %. (50%)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Counter (Monk)', 'dano', 'Al recibir un impacto fisico el monk puede realizar un contragolpe. Al activarlo, tiene un 50% de aplicar [Derribo] sobre el oponente.', null::text, 'pendiente', '{}', '[["Categoría","Activa y Mejora"]]'),
('Aura Sphere', 'dano', 'El monk concentra su fuerza fisica en un esfera de aura que ignora defensa golpeando el alma directa de su enemigo. ((STR + INT + CONST + SAB) + 2d20))', '(STR + INT + CNS + SAB) + 2D20', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'monk-striker' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Champion (Striker)
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Revive', 'cura', 'Ahora revive a un aliado del estado [K.O] con 100%.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Armadura No Visible', 'pasiva', 'El Champion cuenta con un [AC] equivalente al 30% de su HP/SP. A su vez, reduce el daño en un 15% del daño [Psíquico y Espiritual].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Calma', 'pasiva', 'Al declarar que el Champion no hace nada o se pone a meditar. Este gana inmunidad a ciertos estados alterados durante esa ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Chakra Distribuido', 'pasiva', 'El Champion puede concentrar su energía en diferentes puntos de su cuerpo para diferentes uso, incluso manifestando esta energía de forma visible.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Chakra Stance', 'dano', 'Canalizas parte de tu energía espíritual en tus extremidades, haciendo que al golpear con estas, el daño incremente en un 20%. Tienes un 30% de aplicar [Daño Desgarrante] de tipo [Espiritual] durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Soul Storm', 'dano', 'Manipulas la energía espíritual del entorno, creando un tornado espíritual en (5x5) que aplica daño y el estado [Confuse]. Con [15+] puedes guardar/liberar esta habilidad mediante un golpe cuerpo a cuerpo, incrementando su daño en 15%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Spiritual Control', 'utilidad', 'Permite al Champion, controlar espíritus pequeños o de cierto rango para que lo ayuden en combate. [15+] Tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Puño Suave', 'dano', 'El Champion libera un golpe al aire con su puño, dando la idea de que golpe a la nada, pero en realidad, libera una onda de energía concentrada en cono que golpea a los enemigos cercanos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Presence', 'utilidad', 'El Champion siente los espíritus y almas, permitiendo detectar la zona y detectar enemigos en [Hide].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Strike Out', 'dano', 'El Champion junta energía en sus extremidades, para realizar rápidos movimientos que le permite desviar y/o redirigir proyectiles.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Punto Clave', 'dano', 'Lanzas una ráfaga de golpes rápidos a un punto en específico del cuerpo de un objetivo para aplicarle el estado [Debilitado] a dicha zona, además de daño. Repetir este ataque varias veces en la misma zona, puede dar efectos negativos a quien los reciba.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Impulso de Energía', 'utilidad', 'Liberas energía de tus pies para aplicar un potente. Se puede utilizar en combo con una habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('One Strike', 'dano', 'Lanzas un único golpe poderoso sobre un objetivo, que, lo hace retroceder 4 casillas. Además, reduce los bonos de [CNS] o defensas del equipamiento. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Consumo de Energía', 'dano', 'Tras recibir un ataque de energía/magia, el Champion puede adquirir momentaneamente, el atributo u elemento de la habilidad para usarla en su siguiente golpe. En caso de no tener elemento, incrementa el mismo en un 10%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Zen', 'buff', 'Al entrar en meditación, el Champion puede conectar con sus aliados en cualquier punto del campo de batalla.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Slash Energy', 'dano', 'Utilizando tus piernas o mediante un brinco, liberas energía en forma de cuchillas de tus piernas que se lanzan hacia los objetivos aplicando [Knock Back].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Marca Limitante', 'dano', 'Tras haber realizado un golpe exitoso, puedes marcar a un enemigo para: evitar que vuelve o limitar en un valor una de sus estadísticas (No HP/SP).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fuga de Aire', 'dano', 'Mediante una patada o puñetazo, lanzas un único golpe hacia la boca del estomago, el cual deja indefenso al objetivo durante 4 turnos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Zen Spin', 'buff', 'Giras rápidamente creando una cúpula de energía que imposibilita recibir cierto tipo de ataques. Tiene sus detalles.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Call of the Spirit', 'utilidad', 'Realizas una canalización de C.F de una ronda. Este estado no se puede interrumpir, salvo que caigas [K.O], sin embargo, tampoco te puedes defender. Tras terminarlo, canalizas el poder de una entidad que se une momentaneamente a tu cuerpo y alma, otorgandote una nueva apariencia durante 7 rondas. En este estado, tus habilidades ganan más rango de uso, así como [VdM] en +4 casillas. Obviamente, ganas también habilidades/bonos por dicha entidad. Terminadas las 7 rondas, las defensas del Champion caen en un 50% y pierde sus resistencias de daño durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'champion-striker' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Sura (Striker)
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Cuerpo y Alma', 'pasiva', 'La conexión entre cuerpo y alma permite que el Sura absorba el dolor y lo transforme en fuerza. Esta habilidad le da mayor resistencia y poder. Por cada 10% de HP perdido, el Sura gana un 10% de aumento en su daño para las siguientes dos rondas, hasta un máximo del 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Purificador', 'pasiva', 'Al golpear, el Sura puede purificar un aliado (quitar un debuff) o erradicar un buff de un enemigo, dependiendo de a quién esté más cerca en el momento del impacto. Además, inflige daño espiritual extra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerza del Caminante', 'pasiva', 'A medida que el Sura se mueve en el campo de batalla (turno), obtiene un buff de daño (hasta un 5%) cada vez que se acerca a un enemigo, con un máximo de 15% de daño adicional. Este buff dura hasta que el Sura se aleje (3x3) o reciba daño significativo. Este buff se activa y desactiva solo si se encuentra más cerca del objetivo que cuando comenzo su ronda, al estar en rango melee la habilidad se mantiene.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Alma Plena', 'pasiva', 'El Sura tiene una probabilidad del 25% de recuperar 10% de su HP después de cada ataque exitoso, sólo si su HP esta por debajo del 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Enlace del Espíritu', 'pasiva', 'El Sura comparte su [Chakra] con sus aliados, incrementando la fuerza de sus habilidades de tipo energía/magia. Además, los aliados que no se vean beneficiados, les otorgara un escudo espiritual invisible que reduce el daño entrante en un 10%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Souless Strike', 'dano', 'El Sura concentra su chakra en el puño y libera un golpe físico directo que atraviesa la defensa del enemigo. Si el objetivo tiene menos del 50% de HP, el daño aumenta en un 20%. Además tiene un 30% de romper escudos/barrera.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Chakra Dispersion', 'dano', 'Lanzas una esfera de chakra en línea recta que crece de tamaño por cada 2 casillas recorridas. Al impactar o llegar a su distancia máxima, explota en área (hasta 4x4) causando daño espiritual y empujando a los enemigos un casillero.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Spirit Breaker', 'dano', 'Lanzas un golpe cargado hacia un punto del cuerpo humano. Aplicando mucho daño. Reduces en un 20% sus siguientes 3 daños y defensas durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Wave of Exorcism', 'dano', 'Crea una onda de energía espiritual que daña y elimina estados alterados en una zona de 3x3. Además sirve para curarte una cantidad del 10% de HP y allegados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Spiritual Anchor', 'dano', 'Lanza un golpe potente hacia el alma del enemigo, que lo deja anclado en la zona sin posibilidad de movimiento durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ruptura Sutil', 'dano', 'Lanza ráfagas de golpes al enemigo en varios puntos del cuerpo. Esto hace que el enemigo pierda contadores/acumulaciones de cualquier tipo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Aura', 'buff', 'El Sura carga su cuerpo liberando un aura que lo previene de estados alterados negativos. Además, incrementa su capacidad de contraataque.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Eight Strikes', 'dano', 'Movimiento con giros y golpes rápidos con palmas que impactan en cono sobre los puntos del cuerpo de los oponentes utilizando su poder espiritual. Esta habilidad interrumpe casteos. Tiene un 25% de aplicar [Desconcertado].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Calma Interna', 'dano', 'El Sura golpea un punto específico del enemigo que interfiere con su flujo espiritual. Esto hace que no pueda superar el daño realizado por un tiempo determinado. Además, reduce su defensa mágica en un 20%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Soul Expansion', 'dano', 'El Sura expande su chakra en un 3x3, haciendo que este arda en una explosión invisible que daña a los enemigos cercanos y les aplica [Silencio] durante 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cuerpo Puro', 'buff', 'ECreás una marca espiritual en ti o un aliado. Si es en ti, tus ataques aumentan un 20%. Si es en un aliado, mejora su Velocidad de Movimiento y Reacción durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('White Lotus', 'buff', 'Entrás en un estado meditativo ofensivo. Aumenta tu INT y STR por 3 rondas. También te permite ver y atacar enemigos en [Hide].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Meditation', 'buff', 'El Sura medita brevemente, liberando su cuerpo de estados alterados y generando un escudo espiritual equivalente al 15% de su HP. Si no ha recibido daño ese turno, el escudo aumenta a 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Puente Interior', 'dano', 'Estado. Conectás momentáneamente con un espíritu guía, lo que te permite repetir tu última habilidad de ataque o defensa, pero con un 10% menos de eficacia. CD: 4 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Resonance Strike', 'dano', 'Lanzas un golpe que vibra con energía espiritual. El daño se propaga en cadena a un enemigo cercano (hasta 2 enemigos en total). Si el segundo objetivo tiene menos del 30% de vida, recibe el doble de daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Chakra Alineado', 'buff', 'Durante este turno, el Sura ignora penalizaciones por terreno, ceguera o ralentizaciones. Además, su siguiente habilidad gana +2 de alcance o +1 de radio de área.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Palma del Vacío', 'dano', 'Deslizás hacia adelante 2 casillas con la palma envuelta en energía. Al golpear, infligís daño espiritual puro e ignorás cualquier tipo de defensa física o mágica. Si el enemigo tiene un buff activo, se lo consume para potenciar el daño en un 25%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Paso Espíritual', 'utilidad', 'El Sura se desplaza en línea recta hasta 3 casillas, atravesando enemigos como si fuera intangible. No activa trampas ni zonas de control durante este desplazamiento. Si termina su movimiento cerca de un enemigo, su siguiente ataque obtiene prioridad de impacto.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Pulso Consciente', 'debuff', 'Envías una vibración espiritual que interfiere con la percepción del enemigo. Área de 2x3 en cono. Aplica [Desorientado] durante 1 ronda. Si ya estaba afectado por un estado, se prolonga 1 ronda más.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Flor de Chakra', 'cura', 'Invocas una pequeña flor espiritual que flota alrededor de un aliado durante 3 rondas. Mientras esté activa, bloquea un debuff y regenera un 5% de su HP por turno. Solo puede haber una flor activa a la vez.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Peace', 'buff', 'Sellás tu energía interior, lo que te hace inmune a interrupciones y retrocesos durante 2 rondas. Además, tus casteos no pueden ser detenidos. Sin embargo, no podés correr ni esquivar durante este tiempo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ascensión Espiritual', 'dano', 'El Sura desata su poder espiritual al máximo, conectando su chakra con su alma de manera profunda. Este golpe amplificado no solo inflige un daño devastador, sino que también mejora las capacidades del Sura de forma temporal. Aumenta el daño del ataque en un 50% y agrega un 30% de daño adicional de tipo Espiritual. Aplica el estado "Despertar Espiritual" al Sura durante 3 rondas, aumentando su daño un 20% y su resistencia a estados alterados en un 15%. Y en enemigos aplica "Debilidad Espiritual" a los enemigos golpeados, reduciendo su defensa en un 25% por 2 rondas. Sin embargo, sus defensas y resistencias bajan a 0. [1 NATURAL E INALTERABLE].', null::text, 'pendiente', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]'),
('Purificación Suprema', 'dano', 'El Sura canaliza su poder espiritual y su capacidad de purificación al máximo nivel, sacrificando una porción de su vitalidad para liberar una onda purificadora masiva. Este golpe inflige un daño devastador a los enemigos, pero con un alto costo de salud para el Sura. El daño de la habilidad aumenta en un 80%, pero consume 10% de la salud del Sura. El Sura elimina un estado alterado negativo de todos los aliados cercanos (hasta un rango de 3x3) y otorga un escudo espiritual a todos los aliados afectados que absorbe hasta el 15% del daño recibido por 2 rondas. Además el Sura aplica un efecto de Purificación Total a todos los enemigos alcanzados por el ataque. Durante 2 rondas, los enemigos tienen una reducción en su defensa de un 20%, y no pueden recibir ningún tipo de beneficio de buff o sanación. Tras su uso, el daño del Sura se reduce en un 50% durante 3 rondas. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'sura-striker' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Geomancer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Natures Wrath', 'pasiva', 'Contratacas a una habilidad de distancia/mágica que te haya impactado de forma natural con una de tus habilidades de Geomancia sin coste con 25% de probabilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Nature Walk', 'pasiva', 'Concentras energía mística en tus pies para poder desplazarte por terrenos naturales nocivos o dañinos para tu salud sin molestias.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Mandamiento Natural', 'pasiva', 'El Geomancer obtiene un bono del 25% de daño en las habilidades de geomancia que se realicen en su entorno correcto. Sin embargo, de no realizarlo en el entorno correcto, el costo de NE aumenta a un 15% y la potencia se reduce en un 10%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerza Natural', 'pasiva', 'Al subir un nivel, el Geomancer obtiene 5 [Puntos Naturales] que sirven para aumentar el chance de éxito de los efectos secundarios de las habilidades de geomancia. Cada habilidad cuenta con un máximo de puntos posibles por asignarse. *Al evolvear se regalan 20 [PNA].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sinkhole', 'dano', 'Una habilidad de geomancia que inflige daño al abrir brechas en el terreno. Aplica [Inmobilice] (15%) (Máx 50%). *Elemento: Neutro. *Terreno: Suelo, tierra desierta, camino, tierra.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Contortion', 'dano', 'Una habilidad de geomancia que inflige daño con el poder de la piedra. Aplica [Stone] (5%) (Máx 15%). *Terreno: Grava, Ladrillo, Muro de piedra, Pared de tierra, Lápida. *Elemento: Neutro.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Torrent', 'dano', 'Una habilidad de geomancia que inflige daño con el poder del agua. Aplica [Toad] (10%) (Máx 25%). *Elemento: Agua. *Terreno: Canal, Río, Lago, Océano, Cascada.', null::text, 'pendiente', '{elemental,agua}', '[["Categoría","Activa"]]'),
('Tanglevine', 'dano', 'Una habilidad de geomancia que inflige daño con el poder de las plantas. Aplica [Stop] (10%) (Máx 30%). *Elemento: Planta. *Terreno: pastizales, matorrales, vides, jardín, bosque.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Tremor', 'dano', 'Una habilidad de geomancia que inflige daño con el poder de la roca. Aplica [Confuse] (20%) (Máx 50%). *Elemento: Tierra. *Terreno: Banqueta/muro de piedra, Basalto , Asfalto.', null::text, 'pendiente', '{elemental,tierra}', '[["Categoría","Activa"]]'),
('Wind Slash', 'dano', 'Una habilidad de geomancia que inflige daño con el poder del aire. Aplica [Disable] (5%) (Máx 30%). *Elemento: Viento. *Terreno: libro (cuero/cartón), árbol, ladrillo, puente, mobiliario, plancha de hierro, musgo, ataúd.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Will o the Wisp', 'dano', 'Una habilidad de geomancia que inflige daño con el poder del terreno circundante. Aplica [Sleep] (20%) (Máx 50%). *Elemento: Fuego. *Terreno: piso de madera, alfombra, cofre, escaleras, cubierta de madera, incendio, volcán, terreno en llamas.', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Quicksand', 'dano', 'Una habilidad de geomancia que inflige daño con el poder del agua contaminada. Aplica [Doom] (5%) (Máx 30%). *Elemento: Agua. *Terreno: pantano, desague, alcantarillado, veneno.', null::text, 'pendiente', '{elemental,agua}', '[["Categoría","Activa"]]'),
('Sandstorm', 'dano', 'Una habilidad de geomancia que inflige daño con el poder del polvo. Aplica [Blind] (20%) (Máx 50%). *Elemento: Viento. *Terreno: Arena, Estalactita, Salina.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Blizzard', 'dano', 'Una habilidad de geomancia que inflige daño con el poder de la nieve. Aplica [Silence] (20%) (Máx 50%). *Elemento: Hielo. *Terreno: Nieve, Hielo, Escarcha.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Wind Blast', 'dano', 'Una habilidad de geomancia que inflige daño con el poder del viento alto. Aplica [Slow] (30%) (Máx 60%). *Elemento: Viento. *Terreno: Techo, Chimenea, Terraza, Terreno alto.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Magma Surge', 'dano', 'Una habilidad de geomancia que inflige daño con el poder del magma, liberando el mismo desde el suelo para lanzarlo hacia los oponentes. Aplica [Death] sobre los enemigos. (Razas y peculiaridades de cada PJ/NPC/Boss modifican este aspect.) (20 NATURAL E IRREDUCIBLE). *Elemento: Fuego. *Terreno: Lava, Maquinaria.', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'geomancer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Monje del Monasterio
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Defensa desarmada', 'pasiva', 'Mientras no estés equipado con una armadura o no estés equipado con algún escudo ganas 50% de HP como Armadura. (Cap de Armadura) (Incursio no cuenta btw)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Maestría en Artes Marciales', 'pasiva', 'Si estás desarmado, cada nivel te da +2 de fuerza. Además, puedes convertir armas que no sean de 2 manos o pesadas en armas de monje. Además, ganas la habilidad de que cuando golpees y no lleves armadura, puedes utilizar el valor de tu destreza en lugar de tu fuerza para causar daño sin importar la distancia recorrido (Golpear como si fuera daño a Distancia). Cada vez que golpees desarmado o con un arma de monje, puedes dar un golpe extra. (Solo puedes tirar para realizar un ATAQUE extra, no acciones, solo ataques.) (No es stackeable)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('KI', 'pasiva', 'Tu SP se transforma en (Ki). Ganas puntos de (KI) empiezas con uno, ganas uno cada 15 niveles. Además, cada 2 rondas sin utilizar (KI) da uno de (KI).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Golpes de Ki', 'pasiva', 'A voluntad, puedes elegir si tus puños llevan ki impregnado, esto permite decidir si tus puños pegan mágico o no, indiferentemente de cómo sea el daño. (Mientras sea con los puños)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Voluntad Sombra', 'pasiva', 'Tras recibir un impacto critico por un acto donde abrace su sombra el usuario queda a 1hp/1sp.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Rafagas de Ki', 'pasiva', 'Durante tu turno, si has gastado un punto de ki durante tu acción, puedes hacer uso de 10% de tu SP para realizar/expulsar ki que causa el mismo daño que el SP gastado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Evasión del monje', 'pasiva', 'Al tirar defensa a ataques en área de terreno, puedes elegir quedarte en el área y evadir el daño. (Tiene sus Detalles) (13+)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Alma de diamante', 'pasiva', 'Al recibir daño mágico o espiritual, recibes un 20% del daño como armadura.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ataque Extra', 'pasiva', 'Puede atacar 2 veces pasivamente x turno.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Caída de Pluma IV', 'pasiva', 'No recibes daño al caer.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Extra Puño', 'pasiva', 'Golpeó dos veces por puño.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Movimiento desequipado', 'pasiva', 'Puedes moverte una casilla extra mientras no tengas una armadura equipada o un escudo, además, puedes moverte sobre superficies líquidas o verticales. Es decir, puedes caminar por una pared durante el movimiento. (No te puedes quedar parado en ellas)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Perfección Propia', 'pasiva', 'Al iniciar tu turno, 1 vez por combate si tienes 0 puntos de Ki recuperas la mitad.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Precisión del Monasterio', 'pasiva', 'Cuando fallas un ataque, puedes gastar uno de ki para aumentar en +2 el ataque. (1-3 de Ki, máximo +6 en ataque.)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuente de Ki', 'pasiva', 'Por cada dos turnos propios del usuario sin usar KI, se recupera un punto de Ki. (Solamente turnos propios, cuentan los de ataque.)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Paso del Viento', 'utilidad', 'Puedes gastar un punto de Ki para soltarte de un agarre o para moverte 3 casillas con este. Además, cuando usas (Paso del Viento) tu salto se duplica permitiéndote saltar el doble de lo normal.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rafaga de Golpes', 'dano', 'Cada vez que conectas un ataque durante tu turno, puedes gastar un punto de ki para golpear con ambos brazos. Cada vez que golpee con tus puños o arma de monje se toma tu STR como daño. (ATQ Basico = Fisico)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Defensa Paciente', 'buff', 'En tu dado de defensa, el Monje consume un punto de Ki, haciendo fluir la energía dentro de él para poder evadir un ataque muy rápido, prioritarios o continuo, en lugar de tener que bloquearlo. Esta habilidad encuentra su debilidad en ciertos ataques mágicos, sellos, velocidad de armas, etc, contando con detalles sujetos a la habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Curación Rápida', 'cura', 'Puedes gastar 2 de ki para curarte una cantidad de vida igual al daño que ocasionarían 2 de tus ataques básicos. (CD: 5 rondas)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Desviar Misiles', 'dano', 'Cuanto te atacan con proyectiles u objetos arrojadizos, esta habilidad te permite asumir la mitad del daño, redirigiendo el proyectil u objeto a su lanzador. Con 17+, se regresa sin asumir el daño. (13+ en defensas)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Stunning Strike', 'dano', 'Cuando golpeas otro objetivo a Melee, puedes gastar 1 punto de ki para aturdir. (Soft Defense) (Se toma en cuenta la CONST) (Tiene Detalles)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Quietud de la mente (3 rondas)', 'buff', 'Al entrar en este estado, te vuelves inmune a los efectos de Charm, intimidación e ilusiones. (12+)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Pureza del cuerpo (3 rondas)', 'buff', 'Te vuelves inmune a enfermedades, veneno y daño necrótico. [10+].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cuerpo Vacío', 'utilidad', 'Puedes gastar 4 puntos de ki para volverte invisible durante 10 rondas, durante ese tiempo eres inmune a todo tipo de daño menos al espiritual o psíquico, adicionalmente puedes gastar 8 puntos de ki para crear la Proyección Astral.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Cuerpo Astral', 'utilidad', 'En este estado tú proyectas tu cuerpo astral en el plano astral, tu cuerpo físico se queda inconsciente, no necesita comida, aire ni envejece, tu cuerpo astral se parece a tu forma mortal replicando tus objetivos y estadísticas, la diferencia es un cordón invisible que te ata a tu cuerpo físico, mientras esto permanezca así, puedes volver a tu cuerpo normal, si este cordón se rompe, mueres instantáneamente, tu forma astral puede viajar por el plano astral y puedes viajar entre los planos astrales mediante portales Cualquier daño que recibas en la forma astral no repercute en tu cuerpo físico, el hechizo dura hasta que tu lo decidas o hasta que te tiren un hechizo que desvanezca magia, si el cuerpo original desciende a 0 de hp, regresas a tu cuerpo de forma inmediata, si el cordón sigue intacto, simplemente quedas k.o, si el cordón tiene algún tipo de daño, mueres. (Espiritual o Psíquico)', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Brazos Astrales', 'dano', 'Tu maestría con el KI te permite invocar una porción de tu yo astral como una acción bonus durante tu turno, como una acción extra durante tu turno puedes gastar un punto de ki para invocar los brazos de tu yo astral. Cuando lo haces, todos los que están alrededor, aliados o enemigos deben tirar defensa (Soft Defense). Si falla la defensa reciben (1d20 + INT) como daño, si superan la defensa solo reciben la mitad. Además, durante 10 rondas estos brazos espectrales se mueven alrededor de tus hombros, tu eliges como se ven y desaparecen si te stunean, incapacitan o mueres. Además, mientras los brazos astrales están activos, ganas los siguientes beneficios: Puedes sumar SAB a tus ataques, cada brazo puede realizar un ataque, además tu alcance es de un cuadrito más. Además, a voluntad, puedes elegir que tu daño se vuelva daño de tipo “Psíquico”, cuando haces que se vuelva daño de tipo “Psíquico” hace que tu daño use INT en lugar de STR pero puede atravesar objetos tangibles. (15+)', '1D20 + INT', 'lista', '{}', '[["Categoría","Crítico"]]'),
('Apariencia del “Yo Astral”', 'utilidad', 'Puede invocar la apariencia de tu “Yo Astral”, como una acción extra cuando activas los Brazos Astrales, puedes gastar un punto extra para invocar la apariencia de tu “Yo Astral”, respeta las mismas condiciones que los brazos astrales. (Desaparecen si te stunean, incapacitan o mueres) Cuando activas la apariencia del “Yo Astral” te aparece una especie de Casco o Máscara que cubre de tu pecho hacia arriba. Obtienes 1200 de armadura y 900 de resistencia mágica. Además, mientras la apariencia esté activa, ganas los siguientes efectos junto a la de los brazos: Ganas “Astral Sight”, “Sabiduria del Espiritu”, “Palabra del Espíritu”, “Cuerpo del Yo astral” (15+)', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"]]'),
('Astral Sight', 'pasiva', 'Puedes ver en la oscuridad apariencia mágica y no mágica a 6 cuadros alrededor de ti.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sabiduria del Espiritu', 'pasiva', 'Tienes ventajas en tiradas de carisma y sabiduría. (Ventaja es tirar 2 veces y tomar la más alta)', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Palabra del Espíritu', 'pasiva', 'Cuando hablas tus palabras pueden ir directo hacia una criatura que esté a 12 cuadros de ti y hacer que solo ese objetivo te escuche o puedes amplificar tu voz para que TODOS los que estén a 12 cuadros de ti, puedan escucharte.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cuerpo del Yo Astral', 'utilidad', 'Cuando tengas tus brazos y apariencia puedes invocar tu cuerpo astral sin gastar tu acción. El cuerpo espectral, cubre tu forma física como si fuera un traje o una armadura, tu decides como se ve. Mientras esté activado ganas los siguientes beneficios. Ganas la habilidad de “Desviar Energía” y “Brazos Empoderados” (15+)', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"]]'),
('Desviar Energía', 'pasiva', 'Puedes desviar cualquier tipo de ataque de energía. Puede ser elemental, psíquico, espíritu, mágico, etc. Recibiendo solamente un 10% del daño que se hubiera recibido.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Brazos Empoderados', 'pasiva', 'Durante cada uno de tus turnos, mientras golpeas con uno de tus brazos astrales puedes causar un daño extra igual a tu sabiduría con cada golpe.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Despertar Astral (20) (Natural - Irreducible)', 'buff', 'La conexión con tu yo astral es completa, permitiendo liberar todo su potencial. Durante tu turno y con un 20 natural (No reducible) puedes gastar todos tus puzntos de ki para invocar tus brazos, apariencia y tu cuerpo del yo astral y despertarlos durante 10 rondas. Este despertar sólo termina si eres derrotado. Durante este estado no puedes ser incapacitado o aturdido, mientras tu yo astral este despertado ganas los siguientes beneficios: Ganas un +2 a todas tus tiradas de defensa y duplicas el bono de armadura y resistencia magica que da Apariencia del “Yo Astral”, ademas ganas la “Astral Barrage/Rafaga Astral”.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Pasiva', 'pasiva', 'Cuando realices un ataque extra durante tu turno, en lugar de golpear 2 veces realizas 3 ataques con tus brazos astrales.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Astral Barrage', 'dano', 'Desatas una rafaga astral de golpes a una distancia máxima de 4 casillas donde todo el daño es “Psíquico”, “Mágico”, “Perforante” y es (1d20*cantidad de golpes que des en un ataque normal + tu ki Maximo) (19+)', '1D20 * golpes + ki', 'lista', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'monje-del-monasterio' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('fister', 'Peleador Experimentado', 'Peleador Experimentado', null::text, 'El Fister debido a su entrenamiento y conocimiento del combate aumenta exponencialmente el daño de sus habilidades físicas. Obteniendo un extra del 30% de daño en cada una de ellas de forma permanente.'),
('fister', '¡No necesito armas!', '¡No necesito armas!', null::text, 'El Fister esta acostumbrado a pelear sin armas, es por ello que, al pelear sin ningun tipo de arma, mejora su reacción enemiga en +1. Además, obtiene un 10% de daño extra en contraataques.'),
('fister', 'Extremidad Férrea', 'Extremidad Férrea', '700 de STR', 'Se desbloquea con 700 de STR.'),
('berserker', 'Barsarkar', 'Barsarkar', null::text, 'Cuando el STR supera los 600 puntos cada punto por encima de 600 aumenta el daño físico en +1.5. Para el resto de stats cuando superan los 250 cada punto aumenta el daño físico en 0.5. (Se aplican bonos)'),
('berserker', 'Naturaleza Vikinga', 'Naturaleza Vikinga', null::text, 'El ASPD del Berserker no puede ser mayor a 1, debido a su naturaleza propia enfocada solo en dar golpes, mas no en la velocidad. Sin embargo, obtienes entendimiento de navegación y resistencia/anulación a ciertos estados alterados que recibas.'),
('berserker', 'Maestría en Martillo', 'Maestría en Martillo', null::text, 'Otorga la maestría en el uso del Martillo, al igual que el 0.5% por nivel.'),
('brumak', 'Límites Superados', 'Límites Superados', null::text, 'El Brumak ha comenzado a superar sus límites y no solo de fuerza. Ignora la ganancia o pérdida de ASPD del arma bélica. Sin embargo, permite utilizar cualquier porcentaje de STR o ATK al momento de utilizar fórmulas de daño.'),
('brumak', 'Siguiente Movimiento', 'Siguiente Movimiento', null::text, 'Al realizar un ataque exitoso, existe un 10% [+5 cada 50 de LCK natural, máximo 40% en total] de obtener un dado extra de turno igual al último usado. Solo se puede usar una vez por ronda.'),
('brumak', 'Intimidación Avanzada', 'Intimidación Avanzada', null::text, 'Otorga la capacidad de intimidar con la presencia más fácil.'),
('brumak', 'Full Stamina', 'Full Stamina', null::text, 'El Brumak no se siente fatigado tras la batalla además, puede pasar algunos días sin beber ni comer sin sentirse fatigado.'),
('monk-striker', 'Brawler', 'Brawler', null::text, 'El monk al usar armas como vendas o nudilleras obtiene un mayor beneficio de ataque, sin embargo puede portar espadas y demás con una reducción en daño.'),
('champion-striker', 'Puente de Espíritus', 'Puente de Espíritus', null::text, 'El Champion tras su entrenamiento espiritual, es capaz de observar, tocar y hablar con espíritus, fantasmas y entes no étereos.'),
('sura-striker', 'Conexión Interna', 'Conexión Interna', null::text, 'El Sura ha cultivado una profunda conexión con el mundo espiritual. Este vínculo le permite canalizar su energía de manera más eficiente en combate. Al realizar una acción de Purificación Espiritual, el Sura aumenta el daño de su siguiente ataque en un 15% durante 2 rondas.'),
('sura-striker', 'Mano del Alma', 'Mano del Alma', null::text, 'El Sura tiene control total sobre su energía espiritual y física. Al conectar con su espíritu interno, puede mejorar sus ataques y defenderse con fuerza adicional. Cada vez que el Sura golpea a un enemigo, su próximo ataque aumenta su daño en un 10% (No se stackea).'),
('sura-striker', 'Nexotium', 'Nexotium', null::text, 'El Sura no solo ve y toca espíritus, sino que puede identificarlos y reconocer su tipo con exactitud. Esto le permite atacar directamente sus esencias con techniques purificadoras o extraer energía residual espiritual tras derrotarlos. Contra enemigos de tipo espectral o con energía espiritual activa, tus ataques hacen +10% de daño, y puedes ver su estado espiritual.'),
('sura-striker', '8 Puntos', '8 Puntos', null::text, 'El Sura ha memorizado los 8 puntos clave de control espiritual del cuerpo (chakras físicos). Si repite ataques en una misma área, los efectos se agravan con cada golpe: disminución de energía, bloqueo de habilidades, pérdida de sentidos, o debuffs severos.'),
('geomancer', 'Maestría en Campanillas', 'Maestría en Campanillas', null::text, 'El Geomancer al adquirir su arma de clase, aumenta su daño[0.5] por nivel, esto se aplica como si fuese desde nivel 30.'),
('geomancer', 'Geomancia', 'Geomancia', null::text, 'Aumenta las habilidades misticas del geomante, pudiendo aprender nuevas, y le permite el control de terrenos. Tu [SP] se vuelve [Natural Energy/EN] Cada habilidad de geomancia gasta un 5% de [NE]'),
('monje-del-monasterio', 'Arma Dedicada', 'Arma Dedicada', null::text, 'Enfocando tu Ki en un arma que el portador desee, puedes transformar este arma en un arma de Monje. Debe ser un arma marcial o simple, debes de saber utilizarla y no puede ser pesada o de dos manos.'),
('monje-del-monasterio', 'Lengua del sol y la luna', 'Lengua del sol y la luna', null::text, 'Gastando 1 punto de ki, puedes tocar la mente de una criatura o un objetivo para aprender y entender tu lenguaje.'),
('monje-del-monasterio', 'Timeless Body', 'Timeless Body', null::text, 'No sufres los efectos del envejecimiento y no te pueden envejecer de forma mágica (aún puedes morir de envejecimiento) además, no necesitas comer ni beber. Te hace inmune a las habilidades de magia de tiempo.'),
('monje-del-monasterio', 'Extension del dominio', 'Extension del dominio', null::text, 'Eres capaz de extender tu alcance de energia natural afuera de tu cuerpo, pudiendo envolver con suficiente practica un arma con esta misma energía, volviendola parte de tu cuerpo, permitiendote sentir y tener acto reflejo en esta misma como si fuera parte de tu cuerpo, obtienes bonificaciones dependiendo del arma con el que se utilice dicha extension.'),
('monje-del-monasterio', 'Astral Force', 'Astral Force', '700 de DEX', 'Se desbloquea con 700 de DEX. El monje del monasterio posee la habilidad de volar a un costo de 10% de su sp por ronda que pase volando, ademas obtiene 1 turno extra cuando activa alguna de las skills del [Astral Self], asi mismo regenera 1 punto de ki cada que activa alguna de las skills del [Astral Self].')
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
where o.slug in ('striker', 'fighter', 'fister', 'fightlander', 'king-of-fighter', 'world-breaker', 'berserker', 'brumak', 'patriarch-matriarch', 'monk-striker', 'champion-striker', 'sura-striker', 'inquisidor-striker', 'geomancer', 'gaiancer', 'terraformer', 'monje-del-monasterio', 'harmonic', 'bluhen')
order by o.nivel, o.nombre;
