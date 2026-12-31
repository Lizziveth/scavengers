-- 13. El almacén de imágenes. Las ve todo el mundo; cada uno sube a su carpeta
insert into storage.buckets
(id, name, public, file_size_limit, allowed_mime_types)
values
('imagenes', 'imagenes', true, 1048576, array['image/webp', 'image/jpeg']);
create policy "imagenes: subir a la carpeta propia" on storage.objects
for insert to authenticated with check (
bucket_id = 'imagenes'
and (select privado.es_activo())
and (storage.foldername(name))[1] = (select auth.uid())::text
);
create policy "imagenes: ver la lista propia" on storage.objects
for select to authenticated using (
bucket_id = 'imagenes'
and ((storage.foldername(name))[1] = (select auth.uid())::text
or (select privado.es_gm()))
);
create policy "imagenes: borrar las propias" on storage.objects
for delete to authenticated using (
bucket_id = 'imagenes'
and ((storage.foldername(name))[1] = (select auth.uid())::text
or (select privado.es_gm()))
);
