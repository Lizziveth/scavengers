-- lo edita el GM
create table public.sesiones (
id bigint generated always as identity primary key,
numero int not null unique,
titulo text not null,
fecha date,
resumen text,
contenido text not null default '',
oculta boolean not null default false
);
create table public.mundo (
id bigint generated always as identity primary key,
slug text not null unique,
tipo text not null
check (tipo in ('hito', 'personaje', 'lugar', 'faccion', 'criatura')),
nombre text not null,
cuando text,
contenido text not null default '',
imagen text,
orden int not null default 0,
oculta boolean not null default false
);
create table public.cronica (
id bigint generated always as identity primary key,
version text not null unique,
titulo text not null,
categoria text,
-- [{"tipo":"+","texto":"…","seccion":"White Knight"}]
cambios jsonb not null default '[]',
-- borrador
publicada timestamptz,
oculta boolean not null default false
);
alter table public.sesiones enable row level security;
alter table public.mundo enable row level security;
alter table public.cronica enable row level security;
