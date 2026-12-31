-- datos 14. Lo que se sabe de Obsidian Warrior y Filo de Gaia
update public.habilidades
set datos = '[["Tirada", "20, irreducible"], ["Dura", "12 rondas"],
["Gasta", "[coste]"], ["En la calculadora", "−40 % de daño"]]'
where nombre = 'Obsidian Warrior';
update public.habilidades set datos = '[["Crítico", "20+"]]'
where nombre = 'Filo de Gaia';
