-- datos 22. Social, Historia y Notas de Katherine, Edevane y Mara
-- Apunta una lista en una hoja. Cada línea es «nombre: qué es»
create function pg_temp.apunta(quien text, que_tipo text, que_datos jsonb, lista text)
returns void language sql as $$
insert into public.personaje_textos (personaje_id, tipo, datos, orden, titulo,
contenido)
select p.id, que_tipo, que_datos,
-- Sigue la cuenta de lo que ya hubiera
t.n + (select coalesce(max(x.orden), 0) from public.personaje_textos x
where x.personaje_id = p.id and x.tipo = que_tipo),
split_part(t.linea, ': ', 1),
substr(t.linea, length(split_part(t.linea, ': ', 1)) + 3)
from public.personajes p,
string_to_table(lista, e'\n') with ordinality as t (linea, n)
where p.slug = quien
$$;
select pg_temp.apunta('katherine', 'objetivo',
'{"clase": "Objetivo", "estado": "curso"}', 'Conseguir los 6 dofus primordiales
Explorar el Abismo
Dominar a Dynara y conocer la dimensión Fab’Huritu
Dominar el selacubo y la energía wakfu
Averiguar más sobre los elementos corruptos');
select pg_temp.apunta('katherine', 'objetivo',
'{"clase": "Misión", "estado": "curso"}', 'Cazar a King Edevane y a su espíritu, Ifrit
Detener a la Ice Queen
Recuperar el dofus robado y derrotar al Conde
Rescatar a Karina Errel
Detener la amenaza de los Mekk Knights');
select pg_temp.apunta('katherine', 'objetivo',
'{"clase": "Misión", "estado": ""}', 'Volver a su continente natal');
select pg_temp.apunta('katherine', 'objetivo',
'{"clase": "Objetivo", "estado": "cumplido"}', 'Vengarse de los dioses que la '
'abandonaron
Recuperar su raza Xelor
Explotar más su parte Yopuka
Destruir o salvar su ciudad
Conseguir una extremidad del tiempo y otra de gravedad');
select pg_temp.apunta('katherine', 'objetivo',
'{"clase": "Misión", "estado": "cumplido"}', 'Recuperar los huevos del Jalató Real
Circus Monster
Conquista en la isla Wabbit y Sky Sanctuary
Graduación de Ariel e invasión de la Ice Queen
Entenderle a Ifrit');
select pg_temp.apunta('katherine', 'objetivo',
'{"clase": "Objetivo", "estado": "fallido"}',
'Honrar la voluntad de su madre, aventurera');
select pg_temp.apunta('katherine', 'objetivo',
'{"clase": "Misión", "estado": "fallido"}', 'La misión de las lechugas');
select pg_temp.apunta('katherine', 'combate', '{}', 'Juegos de sacrificio: En curso
Alex y Crysis, fusión: Victoria
Lord of Earth: Victoria
Sphinx: Victoria
Windragon: Victoria
Conde Frigost: ¿Victoria?
Invasión Fab’Huritu: Victoria
Protección de Ricardo: ¿Derrota?
Alex y Crysis, primer asalto: Victoria
El personaje de Taka, en el futuro: Victoria
El gordo de gravedad: Fue un sueño
London, en Bonta: xd
La isla Wabbit, mazmorras y conquista: Victoria
Aldea dracónica, misión de Edward: Victoria
La mansión del duque: Victoria');
select pg_temp.apunta('katherine', 'relacion', '{"que": "aliado"}',
'Julith: Sacerdotisa de los Doce
Aria: Heredera de Ariabnel
Abnel: Heredero de Ariabnel
Alex: Pareja de Alende
Elm: Hada que salvó en la nave
Stan: Guardián del valle dracónico
Arkan: Comandante de Miracle
Failinx: Alquimista
Agrias Oak: Familia Belouve
Lime: Bibliotecaria omnipresente
Ariabnel: Segunda parte del planeta Zaliria, murió
Bliss: Vive con los rafolks, no tiene cara
Dynara
Ayn Efilon
Cunejo
Luna
Adriana Heartfilia
T2: Representante de Devotion
Aster
Pepe: Goblin
Nox
Titanomaquia
Emigdio Bellial Woo: Berserker, humano y gigalomaniaco
Takahiro Belserion Vongola: Shogun, High Priest, humano
Winter Pendragon: High Wizard, yokai
Ayn Efilon, Speeder: Ángel caído, Akuma no mi
Dilian Niklas Faust Tryemeth: Necromante, humano
Skadi Moonfang: Conquistador, draconiana
Belgram Tempest: Monk, humano
Yuz Hup n´ghft yogfm´l: Model, God Eater
Gaia, dios Xelor, dios Yopuka y Balanza Krósmica: Dioses
Conde Kontatrás: Semidiós Xelor
Nox, el otro semidiós Xelor
Fylona y las hadas del pueblo de King
El bibliotecario elfo
La aldeana de Frigost: Sabe hacer lechugas
El gremio Albus Nox Luna
Edward y sus hijas robots
Eloise: La niña de la mansión del duque
Los del Circus Monster
Elesa
Pollux
Cayetana y su tripulación');
select pg_temp.apunta('katherine', 'relacion', '{"que": "pareja"}',
'Ariel: La hipermaga');
select pg_temp.apunta('katherine', 'relacion', '{"que": "familia"}',
'Thilion Kinker: Padre, muerto en Frigost
Karina Errel: Madre, paradero desconocido
Dioses Xelor y Yopuka');
select pg_temp.apunta('katherine', 'relacion', '{"que": "enemigo"}', 'Conde Kontatrás
Demonios Fab’Huritu
Mizz Frizz
Ice Queen y los demás enchanters
Mekk Knights');
select pg_temp.apunta('katherine', 'relacion', '{"que": "sello"}',
'Alteración temporal: 8 de sus 12 brazaletes están desactivados. Tiempo indefinido.');
select pg_temp.apunta('katherine', 'lugar', '{}', 'Pueblo de los inicios
Circus Monster
Villa dracónica
Sede de Albus Nox Luna
Isla Wabbit
Bonta
Isla de Berg
Pueblo Sepultado
Frigost y el reino de las hadas
Biblioteca de los 1000 Saberes
Planeta Zaliria y todas sus zonas');
select pg_temp.apunta('katherine', 'hecho', '{}', 'Empiezan los juegos de sacrificio
Consigue una extremidad del tiempo y otra de gravedad
Recupera su raza Xelor
Frigost, su ciudad, queda destruida');
update public.personajes set ajustes = ajustes || '{"grupo": {
"nombre": "Grupo Calamity",
"objetivo": "Sobrevivir a los juegos de sacrificio y detener a Temrom.",
"detalle": "Van a otro planeta con rastros de actividad. Antes tienen que repostar '
'combustible.",
"quienes": [
{"slug": "ariel", "nombre": "Ariel", "texto": "Hipermaga, nivel 120"},
{"slug": "harrison", "nombre": "Harrison",
"texto": "Redimido, Brewer, Ángel caído, nivel 114"},
{"slug": "melanippe", "nombre": "Melanippe",
"texto": "Summoner, Vampiro, nivel 113"},
{"slug": "darrick", "nombre": "Darrick",
"texto": "Ark Knight, SkyPirate, Akuma no mi, nivel 110"}]}}'
where slug = 'katherine';
-- Edevane
select pg_temp.apunta('edevane', 'relacion', '{"que": "familia"}',
'Fylona: Madre adoptiva
Omalis: Padre adoptivo');
select pg_temp.apunta('edevane', 'relacion', '{"que": "aliado"}',
'Elaina Hextech: Monk, humana
Animero D: High Priest, humano
Marc Tryemeth: Enchanter, humano
Junkier Zahard Woo: Super Novato, humano
Adriana Heartfilia: Paladin, humana
Saiceree: Maga del Tiempo, humana
Eliza Tempest: Elementalista, humana
Tommy Winchester: Sky Pirate, humano
Emigdio Bellial Woo: Berserker, humano y gigalomaniaco
Takahiro Belserion Vongola: Shogun, High Priest, humano
Winter Pendragon: High Wizard, yokai
Ayn Efilon: Speeder, Ángel caído, Akuma no mi
Dilian Niklas Faust Tryemeth: Necromante, humano
Skadi Moonfang: Conquistador, draconiana
Belgram Tempest: Monk, humano
Yuz Hup n´ghft yogfm´l: Model, God Eater
Albus: Líder de Albus Nox Luna
Nox: Líder de Albus Nox Luna
Luna: Líder de Albus Nox Luna
Ozen
Lima: Bibliotecaria
Karin: Princesa de London
Raigar: Guardaespaldas de Karin
Sayaka: Esposa de Raigar
Makoto
Ice Queen
Hylia: Hermana de Nox, dragona rosa del valle
Cunejo
Pepe: Armerista, goblin
Ariel
Gamagori
Mizz Frizz
Conde Kontatrás
Las hadas del pueblo en Frigost
Edwyrd: Elfo, Biblioteca de los Mil Saberes
Agrias Oak: Caballera de la familia Belouve
Titanomakia: Líder del Valle de los Dragones
Arkan: Comandante de élite de Miracle
Stan: Guardián del valle dracónico
Failinx: Alquimista
Aster: Bardo
T2: Representante de Devotion
Julith: Sacerdotisa del continente de los 12
Yuki: Enchanter, magicore de Windragon
Ko: Emisaria
Olivia: Hollow
Polux
Elesa
Wyn: Sacerdotisa del Viento de Blaindel
Erias: Sacerdotisa del Agua de Blaindel
Evelynn Grenore
Ausse: Ciudadana de Blaindel, Tierra
Hiita: Ciudadana de Blaindel, Fuego
Dharc: Médico de Blaindel, Oscuridad
Reom
Rektor
Glorise
Edward Grenore: Cabeza de Valasia, Pereza
Shadia Swift: Prima de Phoenix
Kingnix Edevane
Artea: Hija de Edward
Elektra: Hija de Edward');
select pg_temp.apunta('edevane', 'lugar', '{}', 'Villa Tutorial
Villa dracónica
Sede de Albus Nox Luna
La capital de London
Yokohama City
Castillo de la Ice Queen
Isla Wabbit
Bonta
Isla de Berg
Pueblo Sepultado
Frigost
Biblioteca de los 1000 Saberes
Planeta de los Rafolks
Valasia
Ramanasha
Bloomtia
Abyss, mazmorra visitada
Mazmorra de Marae, completada
Estatuilla Floral de Tiempos Antiguos, mazmorra completada
Antro del Dragocerdo, mazmorra visitada
Mazmorra de los Black Wabbits, completada
Armadura Rúnica Dragontina, mazmorra completada');
select pg_temp.apunta('edevane', 'combate', '{}', 'Wonderous: Victoria
Marae: Victoria
Phoenicia: Abandono
Emperor of Fire: Victoria
Touya y Lord of Earth: Derrota
Marc, zombie helado: Victoria
Kraken: Victoria
Rey Black Wabbit: Victoria
Touya y la Princesa: Derrota
Conde Frigost: ¿Victoria?
Windragon: Victoria
Sphinx: Victoria
Lord of Earth: Victoria
Buryas: Victoria
Omen: Victoria
Oberon: Derrota
Monarch of Light: Empate');
update public.personajes set ajustes = ajustes || '{"grupo": {
"nombre": "Su grupo", "objetivo": "", "detalle": "",
"quienes": [
{"nombre": "Phoenix", "texto": "Creator, Pacificador, nivel 120"},
{"slug": "alende", "nombre": "Alende Isora",
"texto": "Innovator, Jaztilin, nivel 113"}]}}'
where slug = 'edevane';
-- Los textos largos: capítulos y notas. Los de Mara y las notas son privados
insert into public.personaje_textos (personaje_id, tipo, titulo, orden, privada, datos,
contenido)
select p.id, d.tipo, d.titulo, d.orden, d.privada, d.datos::jsonb, d.contenido
from public.personajes p join (values
('katherine', 'capitulo', '[Frigost]', 1, false, '{}', ''),
('katherine', 'capitulo', 'Regalo de Navidad', 2, false,
'{"objetos": ["Llave con forma de minutero"]}',
'Lopao le entregó en un sueño la llave del hombre que más la amó, el que murió '
'entre las llamas por salvarla.
Con ella, Katherine debe volver a su [[continente natal]] y encontrar un refugio que '
'quedó preparado para ella.
[sigue el capítulo]'),
('katherine', 'nota', 'Dofus primordiales', 1, true, '{}',
'Buscar a los poseedores de los 6 dofus primordiales. Julith posee el Ébano. El '
'Marfil lo tiene el Conde.
La mazmorra a la que vamos tiene un elemento corrupto.
Julith escribió el libro de Dragones y Dofus.'),
('katherine', 'nota', 'Rangos de los fab’huritus', 2, true, '{}',
'Se dividen por rangos y dominios. Su jerarquía depende de cuántos elementos '
'tengan: infernal, fuego, destrucción…
Los rangos son inferiores, menores, esclavos, mayores, jefes y dioses.'),
('katherine', 'nota', 'Selacubo', 3, true, '{}', ''),
('katherine', 'nota', 'Wakfu y stasis', 4, true, '{}',
'Se conocen dispositivos que almacenan el wakfu y el stasis, e incluso una raza '
'que vive solo del stasis. Es una fuente de energía muy poderosa: puede dar '
'vida a toda una raza.
Se puede manipular, formar, destruir e incluso combinar, pero eso es solo un mito.
Existe un pueblo de seres que manejan la tecnología: los steamers. Cada dios tiene su '
'propia dimensión divina, y no se sabe cómo llegar a ellas.'),
('katherine', 'nota', 'Obsidiana', 5, true, '{}',
'Lo imbuido con obsidiana aumenta el daño en la mitad de mi constitución.
Las creaciones de obsidiana cuentan con sus reducciones pasivas, y con mi CNS + STR × '
'3.'),
('edevane', 'nota', 'Sanctuketsu', 1, true, '{}',
'Fibras para activarlo: 10. Segunda forma: 30. Tercera: 60. Cuarta: 80. Quinta: 100.
Tengo 67 fibras de combate, de 75 en total. Conversión en Fiber: 67 %, igual que las '
'que tengo.'),
('edevane', 'nota', 'Ignemikhal, forma híbrida', 2, true, '{}',
'La versión completa pide entrenamiento y haberla activado al menos 5 veces.
La forma híbrida no tiene la habilidad Dragon Ignemikhal del estado completo. En este '
'estado, la Flama Ignemikhal no aplica vanish de deleteo.'),
('edevane', 'nota', 'Heridas y fuego primordial', 3, true, '{}',
'Sanctu no es capaz de soportar el fuego primordial si lo uso en mi cuerpo.
Debido a sus desgarres, todos sus ataques disminuyen un 10 %.
Dos niveles más después del combate.'),
('edevane', 'nota', 'Espíritus del alma', 4, true, '{}',
'83 de Momotaro y 99 de Sodoret.'),
('edevane', 'nota', 'Blanco', 5, true, '{}',
'Luz pura y inmaculada. Todo nace de eso y nada rompe aquello.'),
('edevane', 'nota', 'Evento de Navidad', 6, true, '{}',
'Tokens de Navidad: 9. Bastones de caramelo: 3. Tazas con chocolate caliente: 3. '
'Emblema de Santa: 1.'),
('mara', 'capitulo', 'Perímetro', 1, true, '{}',
'Noemí creció en una aldea de cazadores, aprendió a usar las trampas gracias a su '
'padre, quien custodiaba el perímetro. Fue el quien le enseñó que una trampa '
'bien puesta es una forma de cuidar a las personas que quieres. Ella y su '
'hermano menor, Teo, de 14 años vivían amados, y juntos criaron a un Halcón '
'herido que el hermano encontró
Noemí aprendió muy pronto por parte de su padre un secreto importante. Le explicó que '
'su familia descendía de los [[quincy]], un linaje antiguo que se hereda por sangre '
'y que ella tambien lo lleva dentro. Le hizo prometer que jamás usaría su poder '
'frente a la aldea, pues mucha gente deseaba tener un quincy como arma.'),
('mara', 'capitulo', 'Asalto', 2, true, '{}',
'Cuando Noemí tenía 19 años, su padre fue asesinado por ladrones, quienes '
'deseaban las riquezas de su aldea, y atrapar al Quincy que se ocultaba allí '
'para esclavizarlo. El día del ataque, Noemí fue encargada de cubrir la aldea '
'con sus trampas, ella misma armó el perímetro con minas, claymores y sus '
'trampas eléctricas para detener a los ladrones mientras los arqueros los '
'asesinaban. Todo funcionó, el ataque se frenó y la aldea quedó a salvo.
Al amanecer, Noemí fue a recoger las trampas que no fueron activadas, pero se '
'encontró con algo aterrador, su hermano Teo estaba muerto en el camino, había '
'salido a buscar al halcón que escapó durante el caos, y pisó una de las minas que '
'la misma Noemí puso. El halcón estaba postrado lamentando la muerte de uno de sus '
'amos'),
('mara', 'capitulo', 'Culpa', 3, true, '{}',
'Nadie más vio el suceso, y, para evitar represalias, mintió diciendo que el '
'enemigo lo asesinó. La aldea la trató como una heroina por detener a los '
'ladrones, pero solo ella y su halcón saben lo que sucedió. Noemí se fue, '
'decidió cambiarse de nombre a Mare para evitar recordar su pasado, y 6 años '
'despues, sigue cargando con esa mentira y su culpa, deseando traer a su '
'hermano devuelta para pedirle perdón y seguir protegiendolo.
Su Halcón, ahora nombrado como Teo la acompaña, pues el no la culpa por querer '
'proteger a los suyos, mientras ella busca comprender su poder y la responsabilidad '
'de ser la última quincy que queda en su familia, pues de su madre no tiene idea.')
) as d (slug, tipo, titulo, orden, privada, datos, contenido) on d.slug = p.slug;
