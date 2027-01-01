-- Merchant y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('alchemist', 'clase', 'Alchemist', 30, 1, false, false),
('brewer', 'clase', 'Brewer', 60, 1, false, false),
('biolo', 'clase', 'Biolo', 100, 1, false, false),
('ecletic', 'clase', 'Ecletic', 150, 1, false, false),
('axiom', 'clase', 'Axiom', 200, 1, false, false),
('blacksmith', 'clase', 'Blacksmith', 30, 2, false, false),
('whitesmith', 'clase', 'Whitesmith', 60, 1, false, false),
('mechanic', 'clase', 'Mechanic', 100, 1, false, false),
('meister', 'clase', 'Meister', 150, 1, false, false),
('armerista', 'clase', 'Armerista', 60, 2, false, false),
('anima', 'clase', 'Anima', 100, 1, false, false),
('prime', 'clase', 'Prime', 150, 1, false, false),
('quimico', 'clase', 'Químico', 30, 3, false, false),
('genetista', 'clase', 'Genetista', 60, 1, false, false),
('creator', 'clase', 'Creator', 100, 1, false, false),
('fakerist', 'clase', 'Fakerist', 150, 1, false, false),
('treasure-hunter', 'clase', 'Treasure Hunter', 30, 4, false, true),
('greedy', 'clase', 'Greedy', 90, 1, false, true),
('avarice', 'clase', 'Avarice', 140, 1, false, true)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('merchant', null::text, null::text, 0, '{"porNivel":{"HP":13,"SP":12}}', null::text),
('alchemist', 'merchant', null::text, 1, '{"porNivel":{"HP":210,"SP":150},"bonos":{"STR":20,"DEX":70,"AGI":10,"INT":100,"SAB":50,"CHR":10,"LCK":20,"HP":2000,"SP":1100}}', null::text),
('brewer', 'alchemist', null::text, 1, '{}', null::text),
('biolo', 'brewer', null::text, 1, '{}', 'El Biolo obtiene los conocimientos de los Homúnculos Primordiales, estos son las creaciones primordiales que todo Biolo debe conocer, siendo solamente de manifestar la versión [Esencial] de los mismos. - Amistir: Tank. - Lif: Soporte. - Filir: Daño Físico. - Vanilmirth: Daño Mágico. Materiales: x1 Piedra Filosofal + Sangre (x1000 por cada Rango de Recurso de Jefe) + x5 Objetos de Jefe del Rango al que se quiera llegar + (Materiales específicos). * El [Cariño] influencia la capacidad de recibir órdenes de los homúnculos. Amistir. Materiales: Requerimientos de H. Primordial + x1 E. Primordial de Tierra + x5 E. Tierra + x1 Escudo de Clase A o Superior + x1 Mineral de Clase A o Superior. Al nivel 50 desbloquea su segunda apariencia y [Piel de Adamantio + Bloodlust]. Lif. Materiales: Requerimientos de H. Primordial + x1 E. Primordial de Planta+ x5 E. Planta + x5 Pociones Concentradas Z + x1 Ser vivo u alguna parte de un ser vivo. Al nivel 50 desbloquea su segunda apariencia y [Neuro Plasticidad + Carga Mental]. Filir. Materiales: Requerimientos de H. Primordial + x1 E. Primordial de Viento+ x5 E. Viento + x5 Plumas+ x1 Arma de clase A o Superior. Al nivel 50 desbloquea su segunda apariencia y [Vuelo Acelerado + SBR 44]. Vanilmirth. Materiales: Requerimientos de H. Primordial + x1 E. Primordial de Fuego y Agua + x1 E. Elemental (Fuego, Agua, Viento, Tierra y Rayo) + x1 Slime +x1Catalizador Mágico u Algo que lo pueda contener + 10.000 de Maná. Al nivel 50 desbloquea su segunda apariencia y [Cambio de Instrucción + Autodestrucción]'),
('ecletic', 'biolo', null::text, 1, '{}', null::text),
('axiom', 'merchant', null::text, 1, '{}', null::text),
('blacksmith', 'merchant', null::text, 2, '{"porNivel":{"HP":200,"SP":100},"bonos":{"STR":90,"DEX":80,"CNS":50,"LCK":40,"CHR":20,"INT":20,"HP":1900,"SP":1300}}', null::text),
('whitesmith', 'blacksmith', null::text, 1, '{}', null::text),
('mechanic', 'whitesmith', null::text, 1, '{}', null::text),
('meister', 'mechanic', null::text, 1, '{}', null::text),
('armerista', 'blacksmith', null::text, 2, '{}', null::text),
('anima', 'armerista', null::text, 1, '{}', null::text),
('prime', 'anima', null::text, 1, '{}', null::text),
('quimico', 'merchant', null::text, 3, '{"porNivel":{"HP":250,"SP":150},"bonos":{"STR":50,"AGI":30,"DEX":90,"INT":50,"LCK":10,"CHR":30,"HP":1500,"SP":1500}}', null::text),
('genetista', 'quimico', null::text, 1, '{}', null::text),
('creator', 'genetista', null::text, 1, '{}', 'El Creator obtiene los conocimientos de los Homúnculos Primordiales, estos son las creaciones primordiales que todo Creador debe conocer, siendo solamente de manifestar la versión [Aberrante] de los mismos. - Amistir: Tank. - Lif: Soporte. - Filir: Daño Físico. - Vanilmirth: Daño Mágico. Materiales: x1 Piedra Filosofal + Sangre (x1000 por cada Rango de Recurso de Jefe) + x5 Objetos de Jefe del Rango al que se quiera llegar + (Materiales específicos). * El [Cariño] influencia la capacidad de recibir órdenes de los homúnculos. Amistir. Materiales: Requerimientos de H. Primordial + x1 E. Primordial de Tierra + x5 E. Tierra + x1 Escudo de Clase A o Superior + x1 Mineral de Clase A o Superior. Al nivel 50 desbloquea su segunda apariencia y [Piel de Adamantio + Bloodlust]. Lif. Materiales: Requerimientos de H. Primordial + x1 E. Primordial de Planta+ x5 E. Planta + x5 Pociones Concentradas Z + x1 Ser vivo u alguna parte de un ser vivo. Al nivel 50 desbloquea su segunda apariencia y [Neuro Plasticidad + Carga Mental]. Filir. Materiales: Requerimientos de H. Primordial + x1 E. Primordial de Viento+ x5 E. Viento + x5 Plumas+ x1 Arma de clase A o Superior. Al nivel 50 desbloquea su segunda apariencia y [Vuelo Acelerado + SBR 44]. Vanilmirth. Materiales: Requerimientos de H. Primordial + x1 E. Primordial de Fuego y Agua + x1 E. Elemental (Fuego, Agua, Viento, Tierra y Rayo) + x1 Slime +x1Catalizador Mágico u Algo que lo pueda contener + 10.000 de Maná. Al nivel 50 desbloquea su segunda apariencia y [Cambio de Instrucción + Autodestrucción]'),
('fakerist', 'creator', null::text, 1, '{}', null::text),
('treasure-hunter', 'merchant', null::text, 4, '{}', 'Al evolucionar se pierden: Aumenta el Peso, Revolución del Carrito, Carrito.'),
('greedy', 'treasure-hunter', null::text, 1, '{}', null::text),
('avarice', 'greedy', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Merchant
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Ruido', 'buff', 'Utiliza un altavoz para amplificar la moral y la fuerza física del usuario y de sus aliados en un 10%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Vendimia', 'buff', 'Otorga la capacidad de desplegar tiendas portátiles en cualquier lugar utilizando el inventario de su carrito.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mammonite', 'dano', 'Lanza una potente ráfaga de energía imbuida con el poder del dinero, gastando una cantidad específica de zennys para infligir daño masivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Revolución de carrito', 'dano', 'Lanza violentamente su carrito contra los enemigos; el daño infligido escala según el peso acumulado, y el vehículo rebota entre los rivales cercanos.', '1D20 + STR + peso * 10', 'lista', '{}', '[["Categoría","Activa"]]'),
('Apreciación', 'buff', 'Concede la habilidad experta para identificar y distinguir con precisión la rareza, calidad y valor de objetos y materiales.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'merchant' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Alchemist
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Mezcladores por doquier', 'pasiva', 'Permite combinar 10 materiales aleatorios cualesquiera para fabricar de forma directa 10 unidades de mezcladores.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Principio de Alquimia', 'pasiva', 'Permite transmutar y crear diversas herramientas alquímicas conocidas por el usuario según la disponibilidad de materiales que posea. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Alquimista (Inspección)', 'pasiva', 'Permite examinar e inspeccionar cualquier material para acceder a recetas que el Alquimista conozca previamente o que formen parte del conocimiento popular.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Busca Poción', 'pasiva', 'El Alquimista conoce con exactitud el inventario de sus pociones y es capaz de localizar y equipar cualquier poción al instante entre el resto de sus objetos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Obtención Sentimental', 'pasiva', 'Al derrotar a un enemigo, permite extraer su [Esencia Sentimental] para utilizarla en creaciones alquímicas (la probabilidad de obtención escala con LCK). Tipos de esencia: Ira, Tristeza, Gozo, Fe, Deseo, Esperanza, Miedo, Culpa y Amor.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Alquimista Sabelotodo', 'pasiva', 'Puedes agregar materiales a tus creaciones para hacerlas de área, concentradas o duraderas:. Potenciación: Piedra roja x1. AoE: Incienso x1. Concentradas (Aumenta su potencia 100%): Piedra luminosa x1. Duradera: Aumenta la duración de los efectos: Tinta x1.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fusión Alquimica', 'pasiva', 'Permite fusionar materiales para crear nuevos materiales:. Piedra Roja: Jellopy + Sangre x1. Piedra Luminosa: Jellopy + Sangre x1 + esencia luz. Incienso: Agua de cualquier tipo x1, E. Ira x1, E. Tristeza x1, E. Amor x1, Cualquier tipo de hierba aromatica.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Alquimia', 'pasiva', 'Permite fusionar materiales para crear nuevos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Equipo de Alquimia', 'utilidad', 'Permite impregnar una pieza de equipo (set, arma o accesorio) en un brebaje especial que evita que sea robada o destruida durante un periodo determinado. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lanzador', 'dano', 'Añade pólvora a cualquier preparado o creación alquímica para otorgarle de forma automática la propiedad de ser arrojadiza o de tipo lanzable.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Venenox', 'dano', 'Lanza una mezcla corrosiva de componentes tóxicos que inflige daño equivalente a INT/2 y posee la capacidad de asestar impactos críticos.', 'INT / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Reacción Simbiótica', 'debuff', 'Mediante una pócima de unión, establece un vínculo orgánico con un objetivo para transferir o recibir un 30% de todas las estadísticas durante 1d10 rondas (en enemigos requiere ingesta previa). Consume un 5% del HP del Alquimista por ronda de forma incurable mientras permanezca activa.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Purificación Athanor', 'cura', 'Aplica un baño astral que disipa por completo estados alterados de veneno, conversiones elementales, corrupción y alteraciones de emociones a cambio de SP y reactivos estándar.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Lectura de Flujo', 'utilidad', 'Analiza detenidamente la estructura de un objetivo para identificar con precisión qué afinidades y propiedades elementales posee activas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mercurio Interno', 'buff', 'Incrementa en un 25% la potencia y efectividad de los estados naturales que posea un aliado o un enemigo. Consume un 20% del SP del usuario.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Flora Nature', 'dano', 'Se crea una planta que hace daño al objetivo. Se debe tocar el objetivo para realizar esta accion. Si un aliado está cerca 1 casilla del enemigo, la planta le hará de STR + AGI del aliado. - Materiales: Semillas de cualquier tipo x1, Planta muerta x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Azufre Ardiente', 'dano', 'Combina azufre, sal y mercurio para generar esferas ígneas. Al acumular 5 esferas, dispara un cañón de azufre que ignora defensas o pasivas, reduce las defensas del blanco en un 60% e inhibe el uso de cualquier tipo de energía durante 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Condensación Etérea', 'utilidad', 'Despliega una niebla mística capaz de cristalizar a un objetivo si este posee menor DEX que el Alquimista (la duración depende de la diferencia de DEX). Materiales: E. Deseo x1 + Baba x1 + Pelo x1 + Agua Mineral x1 + reactivos base.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cambio Emocional', 'buff', 'Imbuye un sentimiento en el objetivo; si coincide con el elemento del ataque, su efectividad aumenta un 30% (en enemigos exige mayor SAB que el rival y roleo): Fuego (Ira), Agua (Tristeza), Viento (Gozo), Tierra (Fe), Rayo (Deseo), Luz (Esperanza), Oscuridad (Miedo), Veneno (Culpa) y Planta (Amor).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Emocional', 'utilidad', 'Permite sintetizar una poción cargada de resonancia sentimental utilizando Esencia Sentimental x1 junto a los catalizadores habituales.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Efervescencia', 'buff', 'Concede una acción o turno adicional a un aliado, o acelera el turno de un enemigo para infligirle de inmediato daño fijo equivalente a la estadística de AGI del Alquimista.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Alquimista Práctico', 'buff', '[10+] Permite crear bebidas nuevas para aumentar los status de sus aliados. Se utiliza [DEX] para el fallo al igual que [LCK]. La poción se mejora en [Brewer] duplicando su efecto al usar doble material. Req: E. (Requerida) x1 + Baba x1 + Resina de Monstruo x1. - Pócima Fuersonis: Aumenta el STR. /. Req: E. Ira. - Pócima Inteligonis: Aumenta INT. /. Req: E. Tristeza. - Pócima Dexonis: Aumenta DEX. /. Req: E. Amor. - Pócima Constitucionis: Aumenta CNS. /. Req: E. Fé. - Pócima Suertonis: Aumenta LCK. /. Req: E. Deseo. - Pócima Agilidonis: Aumenta [AGI] /. Req: E. Gozo. - Pócima Sabiduronis: Aumenta [SAB]. /. Req: E. Esperanza. - Pócima Carismonis: Aumenta CHR. /. Req: E. Miedo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sublimación', 'debuff', 'Liberas una niebla emocional condensada, cuya resonancia provoca un estado alterado dependiendo de la esencia sentimental usada. - E. Dolor: [E. Tristeza] Slow Cast en un [30%] y [Silencio]. - E. Cólera: [E. Ira] Aumenta el daño de habilidades en un 15% y reduce las curaciones en un 70%. - E. Extasis: [E. Gozo] Aplica [Confuse] a los enemigos durante 2 rondas. - E. Vínculo: [E. Amor] Víncula a los enemigos, pudiendo pasar un porcentaje del daño recibido o efecto reducido de estados negativos. - E. Convicción: [E. Fe] Reduce el movimiento y reacción de los afectados en 1 ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ebullición', 'dano', 'Calienta un mezclador con mortero y Esencia de Ira para infligir daño porcentual y [Quemadura Grave] durante 3 turnos (DPT igual a Fuerza y reduce un 90% las curaciones recibidas).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Acid Demonstration', 'dano', 'Botella de ácido que se lanza al objetivo (INT* 3 )+ STR de un Aliado (Base) + INT del Objetivo + (CNS del objetivo* 5). [De no contar con un aliado, la habilidad tiene un índice de fallo]. Materiales: Botella explosivax1, Acido terrorifico x1', 'INT * 3 + str_aliado + int_objetivo + cns_objetivo * 5', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Poder Alquímico', 'utilidad', 'Permite materializar y activar de forma instantánea cualquier creación o fórmula alquímica sobre todos los objetivos del combate sin consumir materiales, a costa de sacrificar un 7% de tus barras de HP y SP. [CRÍTICO INVERSO - 1 NATURAL]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'alchemist' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Brewer
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('La casa invita', 'pasiva', 'Habilita el uso y aplicación de pociones y consumibles a larga distancia mediante técnicas de lanzamiento.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sintetizador de Pociones', 'pasiva', 'Permite fusionar dos o más pociones en un solo frasco para combinar sus efectos; posee un porcentaje de fallo condicionado por la armonía de los componentes mezclados.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Calidad De Objetos', 'pasiva', 'Derrotar a un enemigo que posea un elemento asignado otorga la probabilidad de extraer inciensos, esencias sentimentales o componentes elementales para crafteo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Poción de Mutación', 'utilidad', 'Invierte los estados activos en el objetivo (aquellos que permitan inversión), respetando el tiempo restante si la duración original es menor a 2 rondas. Materiales: Semillas x1 + Botella de Agua x1 + Esencia Planta x1 + Sangre x1. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción de Duración', 'utilidad', 'Extiende la duración de un estado o buff activo por 1 ronda adicional (+1 ronda extra por cada 150 puntos de SAB natural). Materiales: Tinta x1 + Jellopy x1 + Piedra Luminosa x1 + Agua x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Magicula', 'buff', 'Incrementa la estadística secundaria de Magic Attack en 10 puntos por cada nivel del consumidor durante 5 rondas. CD: 2 rondas. Materiales: Botella de Agua x1 + Naranja x1 + Sangre de Animal x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción del Fruto Prohibido', 'debuff', 'Reduce la estadística de Fe en un 10% base (aumenta cada 20 niveles; límite máx. de 50% tras nivel 100) durante 5 rondas. CD: 2 rondas. Materiales: Agua x1 + Manzana x1 + Veneno de Serpiente x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Temple', 'debuff', 'Reduce la estadística de Bravery en un 10% base (aumenta cada 20 niveles; límite máx. de 50% tras nivel 100) durante 5 rondas. CD: 2 rondas. Materiales: Agua de manantial x2 + Incienso x1 + Esencia Hielo x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Defensu', 'buff', 'Incrementa la estadística secundaria de Defensa en 10 puntos por cada nivel del consumidor durante 5 rondas. CD: 2 rondas. Materiales: Agua Purificada x1 + Caparazón x1 + Jellopy x5 + Carne x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Incrimage', 'buff', 'Aumenta en un 15% la probabilidad de ataque crítico del objetivo durante 3 rondas. Materiales: Agua Purificada x5 + Esencia Rayo x5 + Botella de Sangre x1 + Manzana x1. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Crimage', 'buff', 'Incrementa el daño crítico recibido/causado en un 10% (+5% por cada 100 de LCK base; máx. 15%). Materiales: Agua Purificada x10 + Botellas de Sangre x1 + Piedra Roja x1 + Polvo x1 + Hueso x1. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción ASD', 'buff', 'Otorga +1 de ASPD si el consumidor posee 10 o menos de ASPD; si supera dicho umbral, acarrea un 50% de riesgo de inducir paro cardíaco. Materiales: Agua Electrificada x1 + Baba de Caracol x1 + Esencia Rayo x10 + Cuerno x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Agidae', 'buff', 'Incrementa la velocidad de movimiento en +2 casillas (+1 casilla por cada 250 de AGI natural; máx. +4). Materiales: Agua Purificada x3 + Alas de Insecto x1 par + Naranjas x3 + Esencia Viento x3.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción de Amplitud', 'utilidad', 'Amplía el rango de alcance de habilidades y ataques básicos en +3 casillas (+1 por cada 200 de AGI/DEX natural; máx. +6). Materiales: Carne x1 + Plástico x1 + Agua Estancada x1 + Semillas de Sandía x1 + Huesos x2.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Vacc', 'utilidad', 'Antídoto avanzado para remover estados alterados severos (debe especificarse el objetivo o receta). Materiales base: Agua Purificada Grande x1 + Esencia Planta x5 + Esencia Viento x5 + Esencia Tierra x5 + Azúcar x1 + Hueso x1 (más reactivos específicos según la afección a purgar). [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Vidae', 'cura', 'Restaura un 25% del HP máximo del objetivo, superando la potencia de una poción estándar. Materiales: Agua Purificada x1 + Medicina x1 + Hierba Roja x3 + Miel x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Poción Ultra-Vidae', 'cura', 'Restaura un 50% del HP máximo del objetivo mediante una fórmula de alta concentración. Materiales: Agua Purificada x1 + Medicina x3 + Hierba Roja x7 + Miel x2 + Huesos x2 + Manzana x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Poción Zonae-V', 'cura', 'Despliega una nube curativa que restaura un 20% de HP a todos los aliados en un área de 3x3. Materiales: Agua Purificada x1 + Medicina x4 + Hierba Roja x5 + Miel x2 + Naranja x1 + Carne x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Poción Terraform', 'debuff', 'Restaura el terreno alterado revirtiendo las casillas afectadas a sus propiedades originales. Materiales: Agua Purificada x1 + Esencia Planta x2 + Esencia Tierra x4 + Huevos x2 + Flores x5 + Sangre x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Statule', 'debuff', 'Restablece las estadísticas del objetivo a sus valores base previos a sufrir reducciones (no aplica si los puntos se redistribuyeron). Materiales: Esencia Luz x1 + Agua Purificada x3 + Vitamina/Naranja x1 + Manzana x1 + Semillas x2.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción Metamorf', 'cura', 'Permite transmutar las fuentes de curación aplicadas en daño directo, armadura, bonos de estadísticas o Armor Class. Materiales: Agua Estancada x1 + Lodo x1 + Limón x1 + Huesos x2 + Miel x1 + Jellopy x5 + Piedra Luminosa x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Poción V-DATA', 'cura', 'Restaura un 25% de HP y otorga un bono de +1 en tiradas de dado al objetivo durante 2 rondas. Materiales: Agua Purificada x10 + Recurso Jefe Rango A x1 + Piedras x5 + Limón x1 + Carambola x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Poción V-E-R', 'buff', 'Restaura un 25% de HP y concede un 15% de reducción contra daño elemental recibido. Materiales: Agua Purificada x10 + Recurso Jefe Rango B x1 + Esencia Multielemental x3 + Limón x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poción V-EG', 'cura', 'Restaura un 25% de HP y permite intercambiar dos valores de estadísticas (exclusivo entre principales o entre secundarias). Materiales: Agua Purificada x10 + Resortes x2 + Hierba Roja x2 + Hierba Azul x2 + Hierba Morada x1 + Coco x1 + Madera de Calidad x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Poción V-V', 'cura', 'Restaura un 25% de HP y otorga el estado [Visión Verdadera] durante 2 rondas. Materiales: Agua Purificada x10 + Veneno de Serpiente x1 + Luciérnaga x1 + Esencia Luz x5 + Huesos x5.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Poción V-C', 'cura', 'Restaura un 25% de HP, reduce los tiempos de casteo y disminuye los Casteos Fijos en -1. Materiales: Agua Purificada x10 + Botella de Maná x1 + Papel x2 + Tinta x1 + Sangre x1 + Hueso x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ramage Potion', 'dano', 'Elabora una poción ofensiva cuyos daños y efectos secundarios dependen de la poción base elegida; permite añadir mezclas adicionales con [10+] y cada [+2] subsiguiente.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Acrescendo Potion', 'debuff', 'Altera las proporciones físicas de un objetivo incrementando o reduciendo su tamaño corporal. Materiales: Hueso x2 + Hierba Azul x2 + Hierba Roja x1 + Polvo x1.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Éxtasis del Creador', 'utilidad', 'Estado pasivo inamovible que dura todo el combate; permite manufacturar consumibles tácticos en batalla cuya potencia escala con los materiales usados. Habilita crafteos como: Poción (HP), Éter (SP), Gotas de Visión (Blind), Hierba Eco (Silence), Beso de Dama (Frog), Aguja Dorada (Stone), Agua Bendita (Undead/Vampire), Remedio (estados Nivel I) y Cola de Fénix (remueve K.O. con tirada 18+). [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inciensos', 'dano', 'Elabora inciensos que generan efectos de aromaterapia tales como caos mental, fear, charm, sensibilidad al impacto, potenciación sensorial o relajación según las esencias sentimentales empleadas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Restaura Todo', 'debuff', 'Permite sintetizar por única vez en el combate una poción suprema capaz de restaurar y purificar por completo al objetivo seleccionado. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Siguiente Ronda', 'pasiva', 'Cada vez que el homúnculo cae K.O, pierde los efectos de las pociones y entra en el estado de [Sleep], en el cual permanecerá hasta recargarse de energía nuevamente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"],["Grupo","Homúnculo"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'brewer' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Biolo
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Catabolismo', 'utilidad', 'El Creator puede desinvocar o deshacer uno de sus homunculos y no volverlo a invocar dentro de 5 rondas.', null::text, 'no_lleva', '{}', '[]'),
('Llamar Homúnculo', 'utilidad', 'Permite llamar a un homunculo nuevo.', null::text, 'no_lleva', '{}', '[]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'biolo' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Blacksmith
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Ore Discovery', 'pasiva', 'Otorga prioridad al saquear los restos de los enemigos que puedan servir para la forja e incrementa la tasa de obtención de materiales útiles (metales, telas, etc.).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Salesman', 'pasiva', 'Reduce el costo monetario de la habilidad [Mammonite] en un 10% y concede descuentos superiores al comerciar en tiendas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Upgrade Lv.3', 'pasiva', 'Permite elevar el nivel de refinamiento de un arma o pieza de equipamiento hasta un límite máximo de Nivel 3.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ore Craft', 'pasiva', 'Permite procesar y sintetizar acero de forja combinando mineral de hierro y carbón.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Skin Tempering', 'pasiva', 'Otorga un templado corporal permanente que reduce el daño elemental de fuego recibido en un 20% y el daño físico en un 10%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Arms Craft', 'utilidad', 'Permite forjar diversas armas utilizando madera, metal y componentes adicionales. Habilita la creación de: hachas, dagas, nudilleras, espadas, lanzas, bastones, martillos, cadenas, escudos, arcos, pistolas y sus respectivas municiones.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Equipment Craft', 'buff', 'Permite manufacturar piezas de armadura utilizando madera, metal y diversos materiales. Habilita la confección de: cascos, pecheras, botas, correas, capas y hombreras.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ground Barrier', 'buff', 'Asestas un martillazo contra el suelo para levantar una barricada de tierra comprimida que funciona como barrera protectora frente a ataques.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Refinamiento', 'buff', 'Permite incrementar las estadísticas, bonos y fórmulas de escalado de un arma en base a su nivel y al grado de éxito obtenido en la forja. [15+] [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hammer Fall', 'dano', 'Descargas un golpe contundente descendente con el martillo hacia un objetivo o zona, infligiendo daño y aplicando [Stun] por 1 turno con un 30% de probabilidad.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Power Thrust', 'buff', 'Incrementa en un 15% el daño con armas del usuario y en un 10% el daño de las armas de sus aliados durante 2 rondas consecutivas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Adrenaline Rush', 'buff', 'Aumenta la velocidad de ataque (ASPD) de todas las armas de los miembros de tu grupo en +1 durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Enchanted Stone Craft', 'buff', 'Permite fabricar piedras elementales útiles como catalizadores, potenciadores o fuentes de daño elemental (triplicar o quintuplicar materiales aumenta su tamaño y potencia): Agua, Viento, Fuego, Tierra o Rayo (requiere Esencia del elemento respectivo x5).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Light Weapon', 'buff', 'El arma seleccionada ignora por completo cualquier penalización asociada a su tamaño o peso durante 2 rondas. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hilt Binding', 'buff', 'Consume un 10% de SP para duplicar la duración original de las habilidades activas [Adrenaline Rush], [Light Weapon] y [Power Thrust].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Grand Smash', 'dano', 'Asestas un martillazo que causa daño directo y repele al rival 4 casillas hacia atrás; puede ejecutarse a distancia proyectando una onda de viento dañina de hasta 3 casillas de alcance.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Power Release', 'buff', 'Sobrecargas la energía del arma para magnificar sustancialmente la potencia y los efectos de la siguiente habilidad ejecutada con ella.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hammer Spin', 'dano', 'Giras a gran velocidad sujetando el martillo a dos manos para desviar e inutilizar ataques físicos entrantes, permitiendo a su vez dañar a los rivales cercanos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Prensa Ígnea', 'dano', 'Envuelves tus herramientas o martillo en llamas vivas para asestar un golpe ígneo que inflige daño y aplica el estado [Burn].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Power Maximize', 'dano', 'Desata el límite del arma, garantizando que el siguiente impacto exitoso inflija el valor de daño máximo posible según el nivel del artefacto. [CRÍTICO - 20 NATURAL / REDUCCIÓN MÁXIMA HASTA 17]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'blacksmith' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Whitesmith
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Mejor Herrero', 'pasiva', 'Facilita la refinación y mejora de equipo, reduciendo significativamente las probabilidades de fallo o de rotura del armamento durante el proceso.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Forja Ardiente', 'pasiva', 'Otorga control sobre el elemento fuego (escalable en rango y potencia con las evoluciones del WS); permite imbuir armas propias o aliadas para aplicar [Burn III].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Upgrade Lv. 6', 'pasiva', 'Amplía la capacidad máxima de refinamiento permitiendo elevar armas y piezas de equipo hasta el nivel 6 de mejora.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Peletero de Blanco', 'pasiva', 'Incrementa la obtención de botín de recursos para creaciones del WS y permite desarmar armas o armaduras para recuperar componentes y forjar nuevos diseños.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ojo de Herrero', 'pasiva', 'Permite inspeccionar instantáneamente cualquier objeto para deducir de qué materiales está compuesto y obtener de forma directa su receta de creación.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Metal Frenzy', 'pasiva', 'Reduce de forma considerable los tiempos necesarios para fabricar, refinar o reparar todo tipo de armas y piezas de armadura.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Carta Removida', 'pasiva', 'Confiere la técnica necesaria para extraer cartas incrustadas en el equipo (posee probabilidad de fallo, la cual puede reducirse invirtiendo dinero).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('¡El dinero todo lo puede!', 'utilidad', 'Permite pagar cantidades de dinero para incrementar directamente las probabilidades de éxito en las tareas de creación, refinamiento y reparación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Money''s Power', 'buff', 'Incrementa el daño general infligido por el Whitesmith en proporción directa a la cantidad de Zennys que decida invertir y consumir en la acción.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cart Remodeling', 'dano', 'Remodela el carrito a cambio de 100k de zenny (escala con el nivel), optimizando la precisión y daño de ciertas habilidades y habilitando nuevas modificaciones mecánicas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cart Boost', 'buff', 'Aumenta la velocidad de desplazamiento del carrito para desplazarse más rápido por el campo de batalla durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Carronado', 'dano', 'Gira el carrito en círculos para infligir daño alrededor del WS, elevando a los enemigos por el aire y esparciendo fuego dañino (puede aplicarse directo sobre el terreno).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fire Cannon', 'dano', 'Efectúa un disparo ígneo directo utilizando un cañón integrado en el chasis del carrito mejorado.', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Tunear', 'buff', 'Incrementa la velocidad de movimiento (VdM) y la velocidad de ataque (ASPD) del WS durante 1 ronda (+1 a los valores según el nivel de [Cart Remodeling]).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('High Speed Cart', 'dano', 'Embestida veloz con el carrito que causa daño, aplica [Confuse] y un 10% de probabilidad de [Stun] (con [Cart Boost] sube el daño y a 25% de Stun; escala con ASPD, tirando Stun 1 vez). [14+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Shattering Strike', 'debuff', 'Consume un 20% de SP para debilitar y desgastar la armadura o arma de todos los objetivos dañados por 3 rondas, mermando su efectividad; con [20], tiene 40% de quebrar la pieza. CD: 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Mental Work', 'buff', 'Otorga inmunidad frente a habilidades de daño mientras trabajas en forjar o reparar una pieza en combate a cambio de perder dados SD y HD; no protege contra estados o debuffs y termina al acabar o fallar la labor. [15+] CD: 5 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Axe Slice', 'dano', 'Ejecuta un corte frontal con el hacha que cuenta con un 40% de probabilidad de infligir el estado [Bleed].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Armor Power', 'buff', 'Permite asimilar el efecto de 1 pieza de equipo (+1 extra por cada 300 puntos en INT-DEX-STR-CNS o cada 50 de SAB natural) para utilizar dicha propiedad durante el combate. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Weapon Power', 'utilidad', 'Permite asimilar el efecto o habilidad de 1 arma (+1 extra por cada 300 puntos en INT-DEX-STR-CNS o cada 50 de SAB natural) para adaptarla a tus capacidades y usarla en combate. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Axe Boomerang', 'dano', 'Arroja el hacha a larga distancia en trayectoria de retorno, infligiendo daño a los enemigos tanto en el trayecto de ida como al volver a las manos del usuario.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Análisis Optimo', 'utilidad', 'Permite escanear y visualizar con precisión los puntos de salud (HP) totales y las resistencias defensivas del objetivo seleccionado. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Flame Launcher', 'debuff', 'Proyecta una llamarada continua en línea recta (7 casillas) o en un área de 4x4, contando con un 60% de probabilidad de aplicar el estado [Burn V].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Power Swing', 'dano', 'Asesta un golpe pesado con el hacha con un 50% de probabilidad de causar [Parálisis] y un 30% de activar [Axe Boomerang] de forma automática (con tirada de [16+], la activación es del 100%).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Infra-Escan', 'utilidad', 'Emite un destello de luz con sensor infrarrojo que revela enemigos en estado [Hide]; los objetivos detectados tienen un 30% de probabilidad de sufrir -15% de defensa física y -10% de defensa mágica.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Change Efecto', 'utilidad', 'Permite modificar o reconfigurar las propiedades especiales de armas o piezas de equipo en función de las capacidades y límites técnicos del herrero.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Efecto Activo', 'buff', 'Otorga a los portadores de tu equipo una barrera protectora de [AC] equivalente al 25% del HP máximo del Whitesmith, beneficiando también al propio usuario tras su activación. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Maximun Refinement', 'buff', 'Canaliza el calor del fuego para sobrecalentar un arma o armadura, elevándola temporalmente a nivel 10 de refinamiento (o al máximo disponible por nivel) y desbloqueando una nueva habilidad por 5 rondas a cambio del 30% de HP. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'whitesmith' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Armerista
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Precio de Armas', 'pasiva', 'El Armerista gasta una cantidad determinada de dinero o energía para invocar armas en combate, cuyo costo varía según las características y el rango del armamento.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Forjador de Armas Elite', 'pasiva', 'El Armerista elimina la probabilidad de fallo al momento de forjar o craftear armas, reduce los tiempos de creación y aumenta el límite de bonos/runas de refinado hasta un máximo de +5 (exceder este umbral sin la debida técnica puede quebrar el arma).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Habitación de Armerista', 'pasiva', 'Concede una dimensión de bolsillo para almacenar sus creaciones con una capacidad base de 10 armas (+1 espacio adicional por cada 100 puntos naturales en STR, INT, DEX o CNS).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Invocador de Armas', 'pasiva', 'Permite manifestar armas básicas sin bonificaciones para el combate, así como proyectar copias temporales de armas memorizadas que se disipan tras un tiempo y no pueden almacenarse en la habitación.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Mejora de Material', 'pasiva', 'Permite mejorar la calidad de los materiales de las armas, así como alterar o sustituir los componentes de un arma propia ya creada o al momento de su invocación.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Arms Demostration', 'utilidad', 'Permite extraer un arma desde [Habitación de Armerista] o materializar una réplica mediante [Invocador de Armas], ajustando el dado requerido y el costo según el rango de la pieza (puede disiparlas a voluntad sin gastar acción ni tirar dados). [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Manifestation of Power', 'utilidad', 'Permite desatar una habilidad innata o rasgo pasivo de un arma sin necesidad de empuñarla, o ejecutar una técnica "única" propia del artefacto (requiere que el arma sea de rango Mítico o superior para habilidades únicas).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fuerza Armamentil', 'utilidad', 'El Armerista entra en un estado de concentración que le permite extender en 2 rondas completas la duración en el campo de su siguiente arma invocada. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Energía Moldeable', 'buff', 'Imbuye un arma con un efecto o propiedad especial durante 5 rondas consumiendo 5% de SP, o durante todo el combate a cambio de un costo continuo de SP por ronda (limitado a una sola arma y sujeto a cumplir los requisitos del efecto).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Defensa Armenta', 'buff', 'Incrementa sustancialmente los valores defensivos y la resistencia a la rotura/durabilidad del arma seleccionada durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Velocidad Armenta', 'buff', 'Aumenta la velocidad de ataque (ASPD) del arma o incrementa su cantidad de impactos por golpe según su tipo durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fuerza Armenta', 'buff', 'Potencia el daño base del arma seleccionada durante 3 rondas, beneficiando tanto a los ataques básicos como a las habilidades que la utilicen.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Power Swap', 'utilidad', 'Permite transferir e intercambiar libremente las bonificaciones, efectos o estadísticas entre dos o más armas que ya se encuentren invocadas o creadas en el campo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('True Power', 'buff', 'Durante 5 rondas, el Armerista no consume dinero ni energía al invocar armas, se reduce la dificultad de tirada de [Arms Demostration], las armas se refinan automáticamente al nivel máximo disponible y conceden maestrías a sus portadores para potenciar su daño base. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'armerista' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Químico
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Mejora Química', 'pasiva', 'Puedes agregar materiales a tus creaciones para hacerlas de área, concentradas o duraderas:. Potenciación: Piedra roja x1. AoE: Incienso x1. Concentradas (Aumenta su potencia 100%): Piedra luminosa x1. Duradera: Aumenta la duración de los efectos: Tinta x1.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fusión Química', 'pasiva', 'Permite fusionar materiales para crear nuevos materiales:. Piedra Roja: Jellopy + Sangre x1. Piedra Luminosa: Jellopy + Sangre x1 + esencia luz. Incienso: Agua de cualquier tipo x1, E. Fuego x1, E. Agua x1, E. Planta x1, Cualquier tipo de hierba aromatica.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Derrota Científica', 'pasiva', 'Cada que derrotas a un objetivo puedes obtener su elemento para tus creaciones la cantidad y el porcentaje de drop aumenta directamente a tu [LCK].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Aleación', 'pasiva', 'Permite crear diversos tipos de herramientas para el quimico', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Químico', 'pasiva', 'Al identificar un material que conozcas, te permite abrir las recetas con las que se puede usar. (Se pueden desbloquear más recetas).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lanzador', 'pasiva', 'Al agregar "Polvora" a cualquier creación, hace que esta se vuelva de tipo lanzable.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Fusión', 'utilidad', 'Mezclas 10 materiales aleatorios para crear 10 mezcladores.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ebullición', 'dano', 'Calientas un mezclador con un mortero y una E. de fuego para inflingir el estado [Quemadura Grave] que dura 3 turnos; además, de aplicar daño igual al STR. También reduce las curaciones en un 90% durante 1 ronda.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Compuesto Químico', 'dano', 'Lanzas una mezcla química que hace daño igual a [LCK*2] y tiene un 20% de volverse daño crítico.', 'LCK * 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Enlace Covalente', 'buff', 'Mediante una poción de unión alineas tus stats con una bebida doble para ti y un aliado; eliges un stat para que se compartan (Tu decides si se lo compartes o si te lo comparten). Duración 1d10. Quita 5% hp por turno al Químico. Materiales: x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía + x1 Sangre (Químico) +x1 Hierba Roja', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Baño Químico', 'cura', 'Permite eliminar estados alterados quimicos mediante una poción. Materiales: x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía + x1 Hierba Azul +x1 Hierba Verde + x1 Jellopy. Esto consume un 5% de SP de forma fija.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fórmula Estructural', 'utilidad', 'Realizas un análisis rápido de un objetivo, reconociendo su estadística más alta.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Valencia', 'buff', 'Gastando un 20% de tu SP, incrementas en un 50% cualquier estado químico que posea un aliado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Evaporación', 'debuff', 'Puedes liberar un gas toxico para inflingir un estado alterado según la escencia usada:. - Esencia Aqua: Slow cast 30% (E. Agua x1 +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía). - Esencia Pyro: Heridas graves, aumenta el daño fuego 20% y reduce curaciones 50% (E. Fuego x1 +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía). - Esencia Electro: Stunea a los objetivos por un turno (E. Viento x1 +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía). - Esencia Terra: Enraíza a los objetivos por un turno (E. Planta x1 +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía). - Esencia Gaia: Reduce vel de mov y atk a los objetivos por un turno (E. Tierra x1 +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fuego Valyrio', 'dano', 'Hace daño equivalente a la ((Int (Propia) + STR(Propia) + Const (Objetivo))*Int (Objetivo))/100. Materiales: x5 E. Elementales diferentes + x1 Agua Mineral +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía', '(INT + STR + cns_objetivo) * int_objetivo / 100', 'lista', '{}', '[["Categoría","Activa"]]'),
('Plasmático', 'debuff', 'Permite crear una esfera de plasma. Al tener 5 unidades creadas, se puede lanzar un cañón de plasma embotellado que aturde 5 turnos al objetivo y reduce su HP total en un 20%. Cada bola de blasma requiere x5 E. Electro +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Condensación', 'debuff', 'Ejerces presion mediante un gas de presion que puede aturdir si el objetivo tiene menos [DEX] que el Químico. El tiempo de aturdimiento depende de la diferencia de [DEX]. El Gas requiere: E. Electro x1 + x1 Baba + x1 Pelo +x1 Agua Mineral +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cambio Elemental', 'utilidad', 'Mediante una pócima elemental que se desee aplicar, permite alterar el elemento del objetivo. Si el elemento de un ataque es el mismo que el objetivo, el daño recibido aumenta en un 30%. Sobre enemigos requiere tener mayor [SAB]. Materiales: x1 E. Elemental + x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Efervesencia', 'buff', 'Mediante una pócima, le otorgas un turno inmediato a un aliado o a un enemigo, a este último recibe daño igual al [AGI] del [Químico]. Materiales: x1 Agua Mineral + x2 E. Fuego + x2 E. Viento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Químico Práctico', 'buff', 'Permite crear bebidas nuevas para aumentar los status de sus aliados. [1+]. - Pócima fuersonis: Requiere: E. Fuego x1 + x1 Baba +x1 resina de mosntruo. Aumenta en un 10% el STR. - Pócima inteligonis: Requiere: E. Agua x1 + x1 Baba +x1 resina de mosntruo. Aumenta en un 10% el INT. - Pócima dexonis: Requiere: E. Rayo x1 + x1 Baba +x1 resina de mosntruo. Aumenta en un 10% el DEX. - Pócima constitucionis: Requiere: E. Tierra x1 + x1 Baba +x1 resina de mosntruo. Aumenta en un 10% el CNS. - Pócima suertonis: Requiere: E. Planta x1 + x1 Baba +x1 resina de mosntruo. Aumenta en un 10% el LCK. - Pócima agilidonis: Requiere: E. Viento x1 + x1 Baba +x1 resina de mosntruo. Aumenta en un 10% el AGI. - Pócima sabiduronis: Requiere: E. Luz x1 + x1 Baba +x1 resina de mosntruo. Aumenta en un 10% el SAB. - Pócima carismonis: Requiere: E.Oscuridad x1 + x1 Baba +x1 resina de mosntruo. Aumenta en un 10% el CHR.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Descomposición', 'debuff', 'El Químico crea una mezcla que bebe él mismo y un objetivo, su efecto es que, reduce las estadísticas de ambos la cantidad de estadísticas del Químico en 2 turnos. Solo se puede beber la pócima con un 1. [20 NATURAL].', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Químico Loco', 'utilidad', 'Permite materializar y activar de forma instantánea cualquier creación o fórmula alquímica sobre todos los objetivos del combate sin consumir materiales, a costa de sacrificar un 5% de tus barras de HP y SP. [CRÍTICO INVERSO - 1 NATURAL]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'quimico' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Genetista
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Químico Práctico', 'utilidad', 'Al triplicar los insumos, se triplica el efecto.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Cart Remodeling Lvl 1', 'pasiva', 'Remodela el carrito a cambio de 100k de zenny, optimizando la precisión, el daño y los efectos secundarios de ciertas habilidades del personaje (escala por niveles incrementando su coste).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cocina profesional integrada', 'pasiva', 'Transforma el carrito en una estación culinaria integral totalmente equipada con utensilios y mecanismos especializados para procesar cualquier recurso comestible.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Carronado', 'dano', 'Gira el carrito en círculos para infligir daño en área y levantar a los enemigos por los aires, dispersando con el torbellino cualquier gas o efecto de terreno activo. Fórmula: (STR + INT).', 'STR + INT', 'lista', '{}', '[["Categoría","Activa"]]'),
('Cañon de Carrito', 'dano', 'Dispara creaciones del Genetista mediante el cañón del carrito para causar daño y transferir sus efectos respectivos; disparar únicamente para dañar inflige daño directo. Fórmula: (INT + STR + DEX).', 'INT + STR + DEX', 'lista', '{}', '[["Categoría","Activa"]]'),
('Crear Munición', 'utilidad', 'Permite fabricar municiones estándar, balas especiales y proyectiles de cañón personalizados con propiedades elementales o reactivas usando metal, pólvora y componentes base.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tunear', 'buff', 'Incrementa la velocidad de movimiento (VdM) y la potencia de daño del Genetista durante un número de rondas igual a: (+1 ronda por cada nivel de Cart Remodeling).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Semillero', 'dano', 'El Genetista puede craftear semillas elementales para sus skills. - Semilla de Espinosa: x1 Espina + x1 E. Tierra + x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía. - Semilla explosiva : x1 E. Tierra + x1 Polvora + x1 Polvo +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía. - Semilla succionadora: x1 E. Pyro + x1 E. Terra + x1 Diente +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía. - Semilla de espora: x1 Trozo de Hongo +x1 E. Terra +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía. - Semilla de Mandragora : x1 E. Mágica + x1 E.Elemental +x1 Mezclador + x1 Agua Destilada +x1 Botella Vacía.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Trampa de espinas', 'dano', 'Planta una trampa en el suelo mediante una Semilla Espinosa que, al ser pisada, libera un organismo vegetal que inmoviliza y daña al objetivo escalando con INT.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Succionadora de sangre', 'cura', 'Coloca un parásito vegetal en el objetivo usando una Semilla Succionadora para drenar su vitalidad continua (daño basado en AGI) y transferirla como curación al Genetista.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Esporas explosivas', 'dano', 'Consume una Semilla de Espora y una Explosiva para arrojar una salva vegetal sobre un blanco, desatando una detonación en área escalada con STR.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Pared de espinas', 'buff', 'Consume una Semilla de Espinas para erigir una barrera vegetal sólida que bloquea ataques físicos directos y lastima a quienes intenten atravesarla o tocarla con daño basado en INT.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Planta Loca', 'utilidad', 'Consume semillas en múltiplos de 5 para manifestar plantas agresivas que disipan efectos de terreno y atacan a los rivales (crea 1 vaina por cada 5 semillas heredando sus atributos). [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fuego Demoníaco', 'dano', 'Combina alcohol, Mezclador x1, Agua Destilada x1, Botella Vacía x1 y una Esencia Pyro para animar el Fuego Valyrio en un demonio ígneo que persigue objetivos y causa daño masivo en área.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Expansion de fuego', 'dano', 'Si un area esta afectada por el demonio (por donde pase o explote), el Genetista puede agregar materiales cómo si fuera una mezcla para añadir un efecto adicional al demonio o terreno:. - Polvora: Aumenta el daño y area de efecto (80%). - Gas: Se vuelve daño de tipo veneno y causa veneno corrosivo (2d6 turnos). - Esencia elemental: Lo vuelve de ese tipo elemental. - Aceite: Aumenta el daño fuego recibido (50%)', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Planta Infernal', 'dano', 'Entierra semillas para brotar de 3 (+1 por cada 200 de INT) plantas agresivas que cuentan con un 80% de probabilidad de aturdir en su primer impacto y heredan efectos de la semilla usada.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Aullido de Mandragora', 'debuff', 'Consume una Semilla de Mandrágora para emitir un chillido desorientador que incrementa los tiempos de casteo de los enemigos en un 80% y reduce su INT en un 50% en área. [16+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cocina Mixta', 'buff', 'Permite preparar de forma instantánea 10 porciones de comida enriquecida diseñadas para restaurar sustento o aumentar estadísticas específicas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dopaje Ilusorio', 'dano', 'Dispersa una nube de compuestos en un radio de 60 pies que inflige daño (AGI + 4d12), reduce la precisión enemiga y genera copias ilusorias defensivas al ser atacado. [15+]', 'AGI + 4D12', 'lista', '{}', '[["Categoría","Activa"]]'),
('Inyección de vida', 'cura', 'Sintetiza de 1d6 (+1 por cada 300 de INT) jeringas usando 1 esencia de cada elemento, Mezclador x1, Agua Destilada x1, Botella Vacía x1 y una muestra de ADN para insuflar vida a objetos inanimados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Bombas de frutas', 'dano', 'Crea una bomba frutal explosiva lista para detonar por impacto o activación manual. Materiales: Fruta seleccionada (piña, melón, plátano, manzana o coco) x1 + Pólvora x1 + Polvo de monstruo x1.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'genetista' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Creator
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Visionario', 'pasiva', 'Permite prever y conocer de antemano el resultado exacto de la fusión y transmutación de los materiales que posee en su inventario.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Manipulador de Genes', 'pasiva', 'Habilita la alteración genética directa de las creaciones del Creator, permitiendo modificar su naturaleza biológica tanto en combate como a largo plazo. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cambio Material', 'utilidad', 'Permite reconfigurar por completo las propiedades o efectos de una poción previamente elaborada mediante la adición de nuevos reactivos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Genetic Change', 'utilidad', 'Altera la función básica de las creaciones del Creator usando materiales disponibles, invirtiendo sus efectos (por ejemplo, transformar daño en curación o aturdimiento en daño directo).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Vínculo de Laboratorio', 'buff', 'Establece una resonancia psíquica y biológica con uno de tus homúnculos; con una tirada exitosa, le confiere el estado [Combo]. [18+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('React Material', 'utilidad', 'Permite sintetizar nuevos materiales compuestos a partir de reactivos base para emplearlos en creaciones avanzadas o potenciar sustancialmente sus efectos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tormenta Abrasadora', 'debuff', 'Los enemigos alcanzados por [Fuego Demoníaco] sufren el estado [Abrasador], volviéndose vulnerables a recibir un 30% más de daño de fuego y un 20% más de daño general de fuentes aliadas y homúnculos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Planta Abisal', 'dano', 'Utilizas como mínimo 2 semillas de cada tipo de planta que tengas para unificar sus efectos en una sola planta nacida de conocimientos en la genética. Esta planta se adhiere a un aliado o al Creator consumiendo 2% de HP por turno, la planta hará daño a todos los enemigos a una casilla al rededor del usuario de quien la posea y hará [(SAB+LUCK BASE )/2] * la cantidad de turnos que haya estado adherida a alguien. Al pasar 5 rondas con la planta puesta, esta comensará a consumir 5% de HP Y SP, al pasar otras 5 rondas, aumenta a 10% en ambos.', '(SAB + LCK) / 2 * turnos', 'lista', '{}', '[["Categoría","Activa"]]'),
('DescompositronInador', 'utilidad', 'Fabrica un dispositivo de reciclaje alquímico (Materiales: Plástico + Metal Refinado + Gema/Piedra brillante) que permite desmantelar creaciones propias para recuperar íntegramente sus materiales base.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Quimera Aberrante', 'buff', 'Fusiona 2 de tus homúnculos durante 5 rondas para engendrar una aberración quimérica leal que combina y potencia todas las habilidades de sus especies base; permite también hibridar otros seres vivos, plantas o animales. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Catabolismo', 'utilidad', 'El Creator puede desinvocar o deshacer uno de sus homunculos y no volverlo a invocar dentro de 5 rondas.', null::text, 'no_lleva', '{}', '[]'),
('Llamar Homúnculo', 'utilidad', 'Permite llamar a un homunculo nuevo.', null::text, 'no_lleva', '{}', '[]'),
('Castling', 'buff', 'Inmediatamente tras usarla, Amistir cambia de posición con el Creator y todos los ataques que vayan hacia el Creator se redirigen a Amistir y viceversa.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Amistir"]]'),
('Defensa', 'buff', 'Aumenta la defensa de Amistir y el Creator durante 3 rondas, aumenta en 1500 la defensa del Creator y 3000 la Defensa del Amistir.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Amistir"]]'),
('Piel de Adamantio', 'pasiva', 'Permanentemente recibe 2000 de defensa, aumenta su HP 30% y se recupera un 5% por ronda en HP.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"],["Grupo","Amistir"]]'),
('Bloodlust', 'buff', 'Estado que se coloca Amistir, cada ataque que realice tiene una chance de recuperar el HP del homúnculo en 20% del daño hecho, además aumenta su ATK en 1300 y su defensa Mágica en 2000. CD: 9 RONDAS. [20]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Amistir"]]'),
('Toque de Vida', 'cura', 'Recupera el hp de un objetivo con sus manos al ir a tocarlo y aplicar el efecto de una poción, cura lo mismo que una poción concentrada z, pero le cuesta los materiales de una pocíon roja para usar la habilidad.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Lif"]]'),
('Huida de Emergencia', 'buff', 'Durante una ronda, aumenta la velocidad de movimiento suya y de un aliado en 50% y le permite escapar de situaciones críticas. CD: 5 RONDAS.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Lif"]]'),
('Neuro Plasticidad', 'pasiva', 'Tras alterar la vida de Lif, aumenta su SP máximo, su recuperación de SP y la efectividad de sus curas aumenta en un 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"],["Grupo","Lif"]]'),
('Carga Mental', 'dano', 'Intercambia el HP y SP máximo del homúnculo al activar esta skill, LIF recuperara todo su HP y realizara ataques que haran daño igual a la mitad de su SP, dura tras 5 rondas, tras acabar el tiempo, sus valores de HP y SP serán 10. [20]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Lif"]]'),
('Luz de Luna', 'dano', 'Filir recibe una orden de ataque del creator, para con sus garras atacar a un objetivo causando [LUCK * 1D6]', 'LCK * 1D6', 'lista', '{}', '[["Categoría","Activa"],["Grupo","Filir"]]'),
('Flitting', 'buff', 'Temporalmente incrementa el ATK, LCK y AGI de Filir. Durante 2 rondas obtiene ASPD +15 y ATK +1000.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Filir"]]'),
('Vuelo Acerado', 'pasiva', 'Aumenta la EVA de Filir en 60, otorgándole un 20% de probabilidad de evadir ataques físicos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"],["Grupo","Filir"]]'),
('SBR 44', 'dano', 'Sacrifica todo aspecto y lazo creado por el homúnculo y creador para infligir gran daño a un objetivo. [ATK + LUCK * FÉ ] Aumenta en 10 la FÉ por cada ronda que pase Filir en combate. [20]', 'ATK + LCK * fe', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Filir"]]'),
('Capricho', 'dano', 'Al atacar Vanilmirth, castea una skill random tipo Earth Bolt, y debe lanzar un 1d6 para ver cual se activa. Daño: INT de Vanilmirth.', null::text, 'pendiente', '{}', '[["Categoría","Activa"],["Grupo","Vanilmirth"]]'),
('Bendición Caótica', 'pasiva', 'Una vez por turno, antes de su acción se tira 1d100, si cae 1-34 se cura INT * 2, de 35 a 67, cura al Creator, 68-100 cura a un enemigo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"],["Grupo","Vanilmirth"]]'),
('Cambio de Instrucción', 'pasiva', 'Recibe 500 de INT y 400 de STR.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"],["Grupo","Vanilmirth"]]'),
('Autodestrucción', 'dano', 'Ordenas al homunculo autodestruirse en un área de 9x9 que causa la vida máxima del homunculo + su INT + int*2 que inflinge daño que penetra defensas de todos los enemigos en combate. De si explotarse el afecto y cariño entre el homunculo y el Creator se reduce a 1. [20]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Vanilmirth"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'creator' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Treasure Hunter
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Lector de Divisas', 'pasiva', 'Permite conocer y deducir con exactitud el tipo de cambio local en cualquier región, volviéndolo inmune a estafas o engaños con divisas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Apreciación Mejorada', 'pasiva', 'Optimiza la habilidad [Apreciación], otorgando detalles mucho más específicos y exhaustivos sobre los objetos, rarezas y materiales examinados.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Oro Útil', 'pasiva', 'Reduce en un 10% el coste monetario de todas las habilidades que requieran gastar dinero para activarse.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Recompensa Automática', 'pasiva', 'Permite cobrar y recibir recompensas de forma automática e inmediata sin la necesidad de desplazarse físicamente al punto de entrega.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lengua de Oro', 'pasiva', 'Otorga un bono de +2 en tiradas de [CHR] que involucren negociaciones de dinero, joyas o recompensas valiosas para el TH.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Conversión de Moneda', 'pasiva', 'Permite transformar y adaptar mágicamente las monedas propias a la divisa local respetando el tipo de cambio vigente.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Golden Vow', 'buff', 'Permite seleccionar a un aliado (+1 objetivo por cada 250 de INT) para potenciar una de sus estadísticas mediante un pago de dinero (el aumento escala según el monto y la divisa local).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inspire', 'dano', 'Canaliza energía en una cúpula de 2x2 que inflige daño a los enemigos, aplicando el estado [Ceguera] y un 20% de probabilidad de infligir [Stun].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Pagaret', 'buff', 'Permite realizar un gasto monetario con base en un monto mínimo para potenciar las habilidades propias o las de un aliado, aumentando los beneficios a mayor inversión.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desfilfarre', 'dano', 'Lanza monedas en todas direcciones simulando una ráfaga continua para infligir daño masivo a los enemigos a su alrededor.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fortuna Maldita', 'debuff', 'Realiza un gasto continuo con un monto base para reducir la efectividad y perjudicar las habilidades enemigas mientras se mantenga el pago activo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Firefly', 'buff', 'Imbuye monedas de energía para formar un escudo contra proyectiles que se dispara automáticamente al acercarse un enemigo a 2 casillas; con [15+], persigue al blanco por 1 ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Coin Strike', 'dano', 'Lanza rápidamente hasta 5 monedas que infligen daño de tipo [Perforante] con un valor fijo que se incrementa según el nivel del personaje.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('One Coin', 'dano', 'Paga una suma para invocar una moneda gigante que cae en un área de 5x5 aplicando [Gravity] y luego gira para infligir daño y repeler a los afectados 3 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Golden Shower', 'dano', 'Lanza dinero en un área circular de 2x2 (+1 zona de 2x2 por cada 250 de INT) para invocar una lluvia dorada que inflige daño mágico y ralentiza a los enemigos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Impurity', 'dano', 'Asesta un golpe descendente contra el suelo que genera un temblor con [Knock Back], anula la capacidad de volar y permite extraer gemas del terreno.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Efecto Gema', 'buff', 'Permite imbuir habilidades con propiedades elementales o efectos especiales secundarios según el tipo de gema o joya que posea equipada.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Horizon', 'dano', 'Canaliza 3 gemas para disparar 3 rayos de energía similares a [Mammonite] que aplican daño [Desgarrante] y estados alterados según las gemas empleadas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Deudor', 'dano', 'Marca a un objetivo golpeado (o que le deba dinero) con el estado [Deudor], aplicándole un defecto continuo hasta que salde la deuda pendiente.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Milagro Dorado', 'cura', 'Elabora una poción dorada a base de monedas que restaura vitalidad; debido a su composición, solo puede ser consumida por el TH o seres metálicos (actúa como aceite).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gold Dust', 'debuff', 'Exhala un soplido de polvo áureo que aplica el estado [Ceguera] y reduce las defensas elementales de los afectados en un 30%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Zona de Oro', 'cura', 'Gasta dinero para desplegar un área dorada de 5x5 casillas que regenera de forma continua los puntos de HP y SP de todos los que permanezcan dentro.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blindside', 'utilidad', 'Habilidad de teletransporte instantáneo utilizable de forma exclusiva hacia la posición de objetivos que se encuentren bajo el estado [Bancarrota].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Precious Gem', 'dano', 'Canaliza el poder de una gema preciosa para desatar un ataque ascendente en forma de emblema que inflige daño, aplica [Confuse] y un 20% de probabilidad de [Stone]. [17+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Harmattan', 'dano', 'Imbuye dinero en un área de 8x8 que arde en tono anaranjado y se desplaza a gran velocidad, infligiendo daño continuo por turno, aplicando [Bancarrota] (drena dinero u objetos de valor) y bloqueando el uso de habilidades de área dentro de la zona. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'treasure-hunter' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('merchant', 'Carrito', 'Carrito', null::text, 'El Merchant puede conducir un carrito de transporte para ejecutar ciertas habilidades específicas y almacenar una gran cantidad de objetos.'),
('merchant', 'Aumenta el peso', 'Aumenta el peso', null::text, 'Incrementa sustancialmente la capacidad de carga del Merchant, permitiéndole transportar mucho más peso que una persona común.'),
('merchant', 'Descuento', 'Descuento', null::text, 'Otorga precios reducidos al comerciar e interactuar con otros mercaderes y tiendas del entorno.'),
('merchant', 'Sobrecargo', 'Sobrecargo', null::text, 'Permite al Merchant obtener una ganancia extra de zenny al vender objetos y materiales en los comercios.'),
('alchemist', 'Peletero (Alchemist)', 'Peletero', null::text, 'Permite recolectar y extraer diversos materiales útiles de los cuerpos de los enemigos que hayan quedado en estado K.O.'),
('alchemist', 'Maestría en Hachas (Alchemist)', 'Maestría en Hachas', null::text, 'Otorga comprensión técnica y dominio en el manejo de hachas, aumentando el daño de las mismas en un 0.5% por nivel del personaje.'),
('alchemist', 'Hacedor de Pócimas (Alchemist)', 'Hacedor de Pócimas', null::text, 'Confiere los conocimientos teóricos y prácticos fundamentales para la elaboración y preparación de pócimas.'),
('alchemist', 'Pelar', 'Pelar', null::text, 'Otorga técnicas avanzadas para despiezar, diseccionar y extraer recursos específicos de monstruos o criaturas derrotadas (hayan sido vencidas por ti o no).'),
('brewer', 'Brewer', 'Brewer', null::text, 'Permite al Brewer canalizar sus dotes [FITS] para aplicarlos y formularlos directamente como pociones consumibles.'),
('brewer', 'Maestro de Bebidas', 'Maestro de Bebidas', null::text, 'Concede la capacidad de elaborar diversos tipos de pociones con efectos personalizados según los reactivos empleados. Permite diseñar recetas mediante experimentación. Requiere tirada de [10+] para la creación.'),
('brewer', 'Alquimia Avanzada', 'Alquimia Avanzada', null::text, 'Habilita la transmutación de ciertos objetos en materiales conocidos por el Brewer bajo parámetros y restricciones sumamente específicas.'),
('brewer', 'Crafteador', 'Crafteador', null::text, 'Otorga al Brewer la capacidad de añadir un efecto o beneficio adicional a sus creaciones al momento exacto de elaborarlas.'),
('brewer', 'Medicina', 'Medicina', null::text, 'Confiere conocimientos teóricos y prácticos fundamentales sobre la ciencia médica básica.'),
('brewer', 'Primeros Auxilios (Brewer)', 'Primeros Auxilios', null::text, 'Confiere conocimientos especializados para brindar atención inmediata de primeros auxilios en situaciones críticas.'),
('brewer', 'Aromaterapia', 'Aromaterapia', null::text, 'Permite captar, procesar y almacenar diversas esencias sentimentales en el entorno para utilizarlas en preparados futuros.'),
('brewer', 'Contenedor', 'Contenedor', null::text, 'Contenedor en el cual se almacena el homúnculo.'),
('brewer', 'Versatilidad', 'Versatilidad', null::text, 'Permite al homúnculo tras su nacimiento mejorarse mediante pociones que pueden darle efectos permanentes o con tiempo límite de duración, esto desarrolla al homúnculo. Además, el Brewer puede añadir o eliminar porciones a su antojo.'),
('blacksmith', 'Conocimientos de Forja', 'Conocimientos de Forja', null::text, 'Confiere los conocimientos técnicos y la sabiduría requerida para llevar a cabo la forja de armamentos y piezas de equipo.'),
('blacksmith', 'Conocimientos de Refineria', 'Conocimientos de Refineria', null::text, 'Confiere los conocimientos especializados y la pericia práctica para realizar la refinación y mejora de armamentos y equipos.'),
('blacksmith', 'Maestría en Martillos', 'Maestría en Martillos', null::text, 'Otorga dominio técnico y un incremento de daño del 0.5% por nivel del personaje al combatir con armas de tipo martillo.'),
('blacksmith', 'Dominio Básico de Armas', 'Dominio Básico de Armas', null::text, 'El BS domina el uso básico de diversos tipos de armas ofensivas y escudos defensivos sin sufrir penalizadores de empuñadura.'),
('whitesmith', 'Maestro Metalurgico', 'Maestro Metalurgico', null::text, 'Permite trabajar y moldear cualquier tipo de metal existente; si es un material desconocido, posibilita analizar y aprender sus propiedades para comenzar su forja.'),
('whitesmith', 'Herrero Adaptable', 'Herrero Adaptable', null::text, 'Otorga al Whitesmith la versatilidad técnica para emplear y transformar cualquier material que considere viable para iniciar labores de forja o artesanía.'),
('whitesmith', 'Maestría en Hachas (Whitesmith)', 'Maestría en Hachas', null::text, 'Confiere dominio en el uso de hachas, otorgando un bono del 0.5% de daño adicional por cada nivel del personaje al atacar con esta clase de armas.'),
('armerista', 'Memoria Armerística', 'Memoria Armerística', null::text, 'El Armerista es capaz de recordar con precisión absoluta cualquier tipo de arma que haya visto en su vida, pudiendo utilizar dicha información para diversos fines tácticos y de forja.'),
('armerista', 'Analizador de Armas', 'Analizador de Armas', null::text, 'Otorga una capacidad innata para descifrar, comprender y analizar de forma instantánea el funcionamiento mecánico, las propiedades y las capacidades de cualquier arma.'),
('quimico', 'Peletero (Químico)', 'Peletero', null::text, 'Permite recolectar y extraer diversos materiales útiles de los cuerpos de los enemigos que hayan quedado en estado K.O.'),
('genetista', 'Herbolaria Monstruosa', 'Herbolaria Monstruosa', null::text, 'El Genetista adquiere la capacidad de manipular la botánica a nivel genético para sembrar trampas vivas y concebir organismos quiméricos avanzados.'),
('genetista', 'Genético Farmaceutico', 'Genético Farmaceutico', null::text, 'Incrementa la producción, diversidad y efectividad general de las creaciones y preparados farmacéuticos del Genetista.'),
('creator', 'Genética', 'Genética', null::text, 'El Creator posee conocimientos avanzados sobre las leyes de la genética y la herencia biológica, utilizándolos a su favor en experimentación y combate.'),
('creator', 'Intelectual', 'Intelectual', null::text, 'Otorga un bono de +3 en todas las tiradas de Inteligencia y en los procesos de síntesis y creación de homúnculos.'),
('creator', 'Analizador', 'Analizador', null::text, 'Permite analizar la estructura biológica y anatómica de otros cuerpos y criaturas para extraer con precisión sus materiales esenciales.'),
('creator', 'Peletero Élite', 'Peletero Élite', null::text, 'Mejora el botín de objetos, esencias y recursos generales en combate. Permite transformar piezas de equipo obtenidas en sus materiales base (incluso exclusivos) o sustituir el drop de equipo por recursos.'),
('treasure-hunter', 'Golden Speed', 'Golden Speed', null::text, 'Al perder su carrito, el Treasure Hunter incrementa su velocidad de movimiento en +3 casillas y obtiene un bono de AGI al entrar en batalla que escala según su nivel.'),
('treasure-hunter', 'Recolector de Gemas', 'Recolector de Gemas', null::text, 'Al derrotar a un enemigo, el TH obtiene un dado extra de botín exclusivo para conseguir piedras preciosas o joyas como recompensa.'),
('treasure-hunter', 'Arma de Hunter', 'Arma de Hunter', null::text, 'Permite optar por la maestría en un tipo de arma específica a elección (con exclusión de los arcos).'),
('treasure-hunter', 'Gasto Equivalente', 'Gasto Equivalente', null::text, 'El TH obtiene una mayor cantidad de dinero que el resto de su equipo al cobrar recompensas y accede a una tasa de descuentos superior en comercios.')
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
where o.slug in ('merchant', 'alchemist', 'brewer', 'biolo', 'ecletic', 'axiom', 'blacksmith', 'whitesmith', 'mechanic', 'meister', 'armerista', 'anima', 'prime', 'quimico', 'genetista', 'creator', 'fakerist', 'treasure-hunter', 'greedy', 'avarice')
order by o.nivel, o.nombre;
