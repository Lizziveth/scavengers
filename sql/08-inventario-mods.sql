-- lo propio de cada hoja
create table public.personaje_objetos (
id bigint generated always as identity primary key,
personaje_id bigint not null references public.personajes (id) on delete cascade,
objeto_id bigint references public.objetos (id) on delete set null,
nombre text not null,
cantidad int not null default 1 check (cantidad >= 0),
puesto text,
equipado boolean not null default false,
-- por si un objeto está mejorado (+1 +2 +3etc)
mejora int not null default 0,
bonos jsonb not null default '{}',
cartas jsonb not null default '[]'
);
create index personaje_objetos_personaje_idx
on public.personaje_objetos (personaje_id);
create index personaje_objetos_objeto_idx on public.personaje_objetos (objeto_id);
create unique index un_objeto_por_puesto
on public.personaje_objetos (personaje_id, puesto) where equipado;
create table public.modificadores (
id bigint generated always as identity primary key,
personaje_id bigint not null references public.personajes (id) on delete cascade,
nombre text not null,
detalle text,
-- Equipo, Xelor y Aguja, Propios…
origen text not null default 'Propios',
-- alkgo para los estilos
propio boolean not null default false,
control text not null default 'interruptor'
check (control in ('interruptor', 'contador', 'opciones', 'automatica')),
encendido boolean not null default false,
-- cargas
valor int not null default 0,
rondas int,
fijado boolean not null default false,
-- [{"que":"dano","cantidad":15,"unidad":"%","paso":"terceros","ambito":"Tierra"}]
efectos jsonb not null default '[]'
);
create index modificadores_personaje_idx on public.modificadores (personaje_id);
create table public.personaje_textos (
id bigint generated always as identity primary key,
personaje_id bigint not null references public.personajes (id) on delete cascade,
tipo text not null check (tipo in
('capitulo', 'hecho', 'objetivo', 'combate', 'relacion', 'lugar', 'nota')),
titulo text not null,
contenido text not null default '',
datos jsonb not null default '{}',
orden int not null default 0,
privada boolean not null default false
);
create index personaje_textos_personaje_idx
on public.personaje_textos (personaje_id, tipo);
alter table public.personaje_objetos enable row level security;
alter table public.modificadores enable row level security;
alter table public.personaje_textos enable row level security;
