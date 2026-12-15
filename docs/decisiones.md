# Decisiones

Aquí van las decisiones de alcance que ya están tomadas, con la fecha. Si una choca con otro documento, manda esta. Si alguien cambia una, añade una línea nueva con la fecha en vez de borrar la anterior.

## 16 de noviembre de 2026

**Confirmar antes de avanzar.** Todos los juegos conservan el reto acertado durante el feedback común y presentan después su siguiente acción. Las explicaciones necesarias pueden esperar a Siguiente; la última respuesta, incluidas sus preguntas finales, mantiene la victoria y el cierre automáticos. Seleccionar o preparar una pieza no celebra un acierto.

**La recompensa se acepta una vez y su guardado se puede reintentar.** El reintento persiste datos ya calculados, sin reevaluar ni sumar puntos. El reto diario conserva un cierre pendiente para recuperar una escritura parcial sin repetir el bono ni las preguntas. Se mantienen el límite diario, los ajustes independientes de sonido/vibración y el movimiento reducido. La implementación se documenta en [feedback-y-cierre.md](feedback-y-cierre.md) y [el plan de transiciones](historial/plan-feedback-y-transiciones.md).

## 8 de octubre de 2026

**El contenido lo marca el material del colegio.** Es Ciencias de la Naturaleza de 1º a 6º (resumido en `docs/contexto.md`). Encima añadimos un bloque nuestro del cuerpo humano. La idea 9 del colegio (animales, plantas, Tierra y universo) se adapta a ese material, no al revés.

**La Tierra y el universo no tienen bloque propio.** No preparamos sistema solar, Sol, Luna, movimientos ni fases lunares, aunque la idea 9 los pidiera. Del tema solo podría salir lo que trae el material, que es relieve y rocas, y de momento tampoco hacemos ficha de eso (ver `content/cobertura.md`).

**El cuerpo humano sigue la misma progresión que el material.** Cada curso ve en la app lo que ya trabaja en clase:

| Nivel | Contenido |
| --- | --- |
| Fácil | Partes del cuerpo, sentidos, emociones, higiene y hábitos, de dónde salen los alimentos |
| Medio | Funciones vitales, aparatos digestivo, respiratorio y circulatorio, esqueleto y músculos |
| Difícil | La célula, sistema nervioso, reproducción y salud afectiva, nutrientes y etiquetas |

La reproducción hay que validarla con el colegio antes de publicarla.

## 13 de octubre de 2026

**MVP.** Lo que entra seguro es:

- Animales.
- Plantas.
- Seres vivos y ecosistemas.
- Cuerpo humano y salud.

**Ampliación, solo si da tiempo.** Materia, energía, fuerzas, máquinas y el resto del material del colegio. Se empieza cuando el MVP esté terminado. Todavía no está decidido si serían frases dentro de otros juegos o una zona nueva.

**Cada juego tiene selector de nivel.** Antes de empezar, el niño elige el nivel, y las preguntas y la mecánica cambian según lo que elija. Hay tres niveles:

| Nivel | Pensado para | Qué cambia |
| --- | --- | --- |
| Fácil | 1º-2º | 2 o 3 opciones, mucha imagen y poco texto, enunciado leído en voz alta, palabras sencillas |
| Medio | 3º-4º | Más opciones, categorías de ciencias (vertebrado o invertebrado, partes de la planta, aparatos del cuerpo), algo de lectura |
| Difícil | 5º-6º | Clasificaciones más finas, conceptos abstractos (célula, ecosistema, funciones vitales), más texto, tiempo límite opcional |

- En pantalla los niveles se llaman Fácil, Medio y Difícil, no por curso. Así un niño puede subir o bajar sin sentirse etiquetado.
- Cada pregunta o elemento de juego lleva su nivel y su bloque (animales, plantas, seres vivos, cuerpo). Un mismo juego vale para todos los cursos filtrando por nivel.
- El nivel puede cambiar la mecánica, no solo el texto: número de opciones, pistas, tiempo o cuántas cosas hay que arrastrar.
- Ningún nivel está cerrado: se puede jugar a cualquiera.

**Juegos generales.** Además de los juegos de cada zona habrá juegos que mezclan bloques, por ejemplo un repaso o un «¿quién soy?». Pueden tener dificultad fija o el mismo selector de nivel.

**Economía del sobre de Natu.** El sobre cuesta 20 semillas y trae de 2 a 5 objetos (35 % de 2, 40 % de 3, 15 % de 4 y 10 % de 5, 3 de media). Cada objeto es común (45 %), especial (30 %), épico (21 %) o legendario (4 %). Un objeto repetido devuelve 4, 6, 10 o 20 semillas según su rareza: un sobre normal de repetidos devuelve unas 19,5 de las 20 que cuesta, así que abrir sobres nunca da semillas. Si pasan 11 sobres sin legendario, el 12.º trae uno seguro; el aviso previo muestra «Sobre N de 12». La garantía solo se anuncia y se cuenta cuando hay legendarios que puedan tocar. Está pensado para que con el 75 % de las semillas del juego completo (sin retos diarios) se complete el armario: una simulación con 6 comunes, 6 especiales, 16 épicos y 4 legendarios lo completa con unas 600 semillas en el 99,9 % de las partidas. Los números están en `configSobreNatu` (`lib/reglas/sobre_natu.dart`).

