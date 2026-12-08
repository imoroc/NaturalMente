# Ilustraciones de los juegos

El inventario conserva las referencias de estilo y contenido. Los 14 cromos de la sección 18, los siete animales de «Cada uno a su hogar», las cinco portadas señaladas para rehacer y los cinco fondos de «Cuida la reserva» ya tienen WebP. También se completaron las fases de «¿Huevo o barriga?», con el saltamontes adulto reutilizado, y los ejemplares nuevos de «Polen y semillas viajeras».

## Estilo común

Copia este texto al principio de cada petición y añade después la descripción del dibujo:

> Ilustración infantil para una app educativa de primaria. Dibujo a mano con contorno marrón oscuro grueso y redondeado, relleno con textura suave de lápiz de color, colores cálidos y alegres, formas sencillas y amables. Fondo totalmente transparente, sin marco, sin texto ni letras. Un único elemento o escena pequeña centrada, con un poco de suelo o hierba debajo si hace falta. Formato cuadrado.

Como referencia del estilo sirven `assets/cromos/abeja-polen.webp`, `assets/cromos/empatia.webp` y `assets/cromos/hoja-caduca.webp`.

**Formato del fichero:** WebP con transparencia, 460 × 460 px, de unos 40 KB como máximo.

## Lo que falta por generar

Estado de los WebP revisado contra `assets/` y el código. Las secciones indicadas conservan las descripciones. Los recursos pendientes se siguen dibujando con código.

Las 27 tarjetas de dificultad que faltaban en los selectores de «Polen y semillas viajeras», «Los árboles y las estaciones», «Del huerto a la mesa», «Cada pieza en su sitio», «Árbol, arbusto o hierba», «Un plato que cuida», «¿Cómo me siento?», «Así empieza una vida» y «Herbario desmontable» reutilizan ilustraciones existentes.

**La reserva (animales)**

- [x] **Cromos rehechos (2):** `herbivoro` y `pico-garra` (sección 22).
- [x] **Animales nuevos de «Cada uno a su hogar» (7):** `fenec-desierto`, `oso-polar`, `escorpion-desierto`, `foca-hielo`, `perezoso-selva`, `morsa-hielo`, `escarabajo-niebla` → `assets/ilustraciones/retos/<id>.webp` (sección 3).
- [x] **Guardas de la reserva:** los cuatro mapas, las 16 fichas, las 12 medidas y los fondos y dibujos de los estados resueltos ya usan WebP (sección 4).
- [x] **Monta el ecosistema:** fondo del claro, escenas de la red y del equilibrio, 8 recursos, seres de la red, 5 sucesos y el visón americano (sección 5).
- [ ] **¿Vivo o no vivo?:** el parque, las vistas al microscopio y los emblemas de los reinos son opcionales. `vivo-alga` ya tiene WebP (sección 6).
- [x] **¿Cómo respira?:** los animales, las seis cajas y las 21 vistas de la lupa usan WebP (sección 7).
- [x] **¿Huevo o barriga?:** `pollito`, `gallina`, `cachorro`, `perro`, `huevo-gallina`, `huevos-saltamontes`, `ninfa`, `tiburon`, `ovoviviparo` → `assets/ilustraciones/nacimiento/<id>.webp`. El saltamontes adulto reutiliza `assets/ilustraciones/retos/saltamontes-prado.webp` (sección 20).
- [ ] **Picos, dientes y huellas y Grupos de animales:** ya tienen los seis picos o dientes de Medio y las seis vistas de rayos X de Fácil, respectivamente. Quedan las demás vistas y las escenas de temperaturas (sección 21).
- [x] **Carrera de relevos:** los seis tramos, la calle del rival y el arco de meta tienen WebP (sección 23).
- [x] **Explorar, «La reserva viva»:** el paisaje de fondo (sección 26).
- [x] **Tarjetas de dificultad de la Reserva:** las de «Monta el ecosistema» salen de la sección 5. `temp-sangre` ya tiene WebP (sección 27).
- [x] **Portadas rehechas:** `assets/mundos/hogar.webp` (sección 3), `assets/mundos/grupos.webp` (sección 21), y las de Carrera de relevos, Explora el cuerpo y El laboratorio de la luz (sección 17).

**El invernadero (plantas)**

- [x] **Cromos rehechos (2):** `transpiracion` (sección 13) y `recursos-plantas` (sección 19).
- [x] **El laboratorio de la luz:** 15 WebP para los tres niveles y sus tarjetas de dificultad (sección 10).
- [x] **Laboratorio de germinación:** 31 WebP para los tres niveles y sus tarjetas de dificultad (sección 11).
- [x] **El viaje de la savia:** 15 WebP para los tres niveles y sus tarjetas de dificultad (sección 13).
- [ ] **Del huerto a la mesa** (sección 19).
- [x] **La película de la planta:** 18 fotogramas para Fácil y Medio (sección 25), y cuatro madres, doce piezas y cuatro hijas para el vivero de Difícil (sección 15).
- [x] **Explorar, «El jardín del invernadero»:** el paisaje de fondo (sección 26).
- [ ] **Polen y semillas viajeras:** primeros planos de la lupa. Los ejemplares `bellota-ardilla`, `trigo-espiga` y `enebro-galbulo` ya tienen WebP (sección 28).

**Dentro de mí (cuerpo humano)**

- [x] **Cromo rehecho:** `aparato-excretor` (sección 12).
- [x] **Explora el cuerpo:** 7 escenas y 4 piezas del brazo articulado (secciones 16 y 24).
- [x] **Las defensas del cuerpo:** 17 WebP para sus objetos, escenas y alumnos (sección 8).
- [x] **Los cinco sentidos:** 13 WebP nuevos para los experimentos y el recorrido nervioso (sección 14).
- [x] **El viaje de la sangre:** 21 WebP de juego y la portada rehecha (sección 12).
- [x] **Un día con Natu:** ocho escenas, cuatro iconos nuevos, tres reutilizados y la esfera del reloj (sección 9).
- [x] **Explorar, «El cuerpo por dentro»:** el paisaje de fondo (sección 26).

También están hechos los 11 cromos de la sección 1, las 14 situaciones de la sección 2 y los seis hábitats de la sección 3.

## 1. Cromos (11)

- **Dónde:** `assets/cromos/<id>.webp`.
- **Para añadir otro cromo:** registrar el id en `_cromosConWebp` en `lib/ui/arte_webp.dart` y poner `"arteCromo": true` en su ficha de `content/catalog.json`.

| id | Juego | Qué dibujar |
| --- | --- | --- |
| `partes-del-cuerpo` | Explora el cuerpo | Un niño de pie, de frente, con la cabeza, el tronco, los brazos y las piernas bien marcados por colores suaves distintos. |
| `huesos-articulaciones` | Explora el cuerpo | Un esqueleto infantil simpático, de pie, saludando, con las rodillas y los codos marcados con un círculo. (Ya está hecho; si se rehace, que se vea también el bíceps del brazo que saluda y el corazón detrás de las costillas.) |
| `partes-de-la-celula` | Explora el cuerpo | Una célula redonda vista al microscopio: borde (membrana) rosado, interior (citoplasma) gelatinoso y un núcleo morado en el centro. |
| `semilla-brote-planta` | La película de la planta | Tres momentos en fila sobre la tierra: una semilla, la misma semilla con un brote y una plantita con dos hojas. |
| `ciclo-de-la-planta` | La película de la planta | Ciclo circular con flechas: semilla, planta que crece, flor y fruto con semillas. |
| `planta-y-luz` | El laboratorio de la luz | Dos macetas juntas: una al sol, verde y fuerte; otra en una caja oscura, pálida, amarilla y caída. |
| `crece-hacia-la-luz` | El laboratorio de la luz | Una maceta junto a una ventana, con el tallo doblado hacia los rayos de sol que entran por un lado. |
| `hoja-fabrica` | El laboratorio de la luz | Una hoja verde grande y sonriente bajo el sol, con gotas de agua que entran, un azucarillo dentro y burbujitas de oxígeno que salen. |
| `vuela-nada-anda` | Carrera de relevos | Un pájaro volando, un pez nadando y un caballo andando, juntos en una escena con cielo, agua y prado. |
| `formas-de-moverse` | Carrera de relevos | Una ardilla trepando un tronco, una rana saltando y una serpiente reptando. |
| `cuerpo-movimiento` | Carrera de relevos | Las alas de un pájaro, la aleta de un pez, las patas largas de un saltamontes y un caracol con su rastro de baba. |

