-- 28. Elementalista: Vida y SP por nivel, su fit base, los fits de tierra, fuego y rayo,
-- y sus habilidades: seis para todos y las de esos tres elementos.
-- Necesita el 27. Se puede ejecutar más de una vez
update public.origenes
set ficha = ficha || '{"porNivel": {"HP": 13, "SP": 13}}'
where slug = 'elementalista';

-- Quien ya jugaba con las extremidades de tierra y fuego conserva su texto
update public.personaje_fits pf set efecto = f.efecto
from public.fits f, public.personajes p
where f.id = pf.fit_id and p.id = pf.personaje_id and p.nivel > 1
and pf.efecto is null and f.nombre in ('Extremidad tierra', 'Extremidad fuego');

update public.fits set nombre = 'Extremidad de ' || substr(nombre, 12)
where nombre in ('Extremidad fuego', 'Extremidad tierra', 'Extremidad agua',
'Extremidad viento', 'Extremidad luz', 'Extremidad gravedad', 'Extremidad tiempo');

insert into public.fits (nombre, tipo, origen_id, elemento, efecto, bonos)
select v.nombre, 'clase', o.id, v.elemento, v.efecto, v.bonos::jsonb
from public.origenes o, (values
('Natura Force', null,
'Gastas el 25% de energía natural en caso de no contar con el elemento necesario para tus skills.',
'[]'),
('Extremidad de tierra', 'Tierra',
'Aumenta la resistencia al daño físico en 0,1% por nivel del usuario.',
'[{"de": "fisica", "que": "reduccion", "unidad": "%", "cantidad": "NIVEL / 10"}]'),
('Extremidad de fuego', 'Fuego', 'Quemas todo lo que toques.', '[]'),
('Extremidad de rayo', 'Electricidad',
'Tu brazo tiene la probabilidad de paralizar lo que toque.', '[]')
) as v (nombre, elemento, efecto, bonos)
where o.slug = 'elementalista'
on conflict (nombre) do update set elemento = excluded.elemento,
efecto = excluded.efecto, bonos = excluded.bonos, a_mano = false, oculta = false;

