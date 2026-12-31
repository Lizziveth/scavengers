-- datos 13. Los compañeros de Katherine
insert into public.personaje_textos
(personaje_id, tipo, orden, titulo, contenido, datos)
select p.id, 'companero', d.orden, d.titulo, d.contenido, d.datos::jsonb
from public.personajes p, (values
(1, 'Knight Golem', 'Caballero de obsidiana. Vida base 350.000',
'{"nivel": 127, "imagen": "retrato-knight-golem"}'),
(2, 'Knife Golem', 'Cuchillas desprendibles',
'{"nivel": 127, "imagen": "retrato-knife-golem"}'),
(3, 'Tank Golem', 'Moldea obsidiana con la NE de Katherine',
'{"nivel": 127, "imagen": "retrato-tank-golem"}'),
(4, 'Striker Golem', 'Golpea en 2 casillas, 10 % de aturdir', '{"nivel": 127}'),
(5, 'Kalamarin', 'Camina sobre el agua, trepa y combate. 16.000 de HP y SP.',
'{"etiqueta": "Montura"}'),
(6, 'Rapyodo', 'Se alimenta con artilugios Xelor.', '{"etiqueta": "Mascota"}'),
(7, 'Gentibuho', '+2 % de crítico al grupo. Repite Devoción sobre un aliado.',
'{"etiqueta": "Mecanismo"}')
) as d (orden, titulo, contenido, datos)
where p.slug = 'katherine';