## 2. Situaciones de «¿Cómo me siento?» (14)

- **Dónde:** `assets/ilustraciones/emociones/<id>.webp`.
- **Formato:** WebP cuadrado de 400 × 400 px. El juego recurre al icono durante la carga o si falta el recurso.
- **Cuidado:** la cara del niño no debe dar la respuesta. Que se entienda la situación y que sea el niño quien piense cómo se siente.

| id | Qué dibujar |
| --- | --- |
| `columpio` | Un parque con un columpio y un niño que se cuela delante de otro que esperaba en la fila. |
| `cumpleanos` | Una tarta con velas, globos y amigos con un regalo de sorpresa. |
| `tormenta` | Una ventana de noche con rayos y lluvia, y una cama con una manta. |
| `perro-perdido` | Una calle con un cartel de «se busca» con un perrito dibujado y una correa vacía en el suelo. |
| `libros-suelo` | Libros y cuadernos desparramados por el suelo de una clase. |
| `funcion-cole` | Un escenario de colegio con telón rojo y un disfraz colgado esperando. |
| `amiga-se-va` | Un coche cargado de cajas de mudanza y una niña diciendo adiós por la ventanilla. |
| `gana-partido` | Un balón entrando en la portería y un marcador que cambia en el último minuto. |
| `dibujo-roto` | Un dibujo de colores roto en dos trozos sobre un pupitre. |
| `equipo-solo` | Un patio de recreo con dos equipos formados y un niño apartado a un lado. |
| `examen` | Un pupitre con un examen, un lápiz y unas manos que tiemblan (líneas de movimiento). |
| `leer-en-voz-alta` | Un niño de pie en clase leyendo un libro y compañeros sentados mirándole. |
| `balon-quitado` | Un balón en manos de un niño que se aleja y otra niña que lo señala. |
| `ruidos-noche` | Una tienda de campaña de noche, con una linterna dentro y sombras de ramas fuera. |

## 3. Hábitats de «Cada uno a su hogar» (6)

Las tarjetas cargan el desierto, el mar, el polo, el bosque, la selva y el río desde `assets/ilustraciones/habitats/`. Los paisajes llenan el recuadro y representan el entorno sin dibujar a los animales que hay que colocar.

**Animales nuevos (7).** Cada nivel tiene ahora sus propios animales. Los siete ya tienen ilustración en `assets/ilustraciones/retos/<id>.webp`, de 100 × 100 y sin paisaje de fondo, para no dar la respuesta. Los pintores de `lib/ui/dibujos_nuevos_juegos/pintor_hogar.dart` se usan como respaldo:

| Id | Nivel | Qué dibujar |
| --- | --- | --- |
| `fenec-desierto` | Fácil | Un fénec de perfil, pequeño y color arena, con las orejas enormes, el hocico fino y la cola espesa con la punta oscura. |
| `oso-polar` | Fácil | Un oso polar de perfil caminando, blanco crema, con la cabeza alargada, las orejas pequeñas y la nariz negra. |
| `escorpion-desierto` | Medio | Un escorpión amarillo pálido visto de lado y un poco desde arriba, con las pinzas delante, ocho patas y la cola curvada con el aguijón. |
| `foca-hielo` | Medio | Una foca gris con manchas, tumbada, con las aletas y los bigotes. Puede llevar debajo un borde de hielo, sin paisaje. |
| `perezoso-selva` | Difícil | Un perezoso de tres dedos colgado boca abajo de una rama, con el antifaz oscuro, las garras en gancho y el pelo con un toque verdoso de algas. |
| `morsa-hielo` | Difícil | Una morsa sentada, marrón rosada, con los colmillos largos, el bigote espeso y las aletas delanteras. |
| `escarabajo-niebla` | Difícil | El escarabajo del Namib, negro y de patas largas, con el lomo levantado hacia la niebla y unas gotas de agua resbalando hacia la boca. Puede llevar un borde de duna y un poco de niebla. |

Los demás animales nuevos (`caballito-mar`, `ciervo-bellota`, `castor-ribera`, `salamandra-musgo`, `garza-charca` y `medusa-mar`) ya tienen ilustración.

**Portada (`assets/mundos/hogar.webp`).** El libro abierto muestra un zorro entrando en su madriguera, un pingüino junto al hielo y un camello en las dunas.

## 4. Guardas de la reserva (4 mapas y 28 fichas)

Cada hábitat y cada ficha usan WebP. Las fichas y medidas propias se guardan en `assets/ilustraciones/reserva/guarda-<id>.webp` (320 × 240 px). La encina, el hayedo y los conejos se toman de la biblioteca de animales y retos. `lib/ui/dibujos_guardas.dart` conserva el pintor de respaldo.

- **Mapas:** `assets/ilustraciones/reserva/mapa-<habitat>.webp`, apaisados (1200 × 820 px), sin animales ni elementos del juego, porque estos se colocan encima. La carpeta está declarada en `pubspec.yaml`.

| id | Qué dibujar |
| --- | --- |
| `mapa-monte` | Monte mediterráneo: lomas ocres con matorral, alguna encina y cielo despejado. |
| `mapa-bosque` | Bosque cantábrico de montaña: hayas y robles verdes, ladera húmeda. |
| `mapa-dehesa` | Dehesa: pradera amarilla con encinas sueltas de copa redonda. |
| `mapa-rio` | Río de montaña de agua clara que baja entre orillas verdes. |

- **Fichas del mapa** (apaisadas y con fondo transparente). Las amenazas y los elementos sanos comparten el mismo estilo para que el niño pueda reconocerlos por lo que representan.
  - Lince: carretera, madrigueras vacías, matorral, encina.
  - Oso: incendio, bolsas de basura abiertas, arándanos, hayedo.
  - Águila: cebo envenenado (un trozo de carne con un frasco), poste de la luz, conejos, árbol alto con nido.
  - Trucha: presa, tubería de aguas sucias, piedras del fondo, árboles de la orilla.
- **Medidas** (mismo formato): paso de fauna bajo una carretera, conejos sanos, zoo, vigilancia y cortafuegos, contenedor cerrado, comida en el monte, guarda con perro detector, fundas aislantes en un poste, árbol talado, escala para peces, depuradora, truchas de criadero.
- **Estados resueltos:** se reutilizan las ilustraciones de las medidas sobre las amenazas que las admiten. Se superponen los conejos existentes a las madrigueras y se muestran dos escenas específicas, `guarda-presa-escala.webp` y `guarda-vertido-depuradora.webp`, para que el niño vea qué ha cambiado en el río.