## Pendiente

- El catálogo guarda ahora un `curso` por ficha y por actividad. Para el selector hará falta un campo de nivel en cada pregunta o reto. Lo cambia quien lo implemente, avisando a quien lleva `content/`.
- Cómo encaja «seres vivos y ecosistemas» en el mapa: dentro de La reserva y El invernadero, o como sitio aparte.
- Confirmar con el colegio el curso de las guías que no lo dicen.

## 19 de octubre de 2026

**Español e inglés en toda la app.** El idioma inicial es español y un botón ES/EN permite elegir Español o English desde el mapa y las pantallas de zona, juego y álbum. La elección se guarda en el dispositivo y se aplica también a los controles de Material. Cambiar de idioma conserva la partida abierta, las estrellas, los cromos y la medalla.

Los textos originales siguen en español en el catálogo y en las reglas; sus traducciones propias se guardan en `content/en.json`. Se traducen al presentarlos, sin cambiar identificadores ni respuestas. Se mantiene el diseño de Natu y el tono de las pistas en ambos idiomas.

## 20 de octubre de 2026

**Monta el ecosistema va en La reserva.** Conecta animales y plantas mediante un claro del bosque y tres niveles; no añade una cuarta zona al mapa. Esta decisión resuelve la ubicación de esta actividad, no la de todo el bloque de seres vivos. Los demás juegos se decidirán al incorporarlos.

**La cadena es un modelo sencillo.** Hierba → conejo → zorro muestra una de las conexiones del bosque. El zorro también consume otros animales y frutos. Los ejemplos antes/después de Difícil representan una posibilidad, no una predicción numérica ni una dieta exclusiva. El juego no muestra depredación explícita ni animales sufriendo.

**Progreso de ecosistemas.** Cada nivel completo añade una estrella y desbloquea el mismo cromo del bosque, sin duplicarlo ni modificar los requisitos de la medalla. Se recuerda el último nivel; las partidas pendientes se conservan al pausar la app en memoria, pero empiezan de nuevo al cerrar el proceso.

## 28 de octubre de 2026

**Feedback y cierre comunes obligatorios.** Cada juego, existente o nuevo, integra el check verde animado de acierto y la variante de victoria con sonido y vibración, respetando los ajustes y el movimiento reducido. Se aplica a todos sus niveles; las preguntas de comprensión y finales pendientes impiden celebrar el final antes de tiempo.

**Las opciones aparecen automáticamente tras la victoria.** El resultado usa `FinJuego` con resumen, repetición, selector de nivel y vuelta al mundo. El gesto o botón Atrás del sistema también lleva al mundo desde el que se abrió el juego. El reto diario conserva su límite diario y ofrece vuelta al mapa y armario, sin repetir una misión ya completada.

**El reto diario tarda semanas en repetirse.** Cada nivel tiene 96 preguntas, 32 por mundo, en seis formatos: pregunta, verdadero o falso, intruso, ordenar, adivinanza y completa la frase. Cada mundo recorre todas sus preguntas antes de repetir ninguna, y en la vuelta siguiente salen en el mismo orden dentro de cada formato. Así ninguna vuelve antes de dos semanas; lo normal son unos 19 días. Cada día trae cinco preguntas de los tres mundos, con tres del mundo del tema del día (el domingo, uno distinto cada semana) y al menos tres formatos. Al acertar se pasa sola a la siguiente, y lo aprendido sigue a la vista encima de ella. El reparto está en `ExpedicionDiariaPage.generarMisionDelDia` y las preguntas en `lib/ui/expedicion_diaria_bancos.dart` y `lib/ui/expedicion_diaria_retos.dart`.

**El guardado no repite la jugada.** Las acciones esperan a que se guarde el progreso y, si falla, se ofrece reintentar solo la persistencia, sin volver a puntuar. Se reutilizan `FeedbackAcierto`, `DatosFinJuego` y `registrarGuardadoFinal`; no se duplican los efectos ni se encadenan mediante temporizadores por juego. La referencia de implementación es [feedback-y-cierre.md](feedback-y-cierre.md).

## 13 de noviembre de 2026

**Tres modos de apariencia en toda la app.** Los ajustes de Natu ofrecen Claro, Oscuro y Según el teléfono. El modo inicial es Según el teléfono; las elecciones manuales prevalecen sobre el sistema y se guardan localmente, aparte del idioma y del progreso. Un fallo de guardado conserva la última elección confirmada y muestra una explicación traducida. Cambiar de apariencia mantiene las rutas, las partidas y sus recompensas.

**La interfaz sigue el tema y las ilustraciones conservan su significado.** Fondos, tarjetas, texto, bordes, menús, ayudas y cierres usan los temas comunes. Los colores de animales, plantas, órganos y experimentos se conservan cuando enseñan algo. La luz de los simuladores de día/noche y fotosíntesis depende del experimento; los rayos X conservan su escena oscura. Los controles y rótulos que los rodean sí se adaptan a la apariencia elegida.

