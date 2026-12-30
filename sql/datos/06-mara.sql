-- datos 06. Archer, Hunter y Quincy. Salen del Excel de Mara
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Flecha cargada', 'utilidad', null,
'Dispara una flecha que aleja a los rivales sin causarles daño.', null, false),
('Ojo de halcón', 'utilidad', null,
'Aumenta la visión y rango del impacto durante el resto del combate.', null,
false),
('Concentración', 'utilidad', null,
'Una vez es activado, la velocidad de ataque aumenta considerablemente. Se '
'consume con el ataque proximo.',
null, false),
('Doble flecha', 'dano', null,
'Proyectas en el campo 2 saetas que son enviadas a la velocidad de la luz.',
'DEX + 2D10', false),
('Aim', 'dano', null,
'Conforme más tiempo se mantenga la cuerda del arco tenso, más lejos y firme se '
'enviará la flecha. 1d6 adicional por ronda cargada.',
'rondas × 1D6', false),
('Tiro certero', 'dano', null,
'Emite a través del turno una flecha en una trayectoria prácticamente imposible '
'de fallar.',
'DEX + STR', false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'archer';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Beast Bane', 'pasiva', null, 'Aumenta el daño infligido con mascotas. (50%)',
null, false),
('Falcon', 'pasiva', null,
'El hunter tiene afinidad con su halcón que le permite usar skills exclusivas.',
null, false),
('Asalto de Bestias', 'utilidad', null,
'Aumenta el daño del hunter (+100 DEX cada 30 niveles) cuando esta cerca de sus '
'mascotas.',
null, false),
('Ataque de Bestia', 'dano', null,
'Se combina el poder del halcón y del hunter para atacar con una poderosa '
'flecha.',
'STR + DEX + 1D20', false),
('Phantasmatic arrow', 'dano', null,
'Ataca con una flecha fantasma que empuja a los enemigos. No consume flechas.',
'INT', false),
('Arrow Chain', 'dano', null, 'Dispara una flecha con cadena.', 'DEX + peso', false),
('Arrow Sword', 'dano', null, 'Dispara una navaja en vez de una flecha.',
'DEX + AGI + 1D20', false),
('Spring', 'utilidad', null, 'Hace que el halcón mueva una trampa camuflada.',
null, false),
('Impacto de Halcón', 'dano', null,
'El halcón se lanza a atacar a objetivos en área 2x2 y puede cegar (30%).',
'DEX + LCK', false),
('Remover Trampa', 'utilidad', null,
'Remueves trampas que detecte alguna mascota.', null, false),
('Detector', 'utilidad', null, 'Envía una mascota para buscar trampas.', null,
false),
('Desplazadora', 'utilidad', null,
'Al ser activada, desplaza a su víctima de 1 a 5 casillas hacia donde apunte.',
null, false),
('Mina', 'dano', null, 'Coloca una mina camuflada en el terreno.',
'STR + INT + 3D20', false),
('Trampa para Osos', 'debuff', null,
'Camufla una trampa en el terreno que inmoviliza al objetivo.', null, false),
('Trampa Eléctrica', 'dano', null,
'Drena el SP de su víctima igual al daño que causa.', 'INT + SAB', false),
('Sandman', 'debuff', null,
'Trampa camuflada que duerme (50 %) a sus víctimas en un área de 5 × 5.', null,
false),
('Flasher', 'debuff', null,
'Trampa camuflada que ciega (50 %) a sus víctimas en un área de 5 × 5.', null,
false),
('Congeladora', 'debuff', null,
'Trampa camuflada que congela (50 %) a sus víctimas en un área de 5 × 5.', null,
false),
('Blaster', 'dano', null,
'Trampa que explota y causa daño en área un turno después de su lanzamiento.',
'STR + INT + 1D20', false),
('Claymore', 'dano', null,
'Se activa a distancia, al pisarse o al recibir daño. Ignora las defensas, en '
'un área de 5 × 5.',
'STR + INT + 3D20', false),
('Coordinación Cazador Bestia', 'dano', null,
'Se crea una resonancia entre alguna de sus mascotas y otorga visión compartida '
'además de un aumento de daño de rango del 100% para usuario y mascota.',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'hunter';
insert into public.habilidades
(origen_id, nombre, tipo, elemento, efecto, formula, critico, formula_estado)
select o.id, d.*,
case when d.formula is not null then 'lista'
when d.tipo in ('dano', 'cura') then 'pendiente' else 'no_lleva' end
from public.origenes o, (values
('Saeta sagrada', 'dano', null, 'Flecha de luz santa', 'DEX + INT', false),
('Paso de luz', 'utilidad', null, 'Desplazamiento pro', null, false),
('Recolección', 'pasiva', null, 'Recupera SP absorbiendo energía del entorno',
null, false)
) as d (nombre, tipo, elemento, efecto, formula, critico)
where o.slug = 'quincy';