- **Fondo de «Cuida la reserva», Fácil** (`assets/ilustraciones/reserva/bosque-rio.webp`, 1200 × 860 px), con `PintorBosqueRio` como respaldo: un bosque con montañas al fondo, una encina grande a la izquierda, un pino a la derecha, un arbusto en el centro derecha y un río con orillas de arena y juncos que cruza la parte de abajo. Sin basura ni animales, que se colocan encima.

## 5. Monta el ecosistema

Los fondos y recursos usan WebP. La encina, la hierba verde, la piedra y los animales conocidos reutilizan imágenes de la app. Las fichas de sucesos de zorros se componen con el zorro existente. Se dibujan por separado las flechas de la red, los seres que cambian de cantidad y los efectos del clima.

- **Fondo del claro** (`assets/ilustraciones/claro/fondo.webp`, 1200 × 750 px): pradera con unos árboles al fondo, sin animales, sin sol ni charca (se añaden encima cuando el niño los da).
- **Escena de la red (Medio)** (`assets/ilustraciones/claro/red.webp`): el claro en vertical (4 : 5) con un hábitat para cada ser, sin los animales: ladera arriba a la izquierda que baja suave hasta la pradera, con la madriguera del zorro excavada en ella, una encina grande a la derecha con una rama para el búho, la madriguera del conejo en la pradera, el agujero del ratón entre las raíces de la encina, matas de hierba alta, hojarasca sobre el suelo, un tocón junto a las setas y, abajo, el suelo cortado con tierra, piedras, una lombriz y los hilos blancos y finos del micelio que salen de las setas y se ramifican hacia la hojarasca.
- **Escena del equilibrio (Difícil)** (`assets/ilustraciones/claro/equilibrio*.webp`): el claro en horizontal con la ladera y la madriguera de los zorros a la izquierda y un río a la derecha, en cuatro estaciones y en versión de sequía (cielo anaranjado, tierra agrietada y hierba seca). La hierba conviene por matas sueltas, para poder poner más o menos.
- **Recursos** (cuadrados, 240 × 240 px): sol, nube de lluvia, charca, mata de hierba, conejo, madriguera, piedra, bolsa de patatas fritas.
- **Seres de la red**: hierba verde y hierba pálida, encina con bellotas, hojas caídas y setas sobre la hojarasca. Los animales ya existen; el búho debe ser un búho real (orejas de plumas, ojos naranjas).
- **Sucesos** (para la tarjeta de cada uno; hoy se componen con los dibujos de los animales y una insignia, y la sequía con código): campo seco por la sequía, conejo enfermo (sin sangre ni sufrimiento), grupo de zorros llegando, zorro marchándose del claro, y una jaula de granja abierta con visones saliendo (especie invasora).
- **Visón americano** (`assets/ilustraciones/claro/vison.webp`): de perfil, cuerpo alargado marrón muy oscuro, patas cortas, cola larga y una mancha blanca en la barbilla.

## 6. ¿Vivo o no vivo?

Las cosas y muestras tienen ilustración en `assets/ilustraciones/vivo/`, incluida esta:

| id | Qué dibujar |
| --- | --- |
| `vivo-alga` | Un alga verde de una sola célula, ovalada, con un núcleo y dos flagelos para nadar, en una gota de agua. |

Hoy se dibujan con código en `lib/ui/escenas_vivo.dart`:

- **El parque del Fácil** (`PintorParqueVivo`, 4 : 3,7, sin las cosas que se tocan): cielo con sol, colinas con árboles lejanos, césped con matas de hierba y un camino de tierra que se aleja por el centro. Con su sitio para cada cosa: un banco de madera a la derecha del camino (el robot), un arriate de tierra abajo a la izquierda (la semilla), una flor grande blanca abajo a la derecha (la mariquita) y musgo al pie del árbol (la seta). El charco (`PintorCharco`) va sobre el camino; conviene dibujarlo en tres tamaños, del charco lleno a casi seco con vapor.
- **Lo que cambia con el tiempo**: la plantita que sale de la semilla en tres fases (`PintorBrote`), las flores rosas del árbol (`PintorFloresArbol`) y los huevos amarillos de la mariquita.
- **Las vistas al microscopio** (`PintorMicroscopioVivo`, redondas, a ×10 y a ×100): tejido de helecho con células como ladrillos, cloroplastos verdes y núcleo morado; hilos de champiñón (hifas) con tabiques y un núcleo en cada trozo; levaduras ovaladas con una yema; bacterias en bastón con un ovillo dentro y sin núcleo; un paramecio con forma de zapatilla, cilios, surco de la boca, núcleo y bolitas de comida; un alga ovalada con dos flagelos, un cloroplasto en copa, núcleo y mancha roja; tejido de mariquita con células redondeadas sin pared; y cubos de sal transparentes.
- **Los emblemas de los reinos** (`EmblemaReino`, redondos, 120 × 120 px): una boca que se come una hoja (animales), una hoja al sol (plantas), una seta soltando esporas (hongos), una célula con núcleo en una gota de agua (protoctistas), una célula en bastón con flagelo y sin núcleo (bacterias) y un cristal (no es un ser vivo).
- **Cómo se alimenta** (`PintorAlimentoVivo`, 80 × 80 px): el sol que da en una hoja, una boca que come, y gotitas de alimento que entran en un hilo.

## 7. ¿Cómo respira?

Los animales usan los dibujos que ya hay. Estos dos tienen WebP en `assets/ilustraciones/retos/`, con `PintorAnimalMarino` como respaldo:

| id | Qué dibujar |
| --- | --- |
| `ballena` | Una ballena azul de perfil nadando, con el vientre claro con surcos, la aleta y un chorro saliendo de los dos agujeros de la cabeza. |
| `tortuga-marina` | Una tortuga marina de perfil, nadando, con el caparazón marrón de placas, la cabeza verde y las aletas delanteras largas. |

La lupa usa 20 ilustraciones redondas en `assets/ilustraciones/lupa/respira-<animal>.webp`. La trucha reutiliza `assets/ilustraciones/retos/resp-branquias.webp` con las dos flechas del agua dibujadas encima. Se mantiene una animación de entrada, que se omite con movimiento reducido, y `PintorLupaRespira` sirve de respaldo:

- **Delfín y ballena:** el lomo asomando del agua con el agujero de la cabeza (dos en la ballena) y el chorro (en V en la ballena).
- **Tortuga marina:** la cabeza con escamas asomando del agua y el aire entrando por los dos agujeritos de la nariz.
- **Pingüino:** la cabeza y el pico con su agujerito, con vaho saliendo en el aire frío.
- **Murciélago:** la cara con las orejas grandes y la nariz, y el pecho peludo que sube y baja.
- **Peces (sardina, trucha y atún):** la cabeza bajo el agua, con la tapa de las branquias abierta y las láminas rojas; el agua entra por la boca y sale por detrás de la tapa.
- **Caballito de mar:** la cabeza con el hocico en tubo, la abertura detrás de la cabeza y el agua que entra y sale.
- **Pulpo:** el cuerpo blando con una ventana a la branquia en forma de pluma y el chorro que sale por el sifón.
- **Renacuajo:** la cabeza con los penachos de branquias a los lados.
- **Cangrejo:** el borde del caparazón levantado y los penachos mojados junto a las patas.
- **Saltamontes, abeja y mariposa:** el costado del abdomen con un agujerito en cada anillo y el aire entrando.
- **Lombriz:** el cuerpo de anillos, rosa, brillante y con gotitas, en la tierra, con el oxígeno entrando por la piel.
- **Rana y tritón:** la cabeza con la piel mojada, la nariz por la que entra el aire y la garganta hinchada.
- **Medusa y coral:** el cuerpo finísimo y transparente (los pólipos del coral, con sus tentáculos) y el oxígeno del agua entrando por todos lados.
- **Caracol:** el borde de la concha con el agujero redondo abierto.

