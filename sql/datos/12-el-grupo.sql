-- datos 12. El resto del grupo. Faltan sus datos: la web los enseña entre corchetes
insert into public.personajes (slug, nombre, imagen, es_npc, ajustes) values
('harrison', 'Harrison', 'retrato-harrison', false, '{"orden": 2}'),
('darrick', 'Darrick', 'retrato-darrick', false, '{"orden": 3}'),
('alende', 'Alende', 'retrato-alende', false, '{"orden": 4}'),
('melanippe', 'Melanippe', 'retrato-melanippe', false, '{"orden": 5}'),
('ariel', 'Ariel', 'retrato-ariel', true, '{"orden": 7}');
-- El orden de la galería es el del dibujo del grupo
update public.personajes p set ajustes = p.ajustes || d.mas::jsonb
from (values
('mara', '{"orden": 1}'),
('katherine', '{"orden": 6, "notas": '
'{"brazaletes-kinker": "4 de 12 horas activas"}}'),
('edevane', '{"orden": 8}')
) as d (slug, mas)
where p.slug = d.slug;
