-- pregunta los permisos
create function privado.es_gm() returns boolean
language sql stable security definer set search_path = '' as $$
select exists (
select 1 from public.perfiles
where id = (select auth.uid()) and rol = 'gm' and activo
);
$$;
create function privado.es_activo() returns boolean
language sql stable security definer set search_path = '' as $$
select exists (
select 1 from public.perfiles where id = (select auth.uid()) and activo
);
$$;
-- rol y permiso solo los cambia un GM
create function privado.proteger_perfil() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
if (select auth.uid()) is not null and not privado.es_gm()
and (new.rol, new.activo) is distinct from (old.rol, old.activo) then
raise exception 'Solo el GM puede cambiar permisos';
end if;
return new;
end $$;
create trigger proteger_perfil before update on public.perfiles
for each row execute function privado.proteger_perfil();
