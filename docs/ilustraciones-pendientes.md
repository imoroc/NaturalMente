# Ilustraciones de los juegos

Las 11 ilustraciones de cromos de la sección 1 y las 14 situaciones de «¿Cómo me siento?» de esta lista ya están en la app. También tienen WebP los seis hábitats de «Cada uno a su hogar» y las cuatro portadas que se habían compuesto con dibujos de Flutter. La lista conserva las referencias para futuras ilustraciones. Los 14 cromos de la sección 18 todavía se ven con un dibujo provisional.

## Estilo común

Copia este texto al principio de cada petición y añade después la descripción del dibujo:

> Ilustración infantil para una app educativa de primaria. Dibujo a mano con contorno marrón oscuro grueso y redondeado, relleno con textura suave de lápiz de color, colores cálidos y alegres, formas sencillas y amables. Fondo totalmente transparente, sin marco, sin texto ni letras. Un único elemento o escena pequeña centrada, con un poco de suelo o hierba debajo si hace falta. Formato cuadrado.

Como referencia del estilo sirven `assets/cromos/abeja-polen.webp`, `assets/cromos/empatia.webp` y `assets/cromos/hoja-caduca.webp`.

**Formato del fichero:** WebP con transparencia, 460 × 460 px, de unos 40 KB como máximo.

## Lo que falta por generar

Lista de todos los WebP que faltan, revisada contra `assets/` y el código. Cada línea dice dónde va el fichero y en qué sección está la descripción. Mientras no estén, la app usa un dibujo provisional hecho con código, así que se pueden ir añadiendo de uno en uno.

**La reserva (animales)**

- [ ] **Cromos con dibujo provisional (4):** `necesidades-seres-vivos`, `especie-invasora`, `artropodo` y `vertebrados-invertebrados` → `assets/cromos/<id>.webp` (sección 18).
- [ ] **Cromos que conviene rehacer (2):** `herbivoro` y `pico-garra`, porque salen animales que no están en su nivel → `assets/cromos/<id>.webp` (sección 22).
- [ ] **Animales nuevos de «Cada uno a su hogar» (7):** `fenec-desierto`, `oso-polar`, `escorpion-desierto`, `foca-hielo`, `perezoso-selva`, `morsa-hielo`, `escarabajo-niebla` → `assets/ilustraciones/retos/<id>.webp` (sección 3).
- [ ] **Guardas de la reserva:** 4 mapas `mapa-monte`, `mapa-bosque`, `mapa-dehesa`, `mapa-rio` y el fondo `bosque-rio` → `assets/ilustraciones/reserva/` (nueva carpeta, hay que declararla en `pubspec.yaml`); y las 16 fichas del mapa con sus 12 medidas (sección 4).
- [ ] **Monta el ecosistema:** fondo del claro, escenas de la red y del equilibrio, 8 recursos, seres de la red, 5 sucesos y el visón americano (sección 5).
- [ ] **¿Vivo o no vivo?:** `vivo-alga` → `assets/ilustraciones/vivo/vivo-alga.webp`; y, si se quiere, el parque, las vistas al microscopio y los emblemas de los reinos (sección 6).
- [ ] **¿Cómo respira?:** `ballena` y `tortuga-marina`, las 21 vistas de la lupa y las 6 cajas (sección 7).
- [ ] **¿Huevo o barriga?:** `pollito`, `gallina`, `cachorro`, `perro`, `huevo-gallina`, `huevos-saltamontes`, `ninfa`, `saltamontes`, `tiburon`, `ovoviviparo` → `assets/ilustraciones/nacimiento/<id>.webp` (sección 20).
- [ ] **Picos, dientes y huellas y Grupos de animales:** los primeros planos de la lupa y la escena de las temperaturas (sección 21).
- [ ] **Carrera de relevos:** los seis tramos de la pista, la calle del rival y la meta (sección 23).
- [ ] **Explorar, «La reserva viva»:** el paisaje de fondo (sección 26).
- [ ] **Tarjetas de dificultad:** el icono `temp-sangre` → `assets/ilustraciones/retos/temp-sangre.webp`; las de «Monta el ecosistema» salen de la sección 5 (sección 27).
- [ ] **Portadas:** rehacer `assets/mundos/hogar.webp` (sección 3), `assets/mundos/grupos.webp` (sección 21), y las de Carrera de relevos, Explora el cuerpo y El laboratorio de la luz (sección 17).

**El invernadero (plantas)**

- [ ] **Cromos con dibujo provisional (7):** `huerto`, `fotosintesis`, `fotosintesis-hoja`, `de-semilla-a-semilla`, y los nuevos `planta-adaptada`, `plantas-con-truco` y `platanera` (sección 18).
- [ ] **Cromos provisionales generados con código, que hay que sustituir (1):** `transpiracion` (sección 13). Y rehacer `recursos-plantas` (sección 19).
- [ ] **El laboratorio de la luz** (sección 10), **Laboratorio de germinación** (sección 11), **El viaje de la savia** (sección 13), **Plantas sin semillas** (sección 15), **Del huerto a la mesa** (sección 19) y **La película de la planta** (sección 25).
- [ ] **Explorar, «El jardín del invernadero»:** el paisaje de fondo (sección 26).
- [ ] **Herbario desmontable:** las piezas de las tres plantas, las muestras para comparar, las plantas del campo, la prensa y el pliego terminado (sección 30).
- [ ] **Árbol, arbusto o hierba:** las 16 plantas a su tamaño, sus primeros planos y la platanera un año después (sección 31).
- [ ] **Memoria de las plantas:** los 23 dibujos de las cartas y el dorso (sección 32).
- [ ] **Polen y semillas viajeras:** los ejemplares nuevos `bellota-ardilla`, `trigo-espiga` y `enebro-galbulo` → `assets/ilustraciones/retos/<id>.webp`, y los primeros planos de la lupa (sección 28).

**Dentro de mí (cuerpo humano)**

- [ ] **¿Cómo me siento?:** las 12 situaciones nuevas y rehacer el símbolo de la vergüenza `verguenza` (sección 2).
- [ ] **Cromos con dibujo provisional (8):** `fruta-verdura`, `respirar-hondo`, `moverse-cada-dia`, `cuidar-sentidos`, `celula`, y los nuevos `manos-y-pies`, `higado` y `herida-cura` (sección 18).
- [ ] **Cromos provisionales generados con código, que hay que sustituir (1):** `aparato-excretor` (sección 12).
- [ ] **Las defensas del cuerpo** (sección 8), **Un día con Natu** (sección 9), **El viaje de la sangre** (sección 12), **Los cinco sentidos** (sección 14), **El brazo por dentro** (sección 16) y **Explora el cuerpo** (sección 24).
- [ ] **Explorar, «El cuerpo por dentro»:** el paisaje de fondo (sección 26).
- [ ] **Laboratorio «El escáner del cuerpo»:** la silueta del niño y sus huesos para la pantalla de rayos X (sección 37).
- [ ] **Cada pieza en su sitio:** el niño del atlas, el hígado, los riñones con la vejiga y los huesos y músculos de las extremidades (sección 33).
- [ ] **El viaje de la comida:** el niño abierto, el hígado, el esófago y el duodeno en su sitio, y los bocados `nutrientes` y `restos` (sección 34).
- [ ] **Así empieza una vida:** las 11 escenas de las etapas de la línea de la vida (sección 35).
- [ ] **Un plato que cuida:** los alimentos nuevos `plato-agua`, `plato-huevo`, `plato-patata`, `plato-avena`, `plato-zumo`, `plato-cepillo`, `plato-aceite`, `plato-mantequilla`, `plato-manteca` → `assets/ilustraciones/plato/<id>.webp`; y, si se quiere, la fiambrera, el tarro, el plato que cuida, los terrones y las marcas de fresa y chorizo (sección 36).

Ya están hechos y no hace falta generarlos: los 11 cromos de la sección 1, las 14 primeras situaciones de la sección 2 y los seis hábitats de la sección 3.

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

## 2. Situaciones de «¿Cómo me siento?» (26)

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

**Nuevas (12), pendientes.** Mientras faltan, el juego usa su icono. Mismo estilo y mismo cuidado: la cara no da la respuesta.

| id | Nivel | Qué dibujar |
| --- | --- | --- |
| `abrazo-abuelos` | Fácil | Unos abuelos en la puerta de casa con una maleta, abrazando a un niño. |
| `amigo-malito` | Fácil | Un niño junto a la ventana con un balón en las manos y, en una tablet, un amigo en la cama con el termómetro. |
| `empujon-fila` | Fácil | Una fila de niños ante la fuente del patio y uno que empuja para ponerse el primero. |
| `perro-ladra` | Fácil | Un perro grande que viene corriendo y ladrando por un camino del parque, sin dueño a la vista. |
| `llamar-mama` | Medio | Una clase en la que un niño levanta la mano hacia la profe y todos los compañeros se giran a mirarle. |
| `equipo-nuevo` | Medio | La puerta de un polideportivo con un grupo de niños con el mismo uniforme y uno que llega con su bolsa, solo. |
| `perdido-super` | Medio | Un pasillo de supermercado muy alto, con un carro vacío y un niño pequeño entre las estanterías, sin nadie de su familia. |
| `bici-sin-ruedines` | Medio | Una bici sin ruedines en marcha por un parque y, en el suelo, los dos ruedines quitados. |
| `nueva-en-clase` | Difícil | La puerta de una clase con una niña con mochila que se queda en el umbral y la clase ya sentada. |
| `abuelo-hospital` | Difícil | Un niño sentado en el patio, apartado, y un dibujo de su abuelo en una cama de hospital en una burbuja de pensamiento. |
| `castigo-injusto` | Difícil | Un niño sentado en la clase vacía mirando por la ventana cómo juegan los demás en el recreo. |
| `concurso-dibujo` | Difícil | Un tablón del cole con dibujos y una niña junto al suyo, que lleva una escarapela de premio. |

