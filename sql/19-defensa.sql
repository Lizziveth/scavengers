-- datos 19. De qué protege cada cosa
-- Los fits que reducen daño. Los números son los del Excel de Katherine
update public.fits f set bonos = d.bonos::jsonb
from (values
('Armadura ósea',
'[{"que": "reduccion", "de": "fisica", "cantidad": 20, "unidad": "%"}]'),
('Brazo derecho, tierra',
'[{"que": "reduccion", "de": "fisica", "unidad": "%",
"cantidad": "10 + (NIVEL - 109) / 2"}]'),
('Obsidian',
'[{"que": "reduccion", "de": "general", "cantidad": 10, "unidad": "%"}]'),
('Piel tosca',
'[{"que": "reduccion", "de": "magica", "cantidad": 3, "unidad": "%"},
{"que": "reduccion", "de": "elemental", "cantidad": 3, "unidad": "%"},
{"que": "reduccion", "de": "espiritual", "cantidad": 3, "unidad": "%"}]'),
('Revelación',
'[{"que": "reduccion", "de": "sagrada", "cantidad": -20, "unidad": "%"}]'),
('Fisicoculturismo',
'[{"que": "umbral", "de": "fisica", "cantidad": "HPMAX × 5 %"}]')
) as d (nombre, bonos)
where f.nombre = d.nombre;
-- Cada escudo dice cuál es
update public.modificadores set nombre = 'Neorock Armor',
detalle = 'Armor class igual al 80 % de la Vida',
efectos = '[{"que": "escudo", "de": "clase", "cantidad": "HPMAX × 80 %"}]'
where nombre = 'Neo Rockarmor';
update public.modificadores set efectos = efectos ||
'[{"que": "escudo", "de": "armadura", "cantidad": "HPMAX × 50 %"}]'
where nombre = 'Obsidian Warrior';
-- Los textos cortos de la pantalla de Defensa
update public.modificadores m set detalle = d.detalle
from (values
('Obsidian Warrior', 'Duplica la Vida, armadura del 50 % y −40 % de daño'),
('Shade Illusion', '−30 % en los próximos 2 golpes'),
('Protector de las sombras', '+1 % por aliado golpeado, hasta 10'),
('Pride’s Delirium', 'Tus defensas bajan a 0 y pasan a ser daño')
) as d (nombre, detalle)
where m.nombre = d.nombre;
-- Lo que viene de habilidades pasivas y de Maw of the Void
update public.personajes set ajustes = ajustes || '{
"reducciones": [
{"de": "espiritual", "nombre": "Maw of the Void", "cantidad": 20,
"objeto": "Maw of the Void"},
{"de": "desgarrante", "nombre": "Myndighed Fab’hurita", "cantidad": 25},
{"de": "perforante", "nombre": "Myndighed Fab’hurita", "cantidad": 25},
{"de": "oscuridad", "nombre": "Vengativo", "cantidad": 20},
{"de": "sombra", "nombre": "Vengativo", "cantidad": 20},
{"de": "agua", "nombre": "Agua", "cantidad": 0},
{"de": "demoniaca", "nombre": "Demon Protection", "cantidad": 30}
],
"inmunidades": [
{"cuando": "Siempre", "cuales": ["Freeze", "Anclado", "Estabilizado",
"Retirada de dado", "Retirada de turno", "Efectos de CHR"]},
{"cuando": "Con Dynara", "cuales": ["Piedra", "Sapo", "Gallina", "Cerdo",
"Fear", "Ateo", "Creyente", "Frozen", "Escarchado", "Scorching",
"Quemadura", "Veneno", "Iluminación"]}
],
"atajos": {
"vida": [["Carta de rayo", 5], ["Espadachín", 2], ["Sacrificio", -5]],
"sp": [["Carta de rayo", 5], ["Natural Energy", 20], ["Natura Force", -25]]
},
"golpe": {"cuanto": 500000, "clase": "fisica", "alcance": "cuerpo",
"elementos": ["fuego", "oscuridad"], "forma": "desgarrante"}
}' where slug = 'katherine';
update public.personajes set ajustes = ajustes || '{
"reducciones": [
{"de": "espiritual", "nombre": "Katana Mastery", "cantidad": 10}
],
"atajos": {
"sp": [["Regeneración de NE", 20], ["Neo Natura Force", -25]]
}
}' where slug = 'edevane';
