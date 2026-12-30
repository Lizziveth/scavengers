-- 01. quien es cada uno y que puede hacer
create schema if not exists privado;
create table public.perfiles (
id uuid primary key references auth.users (id) on delete cascade,
nombre text not null default 'Sin nombre',
rol text not null default 'jugador' check (rol in ('jugador', 'gm')),
-- el gm lo pone en true para dejar editar
activo boolean not null default false,
tema text not null default 'morado'
check (tema in ('morado', 'verde', 'rojo', 'azul', 'ambar', 'negro')),
creado timestamptz not null default now()
);
-- nadie la lee hasta que los permisos digan quién puede
alter table public.perfiles enable row level security;