**Símbolo que hay que rehacer.** La cara de la emoción `verguenza` (`assets/ilustraciones/emociones/verguenza.webp`, la que se ve en el botón de la respuesta) parece tranquila o a gusto, y no transmite vergüenza. Rehacerla con el mismo estilo, tamaño, trazo y colores que las otras cinco caras (`alegria`, `tristeza`, `enfado`, `miedo` y `nervios`): mejillas muy rojas, la mirada baja o hacia un lado, una sonrisa apretada o torcida y, si se quiere, una mano tapando un poco la cara. Que no parezca triste ni con miedo.

## 3. Hábitats de «Cada uno a su hogar» (6)

Las tarjetas cargan el desierto, el mar, el polo, el bosque, la selva y el río desde `assets/ilustraciones/habitats/`. Los paisajes llenan el recuadro y representan el entorno sin dibujar a los animales que hay que colocar.

**Animales nuevos (7).** Cada nivel tiene ahora sus propios animales. Estos se ven con un dibujo provisional hecho con código (`lib/ui/dibujos_nuevos_juegos/pintor_hogar.dart`); la ilustración va en `assets/ilustraciones/retos/<id>.webp`, de 100 × 100 y sin el hábitat detrás (salvo lo que se indica), para no dar la respuesta:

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

**Portada (`assets/mundos/hogar.webp`).** La actual muestra un cervatillo con una flecha hacia una madriguera, pero los ciervos no viven en madrigueras y en el juego no hay un ciervo que vaya a una. Conviene rehacerla con el mismo formato de libro abierto: por ejemplo, un zorro entrando en su madriguera al pie de una ladera del bosque y, en la otra página, un pingüino junto al hielo y un camello en las dunas, con flechas suaves de cada animal a su hogar.

## 4. Guardas de la reserva (4 mapas y 28 fichas)

Mientras no estén, el juego pinta con código (`lib/ui/dibujos_guardas.dart`) un paisaje para cada hábitat y un dibujo para cada ficha: cómo está la amenaza y cómo queda con su medida (la carretera con el túnel del paso de fauna, las madrigueras con conejos, la presa con su escala…).

- **Mapas:** `assets/ilustraciones/reserva/mapa-<habitat>.webp`, apaisados (1200 × 820 px), sin animales ni elementos del juego, porque estos se colocan encima. Al añadir la carpeta hay que declararla en `pubspec.yaml`.

| id | Qué dibujar |
| --- | --- |
| `mapa-monte` | Monte mediterráneo: lomas ocres con matorral, alguna encina y cielo despejado. |
| `mapa-bosque` | Bosque cantábrico de montaña: hayas y robles verdes, ladera húmeda. |
| `mapa-dehesa` | Dehesa: pradera amarilla con encinas sueltas de copa redonda. |
| `mapa-rio` | Río de montaña de agua clara que baja entre orillas verdes. |

- **Fichas del mapa** (hoy son dibujos hechos con código; cada una sola, apaisada, para una ficha de 160 × 120 px, y una segunda versión con la medida ya puesta). Las amenazas y lo sano deben tener el mismo estilo: el niño tiene que reconocerlas por lo que son, no por el color.
  - Lince: carretera, madrigueras vacías, matorral, encina.
  - Oso: incendio, bolsas de basura abiertas, arándanos, hayedo.
  - Águila: cebo envenenado (un trozo de carne con un frasco), poste de la luz, conejos, árbol alto con nido.
  - Trucha: presa, tubería de aguas sucias, piedras del fondo, árboles de la orilla.
- **Medidas** (mismo formato): paso de fauna bajo una carretera, conejos sanos, zoo, vigilancia y cortafuegos, contenedor cerrado, comida en el monte, guarda con perro detector, fundas aislantes en un poste, árbol talado, escala para peces, depuradora, truchas de criadero.

- **Fondo de «Cuida la reserva», Fácil** (`assets/ilustraciones/reserva/bosque-rio.webp`, 1200 × 860 px), hoy con código (`PintorBosqueRio`): un bosque con montañas al fondo, una encina grande a la izquierda, un pino a la derecha, un arbusto en el centro derecha y un río con orillas de arena y juncos que cruza la parte de abajo. Sin basura ni animales, que se colocan encima.

## 5. Monta el ecosistema

Hoy el claro y los recursos se pintan con código y con iconos.

- **Fondo del claro** (`assets/ilustraciones/claro/fondo.webp`, 1200 × 750 px): pradera con unos árboles al fondo, sin animales, sin sol ni charca (se añaden encima cuando el niño los da).
- **Escena de la red (Medio)**, hoy con código (`_PintorEscenaRed`): el claro en vertical (4 : 5) con un hábitat para cada ser, sin los animales: ladera arriba a la izquierda que baja suave hasta la pradera, con la madriguera del zorro excavada en ella, una encina grande a la derecha con una rama para el búho, la madriguera del conejo en la pradera, el agujero del ratón entre las raíces de la encina, matas de hierba alta, hojarasca sobre el suelo, un tocón junto a las setas y, abajo, el suelo cortado con tierra, piedras, una lombriz y los hilos blancos y finos del micelio que salen de las setas y se ramifican hacia la hojarasca.
- **Escena del equilibrio (Difícil)**, hoy con código (`_PintorEscenaEquilibrio`): el claro en horizontal con la ladera y la madriguera de los zorros a la izquierda y un río a la derecha, en cuatro estaciones y en versión de sequía (cielo anaranjado, tierra agrietada y hierba seca). La hierba conviene por matas sueltas, para poder poner más o menos.
- **Recursos** (cuadrados, 240 × 240 px): sol, nube de lluvia, charca, mata de hierba, conejo, madriguera, piedra, bolsa de patatas fritas.
- **Seres de la red**: hierba verde y hierba pálida, encina con bellotas, hojas caídas y setas sobre la hojarasca. Los animales ya existen; el búho debe ser un búho real (orejas de plumas, ojos naranjas).
- **Sucesos** (para la tarjeta de cada uno; hoy se componen con los dibujos de los animales y una insignia, y la sequía con código): campo seco por la sequía, conejo enfermo (sin sangre ni sufrimiento), grupo de zorros llegando, zorro marchándose del claro, y una jaula de granja abierta con visones saliendo (especie invasora).
- **Visón americano** (`claro:vison`, hoy dibujado con código en `lib/ui/ecosistema.dart`): de perfil, cuerpo alargado marrón muy oscuro, patas cortas, cola larga y una mancha blanca en la barbilla. Mejor como animal detallado (`animal:vison`), con el mismo estilo que el conejo y el zorro.

## 6. ¿Vivo o no vivo?

Las cosas y muestras ya tienen ilustración en `assets/ilustraciones/vivo/`, salvo una:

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

Los animales usan los dibujos que ya hay, salvo dos que hoy se pintan con código (`PintorAnimalMarino` en `lib/ui/lupa_respiracion.dart`):

| id | Qué dibujar |
| --- | --- |
| `ballena` | Una ballena azul de perfil nadando, con el vientre claro con surcos, la aleta y un chorro saliendo de los dos agujeros de la cabeza. |
| `tortuga-marina` | Una tortuga marina de perfil, nadando, con el caparazón marrón de placas, la cabeza verde y las aletas delanteras largas. |

Las vistas de la lupa se dibujan con código (`PintorLupaRespira`) porque se mueven una vez al aparecer; si llegan como ilustración, conviene que sean redondas, una por animal, con las flechas del aire o del agua en azul:

- **Delfín y ballena:** el lomo asomando del agua con el agujero de la cabeza (dos en la ballena) y el chorro (en V en la ballena).
- **Tortuga marina:** la cabeza con escamas asomando del agua y el aire entrando por los dos agujeritos de la nariz.
- **Pingüino:** la cabeza y el pico con su agujerito, con vaho saliendo en el aire frío.
- **Murciélago:** la cara con las orejas grandes y la nariz, y el pecho peludo que sube y baja.
- **Peces (sardina, salmón, trucha, atún):** la cabeza bajo el agua, con la tapa de las branquias abierta y las láminas rojas; el agua entra por la boca y sale por detrás de la tapa.
- **Caballito de mar:** la cabeza con el hocico en tubo, la abertura detrás de la cabeza y el agua que entra y sale.
- **Pulpo:** el cuerpo blando con una ventana a la branquia en forma de pluma y el chorro que sale por el sifón.
- **Renacuajo:** la cabeza con los penachos de branquias a los lados.
- **Cangrejo:** el borde del caparazón levantado y los penachos mojados junto a las patas.
- **Saltamontes, abeja y mariposa:** el costado del abdomen con un agujerito en cada anillo y el aire entrando.
- **Lombriz:** el cuerpo de anillos, rosa, brillante y con gotitas, en la tierra, con el oxígeno entrando por la piel.
- **Rana y tritón:** la cabeza con la piel mojada, la nariz por la que entra el aire y la garganta hinchada.
- **Medusa y coral:** el cuerpo finísimo y transparente (los pólipos del coral, con sus tentáculos) y el oxígeno del agua entrando por todos lados.
- **Caracol:** el borde de la concha con el agujero redondo abierto.

Las cajas (`PintorFormaRespira`) dibujan cada forma de respirar: pulmones con la tráquea, arcos de branquias con su peine rojo y el agua que pasa, un agujerito con tubos con anillos (tráqueas), piel fina con un vaso de sangre debajo, piel y pulmones, y una medusa con el oxígeno entrando por todos lados.

## 8. Las defensas del cuerpo

Todo se dibuja hoy con código en `lib/ui/dibujos_defensas.dart`, con volumen y animaciones cortas (las manos se frotan, el agua corre, las plaquetas bajan al corte, el glóbulo blanco sale del capilar y se traga al microbio). Al cambiarlo por ilustraciones, esas animaciones se siguen haciendo con código encima. Los microbios son bacterias sin cara (bacilos con flagelos y cocos en racimo) y el virus es una esfera con espículas. Para cambiarlo por ilustraciones:

