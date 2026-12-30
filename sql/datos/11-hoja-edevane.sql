-- datos 11. La hoja de King Edevane
insert into public.personajes
(slug, nombre, titulo, apodo, nivel, imagen, identidad, stats, recursos, ajustes)
values (
'edevane', 'King Edevane', null,
'Emisario de un nuevo dolor, Failoss', 120, null,
'{"edad": "21", "sexo": "M", "genero": "Fluido", "sexualidad": "Heterosexual", '
'"nacimiento": "28 de diciembre", "signo": "Capricornio", "altura": "1,68 m", '
'"peso": "63 kg", "alineamiento": "True Neutral", "rol": "Atacante", '
'"elementos": "Naturales, Wakfu", '
'"afiliacion": "Albus Nox Luna, Silbatos del Abismo", '
'"rango": "Retador dracónico, Silbato Blanco", "religion": "Gaia, Selatrop", '
'"soundtrack": "Enemy, de Imagine Dragons"}',
'{"STR": {"base": 6, "nivel": 694, "evo": 103, "bonos": 117}, '
'"AGI": {"base": 13, "nivel": 687, "evo": 283, "bonos": 117}, '
'"DEX": {"base": 13, "nivel": 687, "evo": 283, "bonos": 117}, '
'"CNS": {"base": 6, "nivel": 694, "evo": 223, "bonos": 117, "de20": 1700}, '
'"INT": {"base": 14, "nivel": 686, "evo": 383, "bonos": 117}, '
'"LCK": {"base": 15, "nivel": 850, "evo": 150, "bonos": 127}, '
'"CHR": {"base": 16, "nivel": 4930, "evo": 865, "bonos": 356}, '
'"SAB": {"base": 19, "nivel": 810, "evo": 220, "bonos": 328}, '
'"ATK": {"base": 0, "nivel": 0, "evo": 0, "bonos": 0}, "MATK": {"base": 0, '
'"nivel": 0, "evo": 0, "bonos": 0}}',
'{"vida": {"ahora": 272645, "base": 115, "nivel": 10350, "evo": 16800, '
'"extra": 245380}, "sp": {"nombre": "NE", "ahora": 30740, "base": 110, '
'"nivel": 11130, "evo": 16800, "extra": 2700}, "xp": 0}',
'{"ataque": "sigue", "aspd": 15, "movimiento": 18, "critico": 5, '
'"multiplicadorDeDado": 1000, "rotulos": {"avatar": "Elementalista y Avatar"}}'
);
insert into public.personaje_origenes (personaje_id, origen_id, nivel, experiencia)
select p.id, o.id, d.nivel, d.experiencia
from public.personajes p, public.origenes o, (values
('avatar', 111, 0),
('shogun', 70, 0),
('humano', 120, 0),
('hada', 120, 0),
('selatrop', 120, 0),
('ignemikhal', 1, 0),
('sanctuketsu', 1, 0)
) as d (origen, nivel, experiencia)
where p.slug = 'edevane' and o.slug = d.origen;
-- Sus habilidades: las de estos orígenes, en el grupo que toca
insert into public.personaje_habilidades
(personaje_id, habilidad_id, origen_id, grupo, orden)
select p.id, h.id, d2.id, coalesce(d.grupo, h.elemento), h.id
from public.personajes p, public.habilidades h, public.origenes o,
public.origenes d2, (values
('elementalista', 'avatar', null),
('espadachin', 'shogun', 'Espadachín'),
('samurai', 'shogun', 'Samurai'),
('shogun', 'shogun', 'Shogun'),
('hada', 'hada', null),
('ignemikhal', 'ignemikhal', null),
('sanctuketsu', 'sanctuketsu', null)
) as d (origen, destino, grupo)
where p.slug = 'edevane' and h.origen_id = o.id
and o.slug = d.origen and d2.slug = d.destino
-- Del Elementalista: las que añadió él y las que comparte con Katherine
and (o.slug <> 'elementalista' or h.id > (select id from public.habilidades
where nombre = 'Wild Fire Devastation') or h.nombre in (
'Nature Wrath', 'Refresh', 'Ignición', 'Tornado', 'Thundershock',
'Ignition Blast', 'Paseo Celestial', 'Destello', 'Bendición del Viento',
'Fire Canon', 'Aqua Dash', 'Natural Energy', 'Neo Natura Desire', 'Neo Fire',
'Neo Natura Reborn', 'Neonatus Element', 'Fire Road', 'Inferno',
'Wild Fire Devastation'));
insert into public.personaje_fits (personaje_id, fit_id, requisito, efecto)
select p.id, f.id, d.requisito, d.efecto
from public.personajes p, public.fits f, (values
('Stamina', null, null),
('Stamina +', null, null),
('Maratón', null, null),
('Reacción natural', null, null),
('Movimiento rápido', null, null),
('Movimiento rápido +', null, null),
('Movimiento rápido ++', null, null),
('Concentración', null, null),
('Concentración +', null, null),
('Destreza', null, null),
('Resistir', null, null),
('Resistir +', null, null),
('Fuerza energética', null, null),
('Excepcional', null, null),
('Cambio elemental', null, null),
('Reducción de tirada crítica', null, null),
('Prota', null, null),
('Prota avanzado', null, null),
('Intuición', null, null),
('Armonía elemental', null, null),
('Maestría Elemental', null, null),
('Maestría en espadas', null, null),
('Afinidad Elemental', null, null),
('Fuerza Elemental', null, null),
('Flujo Elemental', null, null),
('Entendimiento', null, null),
('Entendimiento del Lector', null, null),
('Haki del Rey', null, null),
('Brazo Derecho (Fuego Primordial)', null, null),
('Brazo Izquierdo (Luz)', null, null),
('Pierna Izquierda (Viento)', null, null),
('Pierna Derecha (Agua)', null, null),
('Natura Light', null, null),
('Natura Fire', null, null),
('Katana Mastery', null, null),
('Avistamiento de Espíritus', null, null)
) as d (fit, requisito, efecto)
where p.slug = 'edevane' and f.nombre = d.fit;
insert into public.personaje_objetos
(personaje_id, objeto_id, nombre, cantidad, puesto, equipado, mejora, bonos, cartas)
select p.id, o.id, d.nombre, d.cantidad, d.puesto, d.equipado, d.mejora,
coalesce(d.bonos::jsonb, o.bonos, '{}'), d.cartas::jsonb
from public.personajes p, (values
('Casco Sanctuketsu', 1, 'Casco', true, 0, null, '[]'),
('Capa Sanctuketsu', 1, 'Capa', true, 0, null, '[]'),
('Hombreras Sanctuketsu', 1, 'Hombreras', true, 0, null, '[]'),
('Coraza Sanctuketsu', 1, 'Pechera', true, 0, null, '[]'),
('Cinturón Sanctuketsu', 1, 'Cinturón', true, 0, null, '[]'),
('Pantalón Sanctuketsu', 1, 'Pantalón', true, 0, null, '[]'),
('Botas Sanctuketsu', 1, 'Botas', true, 0, null, '[]'),
('Albaritia', 1, 'Arma principal', true, 0, null, '[]'),
('Aquarius Amulet', 1, 'Accesorio 1', true, 0, null, '[]'),
('Alas de Hada', 1, 'Accesorio 2', true, 0, null, '[]'),
('Iris Caelumketsu', 1, 'Accesorio 3', true, 0, null, '[]'),
('Anillo Espiritual', 1, 'Accesorio 4', true, 0, null, '[]')
) as d (nombre, cantidad, puesto, equipado, mejora, bonos, cartas)
left join public.objetos o on o.nombre = d.nombre
where p.slug = 'edevane';
