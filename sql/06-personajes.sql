-- cada hoja la edita su dueño
create table public.personajes (
id bigint generated always as identity primary key,
dueno uuid references public.perfiles (id) on delete set null,
slug text not null unique,
nombre text not null,
-- Lo que sale en las tarjetas
titulo text,
apodo text,
nivel int not null default 1 check (nivel >= 1),
es_npc boolean not null default false,
imagen text,
-- Edad, signo, altura, gustos…
identidad jsonb not null default '{}',
-- {"STR":{"base":20,"nivel":700,"evo":100,"bonos":1446}}
stats jsonb not null default '{}',
-- {"vida":{"ahora":855450},"sp":{"nombre":"NE","ahora":65179}}
recursos jsonb not null default '{}',
-- Multiplicador de dado, reglas propias…
ajustes jsonb not null default '{}',
oculta boolean not null default false,
actualizado timestamptz not null default now()
);
create index personajes_dueno_idx on public.personajes (dueno);
create function privado.puede_editar(p bigint) returns boolean
language sql stable security definer set search_path = '' as $$
select privado.es_gm() or exists (
select 1 from public.personajes c
join public.perfiles f on f.id = c.dueno
where c.id = p and c.dueno = (select auth.uid()) and f.activo
);
$$;
create function privado.poner_fecha() returns trigger
language plpgsql set search_path = '' as $$
begin
new.actualizado = now();
return new;
end $$;
create trigger poner_fecha before update on public.personajes
for each row execute function privado.poner_fecha();
alter table public.personajes enable row level security;
