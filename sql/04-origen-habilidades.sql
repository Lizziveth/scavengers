-- Clases y razas con sus habilidades
create table public.origenes (
id bigint generated always as identity primary key,
slug text not null unique,
tipo text not null check (tipo in ('clase', 'raza', 'poder')),
nombre text not null,
nombre_en text,
-- para expansivas
expandida boolean not null default false,
padre_id bigint references public.origenes (id) on delete set null,
-- nivel minimo
nivel int not null default 0,
descripcion text,
imagen text,
-- ficha bse (movimiento, vision, alineamiento)
ficha jsonb not null default '{}',
oculta boolean not null default false
);
create index origenes_padre_idx on public.origenes (padre_id);
create table public.habilidades (
id bigint generated always as identity primary key,
origen_id bigint not null references public.origenes (id) on delete cascade,
nombre text not null,
nombre_en text,
tipo text not null
check (tipo in ('dano', 'cura', 'buff', 'debuff', 'utilidad', 'pasiva')),
elemento text,
efecto text not null default '',
coste text,
-- por ejemplo, str + dado * dagas
formula text,
formula_estado text not null default 'pendiente'
check (formula_estado in ('lista', 'pendiente', 'no_lleva')),
critico boolean not null default false,
oculta boolean not null default false,
check ((formula_estado = 'lista') = (formula is not null)),
unique (origen_id, nombre)
);
create index habilidades_pendientes_idx on public.habilidades (origen_id)
where formula_estado = 'pendiente';
alter table public.origenes enable row level security;
alter table public.habilidades enable row level security;