| id | Qué dibujar |
| --- | --- |
| `manos`, `pomo`, `panuelo`, `balon`, `manzana`, `toalla` | Las seis cosas de la escena del recreo, cada una sola y sin microbios: unas manos manchadas de jugar, el pomo de una puerta de clase, un pañuelo de papel arrugado, un balón algo sucio, una manzana con gotas de agua y una toalla doblada. Los microbios se pintan encima con código. |
| `fondo-recreo` | La pared y el suelo de baldosas de un pasillo del cole, sin nada encima, de fondo para las seis cosas. |
| `lavabo` | Un lavabo con el grifo abierto, visto de frente, con pared de azulejos y una jabonera, con sitio para unas manos en el centro. |
| `estornudo` | En clase: un niño de perfil a punto de estornudar y dos compañeros sentados al lado, con la pizarra al fondo. Sin gotitas: se animan con código. |
| `panuelo-mesa`, `vacuna` | Un pañuelo usado en una mesa de clase, y un vial con una jeringa. |
| `herida`, `costra` | Una rodilla doblada con un rasguño con tierra, y la misma rodilla con una costra. |
| `corte-piel` | Corte de la piel por dentro (capas de piel, un vaso sanguíneo debajo y un corte en V). |
| `globulo-rojo`, `globulo-blanco`, `plaqueta`, `microbio`, `virus`, `celula-piel` | Las piezas de la sangre, una bacteria y un virus, en el mismo estilo, para usar sueltas. Sin caras. |
| `tejido` | El tejido bajo la piel visto al microscopio, con un capilar abajo a la izquierda, de fondo para cazar microbios. |
| `alumno-sano`, `alumno-enfermo`, `alumno-curado`, `alumno-vacunado` | Un niño en su mesa, de frente, en cuatro versiones, y con varios peinados, tonos de piel y camisetas para que la clase no sea de clones. |
| `emergencia-tobogan` | Un parque con un tobogán y un árbol; al pie de la rampa, un niño tumbado boca arriba con los ojos cerrados y un chichón, y otro niño que llega corriendo. Apaisado (2:1), sin teléfono ni nada que diga qué hacer primero. |

Los cromos de este juego están en la sección 18.

## 9. Un día con Natu

Las opciones usan los dibujos de hábitos que ya hay (`assets/ilustraciones/habitos/`) cuando encajan con lo que dicen. Las escenas, los emblemas de la línea del día y las opciones sin un dibujo que les encaje se pintan hoy con código en `lib/ui/escenas_dia_natu.dart`. El resto de piezas (medidores, bloques de la tarde, reloj) está en `lib/ui/dibujos_dia_natu.dart`. Ninguna escena debe mostrar cuál es la mejor opción.

| id | Qué dibujar |
| --- | --- |
| `despertar` | Escena apaisada (4:1), sin personajes: un dormitorio al amanecer con la ventana (sol saliendo), la cama deshecha, una mesilla con un despertador sonando a las 7:30, una estantería, un armario y una planta. La esquina de arriba a la derecha, despejada para la hora. |
| `desayuno` | La cocina por la mañana: ventana soleada, reloj de pared a las 8, mesa con mantel de cuadros, un plato vacío, una taza que humea y una jarra de agua; al fondo, la nevera y la encimera. |
| `recreo` | El patio del cole a media mañana: el edificio con su reloj a las 11, la valla, un árbol con un banco, una rayuela pintada y una portería, sin balón. |
| `comida` | El comedor del cole: ventanas, un cartel con cubiertos y una mesa larga con bandejas ya vacías. |
| `tarde` | Fuera, por la tarde: cielo anaranjado, una casa con su camino, una valla blanca, árboles y una farola. Sin bici ni balones. |
| `cena` | El comedor de casa al anochecer: ventana con las primeras estrellas, una lámpara que cuelga encima de la mesa puesta (platos vacíos y un vaso) y un aparador. |
| `noche` | El mismo dormitorio de `despertar`, de noche: luna y estrellas por la ventana y la lámpara de la mesilla encendida. |
| `despertar`, `desayuno`, `recreo`, `comida`, `tarde`, `cena`, `noche`, `semana` (emblemas) | Iconos redondos de cada momento para la línea del día: sol saliendo, taza, campana del cole, plato con cubiertos, sol de tarde, cuenco que humea, luna con estrellas y calendario. |
| `lavar-cara` | Un lavabo con el grifo abierto, el espejo y una toalla colgada. |
| `rincon-patio` | El rincón donde se juntan dos tapias del patio, con un taburete solo. |
| `bici` | Una bicicleta de niño, de lado. |
| `sofa-tele` | Un sofá delante de una tele encendida. |
| `consola` | Una pantalla con un juego y el mando de la consola. |
| `cuento-noche` | La camiseta de un pijama, gotas de la ducha y un cuento abierto. |
| `pillar-casa` | Zapatillas corriendo por el suelo de casa y un cojín por el aire. |
| `cena-ligera` | Un plato con un trozo de tortilla y ensalada, un vaso de agua y un reloj a las 8:30. |
| `picar-tele` | Un cuenco de patatas fritas delante de la tele encendida. |
| `leer-cama` | Una cama de noche con un libro abierto sobre la manta y la lamparita encendida. |
| `movil-cama` | Un móvil encendido sobre la almohada, de noche. |
| `deberes`, `parque`, `merienda`, `videojuego`, `tele`, `leer`, `ducha` | Iconos cuadrados de los bloques de la tarde, de un solo color plano para ir sobre el color del bloque. |
| `reloj-dormir` | Esfera de reloj de 12 horas con una luna y un sol pequeños, sin agujas (se pintan con código). |

## 10. El laboratorio de la luz

Todo se dibuja hoy con código en `lib/ui/dibujos_oscuras.dart`, ya con volumen (degradados, luces y sombras): el cuarto con suelo de tablas, la ventana con cortinas y paisaje, el armario con su percha, la caja de cartón con un haz de luz, el flexo articulado con su cono de luz, el vaso de precipitados y el lago con orilla, montes y piedras. Para cambiarlo por ilustraciones:

| id | Qué dibujar |
| --- | --- |
| `cuarto` | Un cuarto visto de frente con una ventana soleada a la izquierda (con alféizar) y un armario abierto y oscuro a la derecha, sin macetas. |
| `judia-luz`, `judia-oscuras` | Una judía en su maceta en cuatro fases (2, 5, 8 y 10 días): con luz, verde y con hojas grandes; a oscuras, más larga, fina, amarilla y con hojas pequeñas. |
| `caja-laberinto` | Una caja de cartón abierta por delante, vista de frente, sin tabiques (se pintan con código). |
| `elodea` | Un vaso de agua con una ramita de elodea y una lámpara de flexo a un lado, por separado para poder moverla. |
| `hueco-maceta` | El sitio vacío donde se pone una maceta: un contorno punteado y redondeado con la sombra de una maceta, en versión clara (alféizar) y oscura (armario). |
| `regadera` | Una regadera pequeña, vista de lado con el caño a la izquierda, en una balda; se gira con código para inclinarla, así que el centro del dibujo debe estar en el cuerpo. |
| `lago` | Un lago visto de lado: orilla poco honda con plantas a la izquierda y fondo hondo sin plantas a la derecha, con el agua del mismo color en todas partes. |
| `judia-ventana` | Una judía en su maceta sobre un alféizar, en tres versiones: doblada hacia el cristal, doblada hacia dentro y recta; y otra pálida que se va poniendo verde. |
| `fabrica-hoja` | Una hoja grande vista de frente con cinco huecos marcados alrededor: sol arriba, raíces abajo por el tallo, poros en el envés, el resto de la planta y el aire. |

## 11. Laboratorio de germinación

Todo se dibuja hoy con código en `lib/ui/dibujos_germinacion.dart`. Para cambiarlo por ilustraciones:

| id | Qué dibujar |
| --- | --- |
| `judia-seca`, `judia-hinchada` | Una judía roja vista de lado: seca, pequeña y arrugada; hinchada, más grande y lisa. |
| `judia-pelada` | La misma judía sin piel, color crema, con la raya donde se separan las dos mitades. Mejor en capas: la piel por trozos para quitarla poco a poco. |
| `judia-abierta` | Las dos mitades (cotiledones) vistas por dentro, separadas en un plato. La plantita (embrión) pegada al borde de una mitad, pequeña pero reconocible: raicita y dos hojitas. La piel quitada a un lado. |
| `sitios-remojo` | Tres viñetas cuadradas: un vaso de agua, una ventana con sol y alféizar, y el interior de una nevera con baldas. Sin la judía, que se pinta encima. |
| `macetas-huerto` | Una maceta de barro vista de frente en una mesa, con la tierra a la vista. Variantes de lo que la rodea: tierra reseca y agrietada con un sol fuerte; una judía encima de la tierra, picotazos y un pájaro en el borde; escarcha, carámbanos y copos; un charco con burbujas y nubes grises. Además, una plantita recién salida. |
| `lupa-tierra` | Una lupa con un corte redondo de tierra y, dentro, cinco variantes: judía arrugada en tierra seca, hoyo vacío, judía con cristales de hielo, judía oscura y podrida en tierra encharcada, y judía muy honda con un brote pálido en gancho que no llega arriba. |
| `herramientas-huerto` | Seis iconos: regadera, maceta con agujeros que escurre, campana de cristal para abrigar, puñado de tierra, pala de jardín y lámpara. |
| `germinador` | Un bote de cristal con tapa, papel secante mojado y una judía apretada contra el cristal con una raicita. Por separado, la raíz y el tallo en tiras para curvarlos. |
| `plantulas-cotiledones` | Tres plantitas de judía recién germinadas en tierra: con sus dos cotiledones, con uno y sin ninguno. Cada una en cinco alturas, con los cotiledones cada vez más arrugados. |
| `escenas-semilla` | Un surco con judías caídas de cualquier manera; un desierto con un cactus y semillas en la arena; la pipa de calabaza y la semilla de zanahoria sobre una regla. |
| `corte-tierra` | Un corte de tierra visto de lado, con cielo y sol arriba, una judía y un brote con hojas que acaba de salir. |
| `ficha-semilla` | Una tarjeta de ficha técnica con hueco para la semilla sobre una regla de 2 cm. |

## 12. El viaje de la sangre

