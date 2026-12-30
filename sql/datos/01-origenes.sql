--clases, razas y otros poderes de los personajes de prueba Katherine, Mara y Edevane
insert into public.origenes (slug, tipo, nombre, nombre_en, expandida, nivel) values
('elementalista', 'clase', 'Elementalista', null, true, 0),
('natura', 'clase', 'Natura', null, true, 30),
('neo-natura', 'clase', 'Neo Natura', null, true, 60),
('avatar', 'clase', 'Avatar', null, true, 100),
('espadachin', 'clase', 'Espadachín', 'Swordman', false, 0),
('crusader', 'clase', 'Crusader', null, false, 30),
('dark-crusader', 'clase', 'Dark Crusader', null, false, 60),
('fallen-guard', 'clase', 'Fallen Guard', null, false, 100),
('samurai', 'clase', 'Samurai', null, false, 30),
('shogun', 'clase', 'Shogun', null, false, 60),
('archer', 'clase', 'Archer', null, false, 0),
('hunter', 'clase', 'Hunter', null, false, 30),
('quincy', 'raza', 'Quincy', null, false, 0),
('xelor', 'raza', 'Xelor', null, false, 0),
('yopuka', 'raza', 'Yopuka', null, false, 0),
('humano', 'raza', 'Humano', null, false, 0),
('hada', 'raza', 'Hada', null, false, 0),
('selatrop', 'raza', 'Selatrop', null, false, 0),
('ifrit', 'poder', 'Ifrit', null, false, 0),
('dynara', 'poder', 'Dynara', null, false, 0),
('brazaletes-kinker', 'poder', 'Brazaletes Kinker', null, false, 0),
('ignemikhal', 'poder', 'Ignemikhal', null, false, 0),
('sanctuketsu', 'poder', 'Sanctuketsu', null, false, 0);
-- De que clase viene cada evolución
update public.origenes h set padre_id = p.id
from public.origenes p, (values
('natura', 'elementalista'),
('neo-natura', 'natura'),
('avatar', 'neo-natura'),
('crusader', 'espadachin'),
('dark-crusader', 'crusader'),
('fallen-guard', 'dark-crusader'),
('samurai', 'espadachin'),
('shogun', 'samurai'),
('hunter', 'archer')
) as d (hija, madre)
where h.slug = d.hija and p.slug = d.madre;
