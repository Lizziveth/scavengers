-- al entrar por primera vez sele crea un perfil sin permisos
create function privado.nuevo_usuario() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
insert into public.perfiles (id, nombre)
values (
new.id,
coalesce(
new.raw_user_meta_data ->> 'full_name',
new.raw_user_meta_data ->> 'name',
'Sin nombre'
)
);
return new;
end $$;
create trigger al_crear_usuario after insert on auth.users
for each row execute function privado.nuevo_usuario();