Todo se dibuja hoy con código en `lib/ui/dibujos_circulacion.dart`, con órganos de forma real (corazón con sus vasos, pulmones con lóbulos y bronquios, riñón con corteza y pirámides, músculo en huso, intestino con vellosidades) y animaciones cortas: el corazón late y la línea del monitor se va dibujando, el niño de cada escena se mueve, las flechas del circuito corren y el aire entra y sale por la tráquea. El cromo `aparato-excretor` es provisional, generado con código para que el álbum tenga su imagen: hay que sustituirlo por una ilustración con el estilo común.

| id | Qué dibujar |
| --- | --- |
| `aparato-excretor` (cromo, `assets/cromos/aparato-excretor.webp`) | Como el cromo del aparato circulatorio: la silueta de un niño de frente y, dentro, los dos riñones con forma de judía, los dos tubitos (uréteres) que bajan y la vejiga con un poco de orina amarilla. |
| `fonendo` | Un fonendo infantil de colores, con la campana redonda y los dos auriculares. |
| `latidos` | Un corazón de verdad (con la aorta, la arteria pulmonar y la vena cava) y una pantallita negra con rejilla y la línea verde del latido. |
| `consulta` | El niño de frente en la consulta, con la pared, una regla de medir y un cartel para la vista, sin nada que diga dónde está el corazón. Mismo encuadre (3:4) que hoy. |
| `nino-actividades` | Tres escenas apaisadas (5:2) con el mismo niño: durmiendo en su cama con la luna en la ventana, andando al cole con la mochila y corriendo por el parque (no Natu: el juego habla del cuerpo del jugador). La de correr también con gotas de sudor. |
| `circuito-sangre` | Un esquema amable del cuerpo con los pulmones arriba, el corazón en medio y un músculo de la pierna abajo, unidos por dos circuitos de tubos rojos y azules con flechas. |
| `globulo-rojo` | Un glóbulo rojo sin cara (un disco con el centro hundido), en dos colores: rojo oscuro (sin oxígeno) y rojo vivo (con oxígeno). |
| `paradas-sangre` | Cuatro órganos grandes (pulmones con alvéolos, intestino delgado con vellosidades, riñón con uréter y vejiga vacía y llena, músculo con fibras) y, para cada uno, un fondo de intercambio en dos franjas: arriba el interior del órgano (aire del alvéolo, comida digerida, riñón, músculo), en medio una pared fina con poros y abajo un capilar con sangre roja. |
| `sustancias` | Cuatro iconos: oxígeno (dos bolitas azules unidas), dióxido de carbono (una bolita gris entre dos azules), nutrientes (un anillo de azúcar dorado con granitos) y desechos (motitas verdes). |
| `diafragma` | El tronco por dentro de frente: nariz, tráquea, bronquios, pulmones y el diafragma como una cúpula debajo, en dos posiciones (arriba con los pulmones vacíos y abajo con los pulmones llenos). |
| `referencias-preguntas` | Imágenes apaisadas (5:3) que acompañan a las preguntas sin dar la respuesta: el tronco de un niño con cada órgano en su sitio (pulmones, intestino, riñones y vejiga, músculos, corazón), el corazón en el pecho con una lupa que lo amplía, el aparato urinario con la aorta y la vena cava, y un niño que corre sudando con un círculo que enseña la piel por dentro (una glándula del sudor con su conducto, un vaso sanguíneo y una gota que sale por el poro). |

## 13. El viaje de la savia

Todo se dibuja hoy con código en `lib/ui/dibujos_savia.dart`, con contorno, degradados y brillos: maceta cortada con raíces y pelillos, regadera con alcachofa, clavel con cáliz y pétalos dentados en vasos de cristal, apio con costillas y su corte en una lupa, bolsas de plástico con arrugas y gotas, tallo con una ventana que deja ver el xilema (con anillos) y el floema (con cribas), árbol con corteza y anillo de madera, y estomas como dos células alrededor de un poro. La ilustración final debería mantener esos rasgos. El cromo `transpiracion` es provisional, generado con código para que el álbum tenga su imagen: hay que sustituirlo por una ilustración con el estilo común.

| id | Qué dibujar |
| --- | --- |
| `transpiracion` (cromo, `assets/cromos/transpiracion.webp`) | Una hoja grande al sol con unos estomas como boquitas abiertas y volutas de vapor de agua que suben de ellos. |
| `planta-maceta` | Una planta en maceta en dos versiones: mustia (hojas caídas, tierra seca y clara) y sana (hojas firmes, tierra oscura y húmeda). Debajo de la tierra se ven las raíces, como en un corte de la maceta. |
| `regadera` | Una regadera infantil de colores, de perfil, derecha e inclinada echando agua. |
| `claveles` | Un vaso con agua de color y un clavel blanco, en tres resultados: igual de blanco, con los pétalos teñidos del color y marchito. Y el clavel con el tallo partido en dos vasos (azul y rojo) con la flor mitad azul y mitad roja. |
| `apio-corte` | Un tallo de apio con sus hojas en un vaso de agua roja, en dos momentos: recién metido y al día siguiente, con rayitas rojas que suben por el tallo y los nervios de las hojas teñidos. Un cuchillo infantil sin punta y el corte visto de cerca, con los puntitos rojos de los tubos. |
| `bolsas-transpiracion` | Tres plantas iguales con una bolsa transparente atada: una al sol (bolsa muy empañada, con gotas), una a la sombra (poco empañada) y una sin hojas (sin empañar). |
| `vasos-planta` | Una planta con su tallo por dentro, como una ventana: los vasos leñosos (en la madera, con anillos) y los liberianos (en la corteza, con cribas), los dos de colores neutros parecidos para que no se distingan por el color, con una gota de agua y un grano de azúcar que viajan por ellos entre la raíz, las hojas, el fruto y un brote, y volutas de vapor saliendo de las hojas. |
| `corte-rama` | El corte de una rama visto de frente: corteza agrietada por fuera y, por dentro, la capa de vasos liberianos; la madera con anillos y los poros de los vasos; la médula blanda en el centro. Y dos lupas: tubos huecos con refuerzos en espiral y agua subiendo, y filas de células vivas con tabiques agujereados y granos de azúcar. |
| `solo-hojas` | La planta en maceta con gotas en las hojas y la tierra seca, en tres resultados: mustia y seca, más grande e igual de sana. |
| `tiron-agua` | Una planta con el tallo abierto para ver un vaso lleno de agua, volutas de vapor saliendo de las hojas y agua entre la tierra, junto a las raíces. |
| `estomas-calor` | Una planta al sol fuerte en tierra cuarteada y una lupa sobre la piel de su hoja con dos estomas, abiertos soltando vapor y cerrados. |
| `dormitorio-noche` | Una habitación de noche: un niño dormido en la cama, una planta en la mesilla y la luna por la ventana. |
| `rama-anillada` | Una rama a la que se ha quitado un anillo de corteza, en tres resultados: abultada por encima del corte, seca e igual que antes. |
| `hoja-dia-noche` | El corte de una hoja, de día (con sol y rayos) y de noche (con luna): piel de arriba, células en empalizada con cloroplastos, células esponjosas con huecos de aire y piel de abajo con un estoma. Moléculas de oxígeno (dos bolas rojas) y de dióxido de carbono (una negra entre dos rojas) entrando o saliendo por el estoma. |

## 14. Los cinco sentidos

Las cosas que se notan (tambor, flores, peluche, fresa, arcoíris, humo, cazuela, semáforo) y las tarjetas de los órganos usan las ilustraciones de `assets/ilustraciones/sentidos/`. El resto se dibuja hoy con código en `lib/ui/dibujos_laboratorio_sentidos.dart`.

| id | Qué dibujar |
| --- | --- |
| `cabeza-sentidos` | Un niño o una niña de frente, de los hombros para arriba (camiseta, cuello y una mano levantada con la palma hacia delante; el brazo sale del hombro, con el codo fuera del cuerpo), con ojos sencillos como en el resto de ilustraciones (sin brillos), en cinco versiones: normal; con un antifaz de dormir con estrellitas; con el antifaz y la boca abierta mordiendo; con el antifaz y una pinza de tender de madera cerrada sobre la nariz; y con el antifaz, la pinza y la boca abierta. Las tarjetas de los cinco sentidos reutilizan los dibujos de ojos, oreja, nariz, boca y mano de `assets/ilustraciones/sentidos/`. |
| `trozos-iguales` | Un platito con un trozo redondeado de color crema pálido, igual para la manzana pelada y la patata cruda (no se tiene que notar cuál es), entero y con un mordisco. |
| `sabor-manzana`, `sabor-patata`, `sabor-duda` | Lo que se piensa al morder, para un bocadillo de pensamiento: una manzana roja con hoja, una patata con sus ojitos y una nube con un signo de interrogación. |
| `pinza-tender` | Una pinza de tender de madera sola, abierta y cerrada, con su muelle. |
| `mano-cazuela` | Un antebrazo con manga y una mano que baja a tocar algo, vista desde un lado (acompaña a la cazuela en la pregunta del dolor). |
| `regla-dedos` | Una regla amarilla de 50 cm, vertical, sujeta por arriba en pinza por la mano de otra persona (el índice por detrás de la regla, el pulgar por delante y los otros dedos recogidos); abajo, junto al cero, tu mano igual pero con el pulgar levantado, abierta. Aparte, tu mano con el pulgar cerrado sobre la regla. |
| `compas-piel` | Un compás de puntas romas abierto 1 cm, con su regla, y un niño o una niña de espaldas, sin camiseta, con un brazo estirado hacia un lado (tan largo como el que cuelga) y la mano abierta con la palma hacia arriba, para tocarle la espalda, el antebrazo, la palma y la yema de un dedo. |
| `sistema-nervioso` | Un niño de frente y de cuerpo entero, en pantalón corto, con proporciones de niño (las manos llegan a medio muslo) y un brazo que baja hacia una cazuela sobre una mesita, en el que se ven el cerebro, el ojo, la médula espinal como un cordón dentro de las vértebras, los nervios del brazo en amarillo y el músculo del brazo. Cada parte que se toca (cerebro, ojo, médula, músculo y piel de la mano) lleva un contorno suave a rayas. |

