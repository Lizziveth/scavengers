-- Evasor y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('speeder', 'clase', 'Speeder', 50, 1, true, false),
('revolution-speeder', 'clase', 'Revolution Speeder', 120, 1, true, false)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('evasor', null::text, null::text, 0, '{"porNivel":{"HP":14,"SP":11}}', null::text),
('speeder', 'evasor', null::text, 1, '{}', null::text),
('revolution-speeder', 'speeder', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- Evasor
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Esquiva', 'pasiva', 'Permite esquivar ataques cuerpo a cuerpo mientras empuñes un arma ligera de 1 mano o estés desarmado; posee un 20% de probabilidad base de fallar (+1% de acierto cada 50 de AGI). A partir del nivel 40, habilita la evasión de ataques a distancia tanto físicos como mágicos. [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Acción evasiva', 'pasiva', 'Otorga 1 tirada adicional de escape durante los turnos defensivos si posees un nivel de aceleración igual o mayor a 3; si la aceleración alcanza el nivel 5, concede 2 tiradas extras.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('5 pasos hacia atrás', 'utilidad', 'Consume media acción para retroceder de forma táctica entre 1 y 5 casillas variables para reposicionarte o esquivar agresiones, calculando el desplazamiento según tu velocidad de movimiento.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Salto', 'utilidad', 'Ejecuta un impulso cinético instantáneo hacia una dirección designada para ganar ventaja posicional.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Doble', 'utilidad', 'Permite manifestar plataformas etéreas temporales de uso exclusivo para el usuario que se disipan inmediatamente tras apoyarse o impulsarse en ellas.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Aceleración', 'buff', 'Incrementa tu velocidad de movimiento y alcance en +5 pies por turno (acumulable hasta 5 veces), elevando el ritmo cardíaco y la respiración con riesgo físico si se superan las 15 rondas en nivel máximo. Fórmula: (AGI + 15% por nivel).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Escalada', 'utilidad', 'Concentra energía en las palmas y plantas de los pies para adherirse y trepar por prácticamente cualquier tipo de superficie sólida.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Doble salto', 'utilidad', 'Permite ejecutar un segundo impulso en el aire para ganar altura o superar obstáculos en el terreno (15 pies de alcance por salto).', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Gemelos', 'utilidad', 'Rompe los límites de aceleración física para moverte a tal velocidad que proyectas una copia idéntica que replica tus desplazamientos y maniobras de combate; exige encontrarse en el nivel máximo de aceleración. [CRÍTICO - 20 NATURAL]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'evasor' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Speeder
insert into public.habilidades
(origen_id, nombre, tipo, efecto, formula, formula_estado, etiquetas, datos)
select o.id, d.nombre, d.tipo, d.efecto, d.formula, d.estado, d.etiquetas::text[], d.datos::jsonb
from public.origenes o, (values
('Velocidad', 'pasiva', 'Cada evasión exitosa que ejecutes por cuenta propia o en la que asistas directamente a un aliado te otorga 1 punto de velocidad como recurso acumulable.', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sonic Acceleration', 'pasiva', 'Duplica de forma pasiva la bonificación de agilidad [AGI] otorgada por la habilidad [Aceleración].', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Sorpresa', 'pasiva', 'Permite al Speeder ejecutar una acción preparatoria antes de dar inicio formal al combate (en PvP se declara previamente a un GM; en eventos de historia se valida con el co-GM).', null::text, 'no_lleva', '{}', '[["Categoría","Pasiva"]]'),
('Rapidez', 'dano', 'Proyectas una onda de energía cinética pura que resulta completamente ineludible para el objetivo, infligiendo siempre 500 puntos de daño fijo garantizado.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Speeder Skill', 'buff', 'Consumes 2 puntos de velocidad para evadir por completo una habilidad enemiga dirigida a un solo objetivo (límite de 1 uso por ronda). [Tiene sus detalles]', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Impacto acelerado', 'dano', 'Tras gastar 2 puntos de velocidad corres enfrente a un objetivo y te detienes en seco para impactar lo con la fuerza de tu velocidad sin tocarlo. (velocidad + 1d6 por casilla recorrida)(7 casillas de rango lineal)', 'velocidad + 1D6 * casillas', 'lista', '{}', '[["Categoría","Activa"]]'),
('Triple', 'utilidad', 'Permite manifestar una plataforma cinética avanzada para impulsarte por el aire a una velocidad y alcance superiores a los de [Doble].', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Ataque veloz', 'dano', 'Aprovechas tu aceleración superior para asestar un golpe sorpresa a un enemigo una vez antes de iniciar formalmente cada batalla.', null::text, 'pendiente', '{}', '[["Categoría","Activa"]]'),
('Reacomodo', 'buff', 'Permite reposicionar en el campo a tus aliados o a ti mismo durante tu turno; duplica tu velocidad de movimiento para esta maniobra, pero se limita exclusivamente a reubicar y no aplica en turnos defensivos.', null::text, 'no_lleva', '{}', '[["Categoría","Activa"]]'),
('Camino carmesí', 'debuff', 'Exclusivo contra objetivos inhabilitados; sujetas al enemigo por la cabeza y el cuerpo para arrastrarlo a máxima velocidad contra el terreno, dejando un rastro de sangre que lo ejecuta o lo deja en estado K.O. directo. [CRÍTICO - 20 NATURAL]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]'),
('Turbo', 'buff', 'Requiere tener 5 o más acumulaciones de aceleración; rompes tus límites físicos para duplicar tu movimiento y reacciones, ganar un doble turno de acción durante 6 rondas y reducir la duración de tus acciones a 1 segundo en lugar de 5. [CRÍTICO - 20 NATURAL]', null::text, 'no_lleva', '{}', '[["Categoría","Crítico"],["Crítico","20 natural"]]')
) as d (nombre, tipo, efecto, formula, estado, etiquetas, datos)
where o.slug = 'speeder' and o.tipo = 'clase'
on conflict (origen_id, nombre) do nothing;

-- Los fits. Vienen con la clase, sin peso
insert into public.fits (nombre, tipo, origen_id, peso, requisito, efecto)
select case when exists (select 1 from public.fits f where f.nombre = d.nombre
and f.origen_id is distinct from o.id)
then d.nombre || ' (' || o.nombre || ')' else d.nombre end,
'clase', o.id, null, d.requisito, d.efecto
from (values
('speeder', 'Ajuste de velocidad', 'Ajuste de velocidad', null::text, 'El cuerpo del Speeder se adapta a la fricción y al desplazamiento extremo, incrementando su umbral de resistencia frente a impactos a alta velocidad (evoluciona cada 100 puntos en [AGI] y [CNS]).')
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
where o.slug in ('evasor', 'speeder', 'revolution-speeder')
order by o.nivel, o.nombre;
