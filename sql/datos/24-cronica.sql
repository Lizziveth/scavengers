-- datos 24. La portada y las cuatro primeras entradas de la Crónica
insert into public.paginas (slug, tipo, nombre, orden, resumen, contenido, niveles)
values ('portada-inicio', 'portada', 'Inicio', 0,
'**Grupo Calamity.** Arriba, Harrison, Darrick y Alende. Abajo, Melanippe, '
'Katherine y Ariel.',
'Hojas de personaje, mecánicas del mundo y la crónica de todo lo que cambia en el '
'rol.',
'["/imagenes/grupo.webp"]');
insert into public.cronica (version, titulo, categoria, fecha, publicada, cambios)
values
('v1.1', 'Entrega de la Azura, pistolas de Rowen', 'Objetos', null,
'2026-10-01 12:00+00', '[]'),
('v1.2', 'Nerfeos al azar', 'Mecánicas', null, '2026-11-01 12:00+00', '[]'),
('v1.3', 'Nerfeo a Liz', null, null, '2026-12-01 12:00+00', '[]'),
('v1.4', 'Añadidas las habilidades del White Knight', 'Mecánicas', '2026-12-13',
'2026-12-13 12:00+00', '[
{"seccion": "White Knight, habilidades", "tipo": "+", "texto": "[FIT] Siervo del '
'Señor: aumenta su daño de forma permanente contra [Sombra, Oscuridad y '
'Espiritual]. Obtiene +2 en tiradas de CHR contra seres Holy, además en '
'acciones de suerte (no aplica en pifias). Se aclara que ahora el tipo de Luz '
'se vuelve [Luz Santa]."},
{"seccion": "White Knight, habilidades", "tipo": "~", "texto": "Lluvia de Cadenas '
'pasa a necesitar de [20] para ser lanzado. (No debe ser natural)."},
{"seccion": "Clases", "tipo": "-", "texto": "Eliminado el Elementalista"}]');
