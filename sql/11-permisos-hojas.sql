-- cada quien dita su propia hoja
create policy ver on public.personajes for select to anon, authenticated
using (not oculta or dueno = (select auth.uid()) or (select privado.es_gm()));
do $$
declare
t text;
mia text := '((dueno = (select auth.uid()) and (select privado.es_activo()))
or (select privado.es_gm()))';
puede text := '(privado.puede_editar(personaje_id))';
extra text;
begin
execute format('create policy crear on public.personajes for insert
to authenticated with check %s', mia);
execute format('create policy cambiar on public.personajes for update
to authenticated using %s with check %s', mia, mia);
execute format('create policy borrar on public.personajes for delete
to authenticated using %s', mia);
foreach t in array array['personaje_origenes', 'personaje_habilidades',
'personaje_objetos', 'personaje_fits', 'modificadores', 'personaje_textos'] loop
-- las notas son privadas
extra := case when t = 'personaje_textos'
then ' and (not privada or privado.puede_editar(personaje_id))' else '' end;
execute format('create policy ver on public.%I for select to anon, authenticated
using (personaje_id in (select id from public.personajes)%s)', t, extra);
execute format('create policy crear on public.%I for insert
to authenticated with check %s', t, puede);
execute format('create policy cambiar on public.%I for update
to authenticated using %s with check %s', t, puede, puede);
execute format('create policy borrar on public.%I for delete
to authenticated using %s', t, puede);
end loop;
end $$;
