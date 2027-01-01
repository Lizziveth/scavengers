-- 26. Los 22 elementos y las 42 fusiones en Mecánicas, el buscador y el Panel GM.
-- Se puede ejecutar más de una vez: no cambia las descripciones que ya estén
alter table public.paginas drop constraint if exists paginas_tipo_check;
alter table public.paginas add constraint paginas_tipo_check
check (tipo in ('regla', 'estado', 'termino', 'portada', 'elemento', 'fusion'));

do $$
declare
  vista text := pg_get_viewdef('public.panel'::regclass);
  buscador text := rtrim(pg_get_viewdef('public.indice'::regclass), ';');
  cronica text := pg_get_functiondef('privado.apunta()'::regprocedure);
begin
  -- En la lista del Panel GM, con su categoría y su dirección
  if vista not like '%mecanicas/elementos%' then
    vista := regexp_replace(vista, '(ELSE ''Portadas''::text)',
      'WHEN ''elemento''::text THEN ''Elementos''::text
      WHEN ''fusion''::text THEN ''Elementos''::text \1');
    vista := regexp_replace(vista,
      '(WHEN ''termino''::text THEN \(?''/mecanicas/glosario#''::text)',
      'WHEN ''elemento''::text THEN
      ''/mecanicas/elementos?ver=''::text || substr(paginas.slug, 10)
      WHEN ''fusion''::text THEN
      ''/mecanicas/elementos#''::text || substr(paginas.slug, 8) \1');
    execute 'create or replace view public.panel with (security_invoker = true) as '
    || vista;
  end if;
  -- En el buscador y en las vistas previas
  if buscador not like '%mecanicas/elementos%' then
    execute 'create or replace view public.indice with (security_invoker = true) as '
    || buscador || ' union all
    select 2, ''elemento'', nombre, null, nullif(contenido, ''''), null,
    case tipo when ''elemento'' then ''Elemento'' else ''Fusión'' end,
    case tipo when ''elemento''
    then ''/mecanicas/elementos?ver='' || substr(slug, 10)
    else ''/mecanicas/elementos#'' || substr(slug, 8) end, ''{}''::jsonb,
    privado.sin_tildes(nombre),
    privado.sin_tildes(concat_ws('' '', nombre, contenido))
    from public.paginas where tipo in (''elemento'', ''fusion'')';
  end if;
  -- En la Crónica, en su propio apartado y no en el Glosario
  if cronica not like '%''elemento''%' then
    execute replace(cronica, 'when ''estado'' then ''Estados alterados'' else',
      'when ''estado'' then ''Estados alterados''
      when ''elemento'' then ''Elementos'' when ''fusion'' then ''Elementos'' else');
  end if;
end $$;

insert into public.paginas (slug, tipo, nombre, orden, resumen, contenido, niveles)
values ('portada-elementos', 'portada', 'Elementos', 9,
'Qué gana a qué, y las 42 fusiones', '', '[]')
on conflict (slug) do nothing;
insert into public.paginas (slug, tipo, nombre, orden, contenido) values
('elemento-fuego', 'elemento', 'Fuego', 0, ''),
('elemento-agua', 'elemento', 'Agua', 1, ''),
('elemento-viento', 'elemento', 'Viento', 2, ''),
('elemento-tierra', 'elemento', 'Tierra', 3, ''),
('elemento-rayo', 'elemento', 'Electricidad', 4, ''),
('elemento-planta', 'elemento', 'Planta', 5, ''),
('elemento-luz', 'elemento', 'Luz', 6, ''),
('elemento-oscuridad', 'elemento', 'Oscuridad', 7, ''),
('elemento-veneno', 'elemento', 'Veneno', 8, ''),
('elemento-estelar', 'elemento', 'Estelar', 9, ''),
('elemento-gravedad', 'elemento', 'Gravedad', 10, ''),
('elemento-tiempo', 'elemento', 'Tiempo', 11, ''),
('elemento-neutro', 'elemento', 'Neutro', 12, ''),
('elemento-espiritual', 'elemento', 'Espiritual', 13, ''),
('elemento-psiquico', 'elemento', 'Psíquico', 14, ''),
('elemento-radiante', 'elemento', 'Radiante', 15, ''),
('elemento-necrotico', 'elemento', 'Necrótico', 16, ''),
('elemento-stasis', 'elemento', 'Stasis', 17, ''),
('elemento-wakfu', 'elemento', 'Wakfu', 18, ''),
('elemento-arcoiris', 'elemento', 'Arco Iris', 19, ''),
('elemento-sombra', 'elemento', 'Sombra', 20, ''),
('elemento-sagrada', 'elemento', 'Holy', 21, ''),
('fusion-vapor', 'fusion', 'Vapor', 0,
'El vapor es un estado gaseoso permite aumentar la temperatura con vapor a un cuerpo, para generar energía o fuerza de diferente estadísticas. Mediante este elemento, también, se puede generar más calor en la zona o en un objetivo, sobresaturándolo. Además, permite traspasar el calor mediante este método, y, permite la generación y formación de geysers.'),
('fusion-emberstream', 'fusion', 'Emberstream', 1,
'Un fenómeno caótico donde ráfagas de viento ardiente y llamas furiosas se combinan, formando tornados de fuego que arrasan con todo a su paso. Este elemento combina la velocidad y la fuerza del viento con el poder destructivo del fuego, generando explosiones y tormentas abrasadoras.'),
('fusion-obsidiana', 'fusion', 'Obsidiana', 2,
'Un sólido material de mucha dureza creado tras unir el elemento fuego y tierra. Este elemento es muy útil para la creación de diferentes estructuras y armas de filo en combate, debido a su afilado filo natural. Al ser bastante duro, no puede ser roto a no ser que se ejecute con demasiada fuerza.'),
('fusion-thundraze', 'fusion', 'Thundraze', 3,
'Este elemento tiene la capacidad de generar un fuego invisible que surge del calentamiento extremo de una región del aire mediante descargas eléctricas controladas. Al introducir una corriente eléctrica intensa en una zona específica, las partículas de aire comienzan a vibrar y chocar entre sí a velocidades altísimas, generando fricción. Este proceso incrementa la temperatura del aire a niveles tan elevados que provoca una combustión espontánea, sin necesidad de un combustible visible. El resultado es una llama intangible y transparente, alimentada únicamente por las propiedades físicas de la electricidad y el aire.'),
('fusion-cindrith', 'fusion', 'Cindrith', 4,
'Un elemento que representa la unión de la vida vegetal y el fuego, donde las plantas pueden crecer en medio de las llamas o incluso generar calor extremo como parte de su desarrollo. Este elemento destaca por su capacidad de regenerar y consumir al mismo tiempo. Las plantas ígneas arden sin ser destruidas, liberando calor, luz y un aura abrasadora a su alrededor.'),
('fusion-pureza', 'fusion', 'Pureza', 5,
'Con el elemento pureza, el portador gana la habilidad de purificar lo que su luz toque, permitiendo negar estados alterados tanto positivos como negativos. Además, alcanza la pureza propia, siendo capaz de potenciar y mejorar sus habilidades, llegando a un potencial totalmente nato de la propia habilidad. Obviamente, también utilizando la pureza, puedes purificar tus emociones, entrando en un estado mental que te haga calmarte.'),
('fusion-infierno', 'fusion', 'Infierno', 6,
'Daño, malus'),
('fusion-solar', 'fusion', 'Solar', 7,
'Daño, agilidad'),
('fusion-flamberge', 'fusion', 'Flamberge', 8,
'Una llama de color rosa que perdura en el tiempo. Es un tipo de fuego especial que a voluntad del usuario, puede arder sin causar daño, acumulando el daño hasta que se decida hacer efecto. Tiene usos comunes del fuego y otros del elemento tiempo.'),
('fusion-ablacon', 'fusion', 'Ablacón', 9,
'Un fuego comprimido por fuerzas gravitacionales que aumenta su intensidad y capacidad destructiva. Las llamas no solo queman, sino que aplastan con su peso, creando un efecto devastador en el entorno. Este elemento puede formar esferas incandescentes, agujeros ardientes o campos gravitacionales abrasadores.'),
('fusion-niebla', 'fusion', 'Niebla', 10,
'Es bastante similar en forma al elemento Vapor, sin embargo, este tiene fines más ópticos y de ilusión. Se manifiesta como una capa de niebla propiamente dicha, que puede alterar la percepción de las personas.'),
('fusion-madera', 'fusion', 'Madera', 11,
'Defensa, daño'),
('fusion-tormenta', 'fusion', 'Tormenta', 12,
'Daño'),
('fusion-musgo', 'fusion', 'Musgo', 13,
'Ralentización, control'),
('fusion-prisma', 'fusion', 'Prisma', 14,
'Puede proyectar destellos resplandecientes a través de superficies líquidas, amplificar la energía de la luz mediante refracción, o manipular el espectro luminoso para crear fenómenos visuales y efectos devastadores o protectores.'),
('fusion-osculmar', 'fusion', 'Osculmar', 15,
'Crear "mareas del olvido" que despojan a los enemigos de sus memorias, erosionar estructuras o seres con tiempo acelerado, o invocar "corrientes del vacío" que arrastran a los enemigos. Generar "mares de sombra" que envuelven áreas en oscuridad líquida con propiedades refractantes.'),
('fusion-lunar', 'fusion', 'Lunar', 16,
'Daño, regen'),
('fusion-aeternis', 'fusion', 'Aeternis', 17,
'Este elemento puede ser utilizado para detener el tiempo en un área, desviarlo o retrocederlo para cambiar la situación a favor del usuario. Esta agua tiene la capacidad de absorber momentos en el tiempo. El agua puede ser usada para detener el paso del tiempo en ciertas áreas o acelerarlo, permitiendo cambios rápidos en la narrativa o el combate. Funciona como un reloj vivo, permitiendo al usuario manipular el tiempo en intervalos pequeños y calculados.'),
('fusion-torbellino', 'fusion', 'Torbellino', 18,
'Acumular, atrapar'),
('fusion-polvo', 'fusion', 'Polvo', 19,
'Defensas bajas, inmunidad'),
('fusion-thundra', 'fusion', 'Thundra', 20,
'El viento puede concentrar la electricidad en espacios específicos creando puntos de alta tensión donde la electricidad se acumula y se descarga de forma devastadora. El usuario puede manipular estos puntos de tensión para liberar explosiones eléctricas dirigidas por las corrientes de viento, haciendo que las descargas sean aún más destructivas y precisas.'),
('fusion-polen', 'fusion', 'Polen', 21,
'Las plantas pueden liberar polen o esporas que se transportan por el viento, causando efectos curativos o hipnóticos al afectar los sentidos de aquellos que lo inhalan. Este elemento podría usarse tanto para atacar como para curar, dependiendo de la naturaleza de las plantas involucradas. Este elemento permite que el viento impulse la germinación y el crecimiento de vides, ramas y arbustos que se expanden rápidamente, cubriendo áreas enteras.'),
('fusion-aurora', 'fusion', 'Aurora', 22,
'El elemento Aurora encapsula la belleza y el poder de los fenómenos lumínicos en la atmósfera. Es una energía brillante y fluida que danza como una aurora boreal, combinando la velocidad y libertad del viento con la iluminación deslumbrante de la luz. Este elemento tiene un enfoque tanto ofensivo como defensivo, con un toque místico que inspira a aliados y confunde a enemigos.'),
('fusion-veloth', 'fusion', 'Veloth', 23,
'Un viento que lleva consigo ecos de sombras. Este elemento se manifiesta como un sonido aterrador que paraliza a quienes lo escuchan, dejando tras de sí un rastro de oscuridad tangible. Además, en forma de viento no son detectables a simple vista, pero desgarran todo a su paso con una fuerza imperceptible. Este elemento es usado para sembrar miedo y provocar un ambiente de desolación.'),
('fusion-magnetismo', 'fusion', 'Magnetismo', 24,
''),
('fusion-flor', 'fusion', 'Flor', 25,
'Permite la manipulación y creación de diversos tipos de flores que se usan con fines puramente defensivos. Se pueden crear de varios tipos, brindando de esta forma varias resistencias e inmunidades al portador o sus allegados.'),
('fusion-holius', 'fusion', 'Holius', 26,
'Das vida a una tierra iluminada que puede transformarse en una superficie radiante capaz de curar, iluminar o proporcionar energía extra a las criaturas que habitan en ella. Puede ser utilizado para impulsar la agricultura, hacer crecer bosques lumínicos o simplemente crear zonas seguras donde los aliados se recuperan bajo la luz de la tierra.'),
('fusion-videntra', 'fusion', 'Videntra', 27,
'Combinas la capacidad de crear sombras de la tierra con la habilidad de sumir áreas en oscuridad total. Los terrenos se cubren con una capa oscura que permite al usuario desmaterializar las formaciones de tierra o hacer que desaparezcan bajo la sombra. Este elemento también puede ser utilizado para crear portales o abismos donde la oscuridad y la tierra se fusionan para formar agujeros que destruyen todo a su paso.'),
('fusion-hidrolimo', 'fusion', 'Hidrolimo', 28,
'Similar a las arenas movedizas, es un elemento único centrado en la defensa. El usuario puede manipular una tierra especial similar a un líquido no newtoniano que puede absorber y devolver ataques.'),
('fusion-neon', 'fusion', 'Neón', 29,
'Se manifiesta un gas de color naranja que tiene propiedades eléctricas. Además, inmuniza por completo cualquier estado de [Invisible] al ser usado sobre el campo. Esta habilidad al concentrar el gas, se puede usar de forma ofensiva o venenosa al tener tener como base el elemento rayo.'),
('fusion-centella', 'fusion', 'Centella', 30,
'Daño'),
('fusion-fulgorion', 'fusion', 'Fulgorion', 31,
'Se manifiesta como un conjunto de corrientes eléctricas que emulan la forma y el movimiento de una nebulosa en el espacio. Su apariencia etérea y danzante lo convierte en un elemento tan bello como destructivo. Este poder está diseñado para ser tanto ofensivo como utilitario, aprovechando su capacidad para abarcar áreas amplias y generar efectos secundarios al impactar.'),
('fusion-fotosintesis', 'fusion', 'Fotosíntesis', 32,
'Regeneración'),
('fusion-vidrano', 'fusion', 'Vidrano', 33,
'Plantas oscuras que sólo brotan en momentos de gran desesperación o sufrimiento. Pueden drenar la luz y la energía de los cuerpos vivos, formando un círculo de energía oscura alrededor del usuario. Estas plantas pueden usarse tanto para sanar como para infligir daño a sus enemigos, dependiendo de cómo se maneje la oscuridad. Son extremadamente venenosas o tienen propiedades parasitarias, pudiendo incluso conectar sus raíces a la energía vital de los seres vivos para alimentarse.'),
('fusion-galaxea', 'fusion', 'Galaxea', 34,
'Plantas que se expanden en forma de espirales que imitan la forma de las galaxias. Pueden emitir destellos de energía estelar que explotan en pequeñas explosiones de luz y calor, y sus raíces pueden almacenar la energía para liberar grandes cantidades de poder cuando sea necesario. Sus raíces pueden manipular el espacio-tiempo en su área inmediata, creando efectos que ralentizan a los enemigos o aceleran la curación de los aliados.'),
('fusion-eonsap', 'fusion', 'Eonsap', 35,
'Una sustancia líquida derivada de la savia de los árboles, capaz de alterar la percepción temporal de quien la ingiera o la absorba. El Eonfluid permite al ser vivo percibir el tiempo de manera diferente, acelerando o ralentizando su envejecimiento o su habilidad para sanar.'),
('fusion-eclipse', 'fusion', 'Eclipse', 36,
'Los usuarios de Eclipse pueden también invocar una "zona de eclipse" donde las energías opuestas luchan entre sí, causando un daño constante y desequilibrio a cualquiera atrapado en su interior. Inmune al elemento Luz y Oscuridad. Este poder permite invocar fenómenos de dualidad, como llamas oscuras que emiten luz o sombras que iluminan. Los usuarios del elemento Eclipse son maestros en confundir a sus oponentes, con ataques que oscilan entre el daño luminoso y el drenaje sombrío, y habilidades que desafían la percepción del entorno. Los ataques de este elemento combinan el poder abrasador de la luz con el frío letal de la oscuridad.'),
('fusion-radiance', 'fusion', 'Radiance', 37,
'Capaz de crear o manipular estrellas en miniatura. Este elemento podría manifestarse como esferas de luz concentrada que explotan en llamas cósmicas, o proyectar rayos cegadores que no solo desintegran lo oscuro, sino que también fortalecen la conexión entre el portador y el universo, aumentando sus habilidades cósmicas o psíquicas.'),
('fusion-genesis', 'fusion', 'Génesis', 38,
''),
('fusion-starshade', 'fusion', 'Starshade', 39,
'Un elemento que combina la intensidad de una estrella moribunda con la negrura de la oscuridad. Shadowflare tiene el poder de crear llamaradas oscuras que afectan la luz y el espacio a su alrededor. Este poder podría permitir la creación de explosiones de energía oscura. Los usuarios de este poder podrían conjurar esferas de energía negra que imitan la esencia de los agujeros negros, donde el tiempo y la luz se distorsionan.'),
('fusion-apocalipsis', 'fusion', 'Apocalipsis', 40,
''),
('fusion-vacio', 'fusion', 'Vacío', 41,
'')
on conflict (slug) do nothing;
notify pgrst, 'reload schema';

select tipo, count(*) from public.paginas
where tipo in ('elemento', 'fusion') group by tipo order by tipo;
