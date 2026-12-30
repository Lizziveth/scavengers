-- datos 10. La hoja de Mara Vogel
insert into public.personajes
(slug, nombre, titulo, apodo, nivel, imagen, identidad, stats, recursos, ajustes)
values (
'mara', 'Mara Vogel', 'Heroína',
'La última quincy de su familia', 49, 'retrato-mara',
'{"edad": "27", "sexo": "F", "genero": "Femenino", "signo": "Tauro", '
'"nacimiento": "8 de mayo", "altura": "1,74 m", "peso": "67 kg", '
'"alineamiento": "True Neutral", "religion": "Rey Quincy", '
'"soundtrack": "The Rumble of Scientific Triumph"}',
'{"STR": {"base": 11, "nivel": 60, "evo": 0, "bonos": 50}, "AGI": {"base": 16, '
'"nivel": 200, "evo": 0, "bonos": 100}, "DEX": {"base": 19, "nivel": 355, '
'"evo": 0, "bonos": 180}, "CNS": {"base": 17, "nivel": 45, "evo": 0, '
'"bonos": 0}, "INT": {"base": 13, "nivel": 100, "evo": 0, "bonos": 50}, '
'"LCK": {"base": 20, "nivel": 200, "evo": 0, "bonos": 30}, "CHR": {"base": 17, '
'"nivel": 0, "evo": 0, "bonos": 0}, "SAB": {"base": 17, "nivel": 0, "evo": 0, '
'"bonos": 0}, "ATK": {"base": 0, "nivel": 0, "evo": 0, "bonos": 0}, '
'"MATK": {"base": 0, "nivel": 0, "evo": 0, "bonos": 0}}',
'{"vida": {"ahora": 5239, "base": 112, "nivel": 5098, "evo": 1500, '
'"extra": 450}, "sp": {"nombre": "SP", "ahora": 2140, "base": 113, '
'"nivel": 2087, "evo": 900, "extra": 213}, "xp": 5700}',
'{"ataque": "sigue", "aspd": 1, "movimiento": 7, "critico": 5, '
'"multiplicadorDeDado": 1, "pesoMax": 19.43, "dinero": 0}'
);
insert into public.personaje_origenes (personaje_id, origen_id, nivel, experiencia)
select p.id, o.id, d.nivel, d.experiencia
from public.personajes p, public.origenes o, (values
('archer', 49, 0),
('hunter', 49, 0),
('quincy', 49, 0)
) as d (origen, nivel, experiencia)
where p.slug = 'mara' and o.slug = d.origen;
-- Sus habilidades: las de estos orígenes, en el grupo que toca
insert into public.personaje_habilidades
(personaje_id, habilidad_id, origen_id, grupo, orden)
select p.id, h.id, d2.id, coalesce(d.grupo, h.elemento), h.id
from public.personajes p, public.habilidades h, public.origenes o,
public.origenes d2, (values
('archer', 'archer', null),
('hunter', 'hunter', null),
('quincy', 'quincy', null)
) as d (origen, destino, grupo)
where p.slug = 'mara' and h.origen_id = o.id
and o.slug = d.origen and d2.slug = d.destino;
insert into public.personaje_fits (personaje_id, fit_id, requisito, efecto)
select p.id, f.id, d.requisito, d.efecto
from public.personajes p, public.fits f, (values
('Mono', null, null),
('Destreza avanzada', null, null),
('Excepcional', null, null),
('Reducción de tirada crítica', null, null),
('Maestría de arco y flecha', null,
'Otorga la maestría en el uso y conocimiento del arco y la flecha. +0,5 % por '
'nivel, ahora +24,5 %.'),
('Maestría en trampas', null, null),
('Quincy maestra', null, null),
('Cooperación', null, null)
) as d (fit, requisito, efecto)
where p.slug = 'mara' and f.nombre = d.fit;
insert into public.personaje_objetos
(personaje_id, objeto_id, nombre, cantidad, puesto, equipado, mejora, bonos, cartas)
select p.id, o.id, d.nombre, d.cantidad, d.puesto, d.equipado, d.mejora,
coalesce(d.bonos::jsonb, o.bonos, '{}'), d.cartas::jsonb
from public.personajes p, (values
('Casco del guardián floral', 1, 'Casco', true, 0, null, '[]'),
('Capa del guardián floral', 1, 'Capa', true, 0, null, '[]'),
('Cinturón del guardián floral', 1, 'Cinturón', true, 0, null, '[]'),
('Vespera', 1, 'Guantes', true, 0, null, '[]'),
('Letargo del Bosque', 1, 'Arma principal', true, 0, null,
'[null, null]'),
('Broche Marchito', 1, 'Accesorio 1', true, 0, null, '[]'),
('Semillas de cerezo letargo', 5, null, false, 0, null, '[]'),
('Madera de cerezo', 7, null, false, 0, null, '[]'),
('Savia de cerezo letargo', 2, null, false, 0, null, '[]')
) as d (nombre, cantidad, puesto, equipado, mejora, bonos, cartas)
left join public.objetos o on o.nombre = d.nombre
where p.slug = 'mara';
