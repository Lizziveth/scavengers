-- La línea del tiempo, de tu imagen. Los que llevan el mismo número pasan a la vez.
-- Se puede ejecutar más de una vez: lo que ya está se queda como lo tengas
-- Los huecos de ejemplo que nunca se escribieron
delete from public.mundo where tipo = 'hito' and nombre like '[%';
-- orden: el momento. subtitulo: el grupo. contenido: qué más pasó. resumen: quiénes
insert into public.mundo (slug, tipo, orden, subtitulo, nombre, contenido, resumen) values
('tiempo-01', 'hito', 1, 'Olds', 'El inicio del todo', '', 'Adri Heartfilia, King Edevane, Jukier Belial Woo, Taka 1 Guns, Lits, Zapador, Nico Bardo, Phoenix 9, Saiceree Sanctum, Animero D, Miel 1'),
('tiempo-02', 'hito', 2, 'Abismopapus', 'Un nuevo amanecer en Orth', '', 'Blozo, Kellogs, Alba, secundarios'),
('tiempo-03', 'hito', 3, 'Abismopapus', 'Liberación del hada Lib y relegación de Ozen del cuartel general del piso 2', '', 'Blozo, Ozen, Kellogs, Alba, secundarios'),
('tiempo-04', 'hito', 4, 'Escuadrón', 'Los nuevos héroes y la villa tutorial', '', 'Harrison, Melanippe, Ayn, Katherine, Odie, Koth, secundarios, Momo'),
('tiempo-05', 'hito', 5, 'Olds', 'Tragedia del renegado y la black mage', 'Sai y Phoenix desaparecen', 'Adri, King, Junkier, Phoenix, Animero'),
('tiempo-06', 'hito', 6, 'Olds', 'Albus Nox Luna, el inicio y el intercambio de Devotion', '', 'Phoenix, Sai, King, Adri, Taka 2, Nico SwordKK, Junk, Animero'),
('tiempo-07', 'hito', 7, 'Sapo Máxico', 'El mago miado y su grupito', '', 'Winterpe, Taka Samurai, Adam'),
('tiempo-08', 'hito', 8, 'Los Reales', 'La academia de London prepara a sus estudiantes', '', 'Ares, Klauth, Zaphyra, Junko Estigma, secundarios'),
('tiempo-09', 'hito', 9, 'Abismopapus', 'Kellogs desaparece mientras todos entrenan', '', 'Kellogs Albus, Blozo, Alba, secundarios'),
('tiempo-10', 'hito', 9, 'Escuadrón', 'La aventura contra el Jalató Real y una misteriosa canción (Circus Monster)', '', 'Harrison, Kath, Mel, Ayn, Momo, Pierina, Lucile'),
('tiempo-11', 'hito', 10, 'Escuadrón', 'La misión del Duke y la fruta misteriosa', 'Un nuevo camino
Edgys', 'Harrison Corrupt, Kath, Mel, Ayn, Momo'),
('tiempo-12', 'hito', 11, 'Abismopapus', 'La reunión de los Abismo Papus y un misterioso S', '', 'Koth, Blozo, Kellogs Kato'),
('tiempo-13', 'hito', 12, 'Los Reales', 'La misión del director: ¡un golem nunca antes visto!', '', 'Touya, Ares, Klauth, Zaphyra, Junko'),
('tiempo-14', 'hito', 12, 'Olds', '¡La conquista del piso 60!', 'La contienda contra Marae y Wonderace', 'Nine, Sai, Adri, King, Junkar, Tommy, Taka 3'),
('tiempo-15', 'hito', 12, 'Escuadrón', '1 hora viendo espinas, la torre de los recuerdos y las hijas de Edward', '', 'Katherine, Mel, Ayn, Harrison, Momo'),
('tiempo-16', 'hito', 13, 'Los Reales', 'Se unen a Touya y viajan a Kyoto a raidear al shogun por el sello del contrato', '', 'Touya, Klauth, Ares, Zaphyra, Junko'),
('tiempo-17', 'hito', 13, 'Olds', 'Sai desaparece, Taka muere y empieza el viaje al continente CRS, London y el Emperor of Fire', '', 'Nine, King, Adri, Junkar, Tommy'),
('tiempo-18', 'hito', 13, 'Sapo Máxico', 'Se unen a Albus Nox Luna', '', 'Taka Soporte, Winterpe'),
('tiempo-19', 'hito', 13, 'Escuadrón', 'Los nuevos integrantes de Albus Nox Luna y la canción interminable del circo', '', 'Kath, Mel, Ayn, Harrison, Momo, ANL'),
('tiempo-20', 'hito', 14, 'Los Reales', 'El shogun es asesinado y Touya revela sus planes y el misterio de las reliquias', '', null),
('tiempo-21', 'hito', 14, 'Olds Máxicos', 'Refuerzos para apoyar al continente de Cru, en London, para enfrentar al Lord of Earth', '', 'Winterp, Taka Soporte, Phoenix, Adri, Junkar, Tommy, Nico Enchanter'),
('tiempo-22', 'hito', 14, 'Escuadrón', 'Inicio del arco de Circus Monster', '', 'Harrison Renegado, Mel BM, Katherine Elem, Ayn, Momo Elem'),
('tiempo-23', 'hito', 15, 'Olds Máxicos', 'Un trato inesperado con Touya tras la revelación de las reliquias y sus motivaciones', '', 'Winterp, Touya, Phoenix, Junkar, Nico Enchanter, Tommy'),
('tiempo-24', 'hito', 16, 'Ice Queen', 'Destrucción de Yokohama y obtención del núcleo del Lord of Earth', '', null),
('tiempo-25', 'hito', 17, 'Olds Máxicos', 'Obtienen la reliquia del unicornio y son enviados por la segunda', '', null),
('tiempo-26', 'hito', 18, 'Los Reales', 'Comienzan su viaje hacia Ivalice en busca de las reliquias', '', null),
('tiempo-27', 'hito', 18, 'Olds Máxicos', 'Enfrentan la mazmorra del dragocerdo, pero es demasiado para ellos', 'Al salir son interceptados por una trampa
Se acaba el contrato de Tommy', 'Winterp, Nico Enchanter, King, Adri, Phoenix'),
('tiempo-28', 'hito', 18, 'Olds Máxicos', 'Son acusados de traición tras los sucesos en London por Lady Narik y Raigar', '', null),
('tiempo-29', 'hito', 18, 'Escuadrón', 'Finaliza el arco de Circus Monster y descubren las reliquias', '', null),
('tiempo-30', 'hito', 19, 'Olds Máxicos', 'Nico muere en el viaje de Villa Tutorial a Villa Dracónica por una intervención de Touya', 'Se esconden con la bibliotecaria tras quitarse los sellos', null),
('tiempo-31', 'hito', 19, 'Escuadrón', 'Recibe la encomienda de encontrar con vida a los traidores para una reunión en Albus Nox Luna', '', null),
('tiempo-32', 'hito', 20, 'Escuadrón', 'Se arregla el asunto político y se unen los grupos', '', 'Harrison, Melanippe, Katherine, Winterpe, Takagado, Adri, Junkar, Ayn, Cunejo, Momo, King'),
('tiempo-33', 'hito', 21, 'Escuadrón', 'Se embarcan en la aventura para visitar el continente de los 12 y la nación de Sufokia', '', null),
('tiempo-34', 'hito', 21, 'Sapo Máxico', 'Winterpe no soporta el viaje en barco y decide llevarse a un grupo con él para planes futuros', '', 'Winterp, Junkar'),
('tiempo-35', 'hito', 22, 'Escuadrón', 'Ariel y Katherine se vuelven pareja', 'El enfrentamiento sorpresa contra un kraken
El asesinato de King a un barco inocente', 'Ariel, Ayn, Cunejo, King Rojo, Kath, Mel, Harrison, Momo, Adri'),
('tiempo-36', 'hito', 23, 'Escuadrón', 'Alianza con Sky Sanctuary tras el ritual de sangre por sangre por los crímenes de King', '', 'Sky Sanctuary, King Moribundo, Momo, Kath, Mel, Harrison, Ayn, Cunejo, Ariel'),
('tiempo-37', 'hito', 24, 'Los Reales', 'Llegan a Ivalice', '', null),
('tiempo-38', 'hito', 24, 'Escuadrón', 'Conquista de la isla Wabbit', 'Zollos
Zombowabbit
Taka deja el grupo
Black Wabbits', null),
('tiempo-39', 'hito', 25, 'Escuadrón', 'Alianza consolidada con Sky Sanctuary', 'Zaaps desbloqueados
Conquista victoriosa', null),
('tiempo-40', 'hito', 26, 'Escuadrón', 'La llegada a Bonta para la graduación de Ariel', 'El entrenamiento de las resonancias
Nuevos equipamentos', null),
('tiempo-41', 'hito', 27, 'Los Reales', 'Conocen a Luzu y su grupo de amigos', 'La Aritmética y Cebolla
Se enteran de que son forajidos de Bonta', 'Luzu, Cebolla, Klauth, Tony, Taka X, Junkier, Zaphyra'),
('tiempo-42', 'hito', 27, 'Escuadrón', 'Una fatídica decisión por hacer una broma termina en una alteración de la línea del tiempo', 'Para evitar el suicidio de Ariel y Harrison, así como una tymadora y otros sucesos trágicos del día', null),
('tiempo-43', 'hito', 28, 'Los Reales', 'Cebolla muere', 'Metapiensan como csm
Se liberan del sello de Touya', null),
('tiempo-44', 'hito', 28, 'Escuadrón', 'Enfrentamiento contra Touya porque kgaron la línea del tiempo jaja', 'Albus Nox Luna les ordena volver a Villa Dracónica', null),
('tiempo-45', 'hito', 29, 'Los Reales', 'El trato contra Gafgarion', 'El metapensamiento intenso
Encontrar doppelgangers es muy normal', null),
('tiempo-46', 'hito', 29, 'Escuadrón', 'Comienzan los arcos narrativos de lore y los separan en grupos para su seguridad', 'Mientras, Albus se prepara para la guerra
Ayn y Cunejo se van de luna de miel', 'King y Katherine, en Frigost; Mel, Skadi y Harrison, en Ivalice; Phoenix y Momo, en Ivalice'),
('tiempo-47', 'hito', 30, 'Los Reales', 'Hablan de más y se kgan los planes de Takagado en camino a la Deep Dungeon', '', null),
('tiempo-48', 'hito', 30, 'Escuadrón', 'Los arcos de lore', 'Dynara
Katherine abre la fabhugruta
Ariel y el Dofus
Liberan al conde Kontatras
El reino de las hadas
Funcionamiento de las mazmos
Lobotomías
Ice Drake
El pasado Moissan
Artorias y Alfonse
Valasia
Naruki
Momomento', null),
('tiempo-49', 'hito', 31, 'Los Reales', 'Inicio de la Deep Dungeon', '', null),
('tiempo-50', 'hito', 32, 'Los Reales', 'Se adentran en la Deep Dungeon y encuentran la sala misteriosa con un acertijo', '', null),
('tiempo-51', 'hito', 32, 'Escuadrón', 'Más sucesos, fueron 3 meses xdlol', 'La traición (eliminada)
La biblioteca de Edwyrd
Las reliquias solo para King
Enfrentamiento con Kontatras
Kontatras y el Dofus
Ozen y los silbatos
Bondrewd desintegrador
Evangeline M.
Nace Menrai
Capa del trotamundos
Traición de Naruki', null),
('tiempo-52', 'hito', 33, 'Los Reales', 'Resuelven el acertijo Hextech', 'El encuentro con Longirisu, Orcust, mechas y almas perdidas', null),
('tiempo-53', 'hito', 34, 'Los Reales', 'Taka se separa y comienza el arco narrativo de Los Reales', '', null),
('tiempo-54', 'hito', 34, 'Escuadrón', 'Más sucesos', 'Frigost es destruido
Pata de tiempo
Sanctu Love
Más traición
Bucle temporal
Rektor
La familiar de Momo, muerta', null),
('tiempo-55', 'hito', 35, 'Escuadrón', 'De regreso a Villa Dracónica para prepararse para la guerra', '¡Pero la guerra ya comenzó!', null),
('tiempo-56', 'hito', 36, 'Escuadrón', 'Se presentan todos los aliados y se dividen en escuadrones', 'Para atrapar a los Devil Golems y derrotar a la Ice Queen', null),
('tiempo-57', 'hito', 37, 'Escuadrón', 'Tras matar muchos golems csm, empieza el enfrentamiento contra Sphinx', '', null),
('tiempo-58', 'hito', 38, 'Escuadrón', 'Mel aprende Force Palm Wave', 'Lobotomías
Sphinx es derrotada
Hylia es empalada por la Ice Queen
Nox Rage
Mekk Knight Green Horizon despierta', null),
('tiempo-59', 'hito', 39, 'Escuadrón', 'Ayn y Cunejo dan su vida para salvar a su hija', 'Harrison se roba la fruta de la luz
Touya se vuelve Lord Knight con la fruta de Cunejo
Empieza el enfrentamiento contra Lord of Earth en su palacio natural', null),
('tiempo-60', 'hito', 40, 'Escuadrón', 'Fase 2. Lord of Earth: Emperador de los 1000 brazos', '', null),
('tiempo-61', 'hito', 41, 'Escuadrón', 'Fase 3. Lord of Earth: Gran señor de la vida', 'Tras una intervención de Winterpe y Sanctu a su máximo poder actual', null)
on conflict (slug) do nothing;
select subtitulo as grupo, count(*) as sucesos from public.mundo
where tipo = 'hito' group by subtitulo order by count(*) desc;
