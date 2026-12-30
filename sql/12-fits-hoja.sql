-- Cada hoja puede decir cómo consiguió un fit y explicarlo con sus palabras
alter table public.personaje_fits
add column requisito text,
add column efecto text;
