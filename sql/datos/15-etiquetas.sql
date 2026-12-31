-- datos 15. Qué es cada habilidad, para que cada bono sepa a cuáles afecta
-- Primero, todas las del Elementalista. Después, las de cada elemento
update public.habilidades set etiquetas = '{elemental,natura,natural,distancia}'
where origen_id = (select id from public.origenes where slug = 'elementalista');
update public.habilidades set etiquetas =
'{elemental,natura,natural,distancia,fuego,fuego_tierra}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and nombre in ('Ignición', 'Ignition Blast', 'Inferno', 'Erupción', 'Neo Fire',
'Fire Road', 'Fire Canon', 'Wild Fire Devastation');
update public.habilidades set etiquetas =
'{elemental,natura,natural,distancia,luz,fuego_tierra}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and nombre in ('Lagrima Centelleante', 'Mirror Light', 'Destello');
update public.habilidades set etiquetas = '{elemental,natura,natural,distancia,agua}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and nombre in ('Water Shot', 'Water Veil', 'Burbuja', 'Llovizna', 'Hidro Cañón');
update public.habilidades set etiquetas =
'{elemental,natura,natural,distancia,viento}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and nombre in ('Wind Sky', 'Spiral Sphere', 'Viento Navaja', 'Windrill Breaker',
'Thyphoon', 'Brisa', 'Tornado', 'Tornado de Viento y Fuego');
update public.habilidades set etiquetas = '{elemental,natura,natural,rayo}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and nombre in ('Thundershock');
update public.habilidades set etiquetas =
'{elemental,natura,natural,tierra,fuego_tierra}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and (nombre in ('Rock Blast') or elemento = 'Tierra y obsidiana');
update public.habilidades set etiquetas =
'{elemental,natura,natural,distancia,tiempo}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and elemento = 'Tiempo';
update public.habilidades set etiquetas =
'{elemental,natura,natural,distancia,gravedad}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and elemento = 'Gravedad';
update public.habilidades set etiquetas = '{elemental,natura,natural,distancia,agua}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and elemento = 'Hidrolimo';
update public.habilidades set etiquetas = '{elemental,natura,natural,distancia,afin}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and nombre in ('Vapor Condensado', 'Steam Eruption', 'Natural Canon');
update public.habilidades set etiquetas =
'{elemental,natura,natural,distancia,afin,otro_elemento}'
where origen_id = (select id from public.origenes where slug = 'elementalista')
and nombre in ('Dragon Elemental Gigante', 'Dragon Bielemental');
update public.habilidades set etiquetas =
'{elemental,natura,natural,fuego,fuego_tierra}'
where origen_id = (select id from public.origenes where slug = 'ifrit');
update public.habilidades set etiquetas =
'{elemental,natura,natural,distancia,fuego,fuego_tierra}'
where origen_id = (select id from public.origenes where slug = 'ignemikhal');
update public.habilidades set etiquetas = '{elemental,afin,distancia}'
where origen_id = (select id from public.origenes where slug = 'sanctuketsu');
update public.habilidades set etiquetas = '{magica,natural,tiempo}'
where origen_id = (select id from public.origenes where slug = 'xelor');
update public.habilidades set etiquetas = '{espada,arma,magica}'
where origen_id = (select id from public.origenes where slug = 'espadachin');
update public.habilidades set etiquetas = '{elemental,fuego,fuego_tierra,espada}'
where origen_id = (select id from public.origenes where slug = 'espadachin')
and nombre = 'Magnum Break';
update public.habilidades set etiquetas = '{elemental,oscuridad,espada}'
where origen_id = (select id from public.origenes where slug = 'crusader');
update public.habilidades set etiquetas = '{arma,magica}'
where origen_id = (select id from public.origenes where slug = 'crusader')
and nombre = 'Shield Boomerang';
update public.habilidades set etiquetas = '{elemental,oscuridad,espada}'
where origen_id = (select id from public.origenes where slug = 'dark-crusader');
update public.habilidades set etiquetas = '{elemental,oscuridad,espada}'
where origen_id = (select id from public.origenes where slug = 'fallen-guard');
update public.habilidades set etiquetas = '{elemental,oscuridad,espada,arma,magica}'
where nombre in ('Rapier', 'Impulso Maligno', 'Chase Sword');
update public.habilidades set etiquetas = '{katana,magica,distancia}'
where origen_id in (select id from public.origenes where slug in ('samurai', 'shogun'));
update public.habilidades set etiquetas = '{arco,distancia}'
where origen_id in (select id from public.origenes where slug in ('archer', 'hunter',
'quincy'));
update public.habilidades set etiquetas = '{arco,distancia,mascota}'
where nombre in ('Ataque de Bestia');
update public.habilidades set etiquetas = '{mascota}'
where nombre in ('Impacto de Halcón');
update public.habilidades set etiquetas = '{trampa}'
where nombre in ('Mina', 'Trampa Eléctrica', 'Blaster', 'Claymore');
update public.habilidades set etiquetas = '{}'
where nombre in ('Rain Of Wisdom', 'Spirit Blade');
-- Las que solo salen con un crítico lo dicen en sus datos. Las demás pueden serlo
update public.habilidades set datos = datos || '[["Crítico", "Solo con crítico"]]'
where critico and datos::text not like '%Crítico%';
update public.habilidades set critico = true where formula is not null;
update public.habilidades set critico = false where nombre = 'Quick Sand';
update public.habilidades set datos = '[["Dagas", "3 + 1D3"]]'
where nombre = 'Obsidian Cascade';
-- Lo que suma cada fit en la cuenta de daño
update public.fits f set bonos = d.bonos::jsonb
from (values
('Fuerza energética',
'[{"que": "dano", "cantidad": 50, "unidad": "%", "paso": "fits", '
'"ambito": {"etiquetas": ["elemental", "magica"]}}]'),
('Reacción natural',
'[{"que": "dano", "cantidad": 10, "unidad": "%", "paso": "fits", '
'"ambito": {"etiquetas": ["afin"]}}, {"que": "dano", "cantidad": 30, '
'"unidad": "%", "paso": "fits", "ambito": {"etiquetas": ["no_afin"]}}]'),
('Maestría en espadas',
'[{"que": "dano", "cantidad": "(NIVEL - 90) / 2", "unidad": "%", '
'"paso": "fits", "ambito": {"etiquetas": ["espada"]}}]'),
('Maestría en guadaña y hoz',
'[{"que": "dano", "cantidad": "(NIVEL - 100) / 2", "unidad": "%", '
'"paso": "fits", "ambito": {"etiquetas": ["guadana"]}}]'),
('Katana Mastery',
'[{"que": "dano", "cantidad": 10, "unidad": "%", "paso": "fits", '
'"ambito": {"etiquetas": ["katana"]}}]'),
('Destreza',
'[{"que": "dano", "cantidad": 15, "unidad": "%", "paso": "fits", '
'"ambito": {"etiquetas": ["distancia"]}}]'),
('Destreza avanzada',
'[{"que": "dano", "cantidad": 30, "unidad": "%", "paso": "fits", '
'"ambito": {"etiquetas": ["distancia"]}}]'),
('Maestría de arco y flecha',
'[{"que": "dano", "cantidad": "NIVEL / 2", "unidad": "%", "paso": "clase", '
'"ambito": {"etiquetas": ["arco"]}}]')
) as d (nombre, bonos)
where f.nombre = d.nombre;
