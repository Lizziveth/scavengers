-- 18. La experiencia en Mecánicas: una regla con su tabla y el término del glosario.
-- Se puede ejecutar más de una vez
insert into public.paginas (slug, tipo, nombre, orden, resumen, contenido)
values
('experiencia', 'regla', 'Experiencia', 5, null,
'Para pasar del nivel 1 al 2 hacen falta 100 de experiencia, y cada nivel pide más que el anterior. Lo que sobra al subir cuenta para el siguiente.

«Para el siguiente» es lo que cuesta subir desde ese nivel. «Total» es todo lo que se ha ganado desde el principio al conseguirlo.'),
('xp', 'termino', 'XP', 0,
'La [[experiencia]] que gana un personaje. Con la suficiente sube de nivel.', '')
on conflict (slug) do nothing;

update public.paginas
set resumen = 'Estadísticas, Fits, evolución de clase, Vida y SP, experiencia'
where slug = 'portada-reglas'
and resumen = 'Estadísticas, Fits, evolución de clase, Vida y SP';

select tipo, nombre from public.paginas where slug in ('experiencia', 'xp') order by tipo;
