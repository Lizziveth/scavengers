-- Thief y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('assassin', 'clase', 'Assassin', 30, 1, false, false),
('assassin-cross', 'clase', 'Assassin Cross', 60, 1, false, false),
('guillotine-cross', 'clase', 'Guillotine Cross', 100, 1, false, false),
('shadow-cross', 'clase', 'Shadow Cross', 150, 1, false, false),
('rogue', 'clase', 'Rogue', 30, 2, false, false),
('stalker', 'clase', 'Stalker', 60, 1, false, false),
('shadow-chaser', 'clase', 'Shadow Chaser', 100, 1, false, false),
('abyss-chaser', 'clase', 'Abyss Chaser', 150, 1, false, false),
('ninja', 'clase', 'Ninja', 30, 3, false, false),
('chunin', 'clase', 'Chunin', 60, 1, false, false),
('jounin', 'clase', 'Jounin', 100, 1, false, false),
('kage', 'clase', 'Kage', 150, 1, false, false)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('thief', null::text, null::text, 0, '{"porNivel":{"HP":13,"SP":12}}', null::text),
('assassin', 'thief', null::text, 1, '{"porNivel":{"HP":210,"SP":90},"bonos":{"STR":150,"DEX":70,"AGI":70,"CNS":50,"LCK":40,"HP":1800,"SP":900}}', null::text),
('assassin-cross', 'assassin', null::text, 1, '{}', null::text),
('guillotine-cross', 'assassin-cross', null::text, 1, '{}', null::text),
('shadow-cross', 'guillotine-cross', null::text, 1, '{}', null::text),
('rogue', 'thief', null::text, 2, '{"porNivel":{"HP":200,"SP":100},"bonos":{"DEX":100,"CHR":50,"LCK":50,"AGI":50,"STR":20,"SAB":20,"HP":2000,"SP":1500}}', null::text),
('stalker', 'rogue', null::text, 1, '{}', null::text),
('shadow-chaser', 'stalker', null::text, 1, '{}', null::text),
('abyss-chaser', 'shadow-chaser', null::text, 1, '{}', null::text),
('ninja', 'thief', null::text, 3, '{"porNivel":{"HP":180,"SP":230},"bonos":{"STR":50,"INT":50,"DEX":100,"CNS":20,"SAB":50,"LCK":50,"HP":1500,"SP":2300}}', null::text),
('chunin', 'ninja', null::text, 1, '{}', null::text),
('jounin', 'chunin', null::text, 1, '{}', null::text),
('kage', 'jounin', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Thief
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Arena en los ojos', 'debuff', '(No hace falta aclarar cuál es su cometido).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Doble ataque', 'dano', 'Permite hincar 2 veces a un adversario.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Curar veneno', 'cura', 'Curación del estado veneno de un objetivo mediante determinadas herramientas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Daga envenenada', 'debuff', 'Emponzoña el puñal para los próximos turnos lograr envenenar al contrincante.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Esconderse', 'utilidad', 'Busca una cobertura para poder ocultarse de la visión enemiga.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dos pasos hacia atrás', 'dano', 'Retrocedes momentáneamente para evadir o prevenir un posible ataque proveniente.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'thief' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Assassin
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Sneak Atack', 'pasiva', 'La primera vez que ataques un objetivo en invisible o por sorpresa se volverá una tirada critica sin importar la tirada.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Veneno Básico', 'dano', 'Creas un veneno que solo causa daño al ser usado. Receta: Botella x1 + agua contaminada + hierbas verdes x1 + residuo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cloaking', 'utilidad', 'Desactivas la regeneración de HP y SP para entrar en el estado de [Invisibilidad]. Atacar estando invisible duplica el porcentaje de crítico.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sonic Blow', 'debuff', 'Serie de 8 impactos que puede aturdir al objetivo con un 30%. Fórmula es (STR x impactos) + AGI.', 'STR * impactos + AGI', 'lista', '{}', '[["Categoría","Activa"]]'),
('Sonic Acceleration', 'buff', 'Buff de 1d6 rondas aumenta la AGI en x1.5. Al estar en [SA] "[Sonic Blow]" añadirá +1 impacto por cada 4+ que salga en una tirada de 2d6.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Grimtooth', 'dano', 'Solo usable en [Hide] o [Invisible], lanzas una serie de ataques de rango que aplica efectos de impacto y se dispersa entre los objetivos. El daño se calcula en base a la dex + (str /2). Al usarse se desactiva el [Hide/Invisibilidad].', 'DEX + STR / 2', 'lista', '{}', '[["Categoría","Activa"]]'),
('Envenenar arma', 'buff', 'Colocas veneno sobre un arma propia o de un aliado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Reaccion Toxica', 'debuff', 'Debuff que se aplica después de 1d6 turnos sobre el objetivo envenenado. Infringe daño en área al objetivo con este debuff basado en el HP del Assassin.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Nube Venenosa', 'debuff', 'Crea una nube de veneno que aplica el estado [Poison III] a los objetivos dentro del área.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dispersador', 'dano', 'El objetivo debe tener menos de 3/4 de hp para poder usar esta skill. El Assassin infecta un objetivo previamente envenenado, si el objetivo no cura el veneno en 2 turnos el veneno se vuelve explosivo y hace daño de veneno al objetivo y dispersa el efecto sobre los objetivos cercanos. El daño es basado en la int del asesino.', null::text, 'pendiente', '{elemental,veneno}', '[["Categoría","Activa"]]'),
('Lanza Cuchillas', 'dano', 'El Assassin lanza cuchillas previamente envenadas a gran velocidad y con buena puntería. Si el dado de uso es mayor al de reacción/defensa, este se vuelve un ataque prioritario.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Crimson Walk', 'dano', 'Infringe 10 hits de [Golpe Crítico] mientras avanza arrastrando a su objetivo por el suelo dejando camino de sangre envenenada. [20 NATURAL]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'assassin' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Assassin Cross
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Katar Avanzado', 'pasiva', 'Incrementa en un 20% los daños infligidos con el arma [Katar].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Hacedor de Venenos', 'pasiva', 'El Assassin Cross conoce sobre venenos, sus efectos, creación y evolución de los mismos. Es capaz de crear diferentes tipos de venenos y aprender a desarrollarlos con facilidad.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sneak Around', 'pasiva', 'Reduce a la mitad la penalidad de reducción de AGI al entrar en el estado de [Hide].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Drain Kill', 'pasiva', 'Al dejar [K.O] a un objetivo por cuenta propia, recuperas un 10% de HP. En caso de estar al máximo, se convierte en armadura.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Venom Up', 'pasiva', 'Permite mejorar venenos normales hasta el nivel [Veneno VI].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Create Deadly Poison', 'utilidad', 'Creas un veneno específico que aplica mucho daño por turno a quienes se vean afectados por este "veneno mortal", el cual no se puede curar de formas convencionales (requiere receta/habilidad específica). Se manipula según materiales y conocimientos. Receta: x1 Botella de Agua Contaminada, x1 Pócima de Berserker, x2 Espora Venenosa, x1 Aguijón de Escorpion, x2 Flor de Cactús, x1 Metal y x1 Diente.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Enchant Deadly Poison', 'debuff', 'Al ser un veneno similar a un ácido, permite imbuir/embadurnar tu arma en veneno sin echarla a perder. Tanto esta habilidad como [Envenenar Arma] aplican el elemento [Veneno] sobre el arma.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Meteor Assault', 'dano', 'El Assassin Cross da un potente golpe al suelo lanzando ferozmente los fragmentos dispersos en círculo, aplicando muchísimo [Daño Caótico]. Tiene un 30% de aplicar [Stun, Parálisis y Sangrado Grave] y su ejecución no se puede interrumpir debido a su velocidad. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Blood and Knife', 'buff', 'Estado activo que hace que todos los ataques exitosos del AC apliquen el estado [Sangrado Grave] con 100% de probabilidad, ignorando resistencias.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Knife Focused', 'dano', 'Lanzas un único cuchillo hacia un objetivo para aplicar daño perforante y marcar un punto débil por 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Guillotine', 'buff', 'Utilizas tu Katar para brindar un perfecto y limpio corte que no aplica daño, sino que rebana una extremidad aplicando [Sangrado Letal]. [18+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Poison Scape', 'buff', 'Al estar frente a un ataque inesquivable, sacrificas una botella de [Deadly Poison] para invocar una nube oscura que reduce en un 30% el daño total recibido.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('ThroatCut', 'dano', 'Lanzas un rápido y consistente corte o estoque que, además de hacer daño, aplica el estado [Silencio].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Head Hunt', 'dano', 'Cruzas tus Katares en forma de X para lanzar un corte que aplica [Daño Desagarrante] físico sobre un único objetivo en un [20%] y lo hace retroceder 3 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Deep Sting', 'debuff', 'Clavas profundamente tu arma, aplicando un sangrado interno que reduce en -1 los dados de evasión del objetivo hasta que sea curado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Puncture Wound', 'dano', 'Tras clavar a un objetivo, mueves tu arma dentro de su cuerpo para aplicar daño interno e infligir diversas molestias/restricciones. Se puede usar en combo con [Deep Sting] si el dado natural supera un 16.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cross Reaping', 'dano', 'Lanzas una rápida sucesión de cortes (ASPD+5 ficticio para la acción) utilizando el elemento veneno, aplicando el estado [Confusión Grave] sobre el enemigo.', null::text, 'pendiente', '{elemental,veneno}', '[["Categoría","Activa"]]'),
('Soul Destroyer', 'dano', 'Rápido y violento ataque con el Katar que quiebra el alma del objetivo, aplicando una gran cantidad de daño físico/espiritual a un único objetivo. Tiene un gran índice de otorgar [Kill] (a decisión del GM). Si no mata, el objetivo queda inhabilitado por 2 rondas, y si resiste ambas condiciones, sufre una gran cantidad de daño físico junto al estado [Debilitado]. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'assassin-cross' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Guillotine Cross
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Venom Eater', 'buff', 'El Assassin Cross es inmune al estado [Veneno] y sus derivados. Al consumir venenos,, recupera vitalidad y, según el veneno, puede obtener algún estado beneficioso. Es inmune ahora, además, a venenos mortales para su cuerpo, e incluso es capaz de idear respuesta ante este tipo de venenos y otro más específicos usando sus conocimientos en el área.', null::text, 'no_lleva', '{}', '[["Categoría","Mejora"]]'),
('Maestro Toxina', 'pasiva', 'Permite la creación de nuevos venenos y toxinas más avanzadas, complejas y letales. El GX es capaz de idear tanto el veneno como su antídoto usando su Kit y conocimientos médicos. Requiere Botella x1, el Kit y los elementos correspondientes; posee efectos negativos para consumidores ajenos al GX.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Killer''s Momentum', 'pasiva', 'Al derrotar a un enemigo, adquiere hasta el final de la batalla una cantidad de la estadística más alta de la víctima, junto a una ligera curación a su HP.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Death Killer', 'pasiva', 'Cuando un objetivo cae por debajo del 30% de su HP, aumenta el porcentaje de asestar asesinato, así como el daño crítico y la precisión del GX.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Night Chaser', 'pasiva', 'Al estar oculto durante 2 rondas sin ser descubierto, permite marcar a un único objetivo mediante un [SD], mejorando la acción y reacción en +2 contra este.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Rolling Cutter', 'dano', 'El GX gira rápida y violentamente en una zona de 4x4 haciendo daño con su Katar. Siempre aplica [Sangrado Grave] y genera 1 contador por ejecución (máx. 10). El contador se reduce tras 3 rondas si no se ejecuta exitosamente otra vez. [10+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cross Ripper Slash', 'dano', 'Solo ejecutable con mínimo 1 contador de Rolling Cutter. Lanzas un Katar con gran fuerza hacia un objetivo, infligiendo una gran cantidad de daño. Cada contador de [RC] aumenta el multiplicador de daño sin consumirse.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cloaking Exceed', 'utilidad', 'El GX oculta totalmente su presencia e incluso su alma, siendo imperceptible para aliados, enemigos normales, habilidades de ubicación o revelación, y seres de tipo [Demonio] e [Insecto]. Permite moverse libremente y solo se disipa al atacar. [14+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Phantom Menace', 'dano', 'Requiere ocultación o estar fuera de la vista enemiga. Golpeas desde el sigilo para infligir daño masivo en una zona de 7x7. Bloquea cualquier tipo de ocultación de los afectados por 7 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hallucination Walk', 'buff', 'Mediante una alteración personal, el GX incrementa violentamente su velocidad al máximo posible y aumenta bastante su capacidad de reacción. Incrementa el dado de evasión física y brinda un 25% de evadir ataques mágicos. Dura 4 rondas; al terminar, reduce sus defensas en un 15% hasta finalizar su CD. CD: 4 Rondas. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Cross Impact', 'dano', 'El GX se lanza rápidamente hacia un objetivo en un rango máximo de 7 casillas (+1 cada 250 de AGI Natural) para provocar una gran cantidad de daño físico y aplicar con un 20% el estado [Debilitado].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Dark Illusion', 'debuff', 'Atrapa y ataca rápidamente a un enemigo; tiene un 15% de activar [Cross Impact] (+5% cada 300 de AGI-DEX, máx. 40%). Si se usa por la espalda, siempre activa [Cross Impact]. [11+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Dark Claw', 'dano', 'Aplica un potente e intenso golpe con tu arma al enemigo, infligiendo el estado de [Herida Grave]. Los ataques a rango melee recibidos por el afectado realizarán un 15% de daño extra.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Weapon Blocking', 'buff', 'Permite bloquear el ataque físico a melee de un enemigo mediante el uso de tu fuerza y arma. Con [16+] es posible desviarlo y habilita encadenar la habilidad [Weapon Crush] en un segundo dado que debe superar [12+].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Weapon Crush', 'buff', 'Al activarse tras un bloqueo exitoso, el GX devuelve el 100% del daño que pudo haber sufrido. Además, permite despojar con un 15% (+5% por cada 150 de LCK Natural) el arma del atacante.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Counter Drive', 'dano', 'Realiza un contraataque ante una habilidad física enemiga para dañar a los oponentes cercanos en una zona de línea horizontal o vertical de 6 casillas, a elección del GX.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Venom Creation', 'utilidad', 'Permite crear un veneno conocido con los materiales disponibles o inventar uno nuevo mediante la habilidad de rol necesaria. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Toxic Impress', 'dano', 'Se lanza una nube o escupitajo de veneno que hace que el objetivo reciba un 25% más de daño del atributo veneno, potenciando los efectos de este elemento sobre el afectado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Poisonous Weapon', 'buff', 'Permite envenenar el arma con el nuevo nivel de veneno de GX. Otorga un 15% de probabilidad (+5% cada 100 de LCK Natural) de traspasar el veneno con cada ataque realizado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Over Pressure', 'dano', 'Lanza un violento y único golpe sobre un enemigo para aplicarle la totalidad del veneno imbuido en tu arma, infligiendo daño y envenenamiento de absoluta gravedad. Al impactar, el arma pierde el efecto del veneno.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Deadly Smoke', 'debuff', 'Con [Poisonous Weapon] activo, genera una nube tóxica en una zona de 5x5. Los afectados dentro reciben los efectos del veneno en cada turno hasta ser sanados. La nube dura 2 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Venom Rust', 'debuff', 'Lanza un veneno especial que, al hacer contacto, reduce significativamente la defensa física del objetivo en un 20% y posee un 30% de probabilidad de aplicar [Alucinación] en el área.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Antidote', 'cura', 'Genera un antídoto con los objetos necesarios para curar el estado de veneno a un objetivo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Lethal Sting', 'dano', 'El GX se lanza en rápida sucesión sobre un enemigo para asestar varios ataques precisos. El daño de este ataque aumenta en relación al porcentaje de vida restante del enemigo (varía contra monstruos tipo [Jefe]).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Grim Chase', 'utilidad', 'Media acción. El GX se desplaza instantáneamente hacia un enemigo marcado; al realizar el movimiento, se remueve dicha marca.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Venom Burst', 'dano', 'Requiere un tipo de cada veneno que poseas. Lanzas todos los venenos en una violenta explosión tóxica en zona que causa gran cantidad de daño y aplica diversos efectos según los componentes usados. [17+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Toxin', 'dano', 'Requiere que el objetivo tenga mínimo 3 venenos activos. Activa el efecto total de las toxinas creando daño interno y un efecto en cadena único, pero libera al oponente del estado de veneno y lo vuelve inmune a ser envenenado por 4 rondas. [12+] [HD]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Last Assassin', 'buff', 'Al obtener un 1 Natural, el GX entra en [Cloaking Exceed] de forma gratuita junto a [Hallucination Walk] y es capaz de marcar a un enemigo. Solo una vez por combate. [1 NATURAL E INALTERABLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]'),
('Guillotine Death', 'dano', 'El GX se posiciona detrás del objetivo a velocidad drástica para ejecutarlo rápidamente. Ignora defensas, protecciones y evasión. Si la víctima está bajo un veneno GX, la probabilidad de dar [Kill] aumenta; de lo contrario, el objetivo queda con [Heridas graves, Sangrado, Inútil y Debilitado] por 3 rondas. [20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'guillotine-cross' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Rogue
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Ojo de Halcón', 'pasiva', 'Aumenta tu visión y percepción.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Traición', 'pasiva', 'Al atacar por la espalda el daño se duplica.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Acoso', 'pasiva', 'Te permite moverte hasta un 50% de tu velocidad normal mientras estas escondido con el estado de Sigilo. Requiere: [Hide]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Asalto', 'pasiva', 'Tras salir del sigilo causas daño en área, según el arma y un 25% de causar [Stun] y [Blind] a los enemigos. Requiere: [Hide]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Emboscada', 'pasiva', 'Tienes un porcentaje de robar un armamento cuando golpeas físicamente, contra mobs solo ganas dinero extra. Robas dinero obviamente. [El porcentaje difiere de cada personaje o mob, consulte a su GM al momento de usarlo]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Graffiti', 'utilidad', 'Permite aprender y utilizar el graffiti.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Limpiador', 'utilidad', 'Liquido especial para limpiar graffiti.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Doble Flecha', 'dano', 'Proyectas en el campo 2 flechas que son enviadas a la velocidad de la luz.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Remueve Trampas', 'utilidad', 'Permite remover trampas del campo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Robar Corazón', 'utilidad', 'Mediante su carisma el Rogue, puede robarse el corazón de sus rivales dependiendo de su orientación.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desarmar: Arma', 'debuff', '15% de probabilidad de Quitar el arma durante 5 turnos a un rival.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desarmar: Escudo', 'debuff', '15% de probabilidad de Quitar el escudo durante 5 turnos a un rival.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desarmar: Armadura', 'debuff', '15% de probabilidad de Quitar el armadura durante 5 turnos a un rival.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Desarmar: Casco', 'debuff', '15% de probabilidad de Quitar el casco durante 5 turnos a un rival.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Intimidar', 'debuff', 'Separas al objetivo para iniciar un combate uno a uno y le causas el estado de [Sangrado] (las curaciones se reducen 50% y se pierde 10% de HP).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Opresión Cercana', 'buff', 'Realizas un agarre a un objetivo y aumenta tu evasión ligeramente (5 por lvl del usuario), si se ocasiona un desplazamiento de cualquier tipo a cualquier objetivo se cancela la skill. Durante su uso no se pueden usar desplazamientos ni skills de casteo, y el Rogue no puede utilizar habilidades ofensivas. Las skills de [Desarmar] aumentan su porcentaje en un x2. Requiere: [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gangster Paradise', 'buff', 'Aumenta x2 todas las estadísticas, además de provocar intimidar a un objetivo e infligirle el estado [Intimidación], reduciendo su tirada contra el adversario en 1d6. No es acumulable.', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'rogue' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Stalker
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Instinto', 'pasiva', 'Aumenta el porcentaje de robo en 1% por cada 50 puntos conjuntos en DEX + LCK.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Preparación', 'pasiva', 'Le permite comenzar el combate con un strip (High / Low) o con el sello de plagio ya activo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Garrapiña', 'debuff', 'Te permite robar un máximo de 2 bonos al mayor stat de un enemigo entre más lo golpees (5% de probabilidad base, [+5% por cada golpe realizado]).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Plagio', 'utilidad', 'Te permite crear un sello en tu cuerpo con grafiti para copiar la siguiente habilidad que te impacte, siempre y cuando sobrevivas a ella. Se debe activar o desactivar manualmente.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Preservar', 'utilidad', 'Permite almacenar las habilidades obtenidas mediante Plagio, con un máximo de 2 espacios (+1 espacio cada 100 de SAB).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Rechazo', 'buff', 'Te permite bloquear hasta un máximo de 50% de ataques físicos enemigos realizados con cualquier tipo de arma, a costa de perder un 10% de SP o energía.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Back Stab', 'dano', 'Ataque que no puede fallar y solo es usable desde el sigilo por la espalda. Al golpear, el objetivo se voltea. Provoca daño (STR + DEX + 3D6) y se repite el dado cada vez que sale un 3+. El daño se reduce a la mitad si se realiza a distancia.', 'STR + DEX + 3D6', 'lista', '{}', '[["Categoría","Activa"]]'),
('Chase Walk', 'buff', 'Permite entrar en [Hide] e impide ser detectado por habilidades de revelación, a costa de un 5% de SP por ronda; no permite atacar y deja huellas en el suelo. Tras 3 rondas sin ser descubierto, aumenta la STR en +300. Lanzar habilidades revela al usuario automáticamente.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Esquiva Asombrosa', 'buff', 'Cuando fallas al esquivar una habilidad, puedes realizar una tirada de destreza para intentar evitar por completo el daño recibido. [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Paint Slugde', 'dano', 'Lanzas una bomba de pintura que inflige daño y posee un 30% de probabilidad de aplicar el estado [Blind].', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Stabber', 'dano', 'Lanzas un corte preciso a un objetivo para infligir daño basado en una única estadística y, de forma inmediata, procedes a esconderte rápidamente.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Full Strip', 'debuff', 'El Stalker realiza un movimiento veloz con su destreza que desequipa absolutamente todos los objetos de un objetivo, impidiendo su uso y eliminando sus bonos durante 10 rondas. Probabilidad del 25% [Hard Defense]. [CRÍTICO]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'stalker' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Shadow Chaser
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Maestro de las Máscaras', 'pasiva', 'Permite la creación de máscaras y el diseño de efectos personalizados en las mismas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Shadow Spell', 'pasiva', 'Permite replicar cualquier clase de habilidad en forma de daño mágico, ignorando el tipo de daño real y los materiales requeridos, pero respetando la condición del arma equipada.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Shadow Paint', 'pasiva', 'Permite materializar figuras o formas de utilidad a través de la pintura. Además, otorga efectos mágicos directamente a sus habilidades de pintura o a las obras creadas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Máscara de la Enervación', 'debuff', 'Reduce el ATK (basado en CHR) de un objetivo mediante una [Soft Defense] y elimina hasta 3 de sus buffs que aumenten el daño. Dura 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Máscara de la Pestilencia', 'debuff', 'Reduce la precisión del objetivo otorgándole un 20% de probabilidad de fallar ataques, reduce a la mitad el ASPD del Chaser y elimina cualquier montura o invocación activa. Dura 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Máscara de la Ignorancia', 'debuff', 'Silencia a un objetivo y drena una parte de su SP, permitiendo al Chaser recuperar la mitad del valor extraído (basado en INT/2). Dura 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Máscara de la Torpeza', 'debuff', 'Reduce la evasión del objetivo, aplica el estado de lentitud y aumenta considerablemente su tiempo de casteo. Dura 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Máscara del Infortunio', 'debuff', 'Reduce la probabilidad de crítico del objetivo equiparándola a la del Chaser. Además, otorga un 20% de probabilidad de fallo crítico y aplica un estado alterado aleatorio (Parálisis, congelar, quemar, silenciar, miedo, piedra, sangrado, confusión o sleep). Dura 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Máscara debilidad', 'debuff', 'Reduce en un 30% el HP máximo del objetivo y remueve simultáneamente tanto su escudo como su arma (aplica strip general).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Reproducir', 'utilidad', 'Sello de pintura mágica que se activa o desactiva a voluntad sin coste de acción. Permite aprender de forma permanente la última habilidad enemiga que haya impactado al Chaser mientras el sello estuvo activo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Auto Shadow Spell', 'dano', 'Sello de estado activo por 5 rondas. Al recibir o causar un impacto, la habilidad aprendida por Plagio o por Reproducir (se debe escoger una) se lanzará de forma automática hacia el objetivo o en un área a su alrededor. CD: 2 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('ManHole', 'debuff', 'Sello de pintura mágica. Dibuja un círculo en una superficie en el que cualquier objetivo cercano en un área de 2x2 queda atrapado por 2 rondas; el afectado pierde su turno y no puede ser atacado, elegido o seleccionado físicamente mientras esté en el hoyo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Formación oscura', 'utilidad', 'Te permite esconderte directamente en la sombra de un objetivo (incluyendo los atrapados en Manhole). Todo el daño que reciba el Chaser en este estado será transferido a la víctima en cuya sombra se oculta.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Maelstorm', 'dano', 'Sello de pintura mágica. Pinta un círculo en espiral de 5x5 sobre una superficie que absorbe, bloquea y niega por completo ciertas habilidades que impacten sobre ese terreno.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Desarmar: accesorio', 'buff', 'Otorga un 15% de probabilidad de remover y desequipar los accesorios de un rival durante 5 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Infección Venenosa', 'debuff', 'Al estar bajo un estado alterado o al golpear a un objetivo que posea uno, permite propagar y contagiar dicho estado a todos los enemigos que se encuentren a su alrededor.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Chaos Panic', 'debuff', 'Sello de pintura mágica. Dibuja una espiral amarilla en el suelo; cualquier unidad que entre en la zona de 5x5 recibirá el estado CHAOS, el cual altera aleatoriamente el movimiento, la dirección de las skills y modifica la habilidad que se intenta ejecutar. Impide pasar el turno.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bloody Lust', 'buff', 'Sello de pintura mágica. Pinta un símbolo rojo en un área de 3x3; cualquiera que lo pise entra en estado [Berserker], lo que reduce su SP a 0, duplica su ASPD y ATK, pero drena un 10% de su HP por ronda.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Body Painting', 'utilidad', 'Dispersa pintura en un área de 5x5 a tu alrededor, revelando de inmediato a cualquier objetivo en sigilo. No se clasifica formalmente como una habilidad de revelación estándar.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Puerta Dimensional', 'utilidad', 'Sello de pintura mágica. Pinta una puerta mística que permite teletransportar al Chaser instantáneamente hasta un punto designado a un alcance máximo de 10 casillas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Escape de Emergencia', 'utilidad', 'Despliega de inmediato una trampa de oso en tu posición actual mientras te retiras rápidamente 5 casillas hacia atrás.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Feint Bomb', 'dano', 'Sello de pintura mágica. Dibuja una copia idéntica del usuario mientras este se desliza libremente 3, 6 o 9 casillas entrando en [Hide]. Tras una ronda o al recibir un impacto, el señuelo explota en un área de 5x5 infligiendo daño (DEX + 1D20).', 'DEX + 1D20', 'lista', '{}', '[["Categoría","Activa"]]'),
('Invisibilidad', 'utilidad', 'Te vuelves completamente invisible e intargeteable (incluyendo tu alma), permitiendo que tus habilidades pasen a ser consideradas de tipo activo puro.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Triangle Shot', 'dano', 'Sello de pintura mágica. Concentra energía en un triángulo pintado para disparar un arco con 3 flechas en aluvión, causando daño equivalente a [DEX + (AGI * 1D4)]. Con una tirada de 6+ posee 10% de probabilidad de empuje; con 12+ se lanza 2 veces; con 18+ (y si el ASPD es mayor a 5) se lanza 3 veces. Un dado de 20 natural ejecuta siempre los 3 disparos.', 'DEX + (AGI * 1D4)', 'lista', '{}', '[["Categoría","Activa"]]'),
('Full Shadow Strip', 'debuff', 'Aplica de forma simultánea Full Strip y los efectos de todas las máscaras sobre un único objetivo, activando además en él el estado Formación Oscura. Tras el impacto, las defensas del Chaser caen a 0, recibe el doble de daño y la próxima habilidad entrante se vuelve crítica. [CRÍTICO - 20 NATURAL, IRREDUCIBLE E INESQUIVABLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'shadow-chaser' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Ninja
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Chakra', 'pasiva', 'Cambia el [SP] a [Chakra]. Permite canalizar tu chakra para la creación de jutsus.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Posición de Mano', 'pasiva', 'Al tener que realizar sellos de mano, se cuenta cualquier habilidad de Chakra (Ninjutsu-Genjutsu) como habilidad de casteo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Naturaleza de Chakra', 'pasiva', 'Obtienes una naturaleza de chakra al evolucionar.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Lanzamiento de Gran Shuriken', 'dano', 'Te permite lanzar una shuriken de gran tamaño para cortar a varios enemigos.', '(DEX / 2 + STR) * 3', 'lista', '{}', '[["Categoría","Activa"]]'),
('Kage Bushin no Jutsu', 'utilidad', 'Permite la creación de un clon de sombra. [15+] El clon tiene un 15% del HP original.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Patada impulsiva de Tigre', 'dano', 'Impactas con una patada a un objetivo empujándolo hacia atrás. Fórmula: [(STR * 1d3) + AGI].', '(STR * 1D3) + AGI', 'lista', '{}', '[["Categoría","Activa"]]'),
('Dispersión', 'utilidad', 'Habilidad que concentra chakra en el cerebro para evitar algunas ilusiones.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Lanza Moneda', 'dano', 'Permite lanzar una moneda como si fuese una shuriken o kunai para dañar al enemigo.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Shadow Leap', 'utilidad', '[Requiere (Hide)] Al encontrarse en estado de [Hide], el ninja puede aplicar un teletransporte en una zona de 3x3 a su alrededor.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Haze Slash', 'dano', 'Lanzas un golpe rápido físico que, al terminar, te activa la habilidad [Hide]. Si el golpe no acierta, el objetivo tiene un 50% de efectuar un contraataque con ventaja.', '(STR / 2) + (DEX / 2) + LCK', 'lista', '{}', '[["Categoría","Activa"]]'),
('Jutsu de Sustitución', 'utilidad', 'Te permite evadir o engañar lanzando un sustituto en el campo. [Tiene sus detalles] [+13]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Suiton - Jutsu Muro de Agua', 'buff', 'Generas un muro de agua delante o una cúpula que te encierra.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Suiton"]]'),
('Suiton - Jutsu Ola Certera', 'dano', 'Tras juntar tus manos y formar una pistola con ellas, lanzas 5 disparos de agua a presión sobre los enemigos. Fórmula: (5d6 + INT).', '5D6 + INT', 'lista', '{elemental,agua}', '[["Categoría","Activa"],["Grupo","Suiton"]]'),
('Suiton - Jutsu Látigo de Agua', 'debuff', 'Creas un látigo de agua que puede usarse para generar daño o atrapar a un objetivo.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Suiton"]]'),
('Suiton - Jutsu Prisión de Agua', 'debuff', 'Técnica que consiste en atrapar a su oponente dentro de una esfera hecha de una gran cantidad de agua, dejándolo inmóvil debido a la pesadez del material; la cárcel es más fuerte que el acero, siendo imposible salir.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Suiton"]]'),
('Suiton - Explosión de Agua - Colisión de Olas', 'dano', 'El usuario expulsa una inmensa cantidad de agua produciendo unas poderosas olas que pueden aplastar a su enemigo, manipulándola para atacar rápidamente al objetivo. [CRÍTICO - 20 NATURAL]', null::text, 'pendiente', '{elemental,agua}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Suiton"]]'),
('Raiton - Jibashi', 'dano', 'El ninja junta sus manos cargándolas con su chakra de electricidad, pudiendo lanzarse a distancia o en rango a melee. Sirve para unificarse con habilidades de elemento agua.', null::text, 'pendiente', '{elemental,agua,rayo}', '[["Categoría","Activa"],["Grupo","Raiton"]]'),
('Raiton - Zona Amarilla', 'utilidad', 'El Ninja crea una zona de 3 rayos en posición de triángulo con respecto al objetivo para prevenir su escape y encerrarle.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Raiton"]]'),
('Raiton - Electroshock', 'dano', 'Lanzas un potente trueno desde tu mano para aturdir durante 1 turno a tu oponente.', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"],["Grupo","Raiton"]]'),
('Raiton - Ikazuchi no Kaiba', 'dano', 'Con esta técnica el usuario puede lanzar dos grandes rayos rodeados de ondas de chakra hacia al cielo para crear o acelerar una tormenta que daña a los oponentes.', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Activa"],["Grupo","Raiton"]]'),
('Raiton - Chidori', 'dano', 'En una postura con el brazo dominante hacia el suelo, cargas energía eléctrica para luego lanzarte a gran velocidad hacia el enemigo; causa muchísimo daño y aplica [Parálisis] con 40% y [Bleed] con 80%. [CRÍTICO - 18]', null::text, 'pendiente', '{elemental,rayo}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Raiton"]]'),
('Fuuton - Hayate', 'buff', 'Manifiestas el chakra de viento en tus extremidades para aumentar tu [AGI] en en un 25%. Además, incrementa el ASPD del jugador en +2. El efecto dura 3 rondas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Fuuton"]]'),
('Fuuton - Kaze no Mai', 'dano', 'Mediante una rápida sucesión de ataques a melee como si fuese una danza, golpeas mediante cuchillas de aire en tus extremidades para golpear a los afectados.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"],["Grupo","Fuuton"]]'),
('Fuuton - Towa Tornado', 'dano', 'Se crea un torneo en la posición deseada. Este tornado puede funcionar como protección o para dañar a los objetivos dentro o cercanos, moviendolos de posición.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"],["Grupo","Fuuton"]]'),
('Fuuton - Sakushon Baito', 'dano', 'Se crea un torbellino de viento directo desde la manos, que se lanza en dirección recta hacia la dirección enemiga para realizar mucho daño de viento. El ataque tiene un 30% de aplicar [Confuse]. durante 2 rondas.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Activa"],["Grupo","Fuuton"]]'),
('Fuuton - Reppu no Yumi', 'dano', 'El usuario retira su brazo derecho con la palma abierta, generando un arco grande hecho de viento, y crea seis flechas grandes que se disparan contra un objetivo. Las flechas pueden bloquear el ataque de un oponente y luego dividirse en flechas más pequeñas que continúan hacia el objetivo.', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Fuuton"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'ninja' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Chunin
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Style - Dual Wielding', 'pasiva', 'Otorga los beneficios del [FIT Dual Wielding] y niega por completo los penalizadores de ASPD al utilizar armas ninja (incluyendo ciertos tipos de espada) en ambos brazos.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Dos naturalezas', 'pasiva', 'Un Chunin es capaz de albergar y manifestar más de una naturaleza de chakra de forma simultánea en su cuerpo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Reducción de sellos', 'pasiva', 'Optimiza la ejecución de las posiciones de manos, reduciendo efectivamente el tiempo de activación y casteo de todos los Jutsus.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Refinamiento de Sentidos', 'pasiva', 'El Shinobi se mantiene en alerta constante; permite percibir alteraciones en el entorno, sentir energías y otorga un bono de +2 en tiradas de sentidos fuera de combate.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Pasiva de naturaleza', 'pasiva', 'Se otorga una pasiva adaptada y específica para la naturaleza del Chakra del usuario.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Camino Ninja', 'pasiva', 'Permite comprender, aprender y adaptar habilidades para su uso en combate con mucha más facilidad. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Jutsu de Invocación', 'utilidad', 'Permite invocar, mediante un sello de manos, a una criatura con la que se haya establecido previamente un pacto de sangre en su respectivo pergamino.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Flip Tatami', 'debuff', 'Eriges un muro frente a ti utilizando un material a tu alcance para aplicar [Knock Back] al oponente y generar un efecto de [Pneuma] en tu propia casilla. [Detalles según material]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Shadow Slash', 'dano', '[Requiere (Hide)] Te desplazas velozmente desde el sigilo hacia un objetivo para asestar un golpe por la espalda con un 30% de probabilidad de daño crítico (no acumulable con LCK). [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ninja Aura', 'buff', 'Sacrificas un porcentaje de tus puntos de HP y SP para obtener un incremento directo en tus estadísticas de STR e INT durante el desarrollo de la batalla.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Paciencia', 'cura', 'Te detienes por completo sacrificando tu capacidad de movimiento y acción durante una ronda para recuperar un gran porcentaje de SP. No es usable dentro de [Hide]. [10+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Cross Slash (Taijutsu)', 'dano', 'Imbuyes tu arma con el chakra de tu elemento activo para ejecutar un corte en forma de X que inflige daño desgarrante basado en dicho elemento. [10+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Jutsu Trampa (Genjutsu)', 'debuff', 'Mediante una tirada de [SD], intercambias tu ubicación actual con la de un enemigo y le aplicas el estado [Confuse] con un 30% de probabilidad por 1 ronda. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Jutsu Vida Efímera (Genjutsu)', 'debuff', 'Mediante una tirada de [SD], reduces temporalmente tus propias estadísticas y las de un objetivo seleccionado durante 2 rondas. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Jutsu Cercanía Falsa (Genjutsu)', 'utilidad', 'Mediante una tirada de [HD], proyectas una ilusión que crea un clon frente al oponente, forzando al objetivo a retroceder un número determinado de casillas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Kunai Explosivo', 'dano', 'Lanzas un kunai equipado con un sello explosivo que detona al impactar, infligiendo daño en un área cuadrada de 4x4 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Filo Mortal', 'dano', 'Arrojas una ráfaga de armas ninja a tu alrededor para golpear a múltiples enemigos de forma simultánea; el daño infligido varía según la cercanía de los objetivos.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Katon - Gran Bola de Fuego', 'utilidad', 'Creas una gigantesca bola de fuego similar a una llamarada en un área de 5x5. Es posible lanzarla hacia un oponente en línea recta con un alcance máximo de 10 casillas.', null::text, 'no_lleva', '{}', '[["Grupo","Katon"]]'),
('Katon - Kaen Senpu', 'dano', 'El usuario genera fuego alrededor de su cuerpo y lo lanza en espiral hacia el objetivo, infligiendo daño y quemaduras aseguradas. Alternativamente, puede mantenerse activo alrededor del usuario para mejorar su ataque y defensa, imbuyendo sus ataques básicos y de armas con el daño del elemento.', null::text, 'pendiente', '{elemental,fuego}', '[["Grupo","Katon"]]'),
('Katon - Ryuka no Jutsu', 'dano', 'Se crea un gran dragón oriental mediante la naturaleza de fuego del chakra, el cual se lanza hacia el objetivo infligiendo muchísimo daño.', null::text, 'pendiente', '{elemental,fuego}', '[["Grupo","Katon"]]'),
('Katon - Onidoro', 'dano', 'Técnica que libera varios fantasmas de fuego en forma de enjambre desde círculos amarillos creados en el suelo. Los fantasmas se dispersan en diferentes direcciones dejando colas de fuego y, al impactar al oponente, aplican los estados [Blind] y [Burn V].', null::text, 'pendiente', '{elemental,fuego}', '[["Grupo","Katon"]]'),
('Katon - Houka Taiho', 'dano', 'El ninja quema el aire alrededor del oponente mediante su chakra, dejándolo atrapado en un domo de fuego por 2 rondas. Mientras esté encerrado, no podrá salir, esquivar, atacar ni ser atacado con taijutsu; al escapar, la falta de oxígeno lo vuelve vulnerable y más lento durante ese turno. El usuario afectado puede intentar salir del domo de forma activa. [14+]', null::text, 'pendiente', '{elemental,fuego}', '[["Grupo","Katon"]]'),
('Katon - Genshibakudan', 'dano', 'El usuario concentra su naturaleza de chakra de fuego en una superficie u objeto durante varios turnos o rondas para posteriormente hacerlo explotar, infligiendo daño y esparciendo ceniza que dificulta la respiración y la visión en el campo.', null::text, 'pendiente', '{elemental,fuego}', '[["Grupo","Katon"]]'),
('Katon - Goka Messhitsu', 'dano', 'Técnica en la que el usuario amasa chakra en el interior de su cuerpo, lo convierte en fuego y lo expulsa por la boca en forma de una corriente masiva de intensas llamas.', null::text, 'pendiente', '{elemental,fuego}', '[["Grupo","Katon"]]'),
('Katon - Phoenix Reborn', 'dano', 'El usuario canaliza gran parte de su chakra total para generar la figura gigante de un fénix que se lanza hacia los adversarios, quemando el terreno a su paso y aplicando el estado [Scorching]. Al impactar, los enemigos reciben [Burn X] y ven su HP total reducido en un 15%. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'pendiente', '{elemental,fuego}', '[["Grupo","Katon"]]'),
('Suiton - Oleaje de Mar', 'debuff', 'Generas agua en el terreno de combate que aplica el estado [Slow] en los enemigos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Suiton"]]'),
('Suiton - Torrential Waterfall', 'dano', 'Generas diversos pilares que encierran a los enemigos que al juntarlos, crean una cascada que dañan y con su fuerza anclan al enemigo en la zona.', null::text, 'pendiente', '{elemental,agua}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Suiton"]]'),
('Futon - Daitoppa', 'debuff', 'Creas una ráfaga de aire hacia una dirección que aplica [Knock Back] al oponente y reduce su siguiente dado de defensa en -2 si continúa bajo dicho estado.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"],["Grupo","Fuuton"]]'),
('Futon - Tornado Rampage', 'dano', 'Creas una corriente de viento con chakra que se transforma en un tornado que ataca a los enemigos en un área de 4x4.', null::text, 'pendiente', '{elemental,viento}', '[["Grupo","Fuuton"]]'),
('Futon - Espada Veloz', 'dano', 'Creas una ráfaga de viento en forma de cúpula (2x2) alrededor de un objetivo, generando cuchillas de viento que lo cortan en todas direcciones.', null::text, 'pendiente', '{elemental,viento}', '[["Grupo","Fuuton"]]'),
('Futon - Aire Agil', 'utilidad', 'Imbuyes tu chakra de viento sobre un objeto para poder moverlo sin necesidad de tocarlo, permitiendo además levitar y volar.', null::text, 'no_lleva', '{}', '[["Grupo","Fuuton"]]'),
('Futon - Corriente', 'dano', 'Lanzas un disparo de aire desde tu boca o extremidades para impulsarte rápidamente en una única dirección.', null::text, 'pendiente', '{elemental,viento}', '[["Grupo","Fuuton"]]'),
('Futon - Shinkuu Renpa', 'dano', 'Lanzas viento concentrado en chakra que genera aspas de viento, cortando al enemigo en un área de 2x6 y aplicando el estado [Sangrado Grave]. [15+]', null::text, 'pendiente', '{elemental,viento}', '[["Grupo","Fuuton"]]'),
('Futon - Bomba de Aire', 'dano', 'Lanzas desde tu boca una bocanada de aire que se concentra en una gran esfera (2x2), la cual explota e inflige daño caótico al entrar en contacto con un objeto u objetivo. Puede ser lanzada. [13+]', null::text, 'pendiente', '{elemental,viento}', '[["Grupo","Fuuton"]]'),
('Futon - Great Tornado', 'dano', 'Lanzas un tornado que viaja rápida y violentamente hacia el rival engullendo todo a su paso. Al impactar, absorbe al adversario haciéndolo girar a gran velocidad mientras lo corta continuamente; al finalizar, el objetivo cae al suelo con debilidad progresiva. Aplica [Knock Back / 3 turnos], [Confuse / 30%], [Sangrado Grave / 100%] y daño Desgarrante del 50% del elemento y ataques mágicos o de energía. [CRÍTICO - 20 NATURAL]', null::text, 'pendiente', '{elemental,viento}', '[["Categoría","Crítico"],["Crítico","20 natural"],["Grupo","Fuuton"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'chunin' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Jounin
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Armadura Oculta', 'pasiva', 'Otorga una armadura oculta [AC] equivalente al 25% de la vitalidad máxima (HP) del Jounin.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sello de Talisman', 'pasiva', 'Permite imbuir efectos de estado alterado para aplicarlos directamente en los talismanes. Cada talismán consta de un solo efecto.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Oculto', 'pasiva', 'Obtienes un bono de [+2] en todas las tiradas que realices mientras te encuentres en el estado de [Hide]. No aplica para tiradas críticas.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('All Fours', 'pasiva', 'Niega por completo cualquier tipo de daño recibido por caída.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Ninja Cumplidor', 'pasiva', 'Otorga mayores bonificaciones, recompensas y regalías al momento de completar con éxito una misión o encargo.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Kekkei Genkai', 'pasiva', 'Libera la barrera de sangre, permitiendo obtener la unificación de ambos elementos de chakra con los que contaba el usuario. Todas las habilidades derivadas de este tipo se lanzan con un requerimiento de [13+].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Shadow Trampling', 'debuff', 'Inmoviliza a los objetivos que se hallen ocultos en el área y los revela por completo. Afecta y cancela los estados de Hide, Cloaking, Camuflaje y Chase Walk. [13+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Empty Shadow', 'buff', 'Nulifica durante 2 rondas los efectos de [Reflect, Shell y Protect] de los ataques que realices, pero reduce en un 30% la potencia de tus ofensivas y bloquea la regeneración de SP. Al terminar el efecto, la duración original de los buffs enemigos continúa. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Sombra Trampa', 'debuff', 'Ordenas a tu sombra que se enlace directamente a la de tu oponente, impidiendo de forma absoluta que este escape, aunque todavía sea capaz de moverse en su sitio. [HD]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Fake Shadow', 'buff', 'A coste de sacrificar un 10% de tu SP, le otorgas de forma inmediata a un objetivo aliado o propio el estado de [Hide].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Pure Soul', 'cura', 'Te quedas completamente inmóvil durante una ronda entera para recuperar un 20% de tus puntos de HP y SP máximos. Si eres perturbado, atacado o movido de alguna forma antes de completar el turno, el efecto se cancela. [10+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Lanza Talisman', 'dano', 'Lanzas un talismán para que realice su efecto programado. Se puede usar como una acción ofensiva, declarando que el talismán explote para aplicar daño.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Sello de Pergamino', 'debuff', 'Permite sellar y apresar una habilidad activa dentro de un pergamino para poder ser utilizada libremente en un futuro. [15+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Swirling Petal', 'dano', 'Lanzas una gran Humma Shuriken para infligir daño masivo en un área de 7x7, haciendo retroceder a todos los objetivos afectados un total de 4 casillas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Fantasia Lunar (Genjutsu)', 'debuff', 'Mediante una tirada de [SD], permite absorber una parte del SP utilizado en una habilidad mágica o de energía enemiga para restaurar el SP propio. Su segundo efecto toma parte del daño recibido y lo dispersa equitativamente entre tus aliados, reduciendo el daño total de cada uno. [16+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Kassatsu', 'dano', 'Cargas tu cuerpo de chakra para que la siguiente acción ofensiva de ataque que conecte con éxito aplique un multiplicador de daño extra de x1.5 (válido para Ninjutsu o Taijutsu).', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Mirror Image', 'utilidad', 'Copias una habilidad de estado activa del enemigo para aplicarla sobre ti mismo. La duración y la efectividad de la copia serán menores que las de la técnica original. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Armor Crush', 'buff', 'Concentras chakra para que tu siguiente acción tenga la probabilidad de acertar en un punto ciego del arma rival, rompiéndola o mermando su poder. En caso de aplicarse contra armaduras, reduce las estadísticas del objetivo e inflige [Daño Desagarrante].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Huraijin (Taijutsu)', 'dano', 'Lanzas un ataque rápido y violento a un enemigo utilizando un arma ninja, aplicando el estado de [Parálisis] con un 30% de probabilidad.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Shukuchi', 'utilidad', 'Permite aplicar un teletransporte instantáneo hacia una zona designada; a mayor distancia recorrida, mayor será el costo de chakra. Permite transportar contigo hasta a una persona (+1 persona por cada 500 puntos de STR-CNS base). [10+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Phantom Kamaitachi', 'dano', '(Requiere Clon de Sombra activo) Tu sombra replica de forma idéntica tu último movimiento realizado, agregando una potencia extra debido a tu naturaleza de chakra. Aplica daño elemental según la naturaleza que decidas manifestar.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hollow Nozuchi', 'debuff', 'Ordenas a tu sombra anclar y fijar a todos los objetivos en un área de 7x7 a tu alrededor, provocando que te ancles tú también en el proceso; este último efecto de autoanclaje no puede ser removido por ningún medio.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gokka Meikaku', 'dano', 'Un ataque combinado de arma ninja y ninjutsu lanzado hacia un único objetivo. Esta habilidad aumenta considerablemente su potencia si la víctima cuenta con una cantidad de HP mayor que la del personaje ejecutor.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Ten Chi Ji', 'buff', 'Habilidad pasiva de estado que aplica para la siguiente habilidad exitosa de daño. Aumenta de forma drástica la potencia del ataque en relación directa con la vida restante del objetivo. Es una acción completa que no puede volverse media acción ni crítica.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Bunshin', 'buff', 'Permite que por cada acción que realices con un arma ninja o taijutsu, tu sombra ejecute ataques básicos adicionales (imbuidos o no con una naturaleza de chakra) sin gastar su propio turno de acción. Dura 4 rondas. Requiere un Clon de Sombra activo. CD: 3 rondas. [12+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hakke Mujinsatsu', 'dano', '(Requiere Clon de Sombra activo) Una acción ofensiva coordinada en conjunto con tu clon, donde ambos se lanzan al ataque utilizando un ninjutsu, taijutsu o arma ninja con una potencia y eficacia sumamente incrementadas. CD: 3 rondas.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Shadow Force', 'buff', 'Imbuye en cada habilidad activa de la rama ninja el efecto de [Double Attack], permitiendo liberar dos veces consecutivas un mismo ataque o habilidad sin gastar el doble de SP. No es aplicable para habilidades críticas. Dura 4 rondas. CD: 2 rondas. [CRÍTICO INVERSO]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico inverso"],["Tirada","1 natural"]]'),
('Hyoton - Prisión Helada', 'debuff', 'Jutsu que permite infundir chakra con hielo para atrapar por completo al oponente controlando sus movimientos. Resiste ataques de elemento [Fuego - NEO Fuego] y puede ser utilizado como defensa propia.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hyoton - Pica de Hielo', 'dano', 'Creas cuatro pilares de hielo que se lanzan violentamente hacia un enemigo para empalarlo y aplicar el estado [Congelado] en su zona por 2 rondas. Si la zona es impactada por un ataque físico, tiene un 30% de probabilidad de romperse. [15+]', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Hyoton - Mirror', 'utilidad', 'Creas espejos de hielo que asisten en la ejecución de Genjutsus y clones, permitiendo además introducirte en ellos. Genera 1 espejo base (+1 cada 250 de DEX).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hyoton - Domo de Pesadilla', 'debuff', 'Ubicas los espejos creados en forma de domo para encerrar a un objetivo, permitiendo al usuario moverse libremente en su interior y atacarlo con total seguridad.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hyoton - Vida Efímera', 'debuff', 'Reduces drásticamente la temperatura del campo de batalla para disminuir las defensas de los afectados en un 20%, aplicando además los estados [Congelado] y [Freeze]. [18+]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Hyoton - Ráfaga de los Dragones Gemelos', 'debuff', 'El usuario libera dos dragones de hielo que se funden en un tornado de destrucción masiva que congela instantáneamente todo lo que toca y atrae a los objetivos cercanos a su interior, intensificando el daño. Aplica el estado [Freeze: -3 a las tiradas]. [CRÍTICO - 20 NATURAL E IRREDUCIBLE]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Ignite', 'dano', 'Chasqueas tus dedos para sobrecargar un punto de electricidad, generando una llama que consume todo el oxígeno en un área de 3x3; inflige daño de elemento fuego sin dejar rastros de quemadura. Dependiendo de tu DEX, puedes aumentar el rango de alcance.', null::text, 'pendiente', '{elemental,fuego}', '[["Categoría","Activa"]]'),
('Kagutsuchi', 'dano', 'Concentras energía en la palma de tu mano para simular una espada. Al realizar cortes en el aire, estos se proyectan hacia el objetivo a gran velocidad. Dichos cortes también pueden mantenerse estáticos en una zona específica hasta ser impactados.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Kantaura', 'utilidad', 'Cargas tu cuerpo de energía eléctrica, lo que te permite calentar las zonas cercanas a tu cuerpo para ganar movilidad o, en su defecto, volar.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Karcell-Suz', 'utilidad', 'Creas una cárcel de 2x2 para retener a un objetivo en una zona determinada. El área interior pierde oxígeno continuamente para alimentar las llamas que sostienen la estructura. Se desactiva únicamente cuando el objetivo cae desmayado por asfixia o es carbonizado por el calor.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Kelguide', 'debuff', 'Estado activo que te permite marcar una parte del cuerpo del objetivo. Los ataques de elemento fuego, rayo, Kyeruton y sus variantes obtienen mayor probabilidad de acierto en la zona, además de prolongar la duración de los estados alterados producidos en dicha marca.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Far´Ex', 'dano', 'Consumes todo el oxígeno de una zona para concentrar un fuego masivo en la palma de tu mano, perdiendo la cualidad de ser invisible a simple vista. Permite ejecutar un ataque único a gran velocidad que inflige daño masivo y aplica los estados de quemadura y parálisis. Fórmula:( ((Dex+int+5d8)*3d5)+2d4 - este último se repite cada +3) [CRÍTICO]', '(DEX + INT + 5D8) * 3D5 + 2D4', 'lista', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'jounin' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('thief', 'Maestría en dagas', 'Maestría en dagas', null::text, 'Depende del daño producido con armas blancas, así como su dominio.'),
('assassin', 'Maestria en Katar', 'Maestria en Katar', null::text, 'Otorga conocimiento en el uso y maestría en el arma conocida como Katar, al igual que el bono del 0.5% por nivel.'),
('assassin', 'Dual Wield (Assassin)', 'Dual Wield', null::text, 'Permite portar 2 armas de 1 mano.'),
('assassin', 'Conocimientos básicos de venenos', 'Conocimientos básicos de venenos', null::text, 'Permite la creación de venenos básicos y la inmunidad a estos.'),
('assassin-cross', 'Venom Eater', 'Venom Eater', null::text, 'El Assassin Cross es inmune al estado [Veneno] y sus derivados, salvo veneno mortal o venenos realmente específicos/raros. Al consumir venenos que no sean los anteriores, recupera vitalidad y, según el veneno, puede obtener un estado beneficioso.'),
('guillotine-cross', 'One Handed Sword''s Mastery', 'One Handed Sword''s Mastery', null::text, 'Obtiene la maestría de uso de armas de espada de una mano. [0.5* Nivel]'),
('guillotine-cross', 'Conocimientos de Asesino', 'Conocimientos de Asesino', null::text, 'Confiere conocimientos medios sobre la medicina, venenos y demás temas descubiertos en su existencia. Sabe cómo tratar heridas y afecciones.'),
('guillotine-cross', 'Instinto de Asesino', 'Instinto de Asesino', null::text, 'El GX reconoce rápidamente puntos vitales y patrones de combate. Obtiene bonificaciones al analizar heridas, debilidades y movimientos repetitivos. Identifica venenos desconocidos con una tirada apropiada.'),
('guillotine-cross', 'Vida Callejera', 'Vida Callejera', null::text, 'El GX tiene un +2 en tiradas de CHR contra engaños, apuestas y temas de similar índole.'),
('rogue', 'Maestría en armas ligeras', 'Maestría en armas ligeras', null::text, 'Te permite aumentar tu habilidad con armas que te permitan correr teniéndolas desenfundadas, esto hace referencia a armas como: Dagas, arcos, ballestas, espadas ligeras, etc.'),
('stalker', 'Pickpot', 'Pickpot', null::text, 'Se obtienen los siguientes FITS: Performance, Persuasión, Acrobática y Juego de manos.'),
('stalker', 'Maestría en Espadas', 'Maestría en Espadas', null::text, 'Confiere el conocimiento y uso de espadas, además del bono del 0.5% por nivel.'),
('stalker', 'Maestría en Arcos', 'Maestría en Arcos', null::text, 'Confiere el conocimiento del uso del arco, además del bono del 0.5% por nivel.'),
('shadow-chaser', 'Acosador de las Sombras', 'Acosador de las Sombras', null::text, 'Las habilidades de revelación no funcionan cuando el Shadow Chaser está en [Hide], ocultando su presencia por completo y volviéndose indetectable para cualquier otro tipo de buscador. [Tiene sus detalles]'),
('ninja', 'Throwing Mastery', 'Throwing Mastery', null::text, 'Esta maestría otorga precisión al lanzar kunais, shurikens y otros artefactos ninja. Además, sirve para lanzar otro tipo de objetos a distancia con mayor precisión.'),
('ninja', 'Conocimientos Shinobi', 'Conocimientos Shinobi', null::text, 'Te permite conocimiento básico como mínimo (mejora en caso de ya saberlo de base) sobre sellos, pergaminos, técnicas de chakra, genjutsu y taijutsu, así como su comprensión.'),
('ninja', 'Chakra Mastery', 'Chakra Mastery', null::text, 'Maestría que aumenta en [0.5%] por nivel la potencia de los ataques que utilicen chakra (solo rama de ninja).'),
('ninja', 'Sellos de Mano', 'Sellos de Mano', null::text, 'Otorga maestría al realizar sellos de mano.'),
('jounin', 'Maestría en Talisman', 'Maestría en Talisman', null::text, 'Permite el dominio, uso y la creación de los talismanes.'),
('jounin', 'Maestro del Chakra', 'Maestro del Chakra', null::text, 'Permite aumentar la velocidad, la potencia de salto, la potencia de los ataques básicos y otorga la capacidad de caminar o adherirse a casi cualquier superficie utilizando el chakra.')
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
where o.slug in ('thief', 'assassin', 'assassin-cross', 'guillotine-cross', 'shadow-cross', 'rogue', 'stalker', 'shadow-chaser', 'abyss-chaser', 'ninja', 'chunin', 'jounin', 'kage')
order by o.nivel, o.nombre;