## 15. Plantas sin semillas («La película de la planta», Difícil)

Hoy se dibujan con código en `lib/ui/dibujos_vivero.dart`, ya con volumen (degradados, luces y sombras): hojas dentadas en la fresera, la banda oscura de las hojas del geranio, las capas del bulbo, un bulbo hijo junto a la madre y un vaso de cristal con brillos sobre una mesa. Ya no hay maceta aparte: el trozo se toca o se lleva a la pantalla. Cada planta necesita la madre entera, con la tierra cortada para ver lo que hay debajo, y sus tres trozos sueltos sobre fondo claro. Para la película: el trozo bueno en un vaso transparente con tierra, el mismo con raíces, con un brote y la planta hija ya crecida en el vaso. Para los trozos que no crecen: cada uno seco o podrido en el vaso.

| id | Qué dibujar |
| --- | --- |
| `vivero-patata` | Una patatera con flores blancas y, bajo tierra, tres patatas con ojos colgando de sus tallos. Trozos: un trozo de patata con un ojo del que asoma un brote morado, un trozo sin ojos y una hoja compuesta de la patatera. |
| `vivero-fresa` | Una fresera con fresas rojas, una flor blanca y un estolón que corre por el suelo con una plantita hija enraizando al final. Trozos: el estolón con su plantita, una fresa y una flor blanca. |
| `vivero-tulipan` | Un tulipán rojo y, bajo tierra, su bulbo con raíces. Trozos: el bulbo (con capas, como una cebolla), un pétalo rojo y una hoja larga. |
| `vivero-geranio` | Un geranio con ramilletes de flores rojas y tallos con nudos marcados. Trozos: un esqueje (un trozo de tallo con dos hojas redondas), una hoja suelta con su rabito y un ramillete de flores con su rabito. |

El cromo «Plantas sin semillas» está en la sección 18.

## 16. El brazo por dentro («Explora el cuerpo», Medio)

Hoy se dibuja con código en `lib/ui/dibujos_brazo.dart`, con el mismo azul de radiografía que el esqueleto. Los dos músculos van del mismo color: el que se encoge solo se distingue por su forma. El antebrazo gira en el codo y los músculos cambian de forma mientras se arrastra, así que conviene que la ilustración vaya por piezas sueltas, sobre fondo transparente, que se colocan encima del dibujo:

| id | Qué dibujar |
| --- | --- |
| `brazo-superior` | El brazo de perfil, del hombro al codo, en radiografía: el húmero blanco, la silueta azul del brazo y un trozo del tronco a la izquierda. Delante del hueso, el hueco para el bíceps; detrás, el del tríceps. |
| `brazo-antebrazo` | El antebrazo con el cúbito y el radio, y la mano con el pulgar hacia delante, en la misma radiografía. Se gira desde el codo. |
| `biceps-relajado`, `biceps-encogido` | El bíceps rojo con sus fibras: largo y delgado (relajado) y corto y abultado (encogido), del mismo rojo en los dos. Con sus tendones blancos en las puntas. |
| `triceps-relajado`, `triceps-encogido` | Lo mismo con el tríceps, detrás del húmero. |

## 17. Portadas de juegos recientes (4)

Las portadas de Carrera de relevos, Explora el cuerpo (antes Linterna y microscopio: conviene rehacerla sin la linterna), La película de la planta y La planta a oscuras (ahora El laboratorio de la luz: conviene rehacerla con las dos macetas) están en `assets/mundos/`. Mantienen el formato de libro abierto y llevan ilustraciones con el estilo de los cromos en las páginas.

## 18. Cromos que han cambiado o son nuevos (19)

Estos cromos han cambiado de contenido para que encajen con lo que enseña su nivel, o son nuevos. Se ha quitado su ilustración anterior y, mientras tanto, se ven con un dibujo provisional hecho con código (`lib/ui/cromos_provisionales.dart`). Conservan su id para no perder el progreso guardado.

- **Dónde:** `assets/cromos/<id>.webp`, con el estilo común de arriba.
- **Al tenerla:** quitar el id de `cromosConArtePendiente` y de `cromoProvisional` en `lib/ui/cromos_provisionales.dart`, añadirlo a `_cromosConWebp` en `lib/ui/arte_webp.dart` y poner `"arteCromo": true` en su ficha de `content/catalog.json`.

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
| `planta-adaptada` | Herbario desmontable, Medio | Cada planta, su casa | Tres plantas en fila, cada una en su sitio: un cactus de tallo gordo en la arena, un nenúfar con hojas anchas flotando en una charca y una planta en cojín pegada a las piedras de la alta montaña. (El provisional es el cactus del juego en su desierto.) |
| `plantas-con-truco` | Herbario desmontable, Difícil | Plantas con truco | Una drosera en primer plano, con sus hojas en cuchara llenas de gotitas pegajosas y un mosquito atrapado; detrás, más pequeñas, una salicornia en el barro salado y una retama de varas verdes. (El provisional es el pliego de la drosera.) |
| `platanera` | Árbol, arbusto o hierba, Difícil | Platanera | Una platanera muy alta junto a un niño, con su «tronco» de vainas enrolladas, hojas enormes rasgadas por el viento y un racimo de plátanos verdes con la flor morada colgando. (El provisional es la platanera del juego.) |
| `manos-y-pies` | Explora el cuerpo, Fácil | Manos y pies | Una mano abierta vista por la palma junto a la huella de un pie descalzo en la arena; en la yema del índice se ven las líneas de la huella dactilar. (El provisional es la mano del juego.) |
| `higado` | Cada pieza en su sitio, Difícil | Hígado | El hígado, granate y grande, debajo de las costillas del lado derecho, con la vesícula verde asomando por debajo; sin cara. (El provisional es el hígado del atlas.) |
| `herida-cura` | Las defensas del cuerpo, Medio | Una herida que se cura | Una rodilla con un rasguño en tres viñetas: la herida que sangra un poco, la costra oscura y la piel nueva y rosada. (El provisional es la costra del juego.) |
| `celula` | Así empieza una vida, Difícil | De una célula a billones | Una célula redonda que se divide en dos, en cuatro y en ocho, en fila de izquierda a derecha. |
| `de-semilla-a-semilla` | La película de la planta, Difícil | Plantas sin semillas | Una fresera con su estolón corriendo por el suelo y una plantita hija enraizando al final. |
| `necesidades-seres-vivos` | Monta el ecosistema, Fácil | Lo que necesitan los seres vivos | Un claro con sol, una charca, hierba verde, un conejo comiendo y la entrada de una madriguera. |
| `especie-invasora` | Monta el ecosistema, Difícil | El equilibrio del claro | Un claro con hierba, conejos y zorros en una balanza de madera; en la orilla del río, un visón americano oscuro llega y la desequilibra. (El provisional es una balanza con el conejo y el zorro.) |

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
- **Cromo `recursos-plantas`:** ahora es «De la planta al producto». Su ilustración (trigo, cebolla, patata y algodón) sigue valiendo a medias; conviene rehacerla con el trigo y el pan, el olivo y el aceite, la remolacha y el azúcar, y el algodón y una camiseta.

## 20. ¿Huevo o barriga? (Medio y Difícil)

Hoy se dibujan con código en `lib/ui/dibujos_nacimiento.dart`, con el mismo marco redondeado que los demás pasos; la ilustración va en `assets/ilustraciones/nacimiento/<id>.webp`, cuadrada y sin fondo.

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

Cada herramienta del laboratorio abre un primer plano dentro de una lupa redonda. Hoy se dibujan con código (`lib/ui/lupa_laboratorio.dart`, `_PintorLupa`, y `lib/ui/lupa_dieta.dart` para «Picos, dientes y huellas»); la ilustración iría en `assets/ilustraciones/lupa/<juego>-<animal>-<herramienta>.webp`, cuadrada, con el fondo claro de la lupa.

- **Picos, dientes y huellas, Fácil** (herbívoros, lobo, lince, jabalí y oso): la dentadura en rayos X (blanca sobre azul oscuro, con los colmillos, los incisivos y las muelas de cada uno), el plato con lo que come y la mandíbula con flechas que enseñan si corta de arriba abajo o muele de lado a lado.
- **Picos, dientes y huellas, Medio** (águila, búho, garza, pato cuchara, ardilla y castor): la cabeza de perfil (de frente el búho) con el pico o los dientes señalados por un halo amarillo (el gancho del águila, el pico escondido entre las plumas del búho, la lanza de la garza sobre el agua, el pico en cuchara con su peine, los incisivos naranjas de la ardilla con una avellana y los del castor sobre un palo mordido); la pata (dedos amarillos con uñas negras curvas sobre una rama, los mismos con plumas en el búho, dos zancos en el agua con una flecha que marca lo largos que son, la pata naranja palmeada vista desde abajo, dos manos que agarran una piña, y la mano del castor con una rama y su pata de atrás palmeada bajo el agua); y un plato sobre un mantel de cuadros con su comida (conejo y perdiz, dos ratones, pez y rana, agua con larvas, pulgas de agua y semillas, piña, nuez, bellota y seta, y una rama con hojas, tiras de corteza y una hoja de nenúfar).
- **Picos, dientes y huellas, Difícil**: la huella en el barro; la pata que la deja (la pezuña partida en dos con los espolones sobre la roca, el casco redondo con el mechón de pelo, la mano de la nutria con la membrana entre los cinco dedos, la almohadilla del lobo con las uñas a la vista y la del lince sin ellas); y el suelo con su rastro (huellas partidas subiendo por la roca, herraduras en el prado, huellas de cinco dedos hacia el río, y el rastro en línea recta del lobo en la nieve y del lince en el monte).
- **Grupos de animales, Fácil y Medio**: ya dibujados con código en `lib/ui/dibujos_grupos.dart`, con la forma de cada uno de los 12 animales (esqueleto en rayos X, piel de cerca y cuerpo con las patas, alas, brazos o aletas resaltadas). No hace falta ilustración salvo que se quiera otro estilo.
- **Grupos de animales, Difícil** (`PintorEscenaTemperatura` en `lib/ui/laboratorio_temperatura.dart`): el sitio de cada animal de día y de noche, con estrellas o nubes, colinas, una roca al sol para la lagartija, el río para la trucha y la charca para la rana. Los termómetros y la gráfica se quedan con código.
- **Portada de Grupos de animales** (`assets/mundos/grupos.webp`): es provisional, compuesta con dibujos que ya había (gorrión, lagartija y caballito de mar en la página izquierda; escarabajo, pulpo y cangrejo en la derecha). Conviene rehacerla con el mismo libro abierto que las demás: a la izquierda, vertebrados con su esqueleto asomando; a la derecha, invertebrados.
## 22. Cromos de La reserva que conviene rehacer (2)

