-- datos 23. La línea de tiempo, el mundo y la primera sesión
insert into public.paginas (slug, tipo, nombre, orden, contenido, niveles)
values
('portada-historia', 'portada', 'El mundo de Scavengers', 20,
'[Dos o tres frases que cuenten cómo es el mundo y en qué momento está la '
'historia.]', '[]'),
('portada-sesiones', 'portada', 'Sesiones', 21,
'Lo que ha pasado en cada partida del grupo Calamity.',
'["/imagenes/grupo.webp"]');
insert into public.mundo (slug, tipo, nombre, orden)
values
('hito-1', 'hito', '[hecho que empieza la historia]', 1),
('hito-2', 'hito', '[hecho]', 2),
('hito-3', 'hito', 'Asalto a la aldea de Mara', 3),
('hito-4', 'hito', '[hecho]', 4);
insert into public.mundo (slug, tipo, nombre, orden, resumen, contenido)
values
('bonta', 'lugar', 'Bonta', 1, 'Su gobernador es aliado del grupo.', ''),
('ariel', 'personaje', 'Ariel', 2, 'Mi bebé', ''),
('rey-quincy', 'personaje', 'Rey Quincy', 3, 'Quien le da el poder a los '
'quincy.', ''),
('aldea-de-cazadores', 'lugar', 'Aldea de cazadores', 4, 'Donde empezó Mara.', ''),
('fab-huritu', 'criatura', 'Fab’Huritu', 5,
'Demonios de otra dimensión. Su jerarquía depende de cuántos elementos tengan.',
'Se dividen por rangos y dominios. Su jerarquía depende de cuántos elementos '
'tengan: infernal, fuego, destrucción…
Los rangos son inferiores, menores, esclavos, mayores, jefes y dioses.'),
('albus-nox-luna', 'faccion', 'Albus Nox Luna', 6,
'El gremio de Katherine y Edevane. Lo lideran Albus, Nox y Luna.', '');
update public.mundo set imagen = 'retrato-ariel', escena = '/imagenes/grupo.webp',
encuadre = '98.4% 77.3% 2.28',
subtitulo = 'Personaje no jugador, aliada del grupo Calamity',
ficha = '[["Relación", "Aliada"], ["Raza", ""], ["Clase", ""], ["Lugar", ""],
["Grupo", "Calamity"]]'
where slug = 'ariel';
insert into public.sesiones (numero, titulo, participan, cambios, contenido)
values (1, '[Título de la sesión]',
array(select id from public.personajes
where slug in ('harrison', 'darrick', 'alende', 'melanippe', 'katherine')
order by array_position(array['harrison', 'darrick', 'alende', 'melanippe',
'katherine'], slug)),
'[["[Liz]", "perdió las tetas"], ["[Ariel]", "[Murió]"]]',
'ROWEN DEJÓ ATRÁS A TULIO Y A MEL POR DOS ESPADAS XDDDDDDDDDDDDDDDDDDDDDDDDDD
Alende demostró sus fetiches y su relación con blozo
[Final de la sesión y lo que queda pendiente.]');
