-- 25. Los tipos de ataque y de daño que añade el GM, además de los que ya hay
create table public.tipos (
id bigint generated always as identity primary key,
-- ataque: Con palillos. dano: Hielo
clase text not null check (clase in ('ataque', 'dano')),
clave text not null unique,
nombre text not null
);
alter table public.tipos enable row level security;
grant select on public.tipos to anon, authenticated;
grant insert, update, delete on public.tipos to authenticated;
create policy ver on public.tipos for select to anon, authenticated using (true);
create policy del_gm on public.tipos for all to authenticated
using ((select privado.es_gm())) with check ((select privado.es_gm()));