Las seis cajas ya usan WebP. La de pulmones reutiliza `assets/ilustraciones/retos/resp-pulmones.webp`; las otras cinco usan `forma-<id>.webp` de la misma carpeta. El pintor de respaldo representa: pulmones con la tráquea, arcos de branquias con su peine rojo y el agua que pasa, un agujerito con tubos con anillos (tráqueas), piel fina con un vaso de sangre debajo, piel y pulmones, y una medusa con el oxígeno entrando por todos lados.

## 8. Las defensas del cuerpo

Los 17 WebP están en `assets/ilustraciones/defensas/`. Las gotas, los microbios de la lupa y los efectos del juego se muestran por separado.

| id | Uso |
| --- | --- |
| `manos`, `pomo`, `panuelo`, `balon`, `toalla` | Cinco objetos del recreo. La manzana reutiliza `plato-manzana.webp`. |
| `lavabo` | El grifo, las manos, el agua y la espuma se combinan en la escena de lavado. |
| `estornudo` | Niño de perfil y dos compañeros. Las gotas cambian según lo que se elige. |
| `herida`, `costra`, `vacuna` | Escenas de las preguntas sobre el rasguño, la costra y las vacunas. |
| `corte-piel` | Corte de la piel sobre el que se colocan las plaquetas. |
| `blanco`, `plaqueta`, `microbio`, `piel` | Piezas del juego. El glóbulo rojo y el capilar se reutilizan de «El viaje de la sangre». |
| `alumno-sano`, `alumno-enfermo` | Dos WebP. Los estados de curación, vacunación y caso inicial se distinguen con un símbolo superpuesto. |

Los cromos de este juego están en la sección 18.

## 9. Un día con Natu

Las 13 ilustraciones nuevas viven en `assets/ilustraciones/habitos/`. Las opciones siguen usando los dibujos de hábitos de esa carpeta.

| Archivos WebP | Uso |
| --- | --- |
| `escena-{despertar,desayuno,cole,recreo,comida,tarde,cena,noche}.webp` | Ocho escenas con la hora superpuesta. `escena-cole.webp` abre el horario de la tarde en Medio. |
| `bloque-{deberes,videojuego,tele,leer}.webp` | Cuatro iconos de actividades. Parque, merienda y ducha reutilizan `jugar-parque.webp`, `fruta-agua.webp` y `ducha-diaria.webp`. |
| `reloj-dormir.webp` | Esfera de 12 horas. Los números y los marcadores de la hora elegida se dibujan en `lib/ui/dibujos_dia_natu.dart`. |

## 10. El laboratorio de la luz

Las 15 ilustraciones viven en `assets/ilustraciones/luz/`. Las tarjetas de dificultad reutilizan el cuarto, la caja y el vaso de elodea. Los elementos interactivos se dibujan en `lib/ui/dibujos_oscuras.dart`.

| id | Estado o qué dibujar |
| --- | --- |
| `cuarto` | WebP. Las macetas, los huecos y las gotas se superponen al cuarto. |
| `judia-luz-{2,5,8,10}`, `judia-oscuras-{2,5,8,10}` | Ocho WebP. La regla y la altura de cada planta siguen los datos del experimento. |
| `caja-laberinto` | WebP. Los tabiques, los huecos y el tallo se dibujan según el reto. |
| `elodea`, `lampara` | Dos WebP separados. El haz y las burbujas cambian al mover la lámpara. |
| Huecos de maceta | Las siluetas y el borde punteado se dibujan sobre el cuarto y se resaltan al seleccionar una maceta. |
| `regadera` | WebP. La regadera se puede arrastrar e inclinar y las gotas caen desde el caño. |
| `lago` | WebP. Orilla poco honda con plantas y fondo profundo sin plantas, con el mismo color de agua. |
| Judía de la ventana | Reutiliza `judia-luz-10.webp`. La inclinación hacia la ventana y la recuperación del color están animadas. |
| `fabrica-hoja` | WebP. Las ranuras y las fichas de la fotosíntesis se dibujan alrededor de la hoja. |

## 11. Laboratorio de germinación

Las 31 ilustraciones se guardan en `assets/ilustraciones/germinacion/`. El gesto de pelar, el crecimiento de las raíces y las reglas de medir se dibujan en `lib/ui/dibujos_germinacion.dart`.

| id | Estado o qué dibujar |
| --- | --- |
| `judia-seca`, `judia-hinchada` | Dos WebP. La judía cambia al remojarse. |
| `judia-pelada` | WebP. A medida que se frota, se retira la capa roja y se revela la judía crema. |
| `cotiledon-izquierdo`, `cotiledon-derecho` | Dos WebP que se separan al arrastrar. La mitad izquierda muestra el embrión dentro de la semilla. |
| `sitio-agua`, `sitio-sol`, `sitio-nevera` | Tres WebP. La judía se superpone al vaso al acertar. |
| `maceta-{bien,seca,pajaro,helada,charco}` | Cinco WebP. La semilla demasiado honda comparte la maceta sana y se distingue al mirar por la lupa. Las herramientas y el brote se animan sobre la escena. |
| `lupa-{bien,seca,pajaro,helada,charco,honda}` | Seis WebP con el corte de tierra. La reparación y el crecimiento se animan dentro de la lupa. |
| `herramienta-{drenar,abrigar,tapar,subir}` | Cuatro WebP. La regadera y la lámpara reutilizan las ilustraciones de la sección 10. |
| `germinador` | WebP. El bote y la judía giran juntos. La raíz y el tallo crecen según la gravedad sobre la ilustración. |
| `plantula` | WebP. Se ajusta a la altura de cada plantita y reutiliza el cotiledón limpio para mostrar cero, uno o dos. |
| `surco`, `desierto` | Dos WebP para las preguntas sobre orientación y reposo de las semillas. |
| `corte-tierra`, `mitad-sembrada` | Dos WebP con el brote que sale a la luz y con la mitad de la judía que se sembró sin embrión. |
| `semilla-calabaza`, `semilla-zanahoria` | Dos WebP sobre una regla de 2 cm. El ancho se calcula con la longitud de cada semilla. |

## 12. El viaje de la sangre

Las 21 ilustraciones del juego están en `assets/ilustraciones/sangre/`. La portada es `assets/mundos/organos.webp`. El cromo del aparato excretor y las animaciones del juego tienen sus propios recursos.

| id | Uso |
| --- | --- |
| `aparato-excretor` (cromo, `assets/cromos/aparato-excretor.webp`) | Como el cromo del aparato circulatorio: la silueta de un niño de frente y, dentro, los dos riñones con forma de judía, los dos tubitos (uréteres) que bajan y la vejiga con un poco de orina amarilla. |
| `fonendo`, `nino` | Fonendo en la tarjeta de Fácil y niño de frente para encontrar el latido. La campana sigue la zona que se toca. |
| `corazon`, `dormir`, `andar`, `correr` | La escena muestra al mismo niño en las tres actividades. El corazón reutilizado cambia de ritmo junto al monitor. |
| `globulo-rojo` | Un WebP que cambia de tono según el oxígeno y se mueve por el circuito y el capilar. |
| `pulmones`, `intestino`, `rinon`, `musculo` | Órganos en las tarjetas, los aparatos y el esquema circulatorio. Las flechas y los tubos del recorrido se dibujan en el juego. |
| `intercambio-{pulmones,intestino,rinon,musculo}`, `capilar` | Fondos de ambas franjas. La membrana, el movimiento de las sustancias y el llenado de la vejiga se animan encima. |
| `o2`, `co2`, `nutrientes`, `desechos` | Cuatro iconos distintos para las fichas que cruzan la membrana. |
| `tronco-respiracion` | Fondo del ejercicio de respiración. Reutiliza los pulmones y permite mover el diafragma con el dedo. |

