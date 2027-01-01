-- 23. Las notas de las hojas son públicas
update public.personaje_textos set privada = false where tipo = 'nota';
