-- fits, objetos y páginas de la wiki
create table public.fits (
id bigint generated always as identity primary key,
nombre text not null unique,
tipo text not null check (tipo in ('estadistica', 'clase', 'raza', 'natural')),
origen_id bigint references public.origenes (id) on delete cascade,
stat text,
peso int not null default 1,
requisito text,
efecto text not null default '',
-- los datos se ven asi [{"que":"dano","cantidad":10,"unidad":"%","paso":"fits"}]
bonos jsonb not null default '[]',
oculta boolean not null default false
);
create index fits_origen_idx on public.fits (origen_id);
create table public.objetos (
id bigint generated always as identity primary key,
slug text not null unique,
nombre text not null,
-- Casco, capa, arma… Vacío si no se equipa
puesto text,
conjunto text,
ranuras int not null default 0,
efecto text,
historia text,
imagen text,
-- {"STR":460,"INT":460}
bonos jsonb not null default '{}',
oculta boolean not null default false
);
create table public.paginas (
id bigint generated always as identity primary key,
slug text not null unique,
tipo text not null check (tipo in ('regla', 'estado', 'termino')),
nombre text not null,
nombre_en text,
resumen text,
contenido text not null default '',
niveles jsonb not null default '[]',
oculta boolean not null default false
);
alter table public.fits enable row level security;
alter table public.objetos enable row level security;
alter table public.paginas enable row level security;