## 13. El viaje de la savia

Los 15 WebP del juego están en `assets/ilustraciones/savia/`. La regadera y los iconos de gases reutilizan ilustraciones de las secciones 10 y 12.

| id | Uso |
| --- | --- |
| `transpiracion` (cromo, `assets/cromos/transpiracion.webp`) | Una hoja grande al sol con unos estomas como boquitas abiertas y volutas de vapor de agua que suben de ellos. |
| `maceta-sana`, `maceta-mustia` | Dos WebP con el corte de las raíces. El recorrido del agua y las gotas se animan encima. |
| `clavel-corola` | La flor cambia según el colorante, el resultado y el tiempo. Los vasos y el tallo se dibujan según el experimento. |
| `apio-vaso`, `apio-corte`, `cuchillo` | Tres WebP. El tallo se separa al cortar y la lupa amplía los vasos teñidos. |
| `bolsa-{sol,sombra,sin-hojas}` | Tres WebP para comparar la condensación, que se añade según pasan las horas. |
| `vasos` | WebP de la planta del xilema y el floema. Los conductos y la carga que viaja se dibujan encima. |
| `anillado-{igual,abultada,seca}` | Tres WebP de la rama con el anillo visible. |
| `hoja-dia`, `hoja-noche` | Dos WebP sobre los que se animan las flechas de intercambio de gases. |

## 14. Los cinco sentidos

Las 13 ilustraciones nuevas se guardan junto a los estímulos y los órganos existentes en `assets/ilustraciones/sentidos/`. Las marcas y los recorridos se animan en `lib/ui/dibujos_laboratorio_sentidos.dart`.

| id | Uso |
| --- | --- |
| `cabeza`, `antifaz`, `pinza` | Tres WebP que se combinan según el experimento. |
| `trozo`, `trozo-mordido` | Dos WebP compartidos por la muestra de manzana y la de patata. |
| `regla`, `mano-{sujeta,suelta,espera,atrapa}` | Cinco WebP. La regla cae y conserva las marcas de medida. |
| `espalda`, `compas-pata` | Dos WebP. El compás usa la misma pata dos veces y conserva la separación de sus puntas. |
| `nervios` | WebP con el cerebro, el ojo, la médula, los nervios del brazo y el músculo. El aviso viaja sobre la ilustración. |

## 15. Plantas sin semillas («La película de la planta», Difícil)

La madre, los tres trozos y la hija de cada planta tienen WebP en `assets/ilustraciones/vivero/`. `lib/ui/dibujos_vivero.dart` reutiliza el trozo elegido sobre el vaso durante el enraizado y el brote, y usa un tinte apagado si se seca. El vaso y las raíces son capas dibujadas por separado.

| id | Qué dibujar |
| --- | --- |
| `vivero-patata` | Una patatera con flores blancas y, bajo tierra, tres patatas con ojos colgando de sus tallos. Trozos: un trozo de patata con un ojo del que asoma un brote morado, un trozo sin ojos y una hoja compuesta de la patatera. |
| `vivero-fresa` | Una fresera con fresas rojas, una flor blanca y un estolón que corre por el suelo con una plantita hija enraizando al final. Trozos: el estolón con su plantita, una fresa y una flor blanca. |
| `vivero-tulipan` | Un tulipán rojo y, bajo tierra, su bulbo con raíces. Trozos: el bulbo (con capas, como una cebolla), un pétalo rojo y una hoja larga. |
| `vivero-geranio` | Un geranio con ramilletes de flores rojas y tallos con nudos marcados. Trozos: un esqueje (un trozo de tallo con dos hojas redondas), una hoja suelta con su rabito y un ramillete de flores con su rabito. |

El cromo «Plantas sin semillas» está en la sección 18.

## 16. El brazo por dentro («Explora el cuerpo», Medio)

El brazo se compone con cuatro WebP transparentes en `assets/ilustraciones/cuerpo/`. El antebrazo gira desde el codo, los músculos cambian de forma y los tendones se dibujan según la postura.

| id | Uso |
| --- | --- |
| `brazo-superior` | El brazo de perfil, del hombro al codo, en radiografía: el húmero blanco, la silueta azul del brazo y un trozo del tronco a la izquierda. Delante del hueso, el hueco para el bíceps; detrás, el del tríceps. |
| `brazo-antebrazo` | El antebrazo con el cúbito y el radio, y la mano con el pulgar hacia delante, en la misma radiografía. Se gira desde el codo. |
| `biceps`, `triceps` | Una ilustración por músculo. El tamaño y el color se adaptan a la contracción. |

## 17. Portadas de juegos recientes (4)

Las portadas de Carrera de relevos, Explora el cuerpo (actualizada sin la linterna), La película de la planta y El laboratorio de la luz (actualizada con las dos macetas) están en `assets/mundos/`. Mantienen el formato de libro abierto y llevan ilustraciones con el estilo de los cromos en las páginas.

## 18. Cromos que han cambiado o son nuevos (14)

Los 14 cromos de esta sección tienen su WebP en `assets/cromos/<id>.webp`, registrado en `lib/ui/arte_webp.dart` y con `"arteCromo": true` en `content/catalog.json`. Conservan su id para mantener el progreso guardado.

| id | Juego y nivel | Título | Qué dibujar |
| --- | --- | --- | --- |
| `fruta-verdura` | Las defensas del cuerpo, Fácil | Los microbios | Unas manos con espuma de jabón bajo el grifo y unos microbios verdes simpáticos escapando con el agua. |
| `respirar-hondo` | Las defensas del cuerpo, Medio | Proteger, avisar y socorrer | Un niño llamando por teléfono (en la pantalla se lee 112) junto a un compañero sentado en el suelo del parque, al lado de un tobogán. |
| `moverse-cada-dia` | Las defensas del cuerpo, Difícil | Las vacunas | Una clase vista desde arriba, con niños en sus mesas; varios llevan un escudo verde y un virus rebota contra ellos. |
| `cuidar-sentidos` | Un día con Natu, Difícil | Una semana con energía | Una cama con la luna en la ventana, unas zapatillas de deporte y una tableta apagada, sobre siete barras de colores que suben. |
| `huerto` | Laboratorio de germinación, Medio | Lo que necesita una semilla | Una semilla bajo tierra, cortada para verla, con una gota de agua, unas burbujas de aire y un termómetro templado alrededor; arriba, una plantita asomando. |
| `fotosintesis` | Laboratorio de germinación, Difícil | Raíz abajo, tallo arriba | Una judía en un bote de cristal tumbado: la raíz se curva hacia abajo y el tallo hacia arriba, con los dos cotiledones abiertos. |
| `artropodo` | Grupos de animales, Difícil | Sangre caliente y sangre fría | Una mañana fría en el campo: un zorro (o un oso) con el aliento echando vaho y, a su lado, una lagartija sobre una piedra tomando el primer sol. Encima de cada uno, un termómetro: el del zorro, alto y rojo; el de la lagartija, bajo y azul. |
| `vertebrados-invertebrados` | ¿Quién soy?, Difícil | La clave dicotómica | Un cuaderno abierto con un camino de flechas que se divide en dos, y otra vez en dos, hasta llegar al dibujo de un caracol. |
| `fotosintesis-hoja` | El viaje de la savia, Difícil | La planta también respira | Una hoja grande de noche, con la luna, y dos flechas: una de oxígeno que entra y otra de dióxido de carbono que sale. |
| `la-flor-por-dentro` | Memoria de las plantas, Difícil | Del pistilo al fruto | Una flor abierta por la mitad con el pistilo en el centro y, al lado, un tomate cortado con sus semillas. |
| `celula` | Así empieza una vida, Difícil | De una célula a billones | Una célula redonda que se divide en dos, en cuatro y en ocho, en fila de izquierda a derecha. |
| `de-semilla-a-semilla` | La película de la planta, Difícil | Plantas sin semillas | Una fresera con su estolón corriendo por el suelo y una plantita hija enraizando al final. |
| `necesidades-seres-vivos` | Monta el ecosistema, Fácil | Lo que necesitan los seres vivos | Un claro con sol, una charca, hierba verde, un conejo comiendo y la entrada de una madriguera. |
| `especie-invasora` | Monta el ecosistema, Difícil | El equilibrio del claro | Un claro con hierba, conejos y zorros en una balanza de madera; en la orilla del río, un visón americano oscuro llega y la desequilibra. |

