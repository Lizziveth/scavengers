-- Bardo y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('singer-bard', 'clase', 'Singer (Bard)', 30, 1, false, false),
('clown', 'clase', 'Clown', 60, 1, false, false),
('ministrel', 'clase', 'Ministrel', 100, 1, false, false),
('troubador', 'clase', 'Troubador', 150, 1, false, false),
('idol-bard', 'clase', 'Idol (Bard)', 60, 2, false, false),
('rhapsody', 'clase', 'Rhapsody', 100, 1, false, false),
('melodius', 'clase', 'Melodius', 150, 1, false, false),
('pintor', 'clase', 'Pintor', 30, 2, false, false),
('ilustrador', 'clase', 'Ilustrador', 60, 1, false, false),
('inksmith', 'clase', 'Inksmith', 100, 1, false, false),
('escritor', 'clase', 'Escritor', 150, 1, false, false),
('escultor', 'clase', 'Escultor', 60, 2, false, false),
('maestro', 'clase', 'Maestro', 100, 1, false, false),
('dramaturgo', 'clase', 'Dramaturgo', 150, 1, false, false)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('bard', null::text, null::text, 0, '{"porNivel":{"HP":12,"SP":13}}', null::text),
('singer-bard', 'bard', null::text, 1, '{}', null::text),
('clown', 'singer-bard', null::text, 1, '{}', null::text),
('ministrel', 'clown', null::text, 1, '{}', null::text),
('troubador', 'ministrel', null::text, 1, '{}', null::text),
('idol-bard', 'singer-bard', null::text, 2, '{}', null::text),
('rhapsody', 'idol-bard', null::text, 1, '{}', null::text),
('melodius', 'rhapsody', null::text, 1, '{}', null::text),
('pintor', 'bard', null::text, 2, '{"porNivel":{"HP":200,"SP":200},"bonos":{"DEX":60,"INT":70,"CNS":70,"CHR":30,"LCK":10,"SAB":10,"HP":1900,"SP":2000}}', null::text),
('ilustrador', 'pintor', null::text, 1, '{}', null::text),
('inksmith', 'ilustrador', null::text, 1, '{}', null::text),
('escritor', 'inksmith', null::text, 1, '{}', null::text),
('escultor', 'pintor', null::text, 2, '{}', null::text),
('maestro', 'escultor', null::text, 1, '{}', null::text),
('dramaturgo', 'maestro', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Bardo
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Canción de Defensa', 'buff', 'Canción que invoca una burbuja especial al rededor del objetivo que reduce el daño mágico recibido. [INT/2]', 'INT / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Son de Guerra', 'buff', 'Canción que aumenta el daño físico en tus aliados. [INT/3]', 'INT / 3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Sonata de Magorium', 'buff', 'Canción que aumenta el daño mágico en tus aliados. [INT/3]', 'INT / 3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Canción de Curación', 'cura', 'Canción que relajante que cura la vida de tus aliados. [INT]', 'INT', 'lista', '{}', '[["Categoría","Activa"]]'),
('Sonic Boom', 'dano', 'Onda de sonido liberada usando el instrumento de turno. Cambia de efecto según el instrumento. [INT + DEX + 1D10]', 'INT + DEX + 1D10', 'lista', '{}', '[["Categoría","Activa"]]'),
('Silbido de Hienas', 'buff', 'Silbido melódico que aumenta la AGI y DEX de tus aliados. [INT/3]', 'INT / 3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Encore', 'debuff', 'Canción que obliga al usuario a repetir su última acción durante 1 ronda entera, independientemente del dado, realizará la misma acción. [13+] Soft Defense.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Soneto de Flores', 'utilidad', 'El usuario manipula las flores de su entorno o crea nuevas utilizando parte de su energia para crear una barrera que defiende de cierta variedad de ataques.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'bard' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Singer (Bard)
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Musicalidad Mejorada', 'pasiva', 'Potencia las fórmulas anteriores de: Canción de Defensa, Son de Guerra, Sonata de Magorium, Canción de Curación y Silbido de Hienas. Encore aumenta a +1 ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Adaptación de las circunstancias', 'pasiva', 'Permite que al termina una canción, resquicios sonoros de la misma se mantegan en el campo de batalla por 2 rondas más. [No se pueden stackear más de dos canciones a la vez usando esta pasiva]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lullaby', 'debuff', 'Canción de cuna en área que duerme o deja somnoliento a los enemigos afectados. [+13]. Puede ser Single Target de ser cantando.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lyric of Chaos', 'debuff', 'Canción que dentro de determinada zona [3x3] reduce la defensa enemiga en -30%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Anillo de Nibelgum', 'dano', 'Zona círcular de [4x4] donde el daño de las habilidades efectuados por armas o golpes básicos aumenta en 20%. Esta habilidad no discrimina entre aliados o enemigos. [10+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Abismia Song', 'buff', 'Todos los jugadores dentro de una zona de 3x3, pueden ejecutar habilidades sin gastar la energía requerida. Esto aplica también en acciones que impliquen cansancio o fatiga. El singer pierde 15% de SP por ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Musical Strike', 'debuff', 'Gran impacto de sonido que puede provocar [Stun] a un oponente con 25%. [INT*2 + CHR] Esta habilidad no se puede usar en área.', 'INT * 2 + CHR', 'lista', '{}', '[["Categoría","Activa"]]'),
('Frost Jocker', 'debuff', 'Creas un chiste helado dentro de un área pequeña (2x2) que de afectar a oponentes puede aplicar [Freeze] con 60%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Manzana de Adán', 'buff', 'Canción especial y cuasi divina al oído de sus oyentes que aumenta en en 50% el HP de los aliados en batalla de forma permanente. Esta canción solo se toca durante el turno del Singer, no puede ser continuada por [Adaptación de las circunstancias]. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Song of Elemental Surge', 'buff', 'Crea una canción mediante la cual invoca sellos de protección elemental que permite bloquear ataques del mismo tipo del sello utilizado. Se debe especificar que elemento de sello se invoca. Máximo 3 sellos. CD: 2 rondas. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Velo de Loki', 'dano', 'Esfera sonora creada por el instrumento que neutraliza un hit por velo. No bloquea habilidades elementales. Además, de recibir un impacto de una habilidad de sonido, ambas habilidades se cancelan independientemente el número de velos. Cantidad de Velos: 10 [+1 cada 200 de INT o CHR]. CD: 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'singer-bard' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Clown
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Músico Absoluto', 'pasiva', 'Esta pasiva otorga ganancia de notas de [Escala de Pentagrama] que funciona solo con habilidades de sonido y música que conozca el Ministrel. Si una habilidad ofensiva tiene éxito, es decir, impacta, se generan notas (+2). Si una habilidad defensiva tiene éxito, gana (+2) notas. Si es una habilidad de soporte (Buff/Debuff/Estados/Control), la habilidad no debe ser interrumpida y aplicarse sobre el objetivo, en esaso ganará (+2) notas. La habilidad incrementa en +1 según la cantidad de objetivos afectados (Máximo 3).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Estrella del Escenario', 'pasiva', 'Cada acto del Clown es un acto para él. Al ser considerado la estrella del mismo, le otorga diversas bonificaciones y notas de [Escala de Pentagrama]. Esta habilidad se evalúa cada ronda. Puede ser beneficiosa o perjudicial según la consideración del GM.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sonata de Libertad', 'pasiva', 'Ignora la penalidad de movimiento del Clown al momento de realizar alguna canción o trova.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Compositor', 'pasiva', 'Permite crear nuevas canciones que otorgaran diversos efectos en su duración. 2 (+1 cada 200 en INT/DEX - 100 en CHR NAT).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('¿Magia?', 'pasiva', 'Otorga conocimientos sobre la magia y su uso sencillo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Escala del Pentagrama', 'buff', 'El Clown genera notas (máximo 35) que le permiten aumentar la efectividad, rango u potencia de sus habilidades de música. (2-5: 2 / 6-9: 3 / 10-12: 4 / 13-16: 5 / 17-18: 6 / 19: 8 / 20: 10). Se toma como acción completa.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Requiém Depresivo', 'debuff', 'Cantas una cancién triste y depresiva que reduce las defensas físicas y mágicas en 20% durante 4 rondas. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Slow Sound', 'utilidad', 'Creas una melodía lenta y relajante que reduce el movimiento de todos aquellos que la escuchen. Con 15+ aplicas el estado [Anclado]. [8+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sínfonia del Alma', 'buff', 'Comienzas a tocar o cantar la canción de tu [CRÍTICO de SINGER] pero esta vez para darle un nuevo efecto. Con esta habilidad, reduces el dado crítico en -2 de todos tus aliados durante 3 rondas. Además, reduce en -1 los [Irreducibles]. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Marionette Control', 'buff', 'Te enlazas mediante un sello especial a un miembro de tu party. A este, le cedes tu turno de ataque, perdiendo el tuyo, dandole además, un aumento de +2 a su dado. También, le otorgas bonos pasivos a sus estadísticas y viceversa. Sin embargo, cada ronda pierdes de forma incurable hasta deshacer la habilidad un 5% de HP and SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Zona de Hermode', 'debuff', 'Creas una zona delimitada de música que cancela los cambios de estadística positivos de enemigos y aliados. Solo ignora los dados por el estado [Berserker]. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Melody Strike', 'dano', 'Cargas las notas acumuladas para manifestarlas en forma de una flecha que se lanza hacia un único objetivo para hacerle daño. Esta habilidad tiene un efecto según la cantidad de notas utilizadas. Si se usa como crítico, la misma siempre se lanzará como si se tuviesen 25 notas. 5 Notas: Aplica un estado alterado aleatorio durante 5 rondas. (Sleep, Sangrado, Paralisis, Fear, Confuse, Anclado, Deep Sleep). 10 Notas: Recupera un 15% el daño efectuado como HP. En caso de estar al 100%, este se toma como armadura. 15 Notas: Incrementa en un 15% el próximo daño que reciba el afectado. 20 Notas: Reduce en un 50% el siguiente daño que realice el enemigo. 25 Notas: Otorga [Sangrado Grave] que impide que este se pueda curar durante 5 rondas. Además, drena su SP hacia ti.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Reverberation', 'dano', 'Cargas las notas acumuladas para manifestarlas en forma de flechas que se lanzan hacia los objetivos para hacerle daño. Esta habilidad tiene un efecto según la cantidad de notas utilizadas. Si se usa como crítico, la misma siempre se lanzará como si se tuviesen 25 notas. Esta habilidad cuenta con menos daños que [Melody Strike] al ser de zona. 5 Notas: Aplica un estado alterado aleatorio durante 3 rondas. (Sleep, Sangrado, Paralisis, Fear, Confuse, Anclado, Deep Sleep). 10 Notas: Recupera un 10% el daño efectuado como HP. En caso de estar al 100%, este se toma como armadura. 15 Notas: Incrementa en un 10% el próximo daño que reciba el afectado. 20 Notas: Reduce en un 25% el siguiente daño que realice el enemigo. 25 Notas: Otorga [Sangrado Grave] que impide que este se pueda curar durante 3 rondas. Otorga +2 notas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Canto de Sirena', 'debuff', 'Realizas un hermosa entonación similar al de los aclamadas sirenas, para cancelar durante 2 rondas los casteos de los enemigos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sueño Profundo', 'debuff', 'Adormece a un objetivo aplicandole [Sueño Profundo] haciendo que este no despierte hasta que pasen 2 rondas o sea golpeado por una habilidad. SD. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Nightmare', 'dano', 'Habilidad de sonido o canto que daña únicamente a objetivos bajo el estado de [Adormecido, Sueño o Sueño Profundo], que además de aplicar un valor de daño, reduce sus dados de defensas en -2 durante 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sheltering Bliss', 'buff', 'Se crea una zona de 5x5 en la cual nadie puede entrar o salir, pero que no bloquea habilidades de daño. Si se realiza en conjunto con un [GYPSY] los efectos mejoran y se dan nuevos. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Armonía Energizante', 'cura', 'Emites una armonía de notas que recuperan la energía de tus aliados (SP, NE, Stamina, etc.) Además, fuera de combate, vigorizas a tus compañeros dandoles más energía.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sínfonia Improvisada', 'buff', 'Como media acción, puedes tomar un hechizo mágico que conozcas (Mago/2nd Class) y aplicarlo como efecto como algunas de tus habilidades. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Trova', 'utilidad', 'Depende de la trova.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'clown' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Ministrel
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Melody Strike', 'dano', '30 Notas: El daño obtiene la propiedad "Perforante". 35 Notas: Se considera la acción como un "Impacto crítico" (De ya ser utilizada con un dado crítico, cambia el multiplicador de crítico de x2 a x3)', null::text, 'pendiente', '{}', '[["Categoría","Mejora"]]'),
('Reverberation', 'dano', '30 Notas: El daño obtiene la propiedad "Perforante". 35 Notas: Se considera la acción como un "Impacto crítico" (De ya ser utilizada con un dado crítico, cambia el multiplicador de crítico de x2 a x3)', null::text, 'pendiente', '{}', '[["Categoría","Mejora"]]'),
('Escala del Pentragrama', 'buff', 'El Clown genera notas (máximo 35) que le permiten aumentar la efectividad, rango u potencia de sus habilidades de música. (2-5: 2 / 6-9: 3 / 10-12: 4 / 13-16: 5 / 17-18: 6 / 19: 8 / 20: 10). Se toma como acción completa.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Músico Absoluto', 'buff', 'Esta pasiva otorga ganancia de notas de [Escala de Pentagrama] que funciona solo con habilidades de sonido y música que conozca el Ministrel. Si una habilidad ofensiva tiene éxito, es decir, impacta, se generan notas (+2). Si una habilidad defensiva tiene éxito, gana (+2) notas. Si es una habilidad de soporte (Buff/Debuff/Estados/Control), la habilidad no debe ser interrumpida y aplicarse sobre el objetivo, en esaso ganará (+2) notas. La habilidad incrementa en +1 según la cantidad de objetivos afectados (Máximo 3).', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Estrella del Escenario', 'buff', 'Cada acto del Clown es un acto para él. Al ser considerado la estrella del mismo, le otorga diversas bonificaciones y notas de [Escala de Pentagrama]. Esta habilidad se evalúa cada ronda. Puede ser beneficiosa o perjudicial según la consideración del GM.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Trova', 'pasiva', 'Al crear una trova puedes darle un efecto según lo mencionado en la misma. Máx 2 (+1 cada 200 en INT- DEX / 50 CHR NAT).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Resonancia Musical', 'pasiva', 'Incrementa la potencia, duración y daño de las habilidades al lanzar habilidades de sonido junto a otras clases musicales (Bardo: Singer y sus evoluciones) y (Dancer: Singer a Trouvere y hasta Idol).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Rey del teatro', 'pasiva', 'El Ministrel puede crear “Marionetas” para que estas interpreten un papel en su obra, permitiéndoles manipularlas por medio de hilos mágicos que las conectan con su propietario. Dichas marionetas obtienen las propiedades otorgadas por su creador y requieren ser imbuidas en su maná para que estas funcionen.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Director de orquesta', 'pasiva', 'El Ministrel puede consumir notas de "Escala de pentagrama" como medias acciones para otorgarse buffos a sí mismo o a sus acciones futuras. A discreción del GM. Habra momentos en que mediante "Estrella del Escenario" le será imposible. 10 Notas: +2 en tu próxima acción defensiva. 15 Notas: Le otorga la propiedad “Loop” a su próxima canción, otorgándole permanencia en el campo por hasta 5 rondas sin necesidad de tocarla durante dicho tiempo. 20 Notas: Otorga +300 dex / +300 int durante 5 rondas. 25 Notas: Aplica aumento de +1 en el Ministrel y +2 a aliados en tiradas de salvación, SD y HD. (Tiene sus detalles) 30 Notas: Permite “Embotellar” dos canciones/cantrips. 35 Notas: Sus próximas 2 tiradas obtienen un +3, si se usan acciones musicales estas no consumen SP y su rango se duplica.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Song of Transcendence', 'cura', 'Con un cántico de inspiración divina el Ministrel crea una zona de 5x5 donde sus aliados se ven curados y sus efectos negativos anulados. No tiene duración, puesto a que solo se aplica y realiza los efectos. (15+) (CD: 4 Rondas) (Cura 75% daño)', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Song of Mana', 'cura', 'Con un cántico / melodía el Ministrel permite recuperar SP a si mismo y sus aliados en una zona de 3x3. El Ministrel recupera un 10%, mientras que los aliados un 15%. +10. CD: 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('True Love Chorus', 'debuff', 'El Ministrel crea un cántico proyectando un arco y flecha que al impactar a su objetivo este obtiene el estado “Enamorado” hacia el primer individuo que vea (2 rondas de duración). (HD) (15+)', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Night Fever Chorus', 'buff', 'Emites una nota que aplica el estado [Frenzy] en 2x2 durante 2 rondas. [10+] CD: 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Warcry from Beyond', 'buff', 'Incrementas el ATK al rededor tuyo mediante una sonata, a cambio de reducir el M.ATK.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sinking Melody', 'buff', 'Incrementas el M.ATK al rededor tuyo mediante una melodía, a cambio de reducir el ATK.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Balad''s of Destruction', 'dano', 'Tocas una canción rápida y frénetica que hace daño a todos los objetivos en un área de 8x8 cerca del Ministrel aplicando muchísimo daño con 30% de aplicar [Stun] durante 3 turnos. Sin enmbargo, remueve todos los buffos/debuffos/estados aplicados por el Ministrel. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fifth Harmony', 'buff', 'Incrementa en una zona de 5x5 el ASPD en +2 y reduce el casteo y C.F en -3 y -2 en orden, durante 3 rondas a cambio de 20% de SP.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Great Echo', 'dano', 'Emite un chillido horrible que daña a todos los objetivos en 7x7 al rededor del Ministrel.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Harmonize', 'buff', 'Mediante un una sinfonía, combina el panel de [Bonos] con el de un aliado durante 4 rondas. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Severe Chordstorm', 'dano', 'Generas mediante tu voz o instrumenos, energía que toma la forma de flechas que se lanzan en aluvión hacia los oponentes en 11x11. [12+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Circle of Nature', 'debuff', 'Conjuras dentro de un área de 8x8, una zona en la cual drenas un 10% de SP de todos los enemigos, impidiendo su cura y/o regeneración. Sin embargo, curas su HP en 5% por ronda. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Echo Song', 'buff', 'Emites una melodía que incrementa las defensas físicas en 20% y las mágicas en 30% durante 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Death Valley', 'cura', 'Revive a un objetivo de K.O con 1 de HP mediante una canción angelical. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dominion Impulse', 'utilidad', 'Permite que las próximas 3 canciones que tengan como objetivo un enemigo persigan al mismo sin importar si este se desplaza. [15+] CD: 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Perfect Symphony', 'buff', 'Emites una sinfonía que incrementa el dado de defensa y reacción en +2 durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Pang Voice', 'debuff', 'Emites un grito extraño, que deja tan extrañado al oponente que le inflige el estado [Confuse] en una SD. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inspiración Bloqueada', 'dano', 'El Ministrel lanza un chillido espantoso que al verse afectado, el objetivo olvida como ejecutar una habilidad que el Ministrel conozca durante 5 rondas. HD. [15+]. Monobjetivo. Una vez por objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Echo Breaker', 'dano', 'El Ministrel lanza en cono un canto en nota alta que es capaz de quebrar defensas con un 20%. CD: 3 rondas (si funciona).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Balad of ¿?', 'utilidad', 'El Ministrel puede crear música proveniente de inspiración y poder divino. Mediante un pacto con una deidad o entidad lo suficientemente poderosa, el Ministrel puede crear una canción que invoque los favores o poderes parciales de la deidad con la que su contrato se realice de manera exitosa. Dicho contrato debe ser firmado sobre una partitura con la sangre del Ministrel y de ser roto, la deidad puede retirar su bendición/favor y su creador olvidara la balada para siempre. (Tiene sus detalles). Los efectos de la canción variaran dependiendo de la deidad y su letra e intención narrativa. [20 o 1, según el trato con la divinidiad].', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'ministrel' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Idol (Bard)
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
where o.slug = 'idol-bard' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Pintor
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Artista', 'pasiva', 'El Pintor se puede concentrar en una de sus obras de forma voluntaria. Al hacer esto, solo se enfoca en su obra, mejorando los efectos de la misma en un x2. Esta habilidad no se puede aplicar en aliados con [Lienzado] solo sobre el terreno o superficies de dibujo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Obra Terminada', 'pasiva', 'Al terminar con [Toque Final] el Pintor puede decidir unificar los efectos y estados que otorgue su obra. Lo cual determinara su tiempo de uso.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Pincelada', 'utilidad', 'Permite pintar una obra parcialmente, mas no terminarla. Asimismo, puede reajustar sus obras. Si no se utiliza en la habilidad "Lienzo", y se usa en el terreno solamente, la zona marcada infringirá el MATK del artista. Esta habilidad se usa varias veces según el tamaño y los acabados necesarios según el GM/Pintor. Requiere: 1 Carga de Pintura.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lienzo', 'utilidad', 'Permite marcar un objetivo o el terreno para crear una obra. En objetivos otorga el estado ''Lienzado''. Lienzo permite crear máscaras, ropajes, gadgets o paisajes que potencien o decrezcan las habilidades del objetivo con lienzado. El estado desaparece una vez terminada la obra. +15 en aliados / +10 en el terreno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Toque Final', 'utilidad', 'Permite terminar la obra otorgando un efecto extra según lo realizado. [Tiene sus detalles]. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Inspiración', 'buff', 'Otorga el estado [Inspiración] que afecta a la habilidad [PINCELADA]. Ahora, Pincelada al usarse, se ejecutará un d6 donde las veces que salga el dado, serán las veces que la habilidad se ejecutará al usarse de nuevo. Se repite el dado cada vez que salga un 3+.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Recarga Pintoresca', 'utilidad', 'Permite recargar los pigmentos a utilizar a coste del turno del pintor.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Pigmentos Mágicos', 'utilidad', 'El Pintor en su nivel actual, cuenta con los 3 colores primarios y secundarios: Amarillo: (Aliado: Frenzy 2 rondas / Enemigo: [Confuse] 2 rondas). Azul: (Enemigo: [Enfriado] / Aliado: regen SP 10% por ronda, 2 rondas). Rojo: (Aliado: [Vampiro] robo de vida / Enemigo: [Sangrado III], 3 rondas). Verde: (Aliado: regen [HP] 10% 2 rondas / Enemigo: [Enraizado] 2 rondas). Anaranjado: (Enemigo: no [Hide] e identifica 3 rondas / Aliado: reduce 15% daño entrante 2 rondas). Morado: (Aliado: estado [Carga] +20% próximo ataque / Enemigo: siguiente daño se replica al 50%).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tempera Coat', 'buff', 'Creas un escudo de pintura que reduce el daño físico en un 10%. Cada 200 de INT sube un 5%. Máximo 25%. Requiere: 1 Carga de Pintura.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Smudge', 'utilidad', 'Creas con tu pincel y pintura, un camino de 4 casillas (+1 cada 150 de INT-DEX) donde tu velocidad de movimiento se duplica. Además, se puede utilizar como un dash. [8+]. Requiere: 1 Carga de Pintura.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Colorful Splash', 'dano', 'Mueves tu pincel con pintura para realizar un ataque a un único objetivo con M.ATK.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Estilo de Dibujo ¿?', 'buff', 'Esta habilidad responde al estilo de dibujo de cada pintor. Se deberá escoger el estilo de dibujo y los colores a utilizar para otorgar este crítico. [20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'pintor' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Ilustrador
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Kit de Dibujante', 'pasiva', 'El Ilustrator cuenta con un set de Ilustrador para poder ejecutar sus obras.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Pigmentos Elementales', 'pasiva', 'El Ilustrator es capaz de al imbuir magia en sus pinturas, adherirles una propiedad elemental a las mismas al crear los pigmentos, permitiendo utilizar ciertas habilidades.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lapíz', 'pasiva', 'Due to su experiencia, el Ilustrator es capaz de utilizar este estilo de dibujo para crear construcciones que se manifestarán en el terreno mediante [Paisaje]. Al ser de un solo un dibujo base, no cuenta con efectos, pero, es capaz de destruir/borrar/agregar el dibujo con muchas más velocidad para luego ser pintado.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sombras', 'pasiva', 'Al aplicar sombras sobre un dibujo, le das una nueva perspectiva o detalles importantes al dibujo, esto se manifiesta con una nueva perspectiva de algunos efectos en colores, dentro los dibujos sin estos, les da más dureza así como propiedades físicas como [Desagarrante, Necrótico y Espiritual] según se cante.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Monocrómatico', 'pasiva', 'Se agrega el color [Blanco] y [Negro] al dibujo. Blanco: Sobre aliados, elimina diversos estados negativos. Sobre enemigos, elimina los estados alterados positivos. Negro: Sobre aliados, elimina momentaneamente alguna debilidad (mágica/física/elemental). Sobre enemigos, hace que estos obtengan el estado [Fear].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Paper Storm', 'dano', 'Utilizas hojas de papel imbuidas en magia para liberar una tormenta de papel en una zona de 4x4 o lanzarlo de forma líneal. Tienes un 30% de aplicar (Sangrado III).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Tempera Grassa', 'buff', 'Elima el estado de [Tempera Coat] para crear en un 3x3, una zona que absorbe un 20% del daño recibido como HP y SP. El daño original tambien se aplica.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Marca de Lapíz', 'utilidad', 'Creas una marca sobre un objetivo, haciendolo blanco de tus habilidades y creaciones, incluso si entra en [Hide].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sombreado', 'buff', 'Creas un sombreado sobre un objetivo, aumentando sus defensas un 20%, pero reduciendo su ataque en un 20%.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Stone in Yellow', 'dano', 'Utilizas un pigmento completo de este color para lanzar un potente ataque de elemento tierra, que devasta el terreno, aplicando [Knock Back].', null::text, 'pendiente', '{elemental,tierra}', '[["Categoría","Activa"]]'),
('Water in Blue', 'dano', 'Utilizas un pigmento completo de este color para lanzar un potente ataque de elemento agua, creando una ola gigante que empuja a los enemigos 4 casillas.', null::text, 'pendiente', '{elemental,agua}', '[["Categoría","Activa"]]'),
('Fire in Red', 'dano', 'Utilizas un pigmento completo de este color para lanzar un potente ataque de elemento fuego, que lanza una llamarada potente sobre los enemigos que aplica [Burn IV].', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Tornado in Green', 'dano', 'Utilizas un pigmento completo de este color para lanzar un potente ataque de elemento viento, que genera un tornado en la zona de la pintura lanzada que aplica [Desconcertado].', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"]]'),
('Thunder in Purple', 'dano', 'Utilizas un pigmento completo de este color para lanzar un potente ataque de elemento rayo, que lanza un rayo hacia la posición designada, aplicando [Paralizado III].', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"]]'),
('Holy in White', 'dano', 'Utilizas un pigmento completo de este color para lanzar un potente ataque de elemento luz, que lanza un potente rayo blanco que hace daño de este elemento aplicando [Blind y Silencio] durante 2 rondas.', null::text, 'pendiente', '{elemental,luz}', '[["Categoría","Activa"]]'),
('Comet in Black', 'dano', 'Utilizas un pigmento completo de este color para lanzar un potente ataque de elemento oscuridad, que manifiesta una pequeño cometa que cae en el campo de batalla o sobre un enemigo marcado por la pintura, que puede aplica [Stone].', null::text, 'pendiente', '{elemental,oscuridad}', '[["Categoría","Activa"]]'),
('Garden in Orange', 'utilidad', 'Utilizas un pigmento completo de este color para generar un campo de elemento planta de color naranja, este campo sirve como zona pulcra, recuperando vitalidad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Creature Motif', 'utilidad', '[Se ejecuta automaticamente tras (Obra Terminada)] Permite al Pintor crear y adaptar habilidades sobre la criatura que dibuja, obviamente según sus conocimientos, capacidades y poder del propio Ilustrator.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Weapon Motif', 'utilidad', '[Se ejecuta automaticamente tras (Obra Terminada)] Permite al Pintor crear y adaptar habilidades sobre el arma que dibuja, obviamente según sus conocimientos, capacidades y poder del propio Ilustrator.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Landscape Motif', 'utilidad', '[Se ejecuta automaticamente tras (Obra Terminada)] Permite al Pintor crear y adaptar habilidades sobre el paisaje que dibuja, obviamente según sus conocimientos, capacidades y poder del propio Ilustrator.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rainbow Drip', 'utilidad', 'Unificas todos los pigmentos en una obra de arte (C.F de 2 rondas), para de este, liberar un pigmento de color arco iris que no se comsume hasta terminar el combate. Además, eres capaz de alterar y cambiar los colores de tus dibujos a voluntad tras finalizar la habilidad. Si se pinta algo en específico durante esta habilidad esta cobrará vida o se hará realidad, realizando lo que se plasma. Tiene sus detalles. (20 NATURAL).', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'ilustrador' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Escultor
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Forja Creativa', 'pasiva', 'Cuando usa materiales de alta calidad (mármol, oro, obsidiana, etc.), sus esculturas obtienen un bono adicional. Esta habilidad ignora el crítico. Es capaz de darle efectos que conozca y sepa colocar a sus artesanías.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Flujo Artístico', 'pasiva', 'Si el Escultor completa una escultura sin ser interrumpido, su siguiente habilidad tendrá un 10% de reducción (1 ronda) en su tiempo de esculpido.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Creador Inquebrantable', 'pasiva', 'Si el Escultor recibe daño mientras está creando una escultura, gana una pequeña reducción de daño del 10% hasta que termine su obra.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Cercanía Artística', 'pasiva', 'Todas las esculturas (solo estas creaciones) tienen un área de efecto aumentado en un 3x3. Los aliados dentro de esta zona alrededor de la escultura reciben un 10% de mejora en sus efectos. Además, todas las esculturas duran un total de 3 rondas, salvo las de ataque. Al pasar su tiempo de creación, se derrumban haciendo daño en el área de 3x3, haciendo daño fijo según su peso.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Golpe Titánico', 'dano', 'Golpea con su cincel o herramienta de escultura en un ataque fuerte que aplica [Daño Desgarrante] sobre la defensa en un 15% durante 4 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fragmentación de Roca', 'dano', 'Lanza múltiples fragmentos afilados de piedra hacia los enemigos en un cono de 5x3, aplicando [Sangrado II].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Estacas de Marmól', 'dano', 'Genera estacas de marmól que emergen desde el suelo en un área de 3x3, causando daño fijo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Tallado Punzante', 'dano', 'El Escultor crea rápidamente una hoja afilada de piedra o metal y la lanza a alta velocidad. Tiene un 30% de probabilidad de aplicar [Irregenerable] hacia su SP. Impidiendo que se cure o regenere SP durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Muro Inquebrantable', 'buff', 'Levanta un muro de piedra que bloquea ataques físicos. Esta muro tiene una cantidad de HP que se quiebra al absorber todo el daño.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fortaleza Esmeralda', 'cura', 'Esculpe una estructura mágica con propiedades reforzadas. Si un aliado se refugia en su interior, recupera un pequeño porcentaje de vida (10%) y gana resistencia a efectos negativos durante 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Guardián de Mármol', 'buff', 'Crea una escultura en forma de escudo gigante que se interpone en el camino de un ataque dirigido a un aliado, absorbiendo el golpe. Si el escudo no es destruido al recibir el golpe, el Escultor puede lanzarlo contra un enemigo, causando daño moderado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Columna Sagrada', 'buff', 'Erige una columna mágica que reduce en 30% el daño mágico y de energía.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Posicionamiento Material', 'utilidad', 'Permite mover o teletransportar una escultura dentro de un área de 7x7 desde su posición original.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Estatua de la Musa', 'buff', 'Esculpe una estatua inspiradora que aumenta la velocidad de movimiento en (+3) y la regeneración de energía de los aliados cercanos en un 20% durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Efigie de la Perseverancia', 'utilidad', 'Crea una estatua inspiradora que reduce los efectos de debuffs en un 30% mientras esté activa en el campo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Coloso Protector', 'debuff', 'Esculpe un gigante de mármol que provoca a los enemigos cercanos, obligándolos a atacarlo durante 1 ronda, mientras absorbe una parte del daño recibido.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Estatua del Guerrero Antiguo', 'dano', 'Esculpe la figura de un guerrero legendario que realiza un ataque poderoso en área antes de desmoronarse.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Talismanes de Mármol', 'buff', 'Otorga inmunidad a efectos negativos menores de nivel III. Si poseen niveles, así como algunos efectos alterados. Efecto de un solo uso.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Tótem de la Concentración', 'buff', 'Aumenta la velocidad de casteo en 1 una ronda para el aliado que lo use. Efecto de un solo uso.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Insignia de Fortuna', 'buff', 'Incrementa la probabilidad de golpe crítico en un 20% durante 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Monumento Eterno', 'buff', 'El Escultor crea una gran escultura indestructible con un efecto persistente en el campo de batalla. Esta escultura permanece en el campo por 5 turnos o hasta que el Escultor la destruya manualmente (a coste del 15% de su SP por ronda). Dependiendo del material usado, la escultura tendrá una de las siguientes propiedades: Mármol (Aumenta defensa y resistencia de aliados un 20% por 3 rondas); Obsidiana (Refleja el 15% del daño recibido por los aliados hacia sus atacantes); Oro (Aumenta la regeneración de energía/mana de los aliados en un 20% mientras esté activa); Cristal (Reduce el tiempo CD de las habilidades de tus aliados en 2 rondas y aumenta el ASPD en +2).', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'escultor' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('bard', 'Maestría en partituras', 'Maestría en partituras', null::text, 'Aumenta la eficacia (%) de las habilidades de sonido en 0.5% por nivel.'),
('bard', 'Maestría en [Instrumento elegido]', 'Maestría en [Instrumento elegido]', null::text, 'Aumenta el dado de [Performance] usando el instrumento y el carisma reflejado. Además de el dominio del instrumento.'),
('bard', 'Canto', 'Canto', null::text, 'Permite conocimiento básico sobre el canto.'),
('bard', 'Bardo', 'Bardo', null::text, 'Todas las habilidades son de Single Target por el arma inicial. Usando un dado crítico se vuelve en zona teniendo el mismo instrumento (Aliados). Asimismo, todas las canciones duran el tiempo que el bardo las toque.'),
('singer-bard', 'Lecciones de Música (Singer, Bard)', 'Lecciones de Música', null::text, 'Aumenta el daño hecho con tus habilidades de música en 10%. [+5% cada 200 en INT + CHR juntos]'),
('clown', 'Maestro Instrumental', 'Maestro Instrumental', null::text, 'El Clown ya es capaz de utilizar y tocar cualquier instrumento que desee. El Clown es incapaz de desafinar, a menos que este mismo lo desee tanto en voz como en instrumentos.'),
('clown', 'Maestro Comediante', 'Maestro Comediante', null::text, 'Otorga +2 en tiradas de gracia y chistes, haciendo que el Clown tenga un muy buen sentido del humor, siendo capaz de hacer reír incluso a la persona más estoica.'),
('clown', 'Marionetista', 'Marionetista', null::text, 'Permite el conocimiento y uso de marionetas.'),
('ministrel', 'Cuentacuentos', 'Cuentacuentos', null::text, 'Permite contar historias y manifestarlas con un efecto en combate o fuera del mismo.'),
('ministrel', 'Performer', 'Performer', null::text, 'El Ministrel al ser un experto en las artes escénicas y control del guión, obtiene un bono de +2 en tiradas que conlleven la manipulación emocional de su objetivo, permitiéndose a sí mismo salir de su “papel” para interpretar otra perspectiva.'),
('idol-bard', 'Idol (Idol, Bard)', 'Idol', null::text, 'Eres basante conocid@ por tus fans y algunas otras personas. Puedes usar este beneficioso de diferentes formas según te conozcan.'),
('idol-bard', 'Corazón Mentiroso (Idol, Bard)', 'Corazón Mentiroso', null::text, 'Tienes una fuerte mentalidad y corazón. Obtienes +1 en dados de ataques/estados mentales que recibas y +2 en mentiras que realices.'),
('pintor', 'Maestría en Pincel', 'Maestría en Pincel', null::text, 'Permite al Pintor utilizar brochas, pinceles y similares como su arma predilecta en combate, ádemas, confiere la habilidad de realizar dibujos y pinturas.'),
('pintor', 'Creador de Pigmentos', 'Creador de Pigmentos', null::text, 'El Pintor es capaz de utilizar diferentes materiales para crear los pigmentos que utilizará, además de imbuirlos en magia.'),
('ilustrador', 'Canvases', 'Canvases', null::text, 'El Ilustrator selecciona sus obras en 3 tipos: Paisajes, Creaturas, Armas; las cuales tomarán vida al terminar el cuadro con [Obra Terminada].'),
('ilustrador', 'Canva''s Memories', 'Canva''s Memories', null::text, 'El Ilustrator cuenta también con un cuaderno de dibujo en el cúal, es capaz de guardar obras de [Canvases] para un uso futuro. Tiene un máximo de 5 dibujos (+1 cada 100 de CHR/SAB - 200 de INT).'),
('escultor', 'Manos de Maestro', 'Manos de Maestro', null::text, 'Reduce el tiempo necesario para esculpir o pintar en un [1d2] rondas en todo el combate al tirar un dado al inicio de la batalla.'),
('escultor', 'Materialista Innato', 'Materialista Innato', null::text, 'Puede identificar inmediatamente las propiedades especiales de cualquier material y aprovecharlas al máximo.'),
('escultor', 'Destreza del Escultor', 'Destreza del Escultor', null::text, 'Reduce la posibilidad de interrupción por daño, permitiéndole mantener su concentración al esculpir en combate.')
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
where o.slug in ('bard', 'singer-bard', 'clown', 'ministrel', 'troubador', 'idol-bard', 'rhapsody', 'melodius', 'pintor', 'ilustrador', 'inksmith', 'escritor', 'escultor', 'maestro', 'dramaturgo')
order by o.nivel, o.nombre;
