-- 19. Los fits naturales, del Excel de Lizzie. El coste es el peso.
-- Se puede ejecutar más de una vez: los que ya existan quedan como en esta lista

-- Estos eran los mismos con otro nombre
update public.fits f set nombre = d.ahora
from (values ('Entendimiento del Lector', 'Entendimiento Lector'), ('Herbolaria', 'Herbolario')) as d (antes, ahora)
where f.tipo = 'natural' and f.nombre = d.antes
and not exists (select 1 from public.fits x where x.nombre = d.ahora);

-- Una clase o raza tiene otro fit con el mismo nombre: el suyo pasa a llamarse "Canto (Bard)"
update public.fits f set nombre = f.nombre || ' (' || o.nombre || ')'
from public.origenes o
where o.id = f.origen_id and f.tipo <> 'natural'
and f.nombre in ('Cocina', 'Cocina Media', 'Cocina Avanzada', 'Herbolario', 'Hacedor de Pócimas', 'Boticario', 'Primeros Auxilios', 'Primeros Auxilios +', 'Cruz Roja', 'Natación', 'Natación +', 'Pesca', 'Pescador', 'Trepar', 'Escalar', 'Lectura Rápida', 'Ratón de Biblioteca', 'Entendimiento Lector', 'Observación', 'Observador', 'Observador +', 'Olfato', 'Olfato de Sabueso', 'Audición', 'Escucha', 'Juegos', 'Afinidad con Animales', 'Afinidad con Monstruos', 'Encantador de Bestias', 'Costura', 'Sastrería', 'Orientación', 'Orientación Avanzada', 'Pickpocket', 'Pickpocket +', 'Sigilo', 'Sigilo +', 'Campesino', 'Granjero', 'Joyero', 'Salto', 'Salto +', 'Performance', 'Performance +', 'Performance ++', 'Canto', 'Canto +', 'Cantante', 'Baile', 'Baile +', 'Bailarín', 'Montar', 'Montar +', 'Montar ++', 'Comedia', 'Cómico', 'Comediante', 'Manejo Emocional', 'Manejo Emocional +', 'Corazón Domador', 'Cooperación', 'Cooperación +', 'Resonador', 'Aprendizaje Rápido', 'Entendimiento', 'Percepción', 'Percepción +', 'Intimidación', 'Intimidante', 'Feroz', 'Supervivencia', 'Sobreviviente', 'Conocedor de Armas', 'Maestro de Armas', 'Voluntad', 'Instinto Sobrenatural', 'Contacto del más allá', 'Médium', 'Ambidiestro', 'Dual Wield', 'Estropear', 'Estropear +', 'Destructor', 'Resiliencia', 'Resiliencia +', '¡No me rendiré!', 'Conocimiento', 'Conocimiento de Religión', 'Conocimiento de Religión +', 'Conocimiento Geográfico', 'Conocimiento Geográfico +', 'Conocimiento de Mecanismos', 'Conocimiento de Mecanismos +', 'Conocimiento de Dungeon', 'Conocimiento de Dungeon +', 'Conocimiento de Anatomía', 'Conocimiento de Anatomía +', 'Conocimiento de Historia', 'Conocimiento de Historia +');

-- Quien ya tenía uno sin peso conserva en su hoja el texto que tenía
update public.personaje_fits p set efecto = f.efecto
from public.fits f
where p.fit_id = f.id and p.efecto is null and f.tipo = 'natural' and f.peso is null
and f.nombre in ('Entendimiento', 'Entendimiento Lector', 'Orientación', 'Herbolario');