**El arranque nativo sigue al sistema.** El splash de Android e iOS usa las variantes del teléfono, antes de leer las preferencias Dart. La primera pantalla Flutter aplica la elección guardada. No se duplica la preferencia en almacenamiento nativo. Los detalles de implementación y comprobación están en [plan-modos-apariencia.md](historial/plan-modos-apariencia.md).


**Los ajustes permanecen abiertos al cambiar una opción.** Apariencia se elige mediante tres botones pequeños con iconos en una sola fila: Claro, Oscuro y Auto (Según el teléfono). Idioma, sonido, música y vibración se pueden cambiar consecutivamente en el mismo panel. Se cierra mediante Listo, la X, atrás o tocando fuera. La selección y los errores de guardado se muestran en el propio panel, con texto ES/EN y soporte de texto ampliado y movimiento reducido.

## 18 de noviembre de 2026

**Bienvenida con Natu y curso del niño.** La primera vez que se abre la app, Natu presenta en tres pantallas los mundos, los cromos y las semillas, y pide el curso (1º a 6º de primaria). Se puede saltar; entonces no se guarda curso y la app funciona como antes. La bienvenida no vuelve a salir. El curso se guarda localmente con el progreso (`perfil/curso`) y se cambia en Ajustes de Natu, en «Mi curso».

**El curso recomienda, no bloquea.** 1º-2º recomienda Fácil, 3º-4º Medio y 5º-6º Difícil (`Progreso.nivelRecomendado`). Los selectores de nivel y el reto diario muestran «Recomendado para ti» en esa tarjeta; todos los niveles siguen abiertos y nada se elige automáticamente. Más adelante el curso servirá para ajustar un temporizador en los juegos.

## 25 de noviembre de 2026

**La app sigue funcionando sin conexión y las cuentas son opcionales.** Esta decisión sustituye a «No hay servidor ni registro» de [contexto.md](contexto.md). Todos los minijuegos se juegan sin conexión y sin cuenta, como hasta ahora. La nube (Supabase, alojado en la UE) solo se usa para Aula, el ranking y recuperar el progreso en otro dispositivo. Si no hay conexión, la app no se bloquea: lo pendiente se envía cuando vuelve la red.

**Los niños no tienen cuentas ni dan datos personales.** Cada niño tiene un perfil en «¿Quién juega?», al que se llega tocando a Natu en el inicio. Su avatar es su propia Natu, con un color de pañuelo y los trajes y la pose de su armario. El nombre es un mote generado (animal + adjetivo, p. ej. «Zorro Veloz»), nunca un texto libre. Cada perfil tiene su progreso, semillas, cromos, racha y curso. El primer perfil conserva el progreso que ya había en el dispositivo, sin migrarlo. Caben 8 perfiles por dispositivo y el principal no se puede borrar. Para recuperar un perfil en otro dispositivo se usa una «llave mágica» (tres dibujos y un número) junto con el mote, con un máximo de 5 intentos por hora.

**Aula: los juegos del profesor, sin tocar código.** Hay un único profesor (el cliente). Crea los juegos con plantillas desde un panel web y los publica para uno o varios cursos. Aula muestra los juegos publicados para el curso elegido en la app. El profesor no gestiona alumnos ni códigos de clase. El modelo de datos admite códigos de clase por si llegan más profesores. El profesor entra con su nombre de usuario o su correo, o con Microsoft (Educacyl) o Google. La contraseña la generamos nosotros (cuatro palabras y un número) y no hay pantalla para cambiarla.

**Ranking por curso, opcional.** Está dentro de Aula, con las pestañas «Esta semana» y «Siempre». Muestra el mote y la Natu de cada niño, el top 10 y tu posición. Solo puntúan los juegos de Aula. El profesor puede desactivarlo. No hay ranking entre colegios. El plan completo y las fases están en [plan-aula.md](historial/plan-aula.md).

## 26 de noviembre de 2026

**La app también se usa en el navegador.** Se publica en https://naturalmente.pages.dev para usarla con el proyector o la pizarra digital, en ordenadores y en dispositivos que no son Android. Es la misma app: el progreso se guarda en ese navegador y se recupera en otro dispositivo con la llave mágica. Los efectos y la música suenan con el audio del navegador después del primer toque. Al fusionar en `main` se publican solos la app y el panel del profe (`.github/workflows/web.yml`). Se puede «instalar» como aplicación desde el navegador. Si un ordenador del colegio borra los datos del navegador al cerrar sesión, se pierde el progreso de ese navegador, pero no el que está guardado con la llave.

## 1 de diciembre de 2026

**Los niveles siguen ligados al ciclo.** Se valoró desligar Fácil, Medio y Difícil del curso y cambiarles el nombre. Se mantienen como estaban: cada nivel está pensado para un ciclo, el curso solo recomienda uno y todos siguen abiertos (decisión del 18 de noviembre).

**Caben 30 jugadores por dispositivo.** Sustituye a los 8 perfiles de la decisión del 25 de noviembre, para que una tablet de clase sirva a un grupo entero.

