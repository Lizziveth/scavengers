-- datos 21. Las reglas, los estados alterados, el glosario y la portada
insert into public.paginas (slug, tipo, nombre, nombre_en, categoria, orden, resumen)
values
('concentrado', 'estado', 'Concentrado', 'Focused', 'buff', 0, 'El usuario aumenta '
'sus daños específicos. Es decir, aumenta el daño que puede realizar dependiendo '
'de la habilidad lanzada.'),
('debil', 'estado', 'Débil', 'Weak', 'debuff', 0, 'Se reduce el HP total del '
'usuario o actual en un 10 %, según lo especifique la habilidad.'),
('enfermo', 'estado', 'Enfermo', 'Sick', 'debuff', 0, 'El objetivo recibe una '
'reducción del 10 % en una de sus estadísticas. O obtiene una enfermedad que '
'tendrá un efecto en combate.'),
('enraizado', 'estado', 'Enraizado', 'Root', 'debuff', 0, 'Similar a anclado, pero '
'esta vez existen raíces que impiden tu desplazamiento mediante el terreno mismo.'),
('intimidacion', 'estado', 'Intimidación', 'Intimidate', 'debuff', 0, 'Reduce la '
'defensa y ataque del objetivo (en su dado) contra un personaje o ser que haya '
'aplicado el estado.'),
('veneno', 'estado', 'Veneno', 'Poison', 'turno', 0, 'El afectado está envenenado, '
'perdiendo [INT] cada turno. Este estado cuenta con niveles.'),
('evolution-mission', 'termino', 'Evolution Mission', null, null, 0, 'Misión que '
'hay que superar para evolucionar en el nivel 100.'),
('fit', 'termino', 'Fit', null, null, 0, 'Mejora permanente. Puede ser de clase o '
'raza, de estadística o natural.'),
('godlike', 'termino', 'Godlike', null, null, 0, 'La última evolución de una clase. '
'Une todas sus ramas.'),
('mision-ultimate', 'termino', 'Misión Ultimate', null, null, 0, 'Misión que se '
'pide para evolucionar en el nivel 150.'),
('peso', 'termino', 'Peso', null, null, 0, 'Los puntos que cuesta un fit. Es el '
'número del rombo.'),
('renacido', 'termino', 'Renacido', null, null, 0, 'Personaje que ha renacido. Es '
'requisito para evolucionar en el nivel 100.'),
('second-job', 'termino', 'Second Job', null, null, 0, 'La primera evolución de una '
'clase base. Hunter es el Second Job de Archer.'),
('sp', 'termino', 'SP', null, null, 0, 'Los puntos que gastan las habilidades.');
-- Los niveles de cada estado: qué hace y cuánto
update public.paginas p set niveles = d.niveles::jsonb
from (values
('veneno', '[
{"texto": "Pierde INT por turno", "valor": "×1"},
{"texto": "Pierde el doble de INT por turno", "valor": "×2"},
{"texto": "Pierde el triple de INT por turno", "valor": "×3"},
{"texto": "Pierde el triple de INT por turno y recibe [[Enfermo]]", "valor": "×3"},
{"texto": "Pierde INT por turno y recibe [[Enfermo]]. Nubla la visión del afectado",
"valor": "×4"},
{"texto": "Los efectos del nivel V. Ignora regeneraciones", "valor": "×5"},
{"texto": "Los efectos del nivel V. Impide curaciones, salvo con habilidades '
'específicas o con un antídoto",
"valor": "×4"},
{"texto": "El daño aumenta", "valor": "×6"},
{"texto": "El daño se convierte en porcentual, por turno", "valor": "3 %"},
{"texto": "El daño porcentual aumenta cada ronda", "valor": "+2 %"}]'),
('debil', '[{}, {}, {}, {}, {}]'),
('enfermo', '[{}, {}, {}, {}, {}]')
) as d (slug, niveles)
where p.slug = d.slug;
-- Las reglas. En el contenido, una línea vacía separa los párrafos
insert into public.paginas (slug, tipo, nombre, orden, contenido, niveles)
values
('estadisticas', 'regla', 'Estadísticas', 1,
'Cada personaje tiene ocho: STR, AGI, DEX, CNS, INT, LCK, CHR y SAB. El total es '
'la suma de cuatro cosas: base, nivel, bonos y equipo.
En LCK, CHR y SAB cada punto de nivel vale 0,1. Hacen falta 10 puntos para subir 1.',
'[{"nombre": "Base", "valor": "19"}, {"nombre": "Nivel", "valor": "355"},
{"nombre": "Bonos", "valor": "180"}, {"nombre": "Equipo", "valor": "100"},
{"nombre": "DEX", "valor": "654"}]'),
('fits', 'regla', 'Fits', 2,
'Un [[fit]] es una mejora permanente. Los de estadística se consiguen con 100 '
'puntos de nivel en esa estadística o con un [[20 natural]], y tienen un '
'peso.', '[]'),
('evolucion-de-clase', 'regla', 'Evolución de clase', 3, '', '[
{"nombre": "30", "texto": "Primera evolución, el Second Job"},
{"nombre": "60", "texto": "Segunda evolución"},
{"nombre": "100", "texto": "Hay que ser Renacido y superar la Evolution Mission",
"pide": ["Renacido", "Evolution Mission"]},
{"nombre": "150", "texto": "Misión Ultimate", "pide": ["Misión Ultimate"]},
{"nombre": "Godlike", "texto": "La última evolución, donde se juntan las ramas"}]'),
('vida-y-sp', 'regla', 'Vida y SP', 4,
'Cada clase suma una cantidad fija de HP y SP por nivel. Un Mago, por ejemplo, '
'gana 10 HP y 15 SP. Cada evolución cambia esa cantidad y da bonos '
'propios.', '[]');
-- La portada de Mecánicas: qué dice y qué enseña cada casilla
insert into public.paginas (slug, tipo, nombre, orden, resumen, contenido, niveles)
values
('portada-reglas', 'portada', 'Reglas', 1,
'Estadísticas, Fits, evolución de clase, Vida y SP', '', '["estadisticas"]'),
('portada-clases', 'portada', 'Clases', 2,
'Mago, Archer, Espadachín, Acólito, Thief',
'Once básicas, que evolucionan en los niveles 30, 60, 100 y 150, y ocho creadas '
'por jugadores.',
'["/imagenes/arco.webp"]'),
('portada-razas', 'portada', 'Razas', 3, 'Quincy, Elfo', '',
'["/imagenes/mara.webp"]'),
('portada-estados', 'portada', 'Estados alterados', 4,
'Veneno, Enfermo, Enraizado, Débil, Intimidación', '', '[]'),
('portada-habilidades', 'portada', 'Habilidades', 5,
'De cada clase y raza, con su tipo y su fórmula', '',
'["Tiro certero", "Paso de luz", "Sandman", "Beast Bane"]'),
('portada-fits', 'portada', 'Fits', 6, 'Mono, Excepcional, Cooperación',
'Mejoras permanentes. Cada una pesa puntos: es el número del rombo.', '["2"]'),
('portada-objetos', 'portada', 'Objetos', 7, 'Vespera, el Telar de la Voz Olvidada',
'', '["/imagenes/vespera.webp"]'),
('portada-glosario', 'portada', 'Glosario', 8, 'De la A a la Z', '',
'["Evolution Mission", "Godlike", "Renacido", "Second Job"]');
-- Tres fits que solo estaban en el diseño
insert into public.fits (nombre, tipo, stat, efecto)
values
('Piel dura', 'estadistica', 'CNS',
'Aumenta en un 5 % la reducción del daño físico recibido.'),
('Idiomas', 'estadistica', 'INT', 'Te permite entender un idioma.'),
('Reconocimiento del terreno', 'estadistica', 'SAB',
'Puedes recordar escenarios y lugares en los que ya has estado.')
on conflict (nombre) do nothing;
-- El peso solo se sabe de cinco. Los demás salen como [n] hasta que alguien lo ponga
update public.fits set peso = case nombre
when 'Mono' then 2 when 'Destreza avanzada' then 2 when 'Excepcional' then 1
when 'Reducción de tirada crítica' then 1 when 'Cooperación' then 1 end;
-- Las imágenes que ya hay. Dos se salen de su hueco
update public.objetos o set imagen = d.imagen, sobresale = d.sobresale,
subtitulo = d.subtitulo
from (values
('vespera', '/imagenes/vespera.webp', false, 'El Telar de la Voz Olvidada'),
('letargo-del-bosque', '/imagenes/arco.webp', true, null),
('broche-marchito', '/imagenes/broche.webp', true, null)
) as d (slug, imagen, sobresale, subtitulo)
where o.slug = d.slug;
-- El orden de los primeros. Los demás van detrás, según se crearon
update public.objetos set orden = array_position(array['letargo-del-bosque', 'vespera',
'casco-del-guardian-floral', 'capa-del-guardian-floral',
'cinturon-del-guardian-floral', 'broche-marchito'], slug)
where slug in ('letargo-del-bosque', 'vespera', 'casco-del-guardian-floral',
'capa-del-guardian-floral', 'cinturon-del-guardian-floral', 'broche-marchito');