insert into public.fits (nombre, tipo, peso, requisito, efecto)
select nombre, 'natural', peso, requisito, efecto from (values
('Cocina', 1, null, 'Permite nociones básicas y la capacidad de cocina.'),
('Cocina Media', 2, 'Evolución de Cocina', 'Permite crear platos de mayor calidad. A su vez, los mismos restablecen la energía del consumidor.'),
('Cocina Avanzada', 3, 'Evolución de Cocina Media', 'Permite crear platos exquisitos. Los platos, ahora, pueden otorgar efectos y estados según los ingredientes.'),
('Herbolario', 1, null, 'Conocimiento acerca de hierbas y plantas, así como sus efectos.'),
('Hacedor de Pócimas', 2, 'Evolución de Herbolario', 'Confiere conocimiento sobre medicamentos naturales, además permite la creación de pócimas.'),
('Boticario', 3, 'Evolución de Hacedor de Pócimas', 'Confiere conocimientos sobre medicamentos en general y cierto grado de enfermería. Permite crear medicina natural.'),
('Primeros Auxilios', 1, null, 'Confiere conocimientos sobre la realización de primeros auxilios si se cuentan con las herramientas necesarias.'),
('Primeros Auxilios +', 2, 'Evolución de Primeros Auxilios', 'Permite que el objetivo no muera.'),
('Cruz Roja', 3, 'Evolución de Primeros Auxilios +', 'Permite el conocimiento de enfermería y medicina. Es capaz de ubicar problemas de salud y determinar estados alterados.'),
('Natación', 1, null, 'Permite los conocimientos y la capacidad de nado.'),
('Natación +', 2, 'Evolución de Natación', 'Aumenta la velocidad y duración del tiempo de nado. Además, reduce la energía utilizada en esta actividad.'),
('Pesca', 1, null, 'Permite el conocimiento de carnada, caña y pesca.'),
('Pescador', 2, 'Evolución de Pesca', 'Permite reconocer a los seres marinos y su clasificación. Aumenta la fuerza en la actividad y el conocimiento de la misma.'),
('Trepar', 1, null, 'Permite la capacidad de escala, reduciendo el riesgo de caída.'),
('Escalar', 2, 'Evolución de Trepar', 'Aumenta la resistencia y velocidad de escala. Evita la caída de otras formas mediante un dado de salvación.'),
('Lectura Rápida', 1, null, 'Lees de forma más rápida.'),
('Ratón de Biblioteca', 2, 'Evolución de Lectura Rápida', 'Disminuye aún más el tiempo de lectura.'),
('Entendimiento Lector', 3, 'Evolución de Ratón de Biblioteca', 'Aplicas de forma práctica lo leído de forma más rápida y eficiente, a su vez, de forma más asertiva.'),
('Observación', 1, null, 'Mejora la vista y la atención a los detalles mediante la vista.'),
('Observador', 2, 'Evolución de Observación', 'Mejora aún más la vista.'),
('Observador +', 3, 'Evolución de Observador', 'Permite a la vista observar cosas a mayor distancia y denotar puntos débiles con más facilidad.'),
('Olfato', 1, null, 'Aumenta la capacidad de olfato del jugador.'),
('Olfato de Sabueso', 2, 'Evolución de Olfato', 'Permite diferenciar olores e incluso, rastrear mediante el mismo.'),
('Audición', 1, null, 'Aumenta la capacidad de audición del jugador.'),
('Escucha', 2, 'Evolución de Audición', 'Permite escuchar a mayor rango, además, poder oír voces/conversaciones son voz y sonidos bajos.'),
('Juegos', 1, null, 'Confiere el conocimiento sobre juegos y sus mecánicas.'),
('Afinidad con Animales', 1, null, 'Los animales no te detectan como un peligro.'),
('Afinidad con Monstruos', 2, 'Evolución de Afinidad con Animales', 'Los animales ahora podrán seguirte. Los monstruos no te atacarán instintivamente al inicio.'),
('Encantador de Bestias', 3, 'Evolución de Afinidad con Monstruos', 'Los monstruos y animales no te ven como un peligro, tienes tiradas de CHR contra esos seres con bonificaciones.'),
('Costura', 1, null, 'Confiere conocimiento de costura.'),
('Sastrería', 2, 'Evolución de Costura', 'Permite la creación de ropaje de forma más rápida. Además, sabes cómo utilizar diversos materiales.'),
('Orientación', 1, null, 'Permite tener noción de tu ubicación geográfica.'),
('Orientación Avanzada', 3, 'Evolución de Orientación', 'Sabes tu orientación, si estás en el norte, sur, etc. Además, reduce los efectos negativos tras estar inconsciente.'),
('Pickpocket', 1, null, 'Permite saber cómo crear una ganzúa y utilizarla para abrir algunos tipos de cerraduras básicas / no complejas.'),
('Pickpocket +', 2, 'Evolución de Pickpocket', 'Ahora puedes abrir cerraduras más complejas.'),
('Sigilo', 1, null, 'Permite mantener un perfil bajo para pasar desapercibido más fácil.'),
('Sigilo +', 2, 'Evolución de Sigilo', 'Permite esconderse fácilmente en el entorno.'),
('Campesino', 1, null, 'Sabes cómo sembrar y cosechar productos de la tierra.'),
('Granjero', 2, 'Evolución de Campesino', 'Tienes conocimientos sobre el terreno circundante, siendo capaz de utilizarlo a tu favor con tu inteligencia.'),
('Joyero', 1, null, 'Confiere conocimiento sobre el valor de los accesorios, cosméticos y joyas, siendo capaz de tasarlas.'),
('Salto', 1, null, 'Aumenta la capacidad de salto del personaje.'),
('Salto +', 2, 'Evolución de Salto', 'Aumenta bastante la capacidad de salto, además, elimina el daño de caída que reciba el personaje.'),
('Performance', 1, null, 'Permite la actuación básica de un acto sea cual sea la índole.'),
('Performance +', 2, 'Evolución de Performance', 'Aumenta la credibilidad/atractivo de la actuación en escena.'),
('Performance ++', 3, 'Evolución de Performance +', 'Permite la ejecución totalmente creíble y atractiva del acto. Cautivando a los observadores.'),
('Canto', 1, null, 'Permite conocimiento básico sobre el canto.'),
('Canto +', 2, 'Evolución de Canto', 'Permite el conocimiento sobre entonación y notas musicales.'),
('Cantante', 3, 'Evolución de Canto +', 'Cautiva el corazón con las canciones o melodías salidas de la boca del personaje.'),
('Baile', 1, null, 'Permite el conocimiento básico sobre el baile.'),
('Baile +', 2, 'Evolución de Baile', 'Los pasos son dados con más coordinación y ritmo, mejorando la observación del mismo.'),
('Bailarín', 3, 'Evolución de Baile +', 'Cautivas con tus movimientos en la pista de baile, permitiendo entrar en sintonía con tu pareja de baile.'),
('Montar', 1, null, 'Permite saber montar animales pequeños / básicos.'),
('Montar +', 2, 'Evolución de Montar', 'Permite saber montar animales/monstruos más grandes de tamaño.'),
('Montar ++', 3, 'Evolución de Montar +', 'Permite saber montar incluso bestias.'),
('Comedia', 1, null, 'Permite realizar chistes con gracia básica.'),
('Cómico', 2, 'Evolución de Comedia', 'Los chistes y el sentido del humor son más graciosos.'),
('Comediante', 3, 'Evolución de Cómico', 'El sentido del humor cambia según la persona y llega a provocar la risa.'),
('Manejo Emocional', 1, null, 'Permite el control básico de emociones propias.'),
('Manejo Emocional +', 2, 'Evolución de Manejo Emocional', 'Permite controlar las emociones en distintas situaciones.'),
('Corazón Domador', 3, 'Evolución de Manejo Emocional +', 'Permite incluso hacerte crear una mentira propia para cambiar o mantener las emociones, asimismo como son percibidas.'),
('Cooperación', 1, null, 'Aumenta ligeramente la sensación de confianza y trabajo en equipo del jugador.'),
('Cooperación +', 2, 'Evolución de Cooperación', 'Aumenta aún más la confianza y el trabajo en equipo entre el jugador y su equipo.'),
('Resonador', 3, 'Evolución de Cooperación +', 'Aumenta la confianza y la amistad en equipo, incluso haciendo más sencillo el desarrollo y uso de una [Resonancia].'),
('Aprendizaje Rápido', 2, null, 'Aprendes de forma más rápida.'),
('Entendimiento', 4, 'Evolución de Aprendizaje Rápido', 'Permite aprender un conocimiento tras practicarlo diariamente un número determinado de veces.'),
('Percepción', 2, null, 'Permite percibir la energía del entorno.'),
('Percepción +', 3, 'Evolución de Percepción', 'Permite percibir energías, auras e intenciones más fácilmente.'),
('Intimidación', 2, null, 'Permite intimidar a animales pequeños y personas por debajo del nivel 1 [No Aventureros].'),
('Intimidante', 3, 'Evolución de Intimidación', 'Permite intimidar a personajes o NPCs menores a tu nivel.'),
('Feroz', 4, 'Evolución de Intimidante', 'Emites un aura intimidante en general, puedes tirar dados de intimidación sin restricción, obteniendo bonos según el objetivo.'),
('Supervivencia', 2, null, 'Otorga conocimientos básicos de supervivencia: como saber hacer fogatas, crear una carpa improvisada, etc.'),
('Sobreviviente', 4, 'Evolución de Supervivencia', 'Permite que cualquier ataque "fulminante" te deje a 1 de HP. Tiene sus detalles.'),
('Conocedor de Armas', 2, null, 'Confiere el conocimiento básico sobre el uso de armas para usarlas sin penalidad.'),
('Maestro de Armas', 4, 'Evolución de Conocedor de Armas', 'Permite utilizar con un nivel de [0.5%] la utilización de armas designadas con su entrenamiento necesario.'),
('Voluntad', 3, null, 'El jugador reduce la probabilidad de ser poseído o que tomen el control del mismo mediante su fuerza mental.'),
('Instinto Sobrenatural', 2, null, 'Permite percibir fantasmas y observar espíritus.'),
('Contacto del más allá', 3, 'Evolución de Instinto Sobrenatural', 'Puedes percibir el aura y energía de las personas, así como de los ya fallecidos.'),
('Médium', 4, 'Evolución de Contacto del más allá', 'Permite hablar con los espíritus y poder contactarlos con mayor facilidad, así como su invocación en tu propio cuerpo.'),
('Ambidiestro', 2, null, 'Eres ambidiestro.'),
('Dual Wield', 3, 'Evolución de Ambidiestro', 'Permite la utilización de armas en ambos brazos sin penalidad en el uso y ejecución.'),
('Estropear', 2, null, 'Permite conocimientos básicos sobre cómo estropear objetos.'),
('Estropear +', 3, 'Evolución de Estropear', 'Permite estropear objetos más complejos y poco conocidos.'),
('Destructor', 4, 'Evolución de Estropear +', 'Permite destruir objetos y mecanismos raros e incluso incompletos.'),
('Resiliencia', 2, null, 'Permite superarse un poco mejor tras alguna adversidad.'),
('Resiliencia +', 3, 'Evolución de Resiliencia', 'Permite superar mejor alguna adversidad.'),
('¡No me rendiré!', 4, 'Evolución de Resiliencia +', 'Permite apreciar las desgracias de las adversidades para seguir adelante.'),
('Conocimiento', 2, null, 'Permite el conocimiento en uno de estos ámbitos: Religión, Geográfico, Mecanismo, Dungeon, Anatomía e Historia'),
('Conocimiento de Religión', 3, 'Evolución de Conocimiento', 'Tienes nociones sobre la religión a nivel intermedio.'),
('Conocimiento de Religión +', 4, 'Evolución de Conocimiento de Religión', 'Conoces a profundidad las religiones del mundo.'),
('Conocimiento Geográfico', 3, 'Evolución de Conocimiento', 'Tienes conocimientos sobre diversas partes del mundo.'),
('Conocimiento Geográfico +', 4, 'Evolución de Conocimiento Geográfico', 'Tienes conocimientos específicos de la geografía del mundo, además, eres capaz de recordar ubicaciones con facilidad.'),
('Conocimiento de Mecanismos', 3, 'Evolución de Conocimiento', 'Tienes conocimiento acerca de ciertos mecanismos más avanzados.'),
('Conocimiento de Mecanismos +', 4, 'Evolución de Conocimiento de Mecanismos', 'Eres capaz de entender rápidamente mecanismos antiguos y complejos con facilidad.'),
('Conocimiento de Dungeon', 3, 'Evolución de Conocimiento', 'Tienes conocimiento sobre algunas dungeons.'),
('Conocimiento de Dungeon +', 4, 'Evolución de Conocimiento de Dungeon', 'Sabes cómo funcionan las dungeons que visitas, además, eres capaz de decirlo en caso de que no lo sepas.'),
('Conocimiento de Anatomía', 3, 'Evolución de Conocimiento', 'Tienes conocimiento sobre el cuerpo de animales, monstruos y bestias.'),
('Conocimiento de Anatomía +', 4, 'Evolución de Conocimiento de Anatomía', 'Tienes el conocimiento del cuerpo de otras razas, así como sus órganos y puntos vitales.'),
('Conocimiento de Historia', 3, 'Evolución de Conocimiento', 'Recuerdas bastante bien la historia del mundo y la personal.'),
('Conocimiento de Historia +', 4, 'Evolución de Conocimiento de Historia', 'Tienes conocimientos de sucesos de un pasado muy lejano, así como una buena memoria para recordarlos y asociarlos a la actualidad.')
) as d (nombre, peso, requisito, efecto)
on conflict (nombre) do update
set peso = excluded.peso, requisito = excluded.requisito, efecto = excluded.efecto
where public.fits.tipo = 'natural';

-- La regla, en Mecánicas, Reglas, Fits
update public.paginas set contenido = contenido || E'\n\n' ||
'Los naturales cuestan su peso en puntos. Algunos son la evolución de otro, pero no hace falta tener el anterior: uno de peso 3 cuesta 3 puntos, no 6.'
where slug = 'fits' and tipo = 'regla' and contenido not like '%Los naturales cuestan%';

-- En la Crónica no salen los 99, uno a uno
delete from public.cambios where tabla = 'fits' and cuando = now();

select peso, count(*) as fits from public.fits
where tipo = 'natural' group by peso order by peso;