-- "Básicas": las de todos los elementalistas. Las demás, las de quien tiene el elemento
insert into public.habilidades (origen_id, nombre, tipo, elemento, efecto, formula,
formula_estado, critico, datos, etiquetas, efectos)
select o.id, v.nombre, v.tipo, v.elemento, v.efecto, v.formula,
case when v.formula is not null then 'lista'
when v.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end,
v.tipo in ('dano', 'cura'), v.datos::jsonb, v.etiquetas::text[], v.efectos::jsonb
from public.origenes o, (values
('Rock Blast', 'dano', 'Básicas',
'Lanzas grandes peñascos de roca a un enemigo. Daño: tu STR total.',
'STR', '[]', '{elemental,natura,natural,tierra}', '[]'),
('Ignición', 'dano', 'Básicas',
'Quemas a un objetivo tocándolo, creando quemaduras que causan daño por turno.',
'INT', '[]', '{elemental,natura,natural,fuego}', '[]'),
('Rock Armor', 'buff', 'Básicas',
'Armadura de roca que aumenta mucho tu defensa física, pero reduce tu velocidad en un 50%.',
null, '[]', '{elemental,natura,natural,tierra}', '[]'),
('Tornado', 'debuff', 'Básicas',
'Creas un tornado que aturde y levanta a los enemigos. Aturde 1 turno.',
null, '[]', '{elemental,natura,natural,distancia,viento}', '[]'),
('Thundershock', 'dano', 'Básicas',
'Lanzas un rayo que puede causar parálisis a un enemigo. Daño: tu DEX total.',
'DEX', '[]', '{elemental,natura,natural,distancia,rayo}', '[]'),
('Refresh', 'cura', 'Básicas',
'Usas agua para curar un poco de HP a un aliado o a ti mismo, además de eliminar algunas debilitaciones. Cura la mitad de tu estadística más alta. No sirve si estás en puntos negativos.',
'MAYOR / 2', '[]', '{elemental,natura,natural,agua}', '[]'),
('Magnitud', 'debuff', 'Tierra',
'Concentras tu maná en tu brazo para dar un golpe en el suelo que derriba a los objetivos alrededor de ti.',
null, '[]', '{elemental,natura,natural,tierra}', '[]'),
('El muro', 'utilidad', 'Tierra',
'Puedes levantar un muro de tierra para defenderte.',
null, '[]', '{elemental,natura,natural,tierra}', '[]'),
('Filo de Gaia', 'dano', 'Tierra',
'Conjuras muchos picos de tierra que salen dirigidos a un objetivo. Gastas el 50% de tu Energía Natural y pierdes tu extremidad de tierra durante 1 ronda, lo que te quita un 10% de HP. Causa daño igual a la Energía Natural gastada, más tu fuerza, más 1d6 por cada 100 de STR y 50 de CNS. Si impacta, tiene un 30% de probabilidad de aturdir.',
'NE / 2 + STR + dados',
'[["Crítico", "20+"], ["Gasta", "50% de Energía Natural y 10% de HP"]]',
'{elemental,natura,natural,tierra}', '[]'),
('Ignition Blast', 'dano', 'Fuego',
'Lanzas una potente esfera de fuego que causa quemaduras difíciles de curar (curar quemaduras, 15+). No consume SP. Quemaduras: 1/3 de INT por 1d6 turnos. Si el objetivo está al 20% de HP o menos, la quemadura hace el daño total de tu INT.',
'(INT + DEX + 1D20) / 2', '[]', '{elemental,natura,natural,distancia,fuego}', '[]'),
('Thunderpunch', 'dano', 'Electricidad',
'Cargas energía eléctrica en tu brazo para pegarle al rival. Puede paralizar.',
null, '[]', '{elemental,natura,natural,rayo}', '[]'),
('Electro', 'dano', 'Electricidad',
'Lanzas una descarga de energía eléctrica que puede causar parálisis.',
null, '[]', '{elemental,natura,natural,distancia,rayo}', '[]'),
('Spark', 'debuff', 'Electricidad',
'Lanzas un chispazo que cancela canalizaciones o casteos.',
null, '[]', '{elemental,natura,natural,distancia,rayo}', '[]'),
('Corriente', 'pasiva', 'Electricidad',
'Permite que tus skills activas de electricidad tengan probabilidad de pasarse a un enemigo cercano.',
null, '[]', '{elemental,natura,natural,rayo}', '[]'),
('Carga de voltios', 'buff', 'Electricidad',
'(Ajustada) Se puede lanzar como media acción: hasta 3 veces con 15+, o 5 veces con 20. Otorga a tu siguiente skill un bono de daño del 15% por cada carga, con un máximo de 10. Además, si la usas durante Armadura eléctrica, restablece la armadura de vida falsa que otorga.',
null, '[]', '{elemental,natura,natural,rayo}',
'[{"que": "dano", "unidad": "%", "cantidad": 15, "cuando": "carga"}]')
) as v (nombre, tipo, elemento, efecto, formula, datos, etiquetas, efectos)
where o.slug = 'elementalista'
on conflict (origen_id, nombre) do update set tipo = excluded.tipo,
elemento = excluded.elemento, efecto = excluded.efecto, formula = excluded.formula,
formula_estado = excluded.formula_estado, critico = excluded.critico,
datos = excluded.datos, etiquetas = excluded.etiquetas, efectos = excluded.efectos,
oculta = false;
notify pgrst, 'reload schema';

select h.elemento, string_agg(h.nombre, ', ' order by h.id) as habilidades
from public.habilidades h join public.origenes o on o.id = h.origen_id
where o.slug = 'elementalista' and not h.oculta group by h.elemento order by 1;