## 19. Del huerto a la mesa

Hoy las plantas se dibujan con código en `lib/ui/dibujos_huerto.dart`. Cada parte (raíz, tallo, hoja, flor, fruto y semilla) es una forma propia, porque se toca justo esa parte: la ilustración tiene que ir **por piezas sueltas, una por parte**, sobre fondo transparente y en un lienzo de 300 × 320 con la tierra a partir de y = 200, cortada para ver lo de abajo.

| Nivel | Plantas | Qué dibujar |
| --- | --- | --- |
| Fácil | zanahoria, lechuga, tomatera, brócoli, espárrago, fresera | La planta entera con raíces, hojas y, si las tiene, flores y frutos. La zanahoria con su umbela blanca; la lechuga espigada con florecitas amarillas; la tomatera con flores amarillas y tomates verdes, naranjas y rojos; el brócoli con sus hojas grandes; tres espárragos brotando y una mata crecida como un plumero con bolitas rojas; la fresera con su estolón. |
| Medio | pimiento, patatera, cebolla, alcachofa, guisante, boniato | La patatera con las patatas (con ojos) colgando de tallos bajo tierra y unos frutos verdes arriba; la cebolla cortada para ver las capas, con su vara de flores; la alcachofa con dos capullos y uno abierto, morado; el guisante con una vaina cerrada y otra abierta con los guisantes; el boniato con sus raíces gordas y tallos rastreros. |
| Difícil | trigo, olivo, remolacha azucarera, roble, algodonero, menta | El trigo con espigas de granos; el olivo con aceitunas y florecitas; la remolacha con su raíz blanca y gorda; el roble con bellotas y amentos; el algodonero con hojas de tres lóbulos, su flor crema y una cápsula abierta con el algodón; la menta con hojas por parejas y espigas moradas. |

Además:

- **Alimentos por dentro (Medio):** el pimiento cortado de través con sus semillas, la patata con un ojo que brota, la cebolla cortada con sus capas, la alcachofa abierta con el corazón y los pelillos morados, la vaina abierta con los guisantes y el boniato cortado, naranja y sin ojos. Hoy se dibujan con código (`PintorPorDentroHuerto`).
- **Lo que va a la mesa (los tres niveles):** junto a cada pregunta se ve, en pequeño (100 × 100), el alimento o el producto: zanahoria, lechuga, tomate, brócoli, manojo de espárragos, fresa, pimiento, patata, cebolla, alcachofa, vaina de guisantes, boniato y, en el Difícil, una hogaza de pan, una botella de aceite, un cuenco de azúcar con terrones, una mesa de madera, una camiseta y una taza de infusión. Hoy se dibujan con código (`PintorAlimentoHuerto`); los productos se ven también en el cartel del Difícil.
- **Cromo `recursos-plantas`:** «De la planta al producto» ya muestra el trigo y el pan, el olivo y el aceite, la remolacha y el azúcar, y el algodón y una camiseta.

## 20. ¿Huevo o barriga? (Medio y Difícil)

Las ilustraciones están en `assets/ilustraciones/nacimiento/<id>.webp`, cuadradas y sin fondo. El adulto del saltamontes reutiliza `assets/ilustraciones/retos/saltamontes-prado.webp`. `lib/ui/dibujos_nacimiento.dart` conserva el marco y el dibujo de respaldo.

| Id | Qué dibujar |
| --- | --- |
| `pollito` | Un pollito amarillo de pie, con el plumón, el pico naranja y las patitas. |
| `gallina` | Una gallina de perfil, marrón, con la cresta y la barbilla rojas. |
| `cachorro` | Un cachorro de perro de perfil, con la cabeza grande para su cuerpo y las orejas caídas. |
| `perro` | El mismo perro ya adulto, de perfil, con el mismo pelo que el cachorro para que se vea que es el mismo animal. |
| `huevo-gallina` | Un huevo de gallina entero sobre un poco de paja. |
| `huevos-saltamontes` | La tierra cortada con la puesta del saltamontes enterrada: una cápsula con los huevos alargados dentro. |
| `ninfa` | Un saltamontes joven, pequeño y sin alas (solo unos muñones), con las patas traseras grandes. |
| `saltamontes` | El saltamontes adulto, con las alas largas plegadas sobre el cuerpo. |
| `tiburon` | Un tiburón blanco de perfil, gris por arriba y blanco por abajo, con la aleta dorsal. |
| `ovoviviparo` | El icono del grupo: el vientre de la madre visto por dentro con un huevo que se está abriendo y la cría dentro, sin cordón. |

## 21. Picos, dientes y huellas y Grupos de animales

Cada herramienta abre un primer plano dentro de una lupa redonda. Los seis picos o dientes de Medio usan `assets/ilustraciones/lupa/dieta-<animal>-pico.webp` y los seis rayos X de Fácil usan `assets/ilustraciones/lupa/grupos-<animal>-rayos-x.webp`. Las demás vistas se dibujan en `lib/ui/lupa_laboratorio.dart` y sus archivos de apoyo.