Tienen ilustración, pero salen animales que no están en su nivel. Al rehacerlos se sustituye el fichero `assets/cromos/<id>.webp` y no hay que tocar el código.

| id | Juego y nivel | Título | Qué dibujar |
| --- | --- | --- | --- |
| `herbivoro` | Picos, dientes y huellas, Fácil | Herbívoros, carnívoros y omnívoros | Un ciervo comiendo hierba, un lobo con un hueso y un jabalí hozando bellotas, juntos en un claro del bosque. (La actual tiene un búho, que no sale en el nivel.) |
| `pico-garra` | Picos, dientes y huellas, Medio | Picos, dientes y garras | Un águila real con el pico en gancho, una garza real con el pico largo en el agua y una ardilla roja royendo una piña. (La actual tiene un martín pescador, que no sale en el nivel.) |

El resto de cromos de La reserva encajan con su nivel. El de `branquias` («Huellas, pezuñas y garras») enseña una huella palmeada, que sirve para la nutria del nivel.

## 23. Carrera de relevos

Los corredores usan los dibujos de animales que ya hay. Se pintan con código en `lib/ui/dibujos_carrera.dart` (`_PintorTramo`, `_PintorCalle` y `_PintorMeta`):

| id | Qué dibujar |
| --- | --- |
| `tramo-vuela`, `tramo-anda`, `tramo-nada`, `tramo-trepa`, `tramo-salta`, `tramo-repta` | El fondo de cada tramo de la pista, alto y estrecho (1 : 2), sin animales: cielo con nubes, prado con hierba, agua, una cuesta con rocas y un árbol para trepar, piedras sobre un arroyo para saltar de una a otra, y tierra con un túnel bajo la hierba. Los tramos se ponen uno al lado del otro, así que los bordes de la izquierda y la derecha deben encajar con el suelo a la misma altura. |
| `calle-rival` | Una calle de pista de atletismo vista de lado, larga y estrecha, con su raya blanca. |
| `meta` | La línea de meta a cuadros con un arco y banderines. |

## 24. Explora el cuerpo

Las escenas se dibujan con código en `lib/ui/dibujos_linterna.dart` (`EscenaLinternaPintor`) sobre un lienzo de 300 × 400, con volumen. Las partes que se tocan tienen su forma propia en el mismo lienzo, así que la ilustración tiene que respetar las mismas medidas y posiciones. El niño de fuera y el esqueleto son el mismo cuerpo: hombros en (112, 138) y (188, 138), codos en (92, 198), muñecas en (76, 252), caderas en (132, 262), rodillas en (130, 320) y tobillos en (128, 366), con el lado derecho en espejo. Ningún dibujo lleva rótulos: los nombres salen al encontrar cada parte.

| id | Qué dibujar |
| --- | --- |
| `nino` | Un niño de pie en su cuarto (pared clara, ventana y suelo de madera), de frente, con camiseta azul de manga corta, pantalón corto azul oscuro, calcetines blancos y zapatillas rojas, y los brazos un poco separados del cuerpo. Codos y rodillas al aire, para que se vea dónde se doblan. |
| `nino-consulta` | El mismo niño en la misma postura, delante de la placa de una sala de rayos X (pared verde agua y suelo gris). Es el fondo del escáner de Medio. |
| `mano` | Una mano derecha grande, abierta y vista por la palma, con los dedos hacia arriba y el pulgar a la izquierda, separado de los demás. Que se vean bien las rayas de cada dedo (donde se doblan), las yemas y las líneas de la palma, sin dibujar las huellas (es lo que se pregunta). Abajo, la muñeca con la manga. |
| `pie` | El pie derecho visto de lado, por dentro, apoyado en el suelo: el talón atrás, el arco en alto (con un hueco claro entre la planta y el suelo), el dedo gordo delante con su uña, y el hueso del tobillo que se nota bajo la piel. Arriba, la pierna con el pantalón corto. |
| `esqueleto` | El mismo cuerpo en rayos X: silueta azul sobre fondo azul oscuro y los huesos blancos con un brillo suave (cráneo con mandíbula y dientes, clavículas, omóplatos bien visibles detrás de las costillas, costillas con esternón, columna, pelvis, fémur, rótula, tibia y peroné, húmero, cúbito y radio, y los huesos de las manos y los pies). |
| `celula-animal`, `celula-vegetal` | Sobre el portaobjetos de un microscopio, una célula animal redondeada (membrana, citoplasma con gránulos, mitocondrias con sus crestas y núcleo con nucléolo y poros) y una vegetal rectangular pegada a trozos de sus vecinas (pared con fibras, membrana por dentro, cloroplastos con sus discos, vacuola grande y núcleo). |
| `organizacion` | El cuerpo con el aparato digestivo (esófago, estómago e intestinos) y dos lupas que amplían un trozo: una con el tejido de la pared del estómago (células iguales pegadas) y otra con una de esas células. |

El brazo de Medio está en la sección 16.

## 25. La película de la planta

Los fotogramas se dibujan con código en `lib/ui/dibujos_pelicula.dart` (`PintorPelicula`) en un lienzo de 100 × 100 con el cielo arriba y la tierra a partir de y = 72. Las plantas sin semillas del Difícil están en la sección 15.

| id | Qué dibujar |
| --- | --- |
| `pelicula-<planta>-<fase>` | Cuatro plantas en siete momentos cada una. Las plantas son `judia` (trepa por una caña, con hojas de tres hojuelas, flores blancas y lilas y vainas), `girasol` (tallo gordo y peludo, hojas grandes), `tomatera` (atada a un tutor, con hojas recortadas, ramilletes de flores amarillas y tomates) y `encina` (árbol joven de copa redonda y verde oscuro). Los momentos son: `semilla` en su hoyito bajo tierra; `germina`, con lluvia, la semilla abierta, la raíz con pelillos y el tallito en gancho; `brote`, con los cotiledones de cada planta (la bellota se queda bajo tierra); `planta`; `flor` (en la encina, amentos que cuelgan); `poliniza`, con una abeja visitando las flores (en la encina, el viento que se lleva el polen); y `fruto`, con un fruto abierto en el suelo para ver las semillas: una vaina con judías, pipas caídas, medio tomate y bellotas. Mismo encuadre en los 28: cielo con sol y lomas, y la tierra cortada desde un poco por debajo de la mitad, con las raíces a la vista. |

## 26. Paisajes de Explorar

Los tres paisajes de Explorar («La reserva viva», «El jardín del invernadero» y «El cuerpo por dentro») se pintan con código: la reserva y el invernadero con `PintorMapaExplorar` (`lib/ui/explorar/mapa_explorar.dart`), a cuatro horas (mediodía, atardecer, noche y amanecer), y el cuerpo con `PintorBiomasSantuarioDetallado` (`lib/ui/dibujos_natu/paisajes_explorar.dart`). El mapa de la reserva también es el fondo del laboratorio «Expedición Día y Noche». Encima se colocan los cromos en los sitios de `lib/ui/explorar/lugares_explorar.dart` (x e y de 0 a 1), así que la ilustración tiene que dejar libre cada sitio y respetar dónde está:

- **La reserva viva** (`assets/mundos/explorar-reserva.webp`, apaisado 5 : 4, en versión de amanecer, mediodía, atardecer y noche): arriba, la copa de la selva con una rama a la izquierda (el tucán, en 0,11 · 0,20), el cielo abierto (la carrera), un nido en la ladera de la montaña (¿Huevo o barriga?) y la costa helada a la derecha (el pingüino); en medio, el claro del bosque, la pradera y el prado de la montaña; más abajo, las dunas del desierto a la izquierda (el camello), el bosque templado (el oso), la orilla de la pradera (Picos, dientes y huellas), la charca de agua dulce (la rana) y el arroyo de la charca (¿Cómo respira?); y abajo, el mar: océano abierto (el delfín), playa de rocas (Grupos de animales), orilla limpia (Cuida la reserva) y el arrecife (el pulpo). Sin animales: los ponen los cromos.
- **El jardín del invernadero** (`assets/mundos/explorar-invernadero.webp`): dehesa, pradera con colmena, bosque de hoja caduca, ladera soleada, ribera del arroyo, rincón del herbario, huerta, campo de cultivo y, abajo, la tierra cortada con las raíces.
- **El cuerpo por dentro** (`assets/mundos/explorar-cuerpo.webp`, vertical 330 × 380): un niño de frente en el centro sobre un fondo de puntos con un foco suave, con una ventana en el tronco que deja ver la columna, las costillas y el diafragma, y los huesos de brazos y piernas en blanco. Los órganos (cerebro, pulmones, corazón, hígado, estómago, intestinos y esqueleto) los ponen los cromos encima, así que su sitio debe quedar libre. Los demás juegos van en dos columnas a los lados (los de la izquierda, en azul; los de la derecha, en verde), unidos por una línea discontinua corta a la parte del cuerpo que tratan: la oreja, la boca, el brazo, la mano y el pie a la izquierda; la cabeza, el ombligo, la otra mano y la rodilla a la derecha (`conexionesCuerpo`).

Para usarlos habría que pintar el WebP debajo de los cromos en `lib/ui/explorar/paisaje_explorar.dart` en lugar del pintor.

