-- 21. Al ocultar una clase se esconden también sus habilidades y sus fits. Lo que ya
-- está en una hoja que se ve no se puede esconder: esa hoja lo está enseñando
drop policy ver on public.origenes;
create policy ver on public.origenes for select to anon, authenticated
using (not oculta or (select privado.es_gm())
or id in (select origen_id from public.personaje_origenes));
drop policy ver on public.habilidades;
create policy ver on public.habilidades for select to anon, authenticated
using ((not oculta and origen_id in (select id from public.origenes))
or (select privado.es_gm())
or id in (select habilidad_id from public.personaje_habilidades));
drop policy ver on public.fits;
create policy ver on public.fits for select to anon, authenticated
using ((not oculta
and (origen_id is null or origen_id in (select id from public.origenes)))
or (select privado.es_gm())
or id in (select fit_id from public.personaje_fits));