- **Picos, dientes y huellas, Fácil** (herbívoros, lobo, lince, jabalí y oso): la dentadura en rayos X (blanca sobre azul oscuro, con los colmillos, los incisivos y las muelas de cada uno), el plato con lo que come y la mandíbula con flechas que enseñan si corta de arriba abajo o muele de lado a lado.
- **Picos, dientes y huellas, Medio** (águila, búho, garza, pato cuchara, ardilla y castor): la cabeza de perfil (de frente el búho) con el pico o los dientes señalados por un halo amarillo (el gancho del águila, el pico escondido entre las plumas del búho, la lanza de la garza sobre el agua, el pico en cuchara con su peine, los incisivos naranjas de la ardilla con una avellana y los del castor sobre un palo mordido); la pata (dedos amarillos con uñas negras curvas sobre una rama, los mismos con plumas en el búho, dos zancos en el agua con una flecha que marca lo largos que son, la pata naranja palmeada vista desde abajo, dos manos que agarran una piña, y la mano del castor con una rama y su pata de atrás palmeada bajo el agua); y un plato sobre un mantel de cuadros con su comida (conejo y perdiz, dos ratones, pez y rana, agua con larvas, pulgas de agua y semillas, piña, nuez, bellota y seta, y una rama con hojas, tiras de corteza y una hoja de nenúfar).
- **Picos, dientes y huellas, Difícil**: la huella en el barro; la pata que la deja (la pezuña partida en dos con los espolones sobre la roca, el casco redondo con el mechón de pelo, la mano de la nutria con la membrana entre los cinco dedos, la almohadilla del lobo con las uñas a la vista y la del lince sin ellas); y el suelo con su rastro (huellas partidas subiendo por la roca, herraduras en el prado, huellas de cinco dedos hacia el río, y el rastro en línea recta del lobo en la nieve y del lince en el monte).
- **Grupos de animales, Fácil y Medio**: el esqueleto en rayos X (o la armadura de fuera, o nada en los de cuerpo blando), la piel de cerca (pelo, plumas, escamas secas, piel húmeda, escamas mojadas, placas, caparazón, ventosas) y el cuerpo con las patas, alas, brazos o aletas contados.
- **Grupos de animales, Difícil** (`PintorEscenaTemperatura` en `lib/ui/laboratorio_temperatura.dart`): el sitio de cada animal de día y de noche, con estrellas o nubes, colinas, una roca al sol para la lagartija, el río para la trucha y la charca para la rana. Los termómetros y la gráfica se quedan con código.
- **Portada de Grupos de animales** (`assets/mundos/grupos.webp`): ya usa el libro abierto con vertebrados a la izquierda e invertebrados a la derecha.
## 22. Cromos rehechos de La reserva (2)

Se han actualizado los dos WebP en `assets/cromos/<id>.webp` con animales del nivel.

| id | Juego y nivel | Título | Qué dibujar |
| --- | --- | --- | --- |
| `herbivoro` | Picos, dientes y huellas, Fácil | Herbívoros, carnívoros y omnívoros | Un ciervo comiendo hierba, un lobo con un hueso y un jabalí hozando bellotas, juntos en un claro del bosque. |
| `pico-garra` | Picos, dientes y huellas, Medio | Picos, dientes y garras | Un águila real con el pico en gancho, una garza real con el pico largo en el agua y una ardilla roja royendo una piña. |

El resto de cromos de La reserva encajan con su nivel. El de `branquias` («Huellas, pezuñas y garras») enseña una huella palmeada, que sirve para la nutria del nivel.

## 23. Carrera de relevos

Los corredores reutilizan los dibujos de animales. Los seis fondos, la calle rival y el arco de meta están en `assets/ilustraciones/carrera/<id>.webp`. Las marcas de cada tramo y la línea de meta se dibujan encima para conservar su posición:

| id | Qué dibujar |
| --- | --- |
| `tramo-vuela`, `tramo-anda`, `tramo-nada`, `tramo-trepa`, `tramo-salta`, `tramo-repta` | El fondo de cada tramo de la pista, alto y estrecho (1 : 2), sin animales: cielo con nubes, prado con hierba, agua, una cuesta con rocas y un árbol para trepar, piedras sobre un arroyo para saltar de una a otra, y tierra con un túnel bajo la hierba. Los tramos se ponen uno al lado del otro, así que los bordes de la izquierda y la derecha deben encajar con el suelo a la misma altura. |
| `calle-rival` | Una calle de pista de atletismo vista de lado, larga y estrecha, con su raya blanca. |
| `meta` | La línea de meta a cuadros con un arco y banderines. |

## 24. Explora el cuerpo

Las siete escenas usan WebP en `assets/ilustraciones/cuerpo/` con las proporciones del lienzo de 300 × 400. La lupa y las miniaturas reutilizan las mismas ilustraciones. El juego conserva las zonas táctiles y sus rótulos.

| id | Qué muestra |
| --- | --- |
| `nino` | Un niño de pie en su cuarto, de frente, con camiseta azul y pantalón azul oscuro y los brazos un poco separados del cuerpo. |
| `cara` | La cara del mismo niño, grande y en su cuarto, con los ojos, la nariz, la boca y las orejas bien marcados. |
| `esqueleto` | El niño en rayos X: silueta azul sobre fondo azul oscuro y los huesos blancos (cráneo, costillas, columna, pelvis, brazos y piernas). |
| `protege` | El esqueleto con los órganos detrás de los huesos que los protegen: el cerebro en el cráneo y el corazón y los pulmones tras las costillas. |
| `celula-animal`, `celula-vegetal` | Sobre el portaobjetos de un microscopio, una célula animal redondeada (membrana, citoplasma y núcleo) y una vegetal rectangular (pared, cloroplastos, vacuola grande y núcleo). |
| `organizacion` | El cuerpo con el aparato digestivo (estómago e intestinos) y dos lupas que amplían un trozo: una con el tejido y otra con una célula. |

El brazo de Medio está en la sección 16.

## 25. La película de la planta

Los 18 fotogramas de Fácil y Medio usan `assets/ilustraciones/pelicula/<planta>-<fase>.webp`. Comparten encuadre y altura del suelo. `PintorPelicula` conserva el dibujo de respaldo. Las plantas sin semillas del Difícil están en la sección 15.

| id | Qué dibujar |
| --- | --- |
| `pelicula-<planta>-<fase>` | Tres plantas (`judia` con su tutor de caña, `girasol` y `tomatera`) en seis momentos cada una: `semilla` en la tierra, `germina` (con la raíz), `brote`, `planta`, `flor` y `fruto`. Mismo encuadre y mismo suelo en los dieciocho, para que al pasarlos parezcan una película. |

## 26. Paisajes de Explorar

Los tres paisajes de Explorar («La reserva viva», «El jardín del invernadero» y «El cuerpo por dentro») usan WebP. La reserva y el invernadero comparten el mismo fondo entre el mediodía y el atardecer, con una capa de luz distinta. Encima se colocan los cromos en los sitios de `lib/ui/explorar/lugares_explorar.dart` (x e y de 0 a 1), así que la ilustración tiene que dejar libre cada sitio y respetar dónde está:

- **La reserva viva** (`assets/ilustraciones/explorar/reserva.webp`, apaisado 5 : 4, en versión de mediodía y de atardecer): arriba, la copa de la selva con una rama a la izquierda (el tucán, en 0,11 · 0,20), el cielo abierto (la carrera), un nido en la ladera de la montaña (¿Huevo o barriga?) y la costa helada a la derecha (el pingüino); en medio, el claro del bosque, la pradera y el prado de la montaña; más abajo, las dunas del desierto a la izquierda (el camello), el bosque templado (el oso), la orilla de la pradera (Picos, dientes y huellas), la charca de agua dulce (la rana) y el arroyo de la charca (¿Cómo respira?); y abajo, el mar: océano abierto (el delfín), playa de rocas (Grupos de animales), orilla limpia (Cuida la reserva) y el arrecife (el pulpo). Sin animales: los ponen los cromos.
- **El jardín del invernadero** (`assets/ilustraciones/explorar/invernadero.webp`): dehesa, pradera con colmena, bosque de hoja caduca, ladera soleada, ribera del arroyo, rincón del herbario, huerta, campo de cultivo y, abajo, la tierra cortada con las raíces.
- **El cuerpo por dentro** (`assets/ilustraciones/explorar/cuerpo.webp`): el cuerpo de frente en el centro, con los órganos en su sitio, y dos paneles a los lados unidos al cuerpo por líneas (`conexionesCuerpo`).