## 27. Tarjetas de dificultad de La reserva

Cada nivel enseña en su tarjeta dos dibujos pequeños de lo que se hace en él. En «Cada uno a su hogar», «Picos, dientes y huellas» y «Grupos de animales» se eligen en `muestrasNivelLugar` (`lib/ui/muestras_nivel.dart`), y en «Monta el ecosistema» en `_muestrasNivel` (`lib/ui/ecosistema.dart`). Casi todos ya tienen WebP; estos todavía se pintan con código:

| id | Dónde sale | Qué dibujar |
| --- | --- | --- |
| `temp-sangre` (`assets/ilustraciones/retos/temp-sangre.webp`, cuadrado) | Grupos de animales, Difícil, y dibujo provisional del cromo `artropodo` | Dos termómetros juntos: uno rojo y alto con un sol pequeño encima (sangre caliente) y otro azul, más bajo, con una flecha que sube y baja (sangre fría). |
| `lluvia`, `setas` | Monta el ecosistema, Fácil y Medio | Los de la sección 5 (recursos y seres de la red). |
| Sucesos `sequia` e `invasora` | Monta el ecosistema, Difícil | Los de la sección 5 (sucesos y visón americano). |

## 28. Polen y semillas viajeras

**Ejemplares nuevos** (`assets/ilustraciones/retos/<id>.webp`, mismo estilo que `cadillo-pelo.webp` o `abeto-cono.webp`). Hoy se ven con un dibujo provisional de `lib/ui/dibujos_nuevos_juegos/pintor_iconos.dart`.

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

## 30. Herbario desmontable: partes y adaptaciones

Todo se dibuja hoy con código en `lib/ui/dibujos_herbario.dart`. Estilo ilustrado y limpio, sin texto, sin ✓/✗ y sin nada que diga qué pieza es la buena. Los fondos no deben llevar plantas que regalen la respuesta (nada de cactus en el desierto ni nenúfares en la charca).

- **Escenas (9)**, en 100 × 80 y con el suelo cortado para ver las raíces (`PintorEscena`, `PintorSitio`): el monte del viento, el prado de las cabras (con valla y una cabra a lo lejos), el bosque oscuro (copas que tapan el cielo), el desierto (mesetas de roca a lo lejos, aire que tiembla de calor, ondas en una capa fina de arena y roca gris con estratos debajo), la charca (arboleda en la otra orilla, agua dulce que se oscurece con la hondura, rayos de luz, cantos en el fondo, juncos con su espiga, peces y una libélula), la alta montaña (sierras azuladas, picos con nieve y cara en sombra, un águila, piedras con líquenes y poca tierra sobre roca agrietada), la turbera (lomas bajas con niebla, montículos de musgo esponjoso, hierba algodonera, charquitos oscuros y la turba por capas empapada, sin plantas que atrapen insectos), la marisma (mar con olas, raya de algas de la marea, caños de agua salada, costra de sal cuarteada, barro gris por capas con conchas, gaviotas y una garceta) y el monte seco (lomas secas, encinas con su sombra, suelo cuarteado, una capa de arcilla roja y, muy abajo, el agua que queda en verano).
- **Piezas (14)**, que encajan entre sí en la escena y sueltas en la bandeja (`PintorPieza`): raíces pequeña, larga y fuerte, anchas y poco hondas, y esponjosas con aire; tallos fino y liso, con pinchos, gordo y jugoso, largo, blando y hueco (en la charca llega a la superficie), y tallitos cortos en cojín; hojas pequeñas, grandes y finas, en forma de espina, redondas con cera (flotan en la charca) y con pelillos blancos.
- **Cómo se estropea (8)**: arrancada por el viento, comida por la cabra (queda un tocón), pálida por falta de luz, seca, podrida, hundida sin luz, helada con escarcha y con el tallo roto.
- **Lo que pasa al probar**: ráfagas de viento, la cabra que llega y se come la planta o se pincha el hocico y huye, el sol que cruza el bosque durante semanas, la lluvia corta y el calor del desierto, las ondas de la charca y la nieve de la montaña.
- **Flores al acertar (4)**: una flor sencilla (Fácil), la del cactus, la del nenúfar y la flor de nieve.
- **Difícil, pliegos (3) y lupa (9: raíz, tallo y hojas de cada planta)**: cada pliego es papel grueso con fibras, alguna mancha y una etiqueta con renglones sin texto; drosera (corro de hojas en cuchara con rabillo, pelillos rojos con gotas pegajosas, un mosquito pegado, el tallito de la flor enrollado en la punta y un montículo de musgo en la base), salicornia (tallo de trocitos carnosos y brillantes con dos escamitas en cada junta, rojizo abajo y verde en las puntas, con barro gris y costra de sal en las raíces) y retama (cepa leñosa, varas verdes, finas y estriadas casi sin hojas, con flores blancas de mariposa, y una raíz larguísima con raicillas que sigue fuera del pliego). Con la lupa, un primer plano redondo por parte: drosera, raíces finas entre cabecitas de musgo en estrella con gotas, el rabillo con flores blancas y la hoja en cuchara con los pelillos doblándose sobre el mosquito; salicornia, los cristales de sal del barro con la raíz, los trocitos gordos del tallo apretados entre dos dedos con una gota de agua y una junta con dos escamitas; retama, la raíz bajando entre capas de tierra hasta el agua, varas verdes con estrías y una vara con una hojita diminuta y otra cayendo (`PintorEjemplar`, `observando`).
- **Iconos de las partes (3)**: raíz, tallo y hojas para elegir el truco (`PintorParte`).

## 31. Árbol, arbusto o hierba

Todo se dibuja hoy con código en `lib/ui/dibujos_porte.dart` y `lib/ui/dibujos_porte_especies.dart`. Cada planta va de pie sobre el suelo, a su tamaño real junto a un niño de 1,3 m (la escena la monta la app: la ilustración es solo la planta, con fondo transparente y la base en el centro de abajo). Sin texto y sin nada que diga si es árbol, arbusto o hierba.

- **Fácil**: pino piñonero (12 m, copa plana de paraguas, tronco rojizo en placas, piñas), chopo (18 m), castaño (14 m, copa ancha con erizos), margarita (40 cm, roseta y cabezuelas blancas), diente de león (30 cm, roseta de hojas dentadas, una flor, una bola de semillas y un capullo) y trigo (90 cm).
- **Medio**: olivo (5 m, dos troncos grises retorcidos con un hueco, copa plateada con aceitunas), encina joven (1 m, más baja que el niño: un tronquito con su copa), lavanda (60 cm, mata gris con espigas moradas), jara pringosa (1,6 m, hojas oscuras brillantes y flores blancas con una mancha granate), adelfa (3,5 m, muchos tallos desde el suelo, hojas largas de tres en tres y ramilletes rosas) y ortiga (80 cm, tallos cuadrados con hojas dentadas y pelillos).
- **Difícil**: girasol (2,3 m), platanera (4,6 m, «tronco» de vainas con manchas, hojas enormes rasgadas, racimo y flor morada), bonsái (45 cm con la maceta: tronco en S, raíces que asoman y copa en almohadillas) y boj podado en bola (1,1 m).
- **Primeros planos** (cuadrados, para la lupa redonda): la corteza o el tallo de cada planta de Fácil y Medio; la base de las de Medio y Difícil (un tronco, muchos tallos de madera o tallos verdes; el bonsái con el borde de la maceta y la platanera con su «tronco» de vainas); y el corte de las de Difícil: médula blanda del girasol, capas de hojas enrolladas de la platanera, unos 30 anillos en el bonsái y 12 en el boj.
- **Un año después**: la platanera con su «tronco» viejo seco y una platanera nueva brotando de la base.

## 32. Memoria de las plantas

Todo se dibuja hoy con código en `lib/ui/dibujos_memoria.dart`. Cada carta es cuadrada, sin texto, y su dibujo no puede parecerse al de su pareja ni mostrarla (nada de raíces en la del agua, hojas en la de la fotosíntesis, espigas en la de la harina ni bellotas en la encina).

- **Partes y plantas (12)**: raíz en un corte de tierra con raicillas y pelillos y un brote arriba; hoja grande con nervios y una gota de rocío; manzana roja con rabito y hoja; tallo con nudos, hojas y una yema; flor rosa de cinco pétalos con estambres; hoja de roble lobulada que pasa de verde a rojo; encina de copa redonda verde oscuro, sin bellotas; abeja con los cestillos de polen junto a una flor morada; flor cortada por la mitad con los estambres resaltados, y la misma con el pistilo resaltado (ovario con óvulos y polen en el estigma); espigas de trigo; amapola con capullo, tallo peludo y centro negro.
- **Lo que hacen o lo que dan (11)**: lluvia que empapa la tierra; sol; judías, pipas y una bellota; granos de polen muy aumentados; día de otoño con nube de lluvia, árbol casi pelado, hojarasca y setas; dos corrientes, el agua que sube y el alimento que baja; tres bellotas; saco de harina abierto con un cacito y una barra de pan; ribazo con hierbas, flores silvestres y una abeja (sin amapolas); luz, agua y aire que entran y salen azúcar y burbujas de oxígeno; tierra con agua y cristalitos de sales.
- **Dorso**: verde con hojitas en diagonal y un brote en un medallón blanco; también en verde oscuro para el modo oscuro.

## 33. Cada pieza en su sitio

El atlas del cuerpo está en `lib/ui/cuerpo_atlas.dart`. El corazón, los pulmones, el estómago, los intestinos y el cerebro ya se ponen dentro del cuerpo con sus webp de `assets/cromos/`. Lo demás se dibuja hoy con código. Cada órgano se coloca en su recuadro de `_sitiosOrgano` (lienzo de 400 × 440), así que sus webp deben tener fondo transparente y el órgano centrado, sin texto, con el mismo trazo marrón y colores suaves que los cromos de órganos.

