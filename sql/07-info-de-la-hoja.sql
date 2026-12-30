-- une cada hoja con sus clases, habilidades y fits
create table public.personaje_origenes (
personaje_id bigint not null references public.personajes (id) on delete cascade,
origen_id bigint not null references public.origenes (id) on delete restrict,
nivel int not null default 1,
experiencia bigint not null default 0,
primary key (personaje_id, origen_id)
);
create index personaje_origenes_origen_idx on public.personaje_origenes (origen_id);
create table public.personaje_habilidades (
id bigint generated always as identity primary key,
personaje_id bigint not null references public.personajes (id) on delete cascade,
habilidad_id bigint references public.habilidades (id) on delete cascade,
origen_id bigint references public.origenes (id) on delete set null,
grupo text,
orden int not null default 0,
-- solo si es propia del personaje, o si cambia algo de la base
nombre text,
tipo text check (tipo in ('dano', 'cura', 'buff', 'debuff', 'utilidad', 'pasiva')),
efecto text,
formula text,
critico boolean,
check (habilidad_id is not null or (nombre is not null and tipo is not null)),
unique (personaje_id, habilidad_id)
);
create index personaje_habilidades_habilidad_idx
on public.personaje_habilidades (habilidad_id);
create index personaje_habilidades_origen_idx
on public.personaje_habilidades (origen_id);
create table public.personaje_fits (
personaje_id bigint not null references public.personajes (id) on delete cascade,
fit_id bigint not null references public.fits (id) on delete restrict,
primary key (personaje_id, fit_id)
);
create index personaje_fits_fit_idx on public.personaje_fits (fit_id);
alter table public.personaje_origenes enable row level security;
alter table public.personaje_habilidades enable row level security;
alter table public.personaje_fits enable row level security;