En `lib/ui/explorar/paisaje_explorar.dart`, el WebP queda por debajo de los cromos y el pintor dibuja las conexiones y los efectos de cada mapa encima.

## 27. Tarjetas de dificultad de La reserva

Cada nivel enseña en su tarjeta dos dibujos pequeños de lo que se hace en él. En «Cada uno a su hogar», «Picos, dientes y huellas» y «Grupos de animales» se eligen en `muestrasNivelLugar` (`lib/ui/muestras_nivel.dart`), y en «Monta el ecosistema» en `_muestrasNivel` (`lib/ui/ecosistema.dart`). El icono `temp-sangre` ya tiene WebP. Las demás muestras de esta tabla reutilizan el arte del juego:

| id | Dónde sale | Qué dibujar |
| --- | --- | --- |
| `temp-sangre` (`assets/ilustraciones/retos/temp-sangre.webp`, cuadrado) | Grupos de animales, Difícil | Dos termómetros juntos: uno rojo y alto con un sol pequeño encima (sangre caliente) y otro azul, más bajo, con una flecha que sube y baja (sangre fría). |
| `lluvia`, `setas` | Monta el ecosistema, Fácil y Medio | Los de la sección 5 (recursos y seres de la red). |
| Sucesos `sequia` e `invasora` | Monta el ecosistema, Difícil | Los de la sección 5 (sucesos y visón americano). |

## 28. Polen y semillas viajeras

**Ejemplares nuevos** (`assets/ilustraciones/retos/<id>.webp`, mismo estilo que `cadillo-pelo.webp` o `abeto-cono.webp`). Los tres ejemplares ya tienen WebP.

| id | Qué dibujar |
| --- | --- |
| `bellota-ardilla` | Bellota de encina con su capuchón en el suelo del bosque y una ardilla roja que la sujeta para enterrarla. |
| `trigo-espiga` | Espiga de trigo dorada con sus granos y sus barbas, y un grano suelto al lado. |
| `enebro-galbulo` | Rama de enebro con hojas en aguja pinchudas y varias bolitas azuladas (gálbulos), una de ellas cortada con sus semillas. |

**Primeros planos de la lupa.** Cada herramienta del laboratorio abre un dibujo dentro de una lupa redonda. Hoy se hacen con código (`lib/ui/lupa_plantas.dart`); la ilustración iría en `assets/ilustraciones/lupa/polinizacion-<reto>-<herramienta>.webp`, cuadrada y con el fondo claro de la lupa.

- **Fácil** (sépalos, pétalos, estambres, polen, estigma y ovario): la flor cortada con la parte señalada; lo que hace esa parte (la lluvia sobre el capullo, la abeja siguiendo las líneas de los pétalos, una abeja con granos de polen pegados al pelo, el estigma pegajoso con el tubo del polen, el tubo que llega al óvulo); y en qué se convierte al formarse la manzana (los pétalos marchitos cayendo al suelo).
- **Medio** (diente de león, arce, coco, nenúfar, cereza, cadillo y bellota): tres pruebas con la misma escena para todas las semillas, para que se puedan comparar. **Soplar viento**: un ventilador de pie sopla sobre un prado; las semillas ligeras se ven en tres momentos del vuelo (las dos primeras transparentes) y las demás siguen en el suelo. **Soltar en el río**: el río visto de lado, con una orilla a la izquierda; las que flotan se quedan en la superficie, medio hundidas, y la corriente se las lleva; las demás bajan al fondo con unas burbujas. **Pasa un animal**: un zorro de perfil pasa junto a la semilla (el cadillo se queda enganchado a su pelo; las demás se quedan atrás en el suelo); la cereza va con un mirlo que se la lleva en el pico y un cerezo pequeño que brota lejos del árbol, y la bellota con una ardilla que la entierra y una encina que nace de otra olvidada. Sin marcas de ✓ o ✗, sin flechas y sin texto: lo que pasa se ve en el dibujo.
- **Difícil** (manzano, trigo, pino, abeto, enebro, helecho y musgo). **Cortar y ver interior**: la manzana cortada de través (estrella con una pepita en cada cámara), el grano de trigo cortado a lo largo (piel finísima pegada a la semilla, reserva blanca y germen), la piña colgando y el cono del abeto de pie sobre su rama, cortados a lo largo con las semillas encima de las escamas (con ala en el abeto), la bolita del enebro entera (costura en Y) y abierta en sus tres escamas carnosas unidas por la base con una semilla encima de cada una, una hoja de helecho por debajo con los puntitos marrones y tres plantitas de musgo con raicillas, hojitas y su cápsula. **Lupa de cerca**: la flor del manzano cortada (pétalos, estambres y la cámara cerrada con los óvulos), espiguillas de trigo sin pétalos con los estambres colgando, una escama suelta con dos piñones o con dos semillas aladas y la bráctea, una ramita de enebro con hojas en aguja de tres en tres, una bolita joven con las escamas separadas y otra madura, las cápsulas de un puntito del helecho con una abriéndose y la cápsula del musgo sin tapa soltando polvillo. **Hábitat**: manzano en flor con una abeja, campo de trigo, pino piñonero de copa plana en suelo seco, abetos nevados en la montaña, mata de enebro en una ladera pedregosa, helechos a la sombra del bosque y musgo sobre una roca húmeda.

## 29. Los árboles y las estaciones

**Primeros planos de la lupa.** Cada herramienta del laboratorio abre un dibujo dentro de una lupa redonda. Hoy se hacen con código (`lib/ui/lupa_estaciones.dart`); la ilustración iría en `assets/ilustraciones/lupa/estaciones-<reto>-<herramienta>.webp`, cuadrada, con lo importante en el centro.

- **Fácil** (haya, roble, cerezo, pino, encina y olivo): el árbol entero, con la forma propia de su especie, en tres escenas: **primavera y verano** (cielo azul, prado con flores; el cerezo cubierto de flores blancas y rosadas), **otoño** (cielo gris, viento, suelo pardo; los de hoja caduca con la copa cobriza, roja o amarilla a medio caer y hojas en el aire y en el suelo; los demás igual de verdes, la encina con bellotas y el olivo con aceitunas) e **invierno** (nieve; los de hoja caduca con las ramas desnudas y nieve encima, los demás con la copa llena y nieve sobre ella).
- **Medio** (roble, castaño, encina, olivo, pino y cedro): **la lupa**, con la hoja grande y su fruto (bellota, erizo con castañas, aceitunas, piña, piña en barril del cedro); la encina y el olivo, por arriba y por debajo. **El calor**: la hoja bajo un sol fuerte con un termómetro muy alto; la hoja ancha arrugada y amarillenta con mucho vapor saliendo, la dura brillando con un solo hilo de vapor y las agujas sin vapor. **El frío**: una ramita en la nieve; desnuda con yemas y la hoja seca en el suelo, con hojas escarchadas o con agujas nevadas.
- **Difícil** (haya, roble, encina, alcornoque, pino negro y abeto): **el climograma** de doce meses (barras de lluvia azules, blancas con un copo cuando hiela; línea roja de temperatura; línea discontinua de 0 °C; franja de colores e iconos de las cuatro estaciones debajo), **la corteza y la hoja** partidas por la mitad (lisa y gris con líquenes, parda con grietas, oscura cuarteada, corcho grueso con la parte baja rojiza, placas del pino negro, gris con bolsitas de resina) y **la estación más dura**: invierno entre la niebla con el árbol desnudo sobre la hojarasca, verano seco con el suelo agrietado y las raíces que bajan hasta el agua, o ventisca con la nieve resbalando por la copa en cono.