- **El niño del atlas** (`cuerpo-atlas`): de frente, de pie, brazos un poco separados, pelo castaño y cara sonriente. El tronco y la parte de arriba de la cabeza, abiertos como una lámina: dentro, un fondo crema con las costillas y la columna muy suaves y la línea del diafragma. Sin órganos dentro.
- **El hígado** (`higado`): grande, rojo oscuro, con el lóbulo derecho más grande (a la izquierda del dibujo) que se estrecha hacia el otro lado, y la vesícula biliar verde asomando por debajo.
- **Los riñones** (`rinones`): dos riñones con forma de alubia, la muesca hacia el centro, los uréteres que bajan y la vejiga amarilla abajo. Sin cuerpo alrededor (el cromo `aparato-excretor` sí lo lleva).
- **Huesos y músculos de las extremidades** (`extremidades`): los cuatro miembros por dentro, para ponerlos encima de brazos y piernas: hueso del brazo, los dos del antebrazo, fémur, rótula, tibia y peroné, con los músculos rojos detrás.

## 34. El viaje de la comida

El cuerpo está en `lib/ui/dibujos_digestion.dart`, en un lienzo de 300 × 400. La boca, los pulmones, el corazón, el estómago y los dos intestinos ya se ponen dentro con sus webp (`assets/ilustraciones/paradas/` y `assets/cromos/`), en los recuadros `_sitio…` del archivo. Lo demás se dibuja hoy con código. Sin texto, sin flechas que marquen el camino y con el mismo trazo marrón y colores suaves que las paradas.

- **El niño abierto** (`viaje-cuerpo`): de frente, hasta la cintura, con pelo castaño con flequillo, cejas, mofletes y la boca sin dibujar (va la de `paradas/boca.webp`). Los brazos caen pegados al cuerpo. El tronco está abierto como una lámina, con un fondo crema rosado, las costillas apenas marcadas a los lados y la línea del diafragma. Sin órganos dentro.
- **El hígado** (`viaje-higado`): rojo oscuro y apagado, para que no compita con las paradas. Ocupa la parte alta de la barriga, a la izquierda del dibujo, bajo el pulmón, con la vesícula verde asomando.
- **El esófago en su sitio** (`viaje-esofago`): el tubo rosado con anillos de músculo, desde la garganta y entre los pulmones, curvándose al final hasta la entrada del estómago. Hacen falta dos versiones, la viva y la apagada.
- **El duodeno** (`viaje-duodeno`): el tubo corto que va de la salida del estómago al principio del intestino delgado. También en versión viva y apagada.
- **Bocados** → `assets/ilustraciones/bocados/<id>.webp`:
  - `nutrientes`: bolitas de colores brillantes, como cuentas, con un halo suave;
  - `restos`: tres grumos pardos, sin nada que dé asco.

## 35. Así empieza una vida

Todo se dibuja hoy con código en `lib/ui/dibujos_vida.dart` (`PintorVida`, `PintorUtero` y `PintorDivision`), en un cuadrado de 100 × 100 sobre un círculo de color suave. Las figuras son siluetas de una pieza, con degradados suaves y contorno marrón. Nada explícito: se habla de células y órganos, no de cómo se unen (ver los límites en `docs/contexto.md`) → `assets/ilustraciones/vida/<id>.webp`.

**Escenas de la línea de la vida**

| id | Qué dibujar |
| --- | --- |
| `celulas` | Un óvulo grande y rosado con su núcleo y la corona de células, y tres espermatozoides diminutos que llegan nadando. Esquemático, como en un libro de texto. |
| `embrion` | Un embrión enroscado en forma de C dentro de su bolsa, con el corazón rojo marcado y el saco vitelino amarillo. |
| `feto`, `embarazo` | El útero por dentro con el feto enroscado y el cordón hasta la placenta; `embarazo` es una madre de perfil con una ventana redonda en la barriga. |
| `nace` | Un recién nacido que llora con los brazos arriba, sostenido por unos guantes azules, con la bata verde de quien lo recibe. |
| `recien-nacido` | El bebé dormido envuelto en su manta, con gorrito. |
| `cuidados` | Una persona adulta que da el biberón al bebé en brazos, con un corazón. |
| `bebe` / `anda` | Un bebé con pañal que da sus primeros pasos con los brazos abiertos. |
| `sonrie`, `sentado`, `gatea` | El bebé que sonríe, el que se sienta solo con un sonajero y el que gatea. |
| `infancia`, `adolescencia`, `adulto`, `vejez` | Cuatro personas de pie, cada vez más altas y con otra ropa: una niña con coletas y mochila, un adolescente, una adulta y un anciano con gafas y bastón. |
| `dilatacion` | El útero con el bebé cabeza abajo y flechas de contracción alrededor. |
| `alumbramiento` | El mismo útero que en `dilatacion`, ya vacío y más pequeño, con flechas de contracción alrededor; la placenta despegada sale por el cuello del útero y el cordón cuelga fuera, con su pinza azul, y una flecha hacia abajo. |
| `ombligo` | La barriga con el ombligo y un dedo que lo señala. |
| `cromosomas`, `lupa-celulas` | Dos células con un rótulo «23» cada una; una lupa sobre un tejido de muchas células. |

**El útero mes a mes** (`PintorUtero`): el útero en forma de pera, que crece del mes 1 al 9, con la placenta arriba, el cordón y el embrión o el feto a su tamaño; al final, cabeza abajo.

**La división del cigoto** (`PintorDivision`): la zona pelúcida dorada con 1, 2, 4, 8 y 16 células moradas dentro, animadas al partirse.

**Objetos, sustancias y células**

| id | Qué dibujar |
| --- | --- |
| `biberon`, `caramelos`, `cuna`, `filete`, `abrazo`, `tableta`, `banera` | Un biberón, tres caramelos, un bebé dormido en su cuna, un filete en un plato, dos brazos que abrazan un corazón, una tableta con iconos y una bañera con espuma y patito. |
| `oxigeno`, `dioxido` | Moléculas de bolas con «O₂» y «CO₂». |
| `nutrientes`, `desechos`, `anticuerpos` | Una manzana, pan y una molécula de glucosa; restos pardos; anticuerpos en forma de Y. |
| `alcohol`, `tabaco`, `peligro` | Una copa de vino, un cigarrillo con humo y una señal de peligro. |
| `hacia-bebe`, `hacia-madre` | La placenta y el feto unidos por el cordón, con una flecha verde hacia el bebé o naranja hacia la madre. |
| `ovulo`, `espermatozoide`, `ambos`, `cigoto` | Las dos células reproductoras por separado, juntas, y el cigoto. |

**Frutas para comparar el tamaño** (`lenteja`, `frambuesa`, `ciruela`, `aguacate`, `platano`, `mazorca`, `berenjena`, `melon`, `sandia`): cada fruta sola, entera, reconocible a 46 px.

## 36. Un plato que cuida

Los alimentos van en `assets/ilustraciones/plato/<id>.webp` y la app los usa en cuanto existen (`IlustracionEstatica`); mientras tanto se dibujan con código en `lib/ui/dibujos_plato.dart`. Mismo estilo que `plato-manzana` o `plato-yogur`: un alimento solo, centrado, con algo de sombra debajo, sin cara ni ojos.

| id | Qué dibujar |
| --- | --- |
| `plato-agua` | Un vaso de cristal transparente con agua y alguna burbuja, sin hielo ni pajita. |
| `plato-huevo` | Un huevo de gallina moreno entero y, delante, medio huevo duro cortado con la yema amarilla. |
| `plato-patata` | Una patata cruda, marrón clara, irregular, con unos pocos ojos (hoyitos) sueltos, no en pareja para que no parezca una cara. |
| `plato-avena` | Un cuenco de loza blanco con una franja azul, lleno de copos de avena, y una espiga de avena apoyada detrás. |
| `plato-zumo` | Un brik de zumo de naranja con su pajita, con una naranja dibujada en el envase y sin letras. |
| `plato-cepillo` | Un cepillo de dientes con pasta de dientes encima, inclinado. |
| `plato-aceite` | Una botella de cristal de aceite de oliva, verde dorado, con tapón verde y una etiqueta sin letras con una ramita de olivo y una aceituna. |
| `plato-mantequilla` | Un bloque de mantequilla amarilla sobre su papel abierto, con la marca de un cuchillo encima. |
| `plato-manteca` | Un tarro de barro lleno de manteca de cerdo blanca, que asoma por la boca. |

Las escenas están en `lib/ui/escenas_plato.dart` y se pintan con código; si se dibujan, deben respetar su rejilla porque los alimentos se colocan encima:

- **La fiambrera** (100 × 76): verde, abierta, con la tapa hacia atrás. Va en dos capas: la tapa y el hueco de dentro detrás, y el frente de la caja delante, que tapa la parte de abajo de lo que se guarda.
- **El tarro de los caprichos** (100 × 100): de cristal con tapa roja, también en dos capas (el cristal de delante, con sus brillos, por encima de lo que hay dentro).
- **El plato que cuida** visto desde arriba (100 × 100): un plato llano de loza con el borde azul claro; el fondo partido por la mitad (verduras y frutas, verde suave) y la otra mitad en dos cuartos (proteínas, rosa; cereales, crema). Sin texto: los nombres los pone la app.
- **Los terrones**: un terrón de azúcar blanco, en perspectiva, para apilarlo sobre un platito.
- **Las marcas** de un producto: una fresa y unas rodajas de chorizo sobre un círculo blanco, para la esquina del yogur de fresa y de las lentejas con chorizo.

## 37. El escáner del cuerpo (laboratorio)

El laboratorio del cuerpo (`lib/ui/laboratorio/cuerpo.dart`) pinta con código la silueta del niño y sus huesos (`_PintorSiluetaRayos`), y encima pone los órganos del atlas («Cada pieza en su sitio»), que ya tienen su ilustración. Si se dibuja, debe respetar el lienzo del atlas (400 × 440) para que los órganos sigan encajando:

- **La silueta** de un niño de frente, con los brazos un poco separados, en azul de radiografía sobre fondo oscuro con una rejilla suave.
- **Los huesos** en blanco: cráneo, columna, costillas, pelvis y los de brazos y piernas, en dos versiones: apagada (fuera de la franja del escáner) y brillante (dentro).
