-- 16. Datos sueltos de una habilidad: [["Dura", "12 rondas"], ["Gasta", "50 NE"]]
alter table public.habilidades
add column datos jsonb not null default '[]';
alter table public.personaje_habilidades
add column datos jsonb not null default '[]';