**La Natu del jugador siempre es el dibujo.** En la cabecera, «¿Quién juega?», el ranking y la pantalla final se ve la Natu dibujada, con el color y el traje de cada jugador. Las ilustraciones de Natu solo se usan como decoración (bienvenida, tarjetas del inicio). Los iconos de la app y de la web son la tortuga Natu.

**Explorar: un paisaje vivo con todos los juegos.** Cada mundo tiene un paisaje en el que cada uno de sus juegos tiene un sitio y despierta su cromo al conseguirlo. Los que faltan se ven como siluetas. Sustituye a los huecos fijos, que solo cubrían los primeros juegos.

**Preguntas sin pistas.** Ninguna respuesta se puede deducir buscando la misma palabra, el mismo dibujo o una posición. Las tarjetas de clasificar llevan solo el nombre del grupo; los descriptores y los laboratorios describen lo que se observa; los distractores son errores verosímiles y de longitud parecida. Las reglas están en [organizacion.md](organizacion.md#preguntas-sin-pistas) y se comprueban en `test/datos/catalogo_reglas_test.dart`.

**Niveles con contenido suficiente.** Cada nivel de clasificar tiene al menos 4 retos (lo comprueba la misma prueba) y, cuando el contenido lo permite, alguna opción se repite para que el último reto no salga por descarte. Quedan niveles de uno a uno por naturaleza, como los cinco sentidos.

**Pendientes del 13 de octubre, resueltos.** Cada reto lleva ya su nivel dentro de la actividad (`niveles` en el catálogo). Los seres vivos y los ecosistemas se reparten entre La reserva y El invernadero, sin un sitio aparte.

## 5 de diciembre de 2026

**Cada juego enseña algo distinto.** Al crear o rediseñar un juego se mira qué tratan los demás del mismo mundo ([juegos.md](juegos.md) y el catálogo) y se elige un tema que no esté cubierto. No se fuerzan relaciones que, aunque sean ciertas, no le dicen nada al niño (por ejemplo, «lavarse las manos cuida las extremidades»).

**Los juegos se manipulan, no solo se eligen.** Siempre que se pueda, el niño prueba algo, ve qué pasa y lo explica: herramientas de laboratorio con un primer plano en la lupa, simulaciones y experimentos. Cada arrastre tiene una alternativa por toques.

**Las preguntas cambian de orden, las respuestas no.** Mover las tarjetas de respuesta entre pregunta y pregunta despista, así que se quedan siempre en su sitio. Lo que cambia en cada partida es el orden de las preguntas, para que no se respondan de memoria («1, 2, 3, 1, 2, 3»). Se aplica a todos los niveles de preguntas sueltas, sean de clasificar, de tipo test o de elegir. Los niveles que cuentan una historia, siguen un camino o tienen fases (el día de Natu, los viajes de la sangre, la comida y la savia, la película, los experimentos…) mantienen su orden. Ningún juego cambia de sitio las respuestas, tampoco en las preguntas de tipo test: cada pregunta sale siempre con sus respuestas en el mismo orden. Ese orden no es el del catálogo, donde la correcta suele escribirse la primera, sino uno fijo calculado a partir de las respuestas; así la correcta no se delata y unas mismas respuestas salen siempre igual. Las piezas que se arrastran (los corredores de la carrera, las cartas de la memoria, los pasos que hay que ordenar) sí se mezclan: son las preguntas, no las respuestas.

**Un cromo por nivel, de Fácil a Difícil.** Cada juego da un cromo al completar cada nivel y sus cromos se muestran en ese orden, también en Explorar. El cromo trata lo que se ve en su nivel.

**El arte que falta no frena un cambio.** Se usa un dibujo provisional hecho con código y se apunta en [ilustraciones-pendientes.md](ilustraciones-pendientes.md), con su ruta y qué dibujar. Las ilustraciones definitivas se generan aparte, con el estilo de la app, y sustituyen a las provisionales sin tocar el código.

**Contacto público: el correo de la universidad.** En la política de privacidad, las fichas de las tiendas, la documentación y las PR solo aparece el correo de la UVA.

## 6 de diciembre de 2026

**Los laboratorios muestran, no responden.** Los dibujos de la lupa y los textos de observación dan lo necesario para razonar, pero no la respuesta: pocos elementos, sin marcas de ✓ o ✗, y sin nombrar el grupo correcto. Sí se puede enseñar el experimento y lo que pasa (la semilla que vuela con el ventilador o se queda en el suelo), con la misma escena para todas las muestras, para que la respuesta se deduzca comparando y no se lea en una marca o en una frase. Las frases que salen al fallar solo explican por qué no vale la opción elegida, sin decir cuál es la buena.

**La pregunta y Natu, siempre a la vista.** En el móvil, la pantalla de un juego se reparte en tres franjas: arriba la pregunta, abajo lo que dice Natu y, en medio, el juego, que se adapta al hueco que queda (la lupa, la escena o la gráfica se encogen hasta un mínimo). Si aun así no cabe, solo se desplaza la franja del medio: nunca hay que bajar para leer la respuesta de Natu ni subir para volver a leer la pregunta. Solo en pantallas muy bajas (el móvil en horizontal) se desplaza la página entera.

**En una pregunta de test, primero la pregunta.** Cuando una pregunta de test lleva un dibujo de apoyo (la planta que se acaba de clasificar o el repaso del nivel), la pregunta y todas sus respuestas salen primero y enteras, y el dibujo va debajo con el alto que sobre (`PreguntaPrimero`, en `lib/ui/pregunta_primero.dart`). Si no cabe todo, lo que se queda fuera es el dibujo, que no hace falta para contestar. En pantallas anchas, la pregunta a la izquierda y el dibujo a la derecha, los dos desde arriba.

**Las pistas son voluntarias.** Lo que ayuda a pensar (abrir un alimento para mirarlo por dentro, acercar la lupa) se ofrece, pero no se exige antes de contestar: quien ya sabe la respuesta puede darla sin pasos de más.

## 7 de diciembre de 2026

**El juego del medio se encoge antes de desplazarse.** Si el contenido de la franja central no cabe, `CentroAjustable` (`lib/ui/centro_ajustable.dart`) lo mide y lo dibuja más pequeño, sin bajar de `escalaMinimaCentro` (un 80 %). Solo lo que sigue sin caber se desplaza. `MarcoJuego`, el clasificar y el ordenar de `juego.dart` lo usan sin hacer nada más; para cambiar cuánto se puede encoger el juego en toda la app basta con tocar esa constante. Un juego cuya escena ya llena el hueco a propósito (la linterna) lo desactiva con `MarcoJuego(ajustarCentro: false)`.

**Nada en pantalla puede parpadear.** El juego del medio no puede saltar de tamaño en cada fotograma: marea, sobre todo en el móvil. `CentroAjustable` guarda entre redibujados el alto que midió, y solo agranda el juego si comprueba en el mismo paso que el nuevo tamaño cabe; si no cabe, se queda como estaba hasta que cambie la pantalla. Antes, con una animación en marcha (el conejo que salta en «Monta el ecosistema»), crecía y encogía sin parar.

**Todas las tarjetas de nivel son iguales.** El selector de dificultad de cada juego usa `TarjetaNivel` (`lib/ui/tarjeta_nivel.dart`): nombre y estrellas, curso, recomendación, dos dibujos pequeños del propio nivel junto a su resumen, los cromos como chips y «✓ Nivel superado». Un juego solo elige sus dos dibujos y, si lo tiene, un título del nivel. Un juego nuevo no debe hacerse su tarjeta propia.

**En la memoria, la racha solo se pierde por un fallo de verdad.** Al principio nadie sabe dónde está cada carta, así que levantar dos que no van juntas es explorar, no fallar. Solo cuenta como fallo, y corta la racha, si ya se habían visto antes las dos cartas que se levantan: entonces se sabía qué eran. Si alguna sale por primera vez, se está explorando. Así mantener la racha depende de la memoria, no de la suerte. (Al principio el fallo contaba si la pareja de la primera carta ya había salido, pero cortaba la racha al destapar una carta nueva, y eso no es justo.)

**Los rollos de una película no se repiten.** Si todos los rollos de un nivel siguen los mismos pasos, en cuanto se aprende el orden se rellenan sin mirar. Por eso cada rollo pide algo distinto sin cambiar la mecánica: uno viene con el principio o el final ya puesto (`dado` en el catálogo), otro trae cartas de otras plantas y otro añade un momento nuevo. Las cartas de otra planta llevan su propio aviso, que explica qué planta sale de ellas.

**En «Cada pieza en su sitio», el cuerpo no da la respuesta.** Antes, el hueco del órgano que tocaba se veía ya dibujado en su sitio, y cada zona decía cuántos órganos le faltaban. Ahora el cuerpo está vacío hasta que se acierta, y las zonas solo cuentan los que ya están puestos. En Difícil hay ocho órganos (se suman el hígado y los riñones) y van sin nombre ni dibujo hasta colocarlos: hay que reconocerlos por cómo son y lo que hacen. La pregunta extra de cada órgano sale con el cuerpo debajo, acercado a su zona y con el órgano resaltado; en el móvil se llega a él desplazando.

**En «El viaje de la comida», la pregunta no aprieta el cuerpo.** La pregunta de cada parada salía abajo, junto a Natu, y dejaba el cuerpo y las paradas encogidos en una franja estrecha. Ahora la pregunta y sus respuestas salen en el centro, enteras, y debajo el cuerpo con la manzana donde está (sin paradas que tocar). Natu solo pide la siguiente parada cuando ya no hay pregunta. Lo que se encoge en el móvil es lo que se arrastra y se toca fuera del cuerpo: la manzana, el botón de masticar (junto a la manzana) y las paradas, en tres columnas cuando son siete. El cuerpo y sus zonas para tocar o soltar la manzana conservan su tamaño. El cuerpo se monta con las mismas ilustraciones que las paradas y los cromos, unidas por tubos dibujados para que el camino de la comida sea continuo.

## 8 de diciembre de 2026

**Toda pregunta de test lleva un dibujo relacionado.** Una pregunta solo con texto se hace pesada y no ayuda a pensar. Cada pregunta de opciones lleva debajo un dibujo de aquello de lo que habla, con `PreguntaPrimero` (la pregunta primero y el dibujo con el alto que sobre). Las preguntas extra del motor de clasificar enseñan el reto que se acaba de colocar (el animal, el alimento, la situación); la pregunta final de una historia ordenada enseña sus pasos en orden, solo con dibujos; las de «El viaje de la sangre» enseñan el órgano del que hablan, y la emergencia de «Las defensas del cuerpo» tiene su escena. El dibujo nunca delata la respuesta: ni marcas de bien o mal, ni textos que la repitan.

**Los experimentos van guiados paso a paso.** En la prueba de la nariz tapada y en la del compás no bastaba con tener los objetos en pantalla: no se sabía qué hacer ni qué se había descubierto. Ahora cada prueba dice qué toca en cada momento, enseña lo que pasa en el dibujo (la boca que muerde, lo que piensas, el compás apoyado) y apunta los resultados en una tabla para compararlos antes de contestar. Probar sigue sin evaluarse.

**En Difícil, los órganos ocultos se describen como adivinanzas.** Sin nombre ni dibujo, la descripción es lo único que hay para reconocer el órgano, así que dice cómo es (forma, tamaño, color, textura) y qué hace, con comparaciones cercanas («como una nuez gigante», «con forma de alubia»), sin nombrarlo ni decir dónde está.

**«Así empieza una vida» se juega en una línea de la vida.** Ordenar todas las tarjetas de texto y pulsar «Comprobar» al final liaba a los niños: no sabían qué estaba mal ni por dónde seguir. Ahora cada etapa se coloca en su hueco de la línea, de la primera a la última, y se comprueba al momento, con una escena grande en cada tarjeta y poco texto. El cuándo de cada etapa solo se ve cuando ya está en su sitio, porque antes delataría el orden. Se eligió frente a «¿qué pasa después?» con tres opciones, que se parecía demasiado a «La película de la planta».

**En «El viaje de la comida», el esófago también está en Fácil.** El esófago se ve en el dibujo y, en Fácil, tocarlo contaba como los pulmones, que pasan por detrás. Ahora es una parada más, contada de forma sencilla, entre la boca y la barriga.

**«Así empieza una vida» pasa a ser una ruta de retos.** Solo ordenar cuatro o cinco escenas enseñaba poco y las explicaciones eran demasiado infantiles. Ahora cada nivel encadena retos distintos (la línea, los nueve meses en el útero, qué necesita un recién nacido, la placenta, el primer año, los gametos, la división del cigoto, las células especializadas y el parto), con explicaciones científicas: mitosis, mórula, 23 + 23 cromosomas, intercambio en la placenta sin que se mezclen las sangres. Cada jugada se corrige al momento y el juego avanza solo, igual que los demás. La interfaz se compacta: la línea va en una sola fila de huecos pequeños y las tarjetas en tres columnas, para que quepa en el móvil sin desplazarse tanto. Los dibujos de las preguntas no delatan la respuesta (el recién nacido dormido, no llorando, en la pregunta de la primera respiración).

**En «Así empieza una vida», lo que se elige no se mueve y lo que se ordena sí cambia.** Las tarjetas de la línea se volvían a barajar con cada toque, y quien respondía deprisa tocaba la que acababa de ocupar ese sitio. Ahora se barajan una vez al empezar el reto y la que se coloca deja su hueco; las respuestas de las preguntas y de la división tienen siempre el mismo orden. En cambio, los logros del primer año, las cosas que se clasifican en Difícil y las preguntas de los meses salían siempre en el orden de la respuesta y ahora cambian en cada partida. El dato de cada mes se lee siempre, pero ya no repite las palabras de la pregunta: se saca leyendo («un órgano que todavía tiene forma de tubo empieza a bombear sangre» para el corazón, «nota los golpecitos» para las patadas, «una capa que le guardará el calor» para la grasa). Se probó a ocultarlo hasta acertar y a meter las pistas en la pregunta, y quedaba peor: las preguntas se volvían largas y había que deducir sin leer nada. La pregunta de qué mes mide como un plátano se cambia por cuándo empieza a oír: las frutas quedan solo como referencia del tamaño. La división, que repetía cuatro veces «¿cuántas habrá?», se queda en dos predicciones, dos días que se miran y una pregunta sobre el tamaño de la mórula.

**«Un plato que cuida» cabe en la pantalla y cada pregunta tiene imagen.** En Medio el plato se salía por abajo y en Difícil la etiqueta y la tabla del semáforo ocupaban casi dos pantallas. Ahora el plato se ajusta al alto, el alimento va al lado de su nombre, el paso comparte línea con la barra, Natu no repite la pregunta que ya está escrita y el límite rojo va en la misma fila de la etiqueta, en vez de en otra tabla. Las preguntas que eran solo texto llevan un dibujo que no regala la respuesta (el bollo, las lentejas con el huevo y el pescado, frutas y verduras de colores, el paquete con su «por 100 g») o un dibujo en cada opción (las tres grasas). Los terrones ya no piden calcular 330 × 10,6 / 100 / 4 de cabeza: la lata enseña sus 35 g y se van poniendo terrones mientras se ve cuánto azúcar suman.

## 10 de diciembre de 2026

**Las curiosidades de los juegos se leen en el álbum.** El botón «Ver curiosidad» salía solo un momento tras acertar, porque el juego pasa solo al siguiente reto, y en los niveles sin pregunta después no llegaba a poder tocarse: casi la mitad de las curiosidades no se leían nunca. Además ocupaba sitio en pantallas que ya van justas. Ahora ningún juego tiene ese botón. En el álbum, «Sobre este cromo» enseña, debajo del dato curioso del cromo, «Lo que has descubierto jugando»: las curiosidades del nivel que da ese cromo. La de un elemento va con el cromo del mismo nombre si el nivel lo da (la del camello, con el cromo del camello); las demás, con el primer cromo del nivel. El catálogo las reúne al cargarse (`Catalogo.curiosidades`) y `curiosidadesDeFicha` (`lib/datos/curiosidades.dart`) las reparte.

**Enciclopedia de Natu: cromos de temas que no trata ningún juego.** Hay temas del temario de Primaria que piden poco más que contarlos y no dan para un juego: los grupos de invertebrados, la migración y la hibernación, las setas y los mohos, la piel, la voz, las hormonas, la pubertad o el daño del tabaco y el alcohol. Ahora son 24 cromos extra, 8 por mundo, con el mismo formato que los demás. Están en una lista aparte del catálogo (`enciclopedia`), así que no cambian los cromos de cada mundo, las medallas ni el paisaje de Explorar, y se ven en el álbum, en una entrada propia debajo de los tres mundos. No se ganan jugando, sino en sobres que traen un cromo que aún no se tiene: uno gratis cada 3 retos diarios completados y otro que se compra en la tienda del armario por 30 semillas, como mucho uno por semana (de lunes a domingo). El límite semanal hace que la colección se complete poco a poco y anima a volver cada día al reto. Todo se deduce de lo guardado (`expedicion/<fecha>`, `enciclopedia/compra/<lunes>` y los cromos), así que se sincroniza con la nube y no hay contadores que se desfasen. Como con el sobre de Natu, el cromo se guarda antes de cobrar y antes de la animación. La pubertad se cuenta de forma general (el cuerpo cambia, a cada uno a su ritmo, se puede preguntar), como pide `docs/contexto.md`. Los dibujos son provisionales y reutilizan ilustraciones que ya existen (lista en `docs/ilustraciones-pendientes.md`).

**Textos más científicos y con menos dos puntos.** Muchas explicaciones usaban palabras vagas donde el temario pide el término exacto: «tubitos» por vasos sanguíneos, vasos leñosos o tráqueas, «tubo del cuello» por esófago, «fonendo» por fonendoscopio, «la raíz bebe» por absorbe. Ahora se usa el nombre científico y, si hace falta, se explica en la misma frase («las tráqueas, unos conductos finísimos»). Solo se evita cuando el nombre es justo la respuesta que se pide: entonces la pista describe el órgano («busca el conducto que baja por el cuello») sin nombrarlo. Además, los dos puntos se usaban casi en cada frase. La RAE los admite antes de una causa, una consecuencia o una explicación, pero abusar de ellos cansa y se lee mal. Ahora se quedan solo para enumeraciones («cabeza, tórax y abdomen») y rótulos («Función:», «Con la lupa:», «Rayos X:», «Día 2:»). En lo demás se cambian por una coma cuando la frase lo admite y, si no, por un nexo («porque», «así que», «sino») o por un punto, ya que unir dos oraciones completas solo con una coma es incorrecto. Se revisaron unos 900 textos del catálogo y unos 110 de la interfaz, y se renombraron sus claves en `content/en.json`. El inglés se ajustó donde cambiaba un término científico (*xylem*, *phloem*, *umbilical cord*, *stethoscope*).

**Las ilustraciones ya no enseñan antes el dibujo provisional.** Mientras se comprobaba si había WebP y mientras se decodificaba, se veía el dibujo hecho en código y, un instante después, la ilustración, así que las cosas desaparecían y volvían a aparecer. Ahora la lista de recursos se lee una vez al arrancar, de modo que al pintar ya se sabe si hay WebP. Mientras se decodifica, el sitio queda reservado y vacío, y la ilustración aparece con un fundido corto (sin fundido con el movimiento reducido). El mismo fundido (`aparicionSuave`, en `lib/ui/aparicion_imagen.dart`) lo usan todas las imágenes de la app, para que se comporten igual, pero solo cuando hay que decodificar la imagen: si ya está en memoria se pinta tal cual. Para que eso sea lo normal, tras el primer fotograma se decodifican en segundo plano las imágenes de las pantallas por las que se pasa siempre (iconos de inicio, paisajes y juegos de cada mundo, texturas del álbum), que son pocas y pequeñas. El dibujo en código se queda solo como respaldo si falta el WebP o no se puede abrir, para no dejar huecos si alguna ilustración no llega. Se descartó precargar todas las imágenes al empezar, porque retrasaría el arranque y gastaría memoria en móviles modestos, y quitar el respaldo, porque una ilustración que falte dejaría la pantalla vacía.

**Limpieza general y reglas de calidad en el CI.** Se quitó el código que nadie usaba y las 1169 claves de `content/en.json` que ya no traducía ningún texto. Una clave cuenta como usada si la pide un texto del catálogo, del código o de las pruebas, entera o por partes, igual que las compone `Idioma.traducir`. Los planes y maquetas de mejoras ya hechas pasan a `docs/historial/`, para que `docs/` tenga solo lo vigente, y el script de release de Android pasa a `tool/`. Todo el código queda con el formato estándar de Dart, y el análisis suma reglas de rendimiento (constructores `const`), de orden y de asincronía (ningún `Future` queda sin esperar si no se marca con `unawaited`). El CI rechaza ahora el código sin formatear y cualquier aviso del análisis (`--fatal-infos`), así que esto ya no depende de acordarse. Las ilustraciones no se tocaron: muchas se cargan con nombres que se forman al jugar (`'lupa-$id-$vista'`), y una búsqueda estática no basta para saber si sobra alguna.

**Errores a la vista, traducciones vigiladas y ficheros más cortos.** Los guardados que fallan siguen sin molestar al niño (devuelven `false`, deshacen el cambio o muestran un aviso), pero ahora cada `catch` que se tragaba el error llama a `registrarError` (`lib/datos/registro_errores.dart`), que en desarrollo escribe en la consola dónde ha fallado y por qué, y en la versión publicada no hace nada. Solo se quedan sin registrar los fallos esperados: el audio o la voz que el dispositivo no tiene y los sonidos opcionales que no existen. Como `content/en.json` usa la frase española como clave, cambiar un texto deja su traducción huérfana; `test/datos/traducciones_huerfanas_test.dart` falla en ese caso con la lista de claves, siguiendo las mismas reglas que la limpieza anterior. Los ocho ficheros de más de 3000 líneas se han partido con `part` en una carpeta con su nombre, moviendo declaraciones enteras; los `switch` enormes de iconos, disfraces y plantas del huerto se reparten por secciones que devuelven `false` o `null` si el id no es suyo. Se quitó también `espinaca-hoja.webp`, la única ilustración que ningún código puede pedir.

## 11 de diciembre de 2026

**El progreso se sincroniza solo y el candado se pide al cambiar de jugador.** Antes, el progreso de un niño con llave solo se juntaba al entrar en Aula, así que quien jugaba en casa y en clase tenía que pasar por Aula para verlo todo. Ahora se junta también al abrir la app, al volver a ella y al cambiar de jugador, sin avisar y como mucho cada 15 minutos por jugador. Cada sincronización son unos pocos KB y el plan gratuito de Supabase no limita el número de llamadas, solo el espacio y la transferencia, así que con este ritmo queda muy lejos del límite y además evita que el proyecto se pause por inactividad. En «Mi llave mágica» hay un botón **Sincronizar progreso** para no esperar. El candado no se volvía a pedir al elegir otra vez a un jugador que ya lo había abierto en esa sesión, y había que reiniciar la app para que funcionara; ahora cada cambio de jugador lo cierra.

**Visita guiada con Natu.** La bienvenida explica qué hay en la app, pero no dónde está cada cosa. Al terminarla, Natu hace una visita por las pantallas de verdad. Oscurece todo menos el botón del que habla y lo explica en un bocadillo, con «Siguiente», «Atrás» y «Saltar». Recorre el mapa (jugador, curso, racha, mundos, reto de hoy, Aula, cromos, armario y ajustes), entra en el primer mundo y en su primer juego para enseñar las pestañas, las estrellas y el nivel recomendado, y abre el álbum para señalar la Enciclopedia y sus sobres. Durante la visita no se puede tocar la app, así que no se juega ni se guarda nada. Al terminar, al saltarla o con el botón atrás del sistema vuelve al mapa. Quien salta la bienvenida no la ve, y cualquiera puede repetirla desde Ajustes de Natu con «Repetir la visita de Natu». Respeta el movimiento reducido y el inglés.

**La vista previa del panel ya no quita el foco al escribir.** En el editor del panel, cada letra cambia el juego y se crea de nuevo su vista previa. Esa vista previa pedía el foco al abrirse, así que en los campos opcionales (la pista si se equivoca, las palabras de más) había que volver a tocar el campo después de cada letra. Ahora la vista previa se crea sin pedir el foco.

**Guía del panel del profe sin recordar nada en el navegador.** El panel tiene la misma guía que la app, con los pasos del profe. Enseña cómo crear un juego o empezar con un ejemplo, y abre el editor con un ejemplo sin guardarlo para señalar los datos, los retos, la vista previa, el guardado automático y Publicar. Luego vuelve al inicio para enseñar el ranking, el estado y la lista de juegos. Un profe puede entrar desde varios ordenadores y navegadores, así que guardar «ya la he visto» en el navegador la haría salir en cada uno. Por eso sale sola solo mientras el profe no tiene ningún juego, una vez por sesión, y deja de salir en cuanto crea el primero. Ese dato ya está en su cuenta, así que no hace falta guardar nada más. Siempre se puede abrir con «¿Cómo funciona?», arriba a la derecha. La app y el panel comparten el motor de la visita (`lib/ui/visita_guiada_motor.dart`) y cada uno define sus pasos. Para que la guía pueda señalar cualquier reto, el formulario del editor ya no es una lista que construye solo lo visible.
