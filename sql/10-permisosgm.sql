-- permisos
grant usage on schema privado to anon, authenticated;
revoke execute on all functions in schema privado from public;
grant execute on function
privado.es_gm(), privado.es_activo(), privado.puede_editar(bigint)
to anon, authenticated;
grant usage on schema public to anon, authenticated;
grant select on all tables in schema public to anon, authenticated;
grant insert, update, delete on all tables in schema public to authenticated;
revoke insert, delete on public.perfiles from authenticated;
-- pueden ver todo pero solo el gm edita
do $$
declare
t text;
gm text := '((select privado.es_gm()))';
begin
foreach t in array array['origenes', 'habilidades', 'fits', 'objetos', 'paginas',
'sesiones', 'mundo', 'cronica'] loop
execute format('create policy ver on public.%I for select
to anon, authenticated using (not oculta or (select privado.es_gm()))', t);
execute format('create policy crear on public.%I for insert
to authenticated with check %s', t, gm);
execute format('create policy cambiar on public.%I for update
to authenticated using %s with check %s', t, gm, gm);
execute format('create policy borrar on public.%I for delete
to authenticated using %s', t, gm);
end loop;
end $$;
-- todos pueden ver los perfiles pero solo el gm cambia
create policy ver on public.perfiles for select to anon, authenticated using (true);
create policy cambiar on public.perfiles for update to authenticated
using (id = (select auth.uid()) or (select privado.es_gm()))
with check (id = (select auth.uid()) or (select privado.es_gm()));
