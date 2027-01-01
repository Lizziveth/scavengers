-- 23. El peso de los fits de estadística y de cuál son evolución, según las hojas.
-- Peso 1, 100 puntos. Peso 2, 300. Peso 3, 600. Se puede ejecutar más de una vez:
-- no cambia los que ya tengan peso o evolución
update public.fits f set peso = coalesce(f.peso, d.peso),
requisito = coalesce(f.requisito, 'Evolución de ' || d.de)
from (values
('Movimiento rápido', 1, null), ('Movimiento rápido +', 2, 'Movimiento rápido'),
('Movimiento rápido ++', 3, 'Movimiento rápido +'), ('Manos rápidas', 1, null),
('Concentración', 1, null), ('Concentración +', 2, 'Concentración'),
('Meditación', 3, 'Concentración +'), ('Destreza', 1, null),
('Destreza avanzada', 2, 'Destreza'), ('Resistir', 1, null),
('Resistir +', 2, 'Resistir'), ('Piel tosca', 1, null), ('Armadura ósea', 3, null),
('Stamina', 1, null), ('Stamina +', 2, 'Stamina'), ('Fisicoculturismo', 3, null),
('Reacción natural', 1, null), ('Cambio elemental', 1, null),
('Fuerza energética', 3, null), ('Prota', 1, null), ('Prota avanzado', 2, 'Prota'),
('Carismático', 1, null), ('Reliquias familiares', 1, null),
('Destino familiar', 2, null)
) as d (nombre, peso, de)
where f.tipo = 'estadistica' and f.nombre = d.nombre;

-- Mecánicas, Reglas
update public.paginas set contenido = contenido || E'\n\n' ||
'En los de estadística cuentan solo los puntos de la columna Nivel de esa estadística, y un punto más si la base fue un 20. Uno de peso 1 cuesta 100 puntos. Una evolución pide también lo anterior: la de peso 2 cuesta 300 (100 + 200) y la de peso 3, 600 (100 + 200 + 300).'
where slug = 'fits' and tipo = 'regla' and contenido not like '%cuesta 300 (100 + 200)%';
update public.paginas set contenido = replace(contenido,
'En las demás, con 700 puntos puestos, subir 1 cuesta 20 puntos.',
'En las demás, cuando la columna Nivel llega a 700, subir 1 cuesta 20 puntos. Los bonos y el equipo no cuentan para llegar a 700.')
where slug = 'estadisticas';

-- En la Crónica no salen uno a uno
delete from public.cambios where tabla = 'fits' and cuando = now();

-- Los que siguen sin peso: hasta que lo tengan, no se pueden escoger
select stat, nombre, efecto from public.fits
where tipo = 'estadistica' and peso is null order by stat, nombre;
