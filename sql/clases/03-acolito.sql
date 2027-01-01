-- Acólito y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('priest', 'clase', 'Priest', 30, 1, false, false),
('high-priest', 'clase', 'High Priest', 60, 1, false, false),
('arch-bishop', 'clase', 'Arch Bishop', 100, 1, false, false),
('cardinal', 'clase', 'Cardinal', 150, 1, false, false),
('hierophant', 'clase', 'Hierophant', 200, 1, false, false),
('dark-priest', 'clase', 'Dark Priest', 30, 2, false, false),
('secular', 'clase', 'Secular', 60, 1, false, false),
('dark-bishop', 'clase', 'Dark Bishop', 100, 1, false, false),
('anticristo', 'clase', 'Anticristo', 150, 1, false, false),
('monk-acolito', 'clase', 'Monk (Acólito)', 30, 3, false, false),
('champion-acolito', 'clase', 'Champion (Acólito)', 60, 1, false, false),
('sura-acolito', 'clase', 'Sura (Acólito)', 100, 1, false, false),
('inquisidor-acolito', 'clase', 'Inquisidor (Acólito)', 150, 1, false, false),
('medic', 'clase', 'Medic', 30, 4, false, false),
('doctor', 'clase', 'Doctor', 60, 1, false, false),
('drugg-master', 'clase', 'Drugg Master', 100, 1, false, false),
('pharmacist', 'clase', 'Pharmacist', 150, 1, false, false),
('boticario', 'clase', 'Boticario', 60, 2, false, false),
('sylvian', 'clase', 'Sylvian', 100, 1, false, false),
('druan', 'clase', 'Druan', 150, 1, false, false),
('profano', 'clase', 'Prófano', 30, 5, false, false),
('cultista', 'clase', 'Cultista', 60, 1, false, false),
('pilgrim', 'clase', 'Pilgrim', 100, 1, false, false),
('encarnado', 'clase', 'Encarnado', 150, 1, false, false)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('acolito', null::text, null::text, 0, '{"porNivel":{"HP":10,"SP":15}}', null::text),
('priest', 'acolito', null::text, 1, '{"porNivel":{"HP":190,"SP":200},"bonos":{"DEX":50,"CNS":90,"INT":80,"CHR":20,"LCK":20,"SAB":50,"HP":2500,"SP":2300}}', null::text),
('high-priest', 'priest', null::text, 1, '{"porNivel":{"HP":300,"SP":280},"bonos":{"INT":150,"STR":80,"SAB":200,"CHR":50,"DEX":100,"CNS":100,"HP":3000,"SP":3500}}', null::text),
('arch-bishop', 'high-priest', null::text, 1, '{}', null::text),
('cardinal', 'arch-bishop', null::text, 1, '{}', null::text),
('hierophant', 'acolito', null::text, 1, '{}', null::text),
('dark-priest', 'acolito', null::text, 2, '{"porNivel":{"HP":160,"SP":230},"bonos":{"DEX":70,"INT":100,"SAB":70,"CNS":20,"CHR":40,"AGI":10,"HP":2200,"SP":2600}}', null::text),
('secular', 'dark-priest', null::text, 1, '{}', null::text),
('dark-bishop', 'secular', null::text, 1, '{}', null::text),
('anticristo', 'dark-bishop', null::text, 1, '{}', null::text),
('monk-acolito', 'acolito', null::text, 3, '{"porNivel":{"HP":220,"SP":180},"bonos":{"STR":110,"AGI":30,"CNS":50,"INT":60,"SAB":50,"LCK":30,"HP":1900,"SP":2000}}', null::text),
('champion-acolito', 'monk-acolito', null::text, 1, '{}', null::text),
('sura-acolito', 'champion-acolito', null::text, 1, '{}', null::text),
('inquisidor-acolito', 'sura-acolito', null::text, 1, '{}', null::text),
('medic', 'acolito', null::text, 4, '{}', null::text),
('doctor', 'medic', null::text, 1, '{}', null::text),
('drugg-master', 'doctor', null::text, 1, '{}', null::text),
('pharmacist', 'drugg-master', null::text, 1, '{}', null::text),
('boticario', 'medic', null::text, 2, '{}', null::text),
('sylvian', 'boticario', null::text, 1, '{}', null::text),
('druan', 'sylvian', null::text, 1, '{}', null::text),
('profano', 'acolito', null::text, 5, '{}', null::text),
('cultista', 'profano', null::text, 1, '{}', null::text),
('pilgrim', 'cultista', null::text, 1, '{}', null::text),
('encarnado', 'pilgrim', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Acólito
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Divine Protection', 'pasiva', 'Aumenta tu defensa y mejora significativamente tu capacidad para resistir ataques, habilidades y efectos provenientes de demonios.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Desprecio a los demonios', 'pasiva', 'Incrementa considerablemente el daño que infliges a demonios y criaturas de naturaleza infernal.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Curación', 'cura', 'Restaura la vitalidad de un aliado recuperando una cantidad de HP igual al 20% de tu INT con un cero adicional más 1d6.', 'INT * 20% * 10 + 1D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Agilidad Aumentada', 'buff', 'Otorga un aumento de agilidad a ti o a un aliado equivalente a un tercio de tu INT y aumenta su movimiento en 15 pies durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Agilidad Disminuida', 'debuff', 'Reduce la agilidad de un enemigo en una cantidad equivalente a la mitad de tu INT y disminuye su movimiento en 15 pies durante 3 rondas. Requiere superar una Soft Defense.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ruwach', 'utilidad', 'Libera una onda de energía espiritual que revela enemigos invisibles, ocultos o camuflados. Además, los objetivos revelados tienen un 30% de probabilidad de quedar paralizados.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Penumbra', 'buff', 'Genera una barrera de luz protectora sobre ti o un aliado capaz de bloquear y desviar proyectiles dirigidos al objetivo protegido.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Teleportación', 'utilidad', 'Permite desplazarte instantáneamente de un lugar a otro dentro de tu alcance. Puedes transportarte junto a un aliado al mismo destino.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cruz Bendita', 'dano', 'Realiza un ataque cuerpo a cuerpo utilizando un crucifijo bendecido para infligir daño sagrado especialmente efectivo contra demonios.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Ángelus', 'buff', 'Otorga una bendición celestial que aumenta el HP máximo de los aliados en un 25%. Requiere una tirada de 13 o superior. Si la tirada resulta crítica, el aumento se incrementa al 50%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blessing', 'buff', 'Bendice a un objetivo aumentando sus atributos de FUE, INT y DEX en una cantidad equivalente a la mitad de tu INT durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Warp Portal', 'utilidad', 'Abre un portal hacia una ubicación previamente conocida. Puedes mantener registradas hasta 5 ubicaciones distintas para utilizar esta habilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Luz Divina', 'dano', 'Invoca un poderoso rayo de energía divina que causa daño equivalente a INT × 5 contra demonios. Contra enemigos normales el daño se reduce a INT × 2. Requiere una tirada de 11 o superior.', 'INT * 2', 'lista', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'acolito' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Priest
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Safety Wall', 'buff', 'Creas una barrera que protege de ataques mágicos o de energía.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Resurection', 'cura', 'Puedes revivir a un aliado. [Revive con la mitad de HP y SP] [+10]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('SP Recovery', 'cura', 'Te permite recuperar SP por turno.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Lex Divina', 'debuff', 'Puedes negar una habilidad. [+15]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lex Eterna', 'debuff', 'Marcas los puntos débiles del enemigo para impactar con golpe crítico. Los aliados pueden ver estos puntos. [+15]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Kyrie Elizon', 'buff', 'Te permite colocar un hechizo que crea escudos ante golpes físicos. Aplica a tus aliados como a ti mismo. [10 hits, +1 por cada 100 de INT]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Imposición de manos', 'buff', 'Aumentas el daño de un arma melee bendiciéndola. Aplica también para armas de arquero. [El aumento es INT]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aprecio', 'utilidad', 'Necesitas un bote de agua bendita para bendecir con aprecio a un arma y crear lealtad con la misma.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Santuario Divino', 'cura', 'Creas una zona de curación constante bastante grande. [1d6]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Recovery', 'cura', 'Curas algunos problemas de estado: Veneno, Fuego, Parálisis y Aturdimiento.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Gloria', 'buff', 'Aumenta la velocidad de movimiento e inteligencia de toda tu party. [+40 de INT] [+15 pies] [1d8 turnos]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Turn Undead', 'dano', 'Tiene posibilidad de causar 1HKO a No muertos. Falla en contra de seres que no son "No muertos".', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bells of Belén', 'cura', 'El Priest manifiesta campanas que eliminan los estados alterados de su equipo, otorgando una regeneración del 10% de HP y SP durante 3 rondas. Además, crea una zona de 4x4 donde el daño se reduce en un 20% durante 2 rondas. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'priest' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- High Priest
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Meditatio', 'pasiva', 'Aumenta el crecimiento de tu SP por turno.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Asumptio', 'buff', 'Te permite darle una protección a un aliado que reduce el daño físico en 50%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Basilica', 'dano', 'Zona de defensa total que activa el efecto: "Zona de Paz" [Nadie puede atacar dentro de esta zona, pero cualquiera puede entrar]. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dan Mage', 'dano', 'Conjuras una zona que hace que todo el daño en esa zona sea equivalente 0 de daño físico.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Potenciación divina', 'buff', 'La resistencia de tus buffos y efectos de los mismos son más potentes. [Aumenta en un x2 y solo a la siguiente habilidad que uses]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shell', 'buff', 'Creas una burbuja que reduce en 30% del daño mágico.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Judex', 'dano', 'Iluminas a un enemigo infligiendo daño divino desde el cielo. [INT*5]', 'INT * 5', 'lista', '{}', '[["Categoría","Activa"]]'),
('Highness Heal', 'cura', 'Curas a un aliado con una efectividad mayor al heal normal. [Heal*5]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cristal Wall', 'dano', 'Reflejas cualquier skill que impacte con esta pared. Tiene sus detalles.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Magno Exorcsimo', 'dano', 'Tras castear algunos turnos creas una zona de energía super divina que causa mucho daño a los tipo demonio y daño normal a los no demonio.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Angel Eques', 'cura', 'Aplica el estado [Auto-Revive] sobre un oponente para que este al caer K.O regrese al combate con un 10% de su HP/SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Epiclesis', 'dano', 'Te permite crear un árbol de resurrección a quienes estén cerca curando su HP y SP; a los [Undead] y de tipo oscuro les causara daño y no les permitirá revivir. [15+] [Reviven con un 25% en HP y SP]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Redención', 'cura', 'Sacrificas tu vida para revivir a todos en un área determinada. Reviven con 100% de HP y SP. [Quedas a 1 de HP y 0 de SP]. [20]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'high-priest' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Arch Bishop
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Kyrie Elizion', 'utilidad', 'Se puede cambiar a habiliades mágicas.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Redención', 'buff', 'Ahora, aparte de curarlos totalmente, les otorga un [AC] igual al 20% de HP base del Arch Bishop.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Dan Mage', 'dano', 'Se puede cambiar su efecto para que sea daño mágico.', null::text, 'pendiente', '{}', '[["Categoría","Mejora"]]'),
('Spiritual Thrift', 'pasiva', 'Reduce en un tercio el costo de SP de todas tus habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerza de Fé', 'pasiva', 'Obtienes un AC equivalente al 50% de tu HP y SP mientras mantengas un rezo diario dirigido a Dios.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Clementia', 'pasiva', 'Al utilizar Blessing, todos los afectados reciben un velo inmaculado que reduce el daño recibido en un 10% durante la duración del efecto.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Coluseo Heal', 'pasiva', 'Cuando utilizas Heal o Highness Heal, el resto de tu equipo recibe una curación equivalente al 15% del valor restaurado por la habilidad principal.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Recovery Force', 'pasiva', 'Al utilizar Recovery puedes gastar un 10% adicional de SP para extender sus efectos a todos los miembros de tu grupo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Conversión', 'pasiva', 'Cada vez que derrotas demonios, realizas exorcismos o erradicas manifestaciones del mal, puedes recibir aumentos de CHR, SAB e INT según criterio del GM.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Modestius', 'buff', 'Mediante una bendición sagrada aumentas en +2 las tiradas de HD y SD de todos los miembros de tu equipo durante 2 rondas. CD: 2 rondas. Requiere 12+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Citam Gloria', 'cura', 'Realizas un rezo que reduce a la mitad los efectos o duración de determinados estados alterados negativos. Requiere 14+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Suffragium', 'buff', 'Tras un rezo celestial y consumiendo el 40% de tu SP, reduces en un 30% los tiempos de casteo y preparación de tu equipo. No afecta habilidades con Casteo Fijo. Requiere 15+. CD: 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lex Aeterna Magis', 'debuff', 'Invocas el poder divino mediante una oración. Tras una ronda aparecen siete cruces de energía sagrada que bloquean el movimiento de un objetivo y reducen su capacidad de reacción durante 2 rondas. Requiere 18+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lex Divina Magis', 'debuff', 'Permite bloquear una habilidad conocida de todos los enemigos presentes en el campo mediante una HD. Si intentas detener una habilidad crítica necesitas obtener un 20 natural, transformando la defensa en un SD. Requiere 15+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Adoramus', 'dano', 'Canalizas la voluntad divina en forma de rayos de luz que impactan sobre un único enemigo causando gran daño sagrado. Aplica Ceguera VII con un 40% de probabilidad y reduce el rango visual y funcional del objetivo en un área de 2x2. Requiere 13+.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Cantocandidus', 'buff', 'Permite extender un buff personal a todos los miembros del equipo reduciendo proporcionalmente su efectividad individual.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Clearence', 'cura', 'Realizando una cruz con las manos eliminas múltiples estados alterados y efectos especiales tanto de aliados como enemigos según corresponda. Requiere 13+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Convenio', 'utilidad', 'Utilizas energía divina para teletransportar hasta dos miembros de tu grupo a otra ubicación dentro del campo de batalla o a una distancia considerable. Requiere 12+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Duple Light', 'buff', 'Puede aplicarse sobre armas bendecidas para incrementar en un 30% su daño elemental natural. Si el arma carece de elemento, aumenta en un 30% el daño Holy que produce.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Oratio', 'debuff', 'Mediante una plegaria y la aparición de un ángel reduces en un 30% la resistencia al daño Holy de un enemigo durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Expiatio', 'debuff', 'Durante 3 rondas los ataques físicos y mágicos aliados obtienen el efecto Desgarrante, reduciendo defensas del objetivo en un 20% durante 2 rondas al impactar.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lauda Agnus', 'buff', 'Emites un aura que elimina estados como Freezing, Frozen, Burn, Poison, Paralyzed, Stun y Bleed. Los aliados que no sufran dichos estados aumentan su HP máximo en un 20% durante 3 rondas. Requiere que al menos un miembro esté afectado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lauda Ramus', 'buff', 'Emites un aura que elimina Berserker, Toad, Chicken, Gravity, Float, Stone, Curse, Doom, Silence, Sleep y Hallucination. Los aliados no afectados aumentan su probabilidad de golpe crítico en un 20%. Requiere que al menos un miembro esté afectado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Praefatio', 'buff', 'Aplica Kyrie Elision a todos los miembros de tu grupo en un área de 6x6, incrementando la cantidad de impactos que puede absorber en 3 adicionales.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Renovatio', 'buff', 'Otorga regeneración continua equivalente al 15% de HP y SP durante 5 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Silentium', 'utilidad', 'Invocas el poder divino para aplicar Silencio VIII en una zona de 6x6 durante 3 rondas mediante una SD.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Vituoeratum', 'debuff', 'Permite utilizar Lex Eterna sobre un área ampliada de 8x8. Requiere 15+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sacrament Power', 'buff', 'Canalizas el poder de los Sacramentos y las Virtudes aumentando en un 40% el daño físico, mágico y a distancia. Además incrementas ATK y M.ATK en 2000 puntos mientras reduces tus defensas en un 50%. Cada ataque aplica una Marca Divina que replica el 10% del daño causado durante 10 turnos. Requiere un 20 natural e irreducible.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Divine Disgrace', 'buff', 'Al obtener un 1 natural e inalterable agradeces la desgracia recibida, duplicando la efectividad de Gloria, Suffragium, Magno Exorcismo, Epliclesis y Ángelus.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'arch-bishop' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Dark Priest
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Secular Protection', 'buff', 'Sustituye a Divine Protection. Aumenta tu defensa (+1), obtienes un (+2) cuando te defiendes de seres de atributo [Holy].', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Desprecio Eclesial', 'buff', 'Sustituye a Desprecio a los Demonios. Aumenta tu potencia contra seres de atributo [Holy] y hacia la raza angelical.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Reverse Cure', 'cura', 'Sustituye a Cure. Cambia el atributo y nombre.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Dissaparition', 'utilidad', 'Sustituye a Ruwach. Hace que un objetivo se oculte o entre en [Hide] durante 1 ronda a coste de 5% de SP.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Dark Wall', 'buff', 'Sustituye a Pneuma. Ahora es un muro de oscuridad.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Cruz Inversa', 'dano', 'Sustituye a Cruz Bendita. Lanzas un golpe potente con tu cruz en posición invertida que le otorga el atributo [Cursed].', null::text, 'pendiente', '{}', '[["Categoría","Mejora"]]'),
('Satanael', 'buff', 'Sustituye a Ángelus. Aumenta en un 20% el HP de aliados y propio. Y suma un +1 en el siguiente dado del equipo. Una vez por combate.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Fallen Blessing', 'buff', 'Sustituye a Blessing. Cambia el atributo y nombre.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Dark Ray', 'dano', 'Sustituye a Luz Divina. Ahora es un rayo de oscuridad maldita.', null::text, 'pendiente', '{}', '[["Categoría","Mejora"]]'),
('SP Recovery', 'pasiva', 'Permite recuperar SP de forma automática cada turno sin necesidad de gastar acciones, aumentando la eficiencia natural de regeneración.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Malignant Rebound', 'buff', 'Permite redirigir una habilidad mágica o de energía dirigida hacia ti contra otro objetivo elegido. Requiere 16+. CD: 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sepulcro Profanado', 'cura', 'Mediante plegarias oscuras revives a un objetivo con un 25% de HP y SP. Además aumenta en un 15% su fuente de daño más alta durante 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Lex Corruption', 'debuff', 'Corrompes una habilidad del objetivo alterando sus propiedades y modificando su funcionamiento original. Requiere 15+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lex Decadentia', 'buff', 'Marcas a un objetivo para que la siguiente habilidad de estado aplicada ignore cualquier tipo de defensa. Además incrementa el daño recibido por las siguientes dos fuentes de daño.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Oscura Daruse', 'buff', 'Creas una barrera oscura contra ataques físicos. Si la protección es destruida y el protegido recibe daño, el atacante obtiene un debuff que reduce su daño en un 25% durante 2 rondas. Su capacidad defensiva equivale a la mitad de Kyrie Elizion.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Void Desire', 'debuff', 'Mediante un SD eliminas todos los estados beneficiosos presentes sobre un objetivo. Requiere 12+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Templo Profano', 'dano', 'Creas una zona profana de 5x5 que inflige daño fijo a quienes permanezcan dentro y bloquea cualquier forma de regeneración mientras dure el efecto.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Maleficiencia', 'buff', 'A través de rezos oscuros y una tirada SD aplicas estados alterados a los enemigos. Obtienes un estado adicional por cada 200 de INT natural. Puede aplicar Burn III, Bleeding, Paralize, Poison, Stun, Blind, Congelado y Debilitado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Vanavagloria', 'buff', 'Aumenta la velocidad de reacción otorgando +2 a los dados de reacción durante 2 rondas. Además incrementa STR, INT o DEX dependiendo del cántico utilizado. Los aumentos de estadísticas no pueden acumularse.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Llamado al Infierno', 'utilidad', 'Consumes un 30% de SP para invocar el espíritu manifestado de un NPC caído que luchará a tu lado. Solo puede utilizarse una vez por combate y requiere la presencia de espíritus caídos en el terreno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Furia Profanica', 'buff', 'Realizas un casteo de una ronda que aumenta en un 25% el daño y la eficiencia de todo tu equipo. Tras 3 rondas el efecto finaliza y aplica Incurable durante 3 rondas a los beneficiados. Si durante la bonificación se obtiene un 15+ natural, puedes utilizar Llamado al Infierno una vez adicional en ese combate. Requiere un 20 natural e irreducible.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'dark-priest' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Secular
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Siervo del Mal', 'pasiva', 'Al desviarse hacia las artes oscuras, la alineación del Secular se corrompe y obtiene un bono incrementado de [CHR] al interactuar o negociar con entidades oscuras y demoníacas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Pecador', 'pasiva', 'Cometer transgresiones o actos pecaminosos durante la batalla incrementa de manera progresiva la potencia y efectividad de las habilidades del Secular.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Alma Negra', 'pasiva', 'Reduce en un 15% todo el daño recibido de fuentes de oscuridad y elemento sombra, otorgando además inmunidad total frente al estado alterado [Condena/Doom].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ancient Ort', 'pasiva', 'Al caer un aliado o enemigo en estado K.O. que posea la condición [Zombie/Undead], tiras 1d100 para tomar su control absoluto (impide su resurrección); controlas 1 objetivo (+1 por cada 200 de DEX) a cambio de un costo continuo de SP.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Souless', 'debuff', 'Maldición directa que impone el estado alterado [Zombie/Undead] sobre el objetivo seleccionado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Predatorium', 'buff', 'Entonas una plegaria profana que imbuye los ataques de todos tus aliados con [Daño Vampírico] durante 3 rondas consecutivas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dark Breath', 'dano', 'Exhalas una bruma pútrida proyectable en línea recta (5 casillas) o en un área de 3x3 que causa daño menor e inflige múltiples estados: Stone (15% prob.), Fear, Burn IV, Deep Sleep, Poison V, Sangrado Grave y Blind.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ocasis', 'buff', 'Despliega un campo de energía negativa que anula por completo y reduce a 0 el daño de cualquier habilidad de tipo [Espiritual/Psíquica].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Magipsis Cae', 'buff', 'Emanas un halo de energía umbría que debilita el flujo mágico del entorno, reduciendo en un 25% la potencia de todos los ataques mágicos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Necropolis', 'buff', 'Erige una zona corrompida donde únicamente se permite la ejecución de habilidades de daño directo, anulando cualquier efecto secundario o pasiva que no otorgue incremento de daño.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Nisgrim', 'buff', 'Incrementa sustancialmente la potencia de tus maldiciones y conjuros de sombra, extendiendo en +1 ronda adicional su duración efectiva sobre los enemigos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dark Hole', 'buff', 'Manifiesta una barrera defensiva que absorbe y reduce un 20% del daño físico recibido y un 60% del daño proveniente de fuentes espirituales o psíquicas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Destino Reverso', 'utilidad', 'Consume tu turno para asimilar una habilidad enemiga que puedas replicar, permitiéndote ejecutarla posteriormente en una versión corrupta que invierte sus efectos originales.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chaos Possesis', 'dano', 'Genera un área profana altamente letal contra seres de elemento Luz o atributo Santo, causando daño moderado a blancos neutrales y daño reducido a entidades demoníacas.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Lost Anima', 'dano', 'Lanza una maldición que inflige daño directo y aplica el estado [Confuse], duplicando el daño total (x2) si impacta contra entidades de atributo alma.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Corrumptio', 'debuff', 'Despliega una zona de oscuridad que sella el flujo de vida e impide por completo la resurrección de cualquier objetivo caído dentro de su radio.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Soul Regret', 'cura', 'Ritual de purificación oscura que disipa y remueve el estado [Zombie/Undead] del objetivo seleccionado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Soul Crash', 'dano', 'Desata una onda expansiva en un área masiva de 9x9 casillas que daña el alma exclusivamente de objetivos que no posean el estado [Zombie/Undead] (afecta a aliados).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Vertium', 'dano', 'Maldice el arma o la reserva de energía de un aliado para transferirle un estado alterado conocido, el cual se aplicará con el siguiente ataque o habilidad que conecte.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Rain of Darkness', 'utilidad', 'Invoca una precipitación umbría sobre el terreno que otorga [Regen. HP] del 10% por turno durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cross of Darkness', 'dano', 'Conjura mediante rezo inverso una cruz invertida colosal que inflige daño masivo de elemento [Sombra] y aplica [Gravity], [Débil] y [Quemadura V]. Si se sustituye por un rezo oscuro, anula el daño y abre un portal del cual emerge un demonio para combatir a tu lado durante 4 rondas. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'secular' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Monk (Acólito)
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Cadencia Espiritual', 'pasiva', 'Permite recuperar HP equivalente a [CONS] y SP equivalente a [INT] cuando no realizas acciones. Esta recuperación se ve afectada por [Azura Strike].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Raging Trifecta Blow', 'pasiva', 'Cada ataque básico ejecutado por el Monk golpea tres veces.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fury', 'buff', 'Consume 5 [Spiritual Sphere] para incrementar el daño crítico en un 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mental', 'buff', 'El Monk entra en concentración absoluta para reforzar sus defensas. Reduce en un 90% el daño recibido, pero disminuye a la mitad su movilidad y reduce en un 90% su daño y capacidad ofensiva.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spiritual Sphere', 'buff', 'Genera una esfera espiritual que aumenta el daño en +10 por cada esfera acumulada. Puede mantener hasta 10 esferas al mismo tiempo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Spiritual Throw', 'dano', 'Lanza una esfera espiritual contra un objetivo. Su potencia aumenta según la cantidad de esferas acumuladas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Spiritual Absorb', 'cura', 'Consume una esfera espiritual para recuperar SP.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Root', 'debuff', 'Ejecuta una técnica de agarre sobre un objetivo. Si tiene éxito, ambos quedan inmovilizados durante al menos una ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Impacto Oculto', 'dano', 'Consume una [Spiritual Sphere] para golpear a un objetivo que solo puede ser percibido por seres con sensibilidad espiritual. El daño se calcula mediante [INT + SAB] y resulta difícil de esquivar.', 'INT + SAB', 'lista', '{}', '[["Categoría","Activa"]]'),
('Raging Quadruple Blow', 'dano', 'Realiza una secuencia de cuatro golpes consecutivos que infligen daño al objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Raging Thrust', 'dano', 'Desata una ráfaga de golpes de gran potencia sobre el objetivo. Solo puede utilizarse después de ejecutar [Raging Quadruple Blow] y la cadena se reinicia tras usarla.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Azura Strike', 'dano', 'Concentra toda la energía en un único ataque devastador consumiendo el 95% del SP actual. Requiere al menos una [Spiritual Sphere] y que el usuario se encuentre bajo [Fury]. Tras ejecutarse, la regeneración de SP queda desactivada durante 3 rondas. Posee una canalización base de 5 rondas, reducida en 1 ronda por cada 200 de [INT - DEX]. Aunque no puede generar un crítico convencional, se considera una habilidad crítica por naturaleza.', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'monk-acolito' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Champion (Acólito)
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Combos Iluminados', 'pasiva', 'El Champion mediante su viaje y acercamiento a la palabra del Señor, es capaz de activar nuevos combos para entrar en pelea. Todos pueden comenzar con los básicos (Raging Trifecta Blow) o mediante (Quadruple Blow), luego se ejecutaría (Raging Thrust), y luego se agregarían estos combos: Chain Crush > Fist of Revelation. Glacier Fist > Fist of Revelation. Glacier Fist > Chain Crush > Azura Strike.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Inquisidor', 'pasiva', 'Mientras Fury esté activo, los básicos del Champion (bajo Raging Trifecta Blow) infligen 10% más de daño y no pueden ser evadidos por enemigos con menos INT que el Champion.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Eco Divino', 'pasiva', 'Al ejecutar un combo o acción que gaste un [SS] existe un 40% de regenerar o ganar un [SS].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ilumination', 'pasiva', 'Reduce el costo de 95% de SP de [Azura Strike] a un 80%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Raging Palm', 'debuff', '(Requiere Fury) Lanza un potente ataque al golpear a un objetivo con su palma mediante fuerza divina. Esta habilidad hace retroceder al objetivo e incluso, tiene un [25%] de aplicarle [Debilitado].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Zen', 'utilidad', 'Permite invocar el máximo de [Spiritual Sphere] de una sentada. [15+] CD: 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Snap', 'utilidad', 'Permite al Champion aplicar un TP hacia rango del objetivo a distancia melee, con el fin de comenzar un combo, sin embargo, este combo siempre comenzará con básicos. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chain Crush', 'dano', '(Solo utilizable luego de Raging Thrust o Glacier Fist) Se abalanza sobre el opontente en una violenta sucesión de golpes que hace mucho daño al objetivo. Además, tiene un 10% de ejecutar [Azura Strike] con un 50% de poder y efectos como acción seguida sin casteo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Glacier Fist', 'dano', 'Mediante el gasto de una [SS] como mínimo, lanza un golpe con el puño que realiza mucho daño y le aplica [Inmobilizado] al afectado durante 1 ronda entera.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sacred Hammer', 'dano', 'Gasta 2 [Spiritual Sphere]. El Champion golpea el suelo enviando una onda sagrada que daña y ralentiza a todos los enemigos en un cono frente a él. (Efecto de Ralentizado: -25% de velocidad de movimiento y ataque durante 2 rondas).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Divine Lance', 'dano', 'Lanza una proyección de su energía espiritual en línea recta, perforando a los enemigos y causando daño sagrado. Aumenta su daño si atraviesa más de un enemigo.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Ascetic''s Wrath', 'buff', 'Durante 3 rondas, el Champion sacrifica 10% de su HP máximo para potenciar todo su daño físico en 25%. No puede ser dispeleado y sigue activo aunque la vida baje peligrosamente.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Blessed Wall', 'buff', 'Manifiesta un muro de energía divina que elimina el daño/efectos de habilidad que no sobrepasen el 50% del actual del Champion.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sacramental Uppercut', 'dano', 'El Champion canaliza su poder espiritual en un devastador gancho ascendente. Si conecta, lanza al objetivo por los aires, interrumpiendo cualquier casteo o habilidad de canalización.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Penance', 'dano', 'Un golpe dirigido a castigar el pecado del enemigo. Entre más daño haya recibido el Champion durante el combate, más fuerte será este golpe. [15+] Tiene sus detalles.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fervent Faith', 'dano', 'Canalizando su fe ardiente, el Champion golpea el suelo provocando una pequeña explosión de energía espiritual alrededor suyo (daño en área pequeña). Todos los enemigos en el área reciben daño moderado y sufren una reducción del 15% a su defensa física durante 2 rondas. Si esta activo [Fury] el daño aumenta en un 50%.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Holy Chain', 'debuff', 'El Champion invoca cadenas sagradas que surgen del suelo para atrapar a varios enemigos cercanos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('First Of Revelation', 'dano', 'El Champion invoca un destello de iluminación divina en su puño, golpeando a su oponente con la manifestación física de su fe inquebrantable. Esta habilidad aplica daño al [Alma] del oponente, aplicando daño perforante. Requiere de [Fury] y 2 [SS]. Si el daño viene de un combo, este multiplica el valor del último ataque en un x2.5 y aplica [Silencio]. Si es usado de forma aútonoma, el daño propio se beneficia en un x3 y aplica [Weak]. Si el enemigo cae al ser impactado, aumenta el ASPD en +2 durante 3 rondas. Se ejecuta en combo con un 25% de probabilidad. [20 NATURAL E IRREDUCIBLE].', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'champion-acolito' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Medic
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Equipo de Medicina', 'pasiva', 'El Medic conoce y sabe utilizar el equipo médico con el que cuenta. Esta habilidad mejora según el conocimiento [SAB e INT] del Medic y su aprendizaje sobre el mundo médico.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Chequeo', 'utilidad', 'El Medic puede emitir un chequeo preeliminar para comenzar su trabajo. Permite conocer el HP de un enemigo, sus estados activos y su nivel.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bísturi Vulcan', 'dano', 'Lanza un bísturi que desfragmente en varios más creando una rafaga de cortes en un objetivo. Gasta el bísturi. [STR+AGI+[INT/2]]', 'STR + AGI + (INT / 2)', 'lista', '{}', '[["Categoría","Activa"]]'),
('Inyection Malus', 'debuff', 'Inyectas a un enemigo para otorgarle un estado aleatorio (Stun, Weakness, Confuse, Seekness).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inyection Happyness', 'debuff', 'Inyecta a un enemigo anestesiandolo, quitandole estados benéficos y en caso de no poseer ninguno durmiendolo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inyection Vitae', 'buff', 'Aumenta el HP total de un aliado otorgando [Armor class] del 25% de su HP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inyection Accel', 'buff', 'Inyecta a un aliado aumentando su agilidad y velocidad, así como su pulso cardíaco otorgando [Frenzy] por 3 rondas. *Aplicar esta habilidad de forma continúa y sin descanso desemboca en daños al objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inyection Adrenaline', 'buff', 'Inyecta adrenalina a un aliado para que este se recupere del estado de K.O, asi mismo otorga el estado [Rush] y otros estados segun su % de hp. A 25% o menos otorga [Frenezy], 50% o menos otorga [Rush], 51 % o mas otorga [Emoción]. [+15]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Primeros Auxilios', 'buff', 'Otorga una curación a un aliado. [Fórmula de HEAL]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Surgery', 'cura', 'Realiza una cirugía a un aliado para que este se recupere, en caso de estar K.O se recupera todo su HP, el efecto de la operación depende del estado del objetivo. Existe un % de éxito y fallo según la dificultad y dominio del Medic. [18+ Irreducible] [De usarse como 20 aumenta ligeramente el % de éxito]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'medic' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Doctor
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Inyectus Malus', 'debuff', '(Stun, Confuse, Fear, Weak, Lento, Sick, Blind, Sleep, Paralize, Drunk, Burn o Frozen). Durante 3 rondas. Además, los estados no se pueden remover en este lapso de tiempo (Salvo Sleep y Frozen) y (Stun) que dura solo una ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Stamina', 'pasiva', 'El Doctor cambia su SP por [Stamina].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cita Médica', 'pasiva', 'El Doctor aplica un contador al momento de "atender" a un objetivo, dicho contador se denomina como "Cita Médica", con un máximo de 5 stacks. En aliados mejora en un 5% las aplicaciones de sus habilidades, y en enemigos tiene el efecto contrario. El Doctor decide en que momento gasta este porcentaje de mejora.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Puntos Vitales', 'pasiva', 'Al atacar a un punto vital o cierto punto importante del cuerpo, puede aplicar un estado alterado según la zona. Esto se puede usar de forma beneficiosa como perjudicial.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Medicina Autotidacta', 'pasiva', 'El Doctor puede crear más habilidades o medicina según sus avances y el equipo que posea.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Dosis', 'pasiva', 'El Doctor puede incrementar o disminuir la dosis utilizando diferente cantidad de materiales o su [Stamina] para lograr diferencia en el intervalo de los efectos de sus medicamentos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Hechos no palabras', 'pasiva', 'El Doctor no se ve afectado en sí por el efecto de [Silence], pues no necesita cantar sus habilidades para efectuarlas o crearlas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Versov Cure', 'cura', 'Creas una medicina la cual al otorgarla elimina el estado [Anticura] y [Antiregeneración].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Electro Therapy', 'cura', 'Utilizas un desfribilador para sacar a un objetivo de [K.O] con un 1 de HP. También, lo puedes usar como ataque a melee para aplicar el estado [Paralísis III].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sutura', 'cura', 'Coses las heridas de un objetivo para detener el estado [Sangrado] y [Sangrado Grave]. Además, lo puedes usar de diferentes formas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Floryngale', 'buff', 'Creas una medicina que al ser consumida, otorga sobre las siguientes 3 rondas [Daño Vampírico].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cure Link', 'cura', 'Creas un estado mediante la unión de hilos en los cuales, permite compartir las curas y estados alterados positivos entre tu equipo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Status Cure', 'buff', 'Creas un medicamento que aumenta una estadística de un objetivo. Según sus materiales es cual estadística se ve mejorada. Al renacer, puede mejorar estadísticas secundarias.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Speed Slice', 'dano', 'Realiza un corte veloz y limpio con un arma afilada que provoca el estado [Sangrado III], además de daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Peplau Rigje', 'utilidad', 'Creas un medicamento que aplicar [Revitalia] durante 4 rondas igual al 10% del HP del Doctor.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Drenaje', 'debuff', 'Clavas una inyección en un objetivo, drenandole su sangre, restando así su [SP] en un 5%. Este SP no puede ser recuperado de manera convencional, salvo con más sangre.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mejora Médica', 'buff', 'El Doctor duplica la potencia de su siguiente habilidad o médicina, costandole un 15% de su [Stamina]. En caso de no poder ser mejorada, le aplica un efecto adicional.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Medicine', 'cura', 'Crea una medicina que cura con mayor efectividad que [Primeros Auxilios].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Anticuerpos', 'utilidad', 'Crea una medicina que genera anticuerpos ante determinados estados alterados, enfermedades o buffos para neutralizarlos. Se deben tener los objetos necesarios.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Medicina Milagrosa', 'buff', 'Crea un medicina que potencia un aspecto en específico sobre algo que se requiera o necesite, mediante los requerimientos necesarios.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Drug Dix', 'buff', 'Es una especie de veneno no letal, el mismo confiere efectos secundarios negativos a las habilidades del Doctor. Mediante este veneno, se puede aplicar un estado alterado de [Inyectus Malus] a elección salvo [Stun]. Receta: x1 Plástico, x1 Agua Estancada, x1 Fruta Prodida, x1 Metal.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Recreación Medicinal', 'utilidad', 'El Doctor al entender como funciona un estado en combate, crea una medicina que se asemeje a dicho estado para poderlo usar. Requiere de materiales y entendimiento del estado en mayor o menor medida, en caso de comprenderlo, lo recrea en su totalidad si posee lo necesario.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Angel Sleep', 'debuff', 'Mediante esta medicina, invierte los estados alterados positivos en negativos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Excess Heal', 'cura', 'Crea una medicina que quiebra la estabilidad de salud de un objetivo, haciendo que el mismo al recibir una cura, reciba daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Grace Vid', 'utilidad', 'Crea una medicina que recupera de diversos estados alterados negativos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Experimentell Medizin', 'buff', 'Mediante tus conocimientos en medicina y mentalidad, creas una sala de operación en el campo de batalla igual a un 8x8, en este, obtienes un x5 de todas tus medicinas durante la duración del crítico (4 rondas), en esta zona, mediante un [SD] al lanzar esta habilidad, creas una marca sobre enemigos y aliados, sobre los cuales podras hacer TP en tu turno, para poder "experimentar" con ellos, otorgandoles debuffos en sus tiradas de defensa o reacción contra ti o un usuario designado por el Doctor. [20 NATURAL E IRREDUCIBLE].', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'doctor' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Prófano
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Divine Protection', 'pasiva', 'Tu defensa aumenta ante ataques de miembros de otras congregaciones religiosas en un 10%. Aumenta en un 30% ante ataques de tus enemigos eclesiales.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Desprecio Sobrio', 'pasiva', 'Aumenta tu daño en un 15%, contra tus enemigos eclesiales, y un 10% contra los demonios. Si es un demonio profesante de tu fé, esta pasiva se anula.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Blessing', 'buff', 'Bendices una bebida alcoholica la cual, al ser tomada, aumenta tu [STR/INT/DEX] en [AGI/3], además, obtienes resistencia a estados alterados mentales/ilusorios.', 'AGI / 3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Alcohol Bendito', 'dano', 'Ataque a melee o distancia, en la cual lanzas o revientas una botella de alcohol bendito a un enemigo. Es monobjetivo. Hace mayor daño a los objetivos enemigos de tu religión.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Extasis Humeante', 'debuff', 'Se libera un humo denso y ardiente de color rosa en una zona de 4x4, los cuales al ser aspirados aplican daño. El daño es el doble contra enemigos eclesiales.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Vinum Proetia', 'buff', 'Rompes una botella de vino de la cual surgue una cúpula de 2x2 que protege de ataques mágicos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Resurrection', 'cura', 'Bendices una copa de vino, con la cual revives a un aliado del estado de K.O con un [25%] de [HP/SP]. Además, el mismo se vuelve inmune a estados alterados por 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Kyrie Elizon', 'buff', 'Se crea un un aura de color rosa alrededor del afectado el cual le brinda mayor probabilidad evasiva.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Recovery', 'utilidad', 'Se reemplaza [Stun/Aturdimiento] por [Sueño/Sleep].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Devon Pleasure', 'dano', 'Conjuras el poder de tu deidad mediante un rezo, en el cual, lanzas un potente ataque den forma una tormenta de pétalos de color rosa y dorado, el daño se efectua ante enemigos eclesiales y demonios que no sean de tu fé. A los que no cumplen esta condición, se les otorga el estado [Placer], el cual reduce sus defensas en -2 durante una ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'profano' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Cultista
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Asumptio', 'buff', 'Otorga un aura de color rosa a un aliado, el cual reduce el daño físico en un 25%. Pero, otorga un 50% de probabilidad de efectuar un contraataque con una habilidad que no sea [CRÍTICA] ni supere un el 15+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dan Mage', 'dano', 'Viertes alcohol en una zona de 3x3, en la cual, todo daño mágico/o energía es equivalente a 0.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Shell', 'buff', 'Otorgas un aura de color dorado a un objetivo, para reducir el daño espiritual, psiquico y radiante en un 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Magno Exorcismo', 'dano', 'Aplica mucho daño a los enemigos eclesiales y demonio. Daño normal a los que no cumplan estas características. Los aliados dentro de la zona, obtienen [Frenzy] durante una ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Manzana de Erise', 'cura', 'Se crea en el suelo una silueta de una manzara rosada que elimina los estados alterados negativos y revive a los que esten dentro de la zona con un 10% de HP/SP. Los enemigos de tipo [Holy] no podran ser resucitados si caen K.O en esta zona.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Aura Festiva', 'buff', 'Al emitir un rezo al despertar, permite aumentar en +2 los (2) primeros dados de [Charm] efectuados durante el día.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Festejo en Equipo', 'buff', 'Al haber brindado con tu equipo al menos una vez, el primer buffo efectuado obtiene un efecto extra.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Encanto Profano', 'debuff', 'Lanzas un [Charm] a los enemigos para inducirles el estado [Provoke], los ataques que recibas de los afectados, se reducen en un 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aburistim', 'buff', 'Marcas a un objetivo mediante un [SD] que le aplica el estado [Aburrido], este hará que sus animos de combate bajen, reduciendo el daño que realice, pero tambien reduciendo el daño que reciba en un 50%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'cultista' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Pilgrim
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Alcholium Thrift', 'pasiva', 'Sustituye a Spiritual Thrift. Reduce el costo de SP en un tercio.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fuerza de Fé', 'pasiva', 'El Pilgrim cuenta con un [AC] equivalente al 30% de su HP y SP, siempre y cuando emita un rezo a Dios al día. Además, obtiene +1 en defensas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Modestius', 'buff', 'Aumenta en +1 las tiradas de [HD] y [SD] de tu equipo durante 2 rondas. CD: 5 rondas. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Suffragium', 'buff', 'Mediante un rezo al cielo, y gastando un 40% de SP, el Arch Bishop reduce en un 30% los casteos fijos de su equipo. [15+] CD: 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lex Aeterna Vinum', 'buff', 'Sustituye a Lex Aeterna Magis. Conjuras el poder divino de tu deidad, mediante un rezo, del cual, tras una ronda. Caen 7 botellas de alcohol de energía divina que vierten su contenido al enemigo que reduce su reacción durante 2 rondas, además de duplicar el daño recibido por ataques mágicos y de energía en un x2. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Adoramus', 'dano', 'Se realiza un casteo donde el Pilgrim convoca el poder de Dios en forma de petalos de luz que caen sobre un único enemigo, realizando mucho daño, e incrementando según la naturaleza del objetivo. Esta habilidad aplica [Placer] en los objetivos durante 2 rondas. Además, reducen en -2 las tiradas de [CHR/SD/HD] durante 2 rondas. [16+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Oratio', 'debuff', 'Realizas un sacrificio de botella de alcohol para tras castear una ronda fijo (no se puede reducir), una manifestación de tu deidad, la cual, lanza una lluvia de pétalos que aumenta en un 30% el daño físico que reciba dicho objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Expiatio', 'buff', 'Los ataques físicos y mágicos de los aliados, durante 3 rondas, obtienen los efectos de volverse [Radiantes/Necróticos/Espirituales] según el canto del Pilgrim. Puede cambiar entre tipo por aliado, pero no más de uno a la vez.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Praefatio', 'buff', 'Utiliza [Kyrie Elizion] sobre todos los miembros de tu party a tu al rededor en un 6x6. Además, obtienes un 30% de poder reedirigir habilidades de energía/magia que recibas durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Canto de Diva', 'debuff', 'Sustituye a Silentium. Llamas al poder de tu deidad, para aplicar mediante un [SD] manipular el accionar enemigo, impidiendo que este realice su siguiente acción sea tanto ofensiva como defensiva. [13+] [CD: 3 rondas]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Flare Passion', 'dano', 'Evocas una llama del calor de tu cuerpo, el cual se manifiesta sobre el escenario, la misma al entrar en contacto con tu alcohol divino, genera una explosión de 8x8 que hace mucho daño. Además, aplica una marca divina que aumenta el daño que reciban dichos objetivos con el elemento fuego. [13+]', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Contact of Love', 'buff', 'Colocas un aura de color dorado sobre ti o un aliado, que permite compartir estados. Esto se puede usar para compartir estados únicos. Los estados únicos tienen una duración de 3 rondas, con un CD de 2 rondas. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Malfiction Down', 'cura', 'Utilizas tu calentura para hacer ??? y eliminar estados alterados negativos de nivel alto de tu cuerpo y alma. Al ser aplicado en aliados estos se ¿calientan? y obtienen el estado [Frenzy] durante 3 rondas, además todos los afectados, se vuelven inmune a estados de hielo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Wine Circulation', 'buff', 'Tomas una bebida santificada, para incrementar los efectos de protección sobre ti o un único aliado. Este efecto no puede ser traspasado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Petal Seducction', 'dano', 'Lanzas petalos afilados hacia un enemigo, al cual marcas con [Placer]. Si vuelves a efectuar esta habilidad a un objetivo con placer, le aplicaras el estado [Knock Back] durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('End of a Euphoria', 'buff', 'El Pilgrim sacrifica hasta su ultima botella de alcohol para realizar un último brindis. Al tomar esta copa, obtiene el estado [Invencible] siendo inmune el daño/estados alterados que reciba durante 5 rondas, pero no porá utilizar habilidades de soporte. Pasado este efecto, el Pilgrim caerá K.O.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]'),
('Benediction of Pleasure', 'buff', 'Utilizando el poder del placer, aumentas el Daño Físico, Mágico y de Distancia en 40%. Además, incrementas en [+1000] las estadísticas de [ATK] y [M.ATK] a coste de reducir las defensas en 25%. Cada ataque efectuado aplica el estado [Placer Carnal] que reduce la reacción ante ataques en -5. Este ultimo efecto dura solo una ronda. [20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'pilgrim' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('priest', 'Bienaventurado', 'Bienaventurado', null::text, 'Aumenta tu CHR en +1 por nivel. Además, permite tirar dados de convencimiento sobre la religión. Y te vuelves más carismático con los miembros de las iglesias'),
('arch-bishop', 'Miembro Eclesial', 'Miembro Eclesial', null::text, 'Al ser un alto miembro de la Iglesia, puedes utilizar tu SAB como reemplazo en tiradas de estadísticas cuando corresponda. Además, obtienes bonificaciones adicionales determinadas por tu rango eclesiástico.'),
('arch-bishop', 'Fé Escuchada', 'Fé Escuchada', null::text, 'Reduce el tiempo necesario para completar los casteos de las habilidades del Arch Bishop.'),
('arch-bishop', 'Iglesia', 'Iglesia', null::text, 'Tu posición dentro de la Iglesia te otorga autoridad en asuntos religiosos, capacidad de mediación y reconocimiento como figura diplomática.'),
('arch-bishop', 'Santidad', 'Santidad', null::text, 'Permite iniciar el combate con un buff previamente preparado siempre que no sea una habilidad crítica.'),
('dark-priest', 'Excomulgado (Dark Priest)', 'Excomulgado', null::text, 'Fuiste exiliado de la iglesia debido a tus conductas impulcras y profánas. Pierdes el atributo [Holy] en tus habilidades, ahora ganando el atributo [Cursed]. Todas las habilidades de [ACÓLITO] cambian a su versión oscura.'),
('secular', 'Maledictor', 'Maledictor', null::text, 'El Secular puede proferir maldiciones contra sus enemigos para imponerles penalizadores o estados alterados durante el combate, escalando según sus capacidades mágicas oscuras.'),
('monk-acolito', 'Puño de Acero', 'Puño de Acero', null::text, 'Aumenta el daño infligido con armas de nudillo y permite utilizar prácticamente cualquier tipo de armamento basado en puños o nudilleras.'),
('champion-acolito', 'Devoción Implacable', 'Devoción Implacable', null::text, 'Aumenta la efectividad de todos los combos ejecutados por el Champion. Cada golpe de combo exitoso incrementa el daño de los siguientes en un 5% (máximo 20% de bonificación acumulativa por combo).'),
('medic', 'Abandono Religioso', 'Abandono Religioso', null::text, 'El Medic pierde todas sus habilidades de Acólito, pero es capaz de obtener recetas y conocimientos para nuevas inyecciones y demás que antes la Iglesia le impedia observar.'),
('medic', 'Primeros Auxilios (Medic)', 'Primeros Auxilios', null::text, ''),
('medic', 'Maestría en Inyecciones', 'Maestría en Inyecciones', null::text, 'Permite el conocimiento, función y aplicación de inyecciones. A niveles altos, permite la creación y utilización de otras/diferentes tipos de inyecciones. *Nota: Todas las habilidades [Inyection] gastan 1 aguja y sus respectivos componentes. *Nota: El Medic demora 1 ronda en preparar la inyección en caso de no contar con los componentes necesarios.'),
('medic', 'Maestría en Bísturi', 'Maestría en Bísturi', null::text, 'Otorga dominio y aumento de daño en ataques que utilicen un bisturí como arma principal.'),
('medic', 'Medicina Básica', 'Medicina Básica', null::text, 'Otorga los conocimientos básicos de medicina.'),
('doctor', 'Doctor', 'Doctor', null::text, 'Confiere conocimientos médicos de alto nivel. Asimismo, otorga bonificaciones en situaciones de inteligencia, diplomacia, tretas y demás.'),
('doctor', 'Salvador', 'Salvador', null::text, 'El Doctor es capaz de salvar la vida de un NPC/Jugador con riesgo de muerte o de revivirlo de contar con lo necesario.'),
('doctor', 'Medicina Natural', 'Medicina Natural', null::text, 'El Doctor conoce sobre las plantas y sus efectos medicinales, siendo capaz de usarlos en sus farmacos.'),
('doctor', 'Ojo Médico', 'Ojo Médico', null::text, 'El ojo de un médico es invaluable. El Doctor es capaz de reconocer casi cualquier estado alterado, buffo, debuffo u enfermedad que se le presente.'),
('doctor', 'Compactador', 'Compactador', null::text, 'El Doctor tiene la capacidad de modificar la forma en la cual presenta sus medicamentos, pudiendo ser en pastillas, jarabe, inyecciones, gas y demás medios con los que pueda contar.'),
('doctor', 'Conocimientos Anátomicos', 'Conocimientos Anátomicos', null::text, 'El Doctor conoce la anatomía de diferentes especie y cuerpos, es capaz de utilizar este conocimiento a su disposición.'),
('doctor', 'Maestría de Pulso', 'Maestría de Pulso', null::text, 'Otorga maestría en instrumentos de tijeras, agujas y el conocimiento de realizar costuras médicas, así como un buen pulso.'),
('doctor', 'Conocimiento en Venenos', 'Conocimiento en Venenos', null::text, 'Confiere conocimiento en venenos.')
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
where o.slug in ('acolito', 'priest', 'high-priest', 'arch-bishop', 'cardinal', 'hierophant', 'dark-priest', 'secular', 'dark-bishop', 'anticristo', 'monk-acolito', 'champion-acolito', 'sura-acolito', 'inquisidor-acolito', 'medic', 'doctor', 'drugg-master', 'pharmacist', 'boticario', 'sylvian', 'druan', 'profano', 'cultista', 'pilgrim', 'encarnado')
order by o.nivel, o.nombre;
