-- Novice y sus evoluciones. Se puede ejecutar más de una vez
-- Las evoluciones. Las que ya existen se quedan como están
insert into public.origenes (slug, tipo, nombre, nivel, orden, expandida, oculta) values
('super-novice', 'clase', 'Super Novice', 45, 1, true, false),
('hyper-novice', 'clase', 'Hyper Novice', 70, 1, true, false),
('nova', 'clase', 'Nova', 120, 1, true, false)
on conflict (slug) do nothing;
-- De cuál sale cada una, sus bonos y su Vida y SP por nivel. Lo que ya tuvieran escrito manda
update public.origenes h set
padre_id = coalesce(h.padre_id, (select id from public.origenes where slug = d.madre)),
otro_padre_id = coalesce(h.otro_padre_id, (select id from public.origenes where slug = d.otra)),
orden = case when h.orden = 0 then d.orden else h.orden end,
ficha = d.ficha::jsonb || h.ficha, descripcion = coalesce(h.descripcion, d.descripcion)
from (values
('novato', null::text, null::text, 0, '{"porNivel":{"HP":15,"SP":15}}', 'Es una clase expansiva que tiene como base, el aprendizaje y capacidad innata de cada ser vivo. Esta clase en su etapa base, aprende habilidades de todas las clases base que NO son expansivas. El jugador es capaz de escoger entre todas es clases un total de: (2) feats, (5) habilidades pasivas y (10) habilidades activas que no sean críticos, una vez alcanza el nivel 15.'),
('super-novice', 'novato', null::text, 1, '{"porNivel":{"HP":170,"SP":170},"bonos":{"STR":80,"DEX":80,"AGI":80,"CNS":80,"INT":80,"LCK":30,"CHR":30,"SAB":30,"HP":1500,"SP":1500}}', 'Es una clase expansiva que tiene como base, el aprendizaje y capacidad innata de cada ser vivo. En esta etapa el Super Novice al nivel 45, nuevamente es capaz de aprender: (2) feats, (5) habilidades pasivas y (10) habilidades activas que no sean críticos, pero esta vez lo hace de las 1st Job (Primera evolución) de las clases no expansivas.'),
('hyper-novice', 'super-novice', null::text, 1, '{}', null::text),
('nova', 'hyper-novice', null::text, 1, '{}', null::text)
) as d (slug, madre, otra, orden, ficha, descripcion)
where h.slug = d.slug and h.tipo = 'clase';

-- En la Crónica salen las clases nuevas, no cada habilidad
delete from public.cambios where tabla in ('habilidades', 'fits') and cuando = now();
-- Lo que ha quedado
select o.nivel, o.nombre as clase, m.nombre as sale_de,
(select count(*) from public.habilidades h where h.origen_id = o.id) as habilidades,
(select count(*) from public.fits f where f.origen_id = o.id) as fits
from public.origenes o left join public.origenes m on m.id = o.padre_id
where o.slug in ('novato', 'super-novice', 'hyper-novice', 'nova')
order by o.nivel, o.nombre;
