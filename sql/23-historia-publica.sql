-- 23. La historia de cada personaje la puede leer todo el mundo
update public.personaje_textos set privada = false where tipo = 'capitulo';
