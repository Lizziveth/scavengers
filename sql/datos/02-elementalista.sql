-- datos 02. Habilidades del Elementalista. Salen del Excel de Katherine
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Thundershock', 'dano', 'Básicas',
'Lanzas un rayo que puede causar parálisis a un enemigo. (Dmg: Tu Dex Total)',
'DEX', false),
('Ignición', 'dano', 'Básicas',
'Quemas a un objetivo tocándolo creando quemaduras que causan dmg por turno.',
'INT', false),
('Fire Canon', 'dano', 'Básicas', 'Lanzas un Disparo de fuego hacia el objetivo.',
null, false),
('Posesión de Ifrit', 'buff', 'Básicas',
'Canalizacion de 3 rondas (20 irreducible), libera el espiritu ancestral de '
'ifrit en el portador',
null, false),
('Elemental Sting', 'buff', 'Básicas',
'Eres capaz de imbuir tú aguja con algún elemento que desees y seas capaz de '
'usar, al impactar la aguja el elemento seleccionado provocará un efecto '
'secundario que dura una ronda, además de aumentar el daño base de la aguja '
'(1d10).',
null, false),
('Neo Natura Desire', 'buff', 'Básicas',
'Tu cuerpo se divide en 2 otorgándote el control completo de 2 elementos (1 por '
'cada mitad) Esto permite el uso de estos elementos sin costo. (Requiere 15 de '
'Tirada o Mas)',
null, false),
('Neonatus Element', 'buff', 'Básicas',
'Potencias tu siguiente skill duplicando su dmg.', null, false),
('Tornado', 'debuff', 'Básicas',
'Creas un tornado que aturde y levanta a los enemigos. (Aturde 1 turno)', null,
false),
('Destello', 'debuff', 'Básicas', 'Ciegas a un enemigo.', null, false),
('Bendición del Viento', 'utilidad', 'Básicas', 'Puedes pisar el aire y volar.',
null, false),
('Paseo Celestial', 'utilidad', 'Básicas', 'Camino o área de rocas puntiagudas.',
null, false),
('Aqua Dash', 'utilidad', 'Básicas',
'Te desplazas en una ola de agua en una corta dirección.', null, false),
('Neo Natura Reborn', 'cura', 'Básicas',
'Te permite consumir la energía natural de tu alrededor para revivir.', null,
false),
('Natural Energy', 'cura', 'Básicas',
'Recuperas energía natural absorbiendo la energía de la naturaleza. (20% de NE)',
null, false),
('Refresh', 'cura', 'Básicas',
'Usas agua para curar un poco de hp a un aliado o ti mismo además de eliminar '
'algunas debilitaciones. (Cura la mitad de tu status mas alto)',
'MAYOR / 2', false),
('Nature Wrath', 'pasiva', 'Básicas',
'Al ser impactado por un ataque que afecte directamente tu hp puede que se '
'realice un auto-ataque con una de tus skills según los elementos que tengas '
'cerca. (25% de probabilidad de activarse)(No Consume NE)',
null, false),
('Natura Force', 'pasiva', 'Básicas',
'Gastas el 25% de energía natural en caso de no contar con el elemento '
'necesario para tus skills en caso de tenerlo este costo se reduce a 5%.',
null, false),
('Obsidian Blast', 'dano', 'Tierra y obsidiana',
'Lanza grandes peñascos de obsidiana a un enemigo.', 'STR', false),
('Obsidian Cascade', 'dano', 'Tierra y obsidiana',
'Crea 3 + 1D3 dagas de obsidiana que viajan a gran velocidad. Cada daga que '
'impacta causa Bleed con un 15 %.',
'(STR + 1D10) × dagas', false),
('Tectonic Drill', 'dano', 'Tierra y obsidiana',
'Cubre el brazo con un taladro de piedra y embiste a un enemigo. Daño '
'desgarrante y mágico; baja un 15 % las resistencias mágicas.',
'(STR + CNS) / 2 + dados', false),
('Terra Ring', 'dano', 'Tierra y obsidiana',
'El Terreno peligroso se separa del suelo e impacta a todos los enemigos del '
'área.',
'(STR + 1D20) × enemigos', false),
('Earthquake', 'dano', 'Tierra y obsidiana',
'Hace chocar las rocas a su alrededor. 50 % de aturdir; puede cancelar casteos '
'y canalizaciones.',
'CNS + 3D20', false),
('Filo de Gaia', 'dano', 'Tierra y obsidiana',
'Conjura picos de tierra hacia un objetivo, con un 30 % de aturdir. Gasta la '
'mitad de la NE y un 10 % de Vida.',
'NE / 2 + STR + dados', true),
('Terreno peligroso', 'dano', 'Tierra y obsidiana',
'Rocas sueltas en 5 × 5: quien se desplaza por ellas recibe daño.', 'STR', false),
('Obsidian Warrior', 'buff', 'Tierra y obsidiana',
'Funde fuego y roca en una armadura que duplica la Vida máxima y quita un 40 % '
'de cualquier daño, menos el necrótico y el espiritual. Reduce el movimiento a '
'la mitad y la deja anclada. Todas sus habilidades pasan a ser de lava y suben '
'sus efectos un 200 %. Cada impacto, hecho o recibido, aplica Obsidianizenico: '
'quita un 10 % de la energía del afectado.',
null, false),
('Obsidian Armor', 'buff', 'Tierra y obsidiana',
'Sube mucho la defensa física, un 50 %, y baja un 50 % la velocidad.', null,
false),
('Neo Rockarmor', 'buff', 'Tierra y obsidiana',
'Da una armor class igual al 80 % de su Vida.', null, false),
('Afiladura', 'buff', 'Tierra y obsidiana',
'Permite cortar casi todo. Los ataques físicos, hechos y recibidos, aplican un '
'60 % de sangrado.',
null, false),
('Earth Knuckles', 'buff', 'Tierra y obsidiana',
'Cubre los brazos de obsidiana: sus golpes pasan a contusión, con un 10 % de '
'aturdir.',
null, false),
('Magnitud', 'debuff', 'Tierra y obsidiana',
'Golpea el suelo y derriba a los objetivos a su alrededor.', null, false),
('Catapulta', 'debuff', 'Tierra y obsidiana',
'Encierra a un aliado en roca y lo lanza. Al caer aturde y levanta a los '
'enemigos en 3 × 3 durante 1 ronda.',
null, false),
('El muro', 'utilidad', 'Tierra y obsidiana',
'Levanta un muro de obsidiana para defenderse.', null, false),
('Terraformación', 'utilidad', 'Tierra y obsidiana',
'Modifica una zona afectada por habilidades de terreno, para potenciarla o '
'eliminarla.',
null, false),
('Río de roca', 'utilidad', 'Tierra y obsidiana',
'Se desplaza de 2 a 10 casillas en línea recta o diagonal.', null, false),
('Camino deslizante', 'utilidad', 'Tierra y obsidiana',
'3 casillas en línea que aumentan su velocidad y reducen la de los enemigos que '
'pasen.',
null, false),
('Excavación', 'utilidad', 'Tierra y obsidiana',
'Crea túneles bajo tierra o en las paredes.', null, false),
('Golem Creation', 'utilidad', 'Tierra y obsidiana',
'Crea un golem de obsidiana con sus mismas estadísticas. Según su forma, tiene '
'unas habilidades u otras.',
null, false),
('Ignition Blast', 'dano', 'Fuego y lava',
'Lanzas una potente esfera de fuego que causa quemaduras difíciles de curar. '
'(Int+Dex+1d20)/2 (Curar Quemaduras +15)(No Consume Ne)(Quemaduras: 1/3 Int por '
'1d6 turnos)(Si el Objetivo esta al 20% de hp o menos la quemadura haca el daño '
'total de tu Int)',
'(INT + DEX + 1D20) / 2', false),
('Inferno', 'dano', 'Fuego y lava',
'Traspasas toda tu energía de neo fire a un objetivo y lo calcinas. (Requiere '
'15 de Tirada o Mas)(Requiere tocar al objetivo)(Después de golpear se realiza '
'una tirada: 18+ InstaKO (no se ve sumado por nada), -18 haces daño: Tus 2 '
'Status mas altos+2d20)(Inferno no puede ser apagado)',
'MAYOR + SEGUNDA + 2D20', false),
('Neo Fire', 'dano', 'Fuego y lava',
'Lanzas una llamarada que no puede ser apagada facilmente', null, false),
('Erupción', 'dano', 'Fuego y lava',
'Crea una erupción que daña al objetivo (300% Const + Int) el daño se duplica '
'si el usuario esta al 100% de su hp (Se reduce un 10% por cada 10% de hp '
'faltante) 15+',
'(CNS × 3 + INT) × (1 + HP / HPMAX)', false),
('Fire Road', 'dano', 'Fuego y lava',
'Te desplazas igual a la cantidad de pies que puedas moverte y todo por donde '
'pases durante 2 rondas se cubrirá de fuego. (Cualquiera que pase por el camino '
'o caiga en el recibirá dmg igual a la cantidad turnos que dure en el camino x '
'tu status mas alto)(Requiere 15 de Tirada o Mas)',
null, false),
('Tiempo Acumulado', 'dano', 'Tiempo',
'Se suma (20% de Agi) por cada impacto que haga el jugador al contador. El '
'contador al llegar a 5, se libera como energía hacia un objetivo que decida el '
'jugador, pero se puede lanzar antes utilizando todas las cargas como ataque. '
'[15+ Para lanzar la habilidad]',
'AGI × 20 % × cargas', false),
('Quemadura Temporal', 'dano', 'Tiempo',
'Le causas daño al SP a un objetivo igual al último daño recibido.', null, false),
('Orbes Paralelos', 'dano', 'Tiempo',
'Colocas 2 orbes en el cielo de los cuales se disparan rayos iguales a '
'[AGI+1d20]. Si ambos rayos impactan al mismo objetivo el daño aplica también '
'al SP. (Se debe lanzar doble tirada de defensa)',
'AGI + 1D20', false),
('Convergencia Paralela', 'dano', 'Tiempo',
'Creas una copia tuya de un espectro de un tiempo pasado que lanza un onda de '
'tiempo a una zona de 3x3. Cuando una skill propia de tiempo o te colocas '
'dentro de la zona, el tiempo dentro de esta se detiene, se aplica stop '
'aquellos dentro de la misma.',
null, false),
('Chrono Ruptura', 'dano', 'Tiempo',
'Fracturas tu línea temporal volviéndote in-targeteable y volviendo en el '
'tiempo a un punto atrás. te curas el daño recibido en las últimas 3 rondas y '
'los enemigos que estén en la zona a donde regreses reciben daño igual a tu '
'[(INT+AGI)*1D6] [20 natural e irreducible]',
'(INT + AGI) × 1D6', false),
('Haste', 'buff', 'Tiempo',
'Acelera el tiempo del objetivo, otorgándole un turno extra de ataques y '
'defensas durante 3 rondas [Solo se puede usar una vez por combate][Balance lvl '
'alto: Ahora se puede utilizar más de una vez por combate, pero con un CD de 5 '
'rondas.]',
null, false),
('Influjo Lento', 'buff', 'Tiempo',
'Aumenta 2% la probabilidad de golpe crítico para todos tus aliados. Se usa por '
'turnos con un máximo de 20% [Media acción]',
null, false),
('Tac-Tic', 'debuff', 'Tiempo',
'Permite sacrificar tu tirada para reducírsela a un enemigo en su valor. [Soft '
'Defense] [3 Rondas de CD en caso de funcionar] [Si no funciona, no se pierde '
'la tirada][Funciona con bonus de retirada de xelor]',
null, false),
('Tic-Tac', 'utilidad', 'Tiempo',
'Habilidad que permite retrasar el efecto de daño de cualquier habilidad a '
'voluntad del usuario.',
null, false),
('Time Beyond', 'utilidad', 'Tiempo',
'Reduce el CD de un objetivo [d2]. [CD: 15 rondas y al mismo objetivo]', null,
false),
('Teleport', 'pasiva', 'Tiempo', 'Te permite teletransportarte en vez de caminar.',
null, false),
('Liberación Cinética', 'dano', 'Gravedad',
'El elementalista acumula gravedad durante un máximo de 7 rondas, en las cuales '
'acumula su [SAB], que al llegar al límite, lo libera como un golpe a melee o a '
'distancia de gravedad que hace daño al objetivo y le quita o aplica el estado '
'de [Gravity].',
null, false),
('Gravity Onslaught', 'dano', 'Gravedad',
'Permite utilizar el elemento gravedad del elementalista para atraer mediante '
'esta, un meteorito gigante que impacta sobre el escenario haciendo muchísimo '
'daño. [(SAB* 20) + (M.ATTACK* 2) + 1D12 (Por cada 300 de DEX)][Aplica Gravity '
'en todo el area][15x15]. [Casteo de 2 rondas fijas] [20 Natural e Irreducible]',
'SAB × 20 + MATK × 2 + dados', true),
('Peso Extra', 'buff', 'Gravedad',
'Permite realizar un daño extra de gravedad [SAB] sobre los objetivos tras '
'haber impactado algún golpe o habilidad. Se debe activar. Duran 5 rondas. '
'[CD:2 Rondas]',
null, false),
('Gravity', 'debuff', 'Gravedad',
'Habilidad que aumenta la gravedad de la zona impidiendo la movilización. Es '
'Soft Defense. [14+]',
null, false),
('Peso Ligero', 'debuff', 'Gravedad',
'Elimina la gravedad de un objetivo haciéndolo flotar. [13+] [Float]', null,
false),
('Peso pesado', 'debuff', 'Gravedad',
'Aumenta la gravedad de un objetivo haciéndolo más pesado. [13+] [Primero se '
'aumenta la mitad de peso, luego el doble, luego x4][Máximo x4 de peso]',
null, false),
('Campo Gravitacional', 'debuff', 'Gravedad', 'Aplica [Peso Ligero] en área.',
null, false),
('Centro de Gravedad', 'debuff', 'Gravedad',
'Vuelves a un objetivo el centro de gravedad, haciendo que las cosas sean '
'atraídas hacia el objetivo.',
null, false),
('FloorTilting', 'debuff', 'Gravedad',
'Permite cambiar el centro de gravedad de un objetivo para que este se ancle a '
'un punto diferente o aplicarle el estado. Aplica también para el movimiento '
'por techos, paredes, etc.',
null, false),
('Repulsión', 'utilidad', 'Gravedad',
'Una onda de gravedad que permite repeler o alejarse.', null, false),
('Unweighted', 'utilidad', 'Gravedad',
'Otorga una sensación de que el objeto o ser con este efecto, tiene un peso '
'nulo, permitiendo su carga sin esfuerzo alguno.',
null, false),
('Motion Manipulation', 'utilidad', 'Gravedad',
'Permite eliminar el estado de [Anclaje] o [Float] de un objetivo o aliados. '
'[Adicional, permite cambiar el curso de las cosas (agua, proyectiles, etc.) '
'Descubierto en zaliria cruce del río]',
null, false),
('Cambio Gravitatorio', 'utilidad', 'Gravedad',
'Permite intercambiar los estado de [Peso Pesado] y [Peso Ligero] entre sí.',
null, false),
('Quick Sand', 'dano', 'Hidrolimo',
'Generas arena movediza debajo de un aliado u enemigo, dependiendo de quién, '
'tendrá diferentes efectos. En aliados permite que estos no puedan ser '
'seleccionados, pero pierden sus turnos mientras duren en el hoyo, en enemigos, '
'estos recibirán daño residual por ronda mientras no se libere de la habilidad. '
'[STR+CHR (Natural)]',
'STR + CHR', false),
('Armalimo', 'buff', 'Hidrolimo',
'El usuario se coloca una cobertura de hidrolimo volviéndolo inmune a golpes '
'físicos y atrapando a aquellos que le impactan en cuerpo a cuerpo Mientras un '
'objetivo este atrapado, reduce su movimiento y velocidad de ataque un 90% '
'además, de causar 30% de daño menos. [20 Natural e Irreducible]',
null, false),
('Hundimiento', 'debuff', 'Hidrolimo',
'Permite hundir a un objetivo en arena movediza, no causa daño pero lo mantiene '
'dentro.',
null, false),
('Soil', 'debuff', 'Hidrolimo',
'Utilizando las arenas movedizas silencia a un objetivo. [Soft Defense] [1 '
'ronda de Silencio + 1 cada 800 de sab total]',
null, false),
('Licuefacción de la Arena', 'utilidad', 'Hidrolimo',
'Te permite absorber una habilidad que vaya a impactar o un efecto de terreno, '
'y luego en la siguiente utilización, permite liberarlo en la zona que desees. '
'En caso de absorber la habilidad, tu dado debe superar el del objetivo de '
'forma natural.',
null, false),
('Hidrolimo', 'pasiva', 'Hidrolimo',
'Al juntar sus extremidades de gravedad y tierra, crea el elemento aberrante '
'[Hidrolimo] el cual, permite alterar el terreno en arenas movedizas a voluntad '
'del usuario.',
null, false),
('Wild Fire Devastation', 'dano', 'Resonancia',
'Los elementalistas Katherine y King juntan sus fuerzas, poniendo en sintonía '
'ambas llamas para liberarlas en una ráfaga de [Neo Fire] que incinera todo a '
'su paso en un gran área (Sacrifica los brazos durante 1d10 rondas) [Requiere '
'sacar el mismo dado]',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'elementalista';

