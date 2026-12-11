# Ilustraciones de los juegos

Este inventario reúne las ilustraciones estáticas de los juegos y los cromos, sus referencias visuales y el estado de su migración:

- los dibujos con código que ya están bien, o que se animan, se tocan por partes o cambian de forma mientras se juega (un WebP no puede hacerlo); están en «[Lo que se queda con código](#lo-que-se-queda-con-código)»;
- las piezas que ya tienen un WebP que dibuja lo mismo: se reutiliza (ver «[Reutilizadas](#reutilizadas)»).

## Estilo común

Copia este texto al principio de cada petición y añade después la descripción del dibujo:

> Ilustración infantil para una app educativa de primaria. Dibujo a mano con contorno marrón oscuro grueso y redondeado, relleno con textura suave de lápiz de color, colores cálidos y alegres, formas sencillas y amables. Fondo totalmente transparente, sin marco, sin texto ni letras. Un único elemento o escena pequeña centrada, con un poco de suelo o hierba debajo si hace falta. Formato cuadrado.

Como referencia del estilo sirven `assets/cromos/abeja-polen.webp`, `assets/cromos/empatia.webp` y `assets/cromos/hoja-caduca.webp`.

**Formato del fichero:** WebP con transparencia, 460 × 460 px, de unos 40 KB como máximo, salvo que la sección diga otra cosa.

## Ilustraciones incorporadas

- **Migración de recursos ya incluidos:** Explorar carga los tres fondos WebP y superpone las conexiones del cuerpo y los efectos del mapa. El laboratorio de la luz usa WebP para el cuarto, el laberinto, las etapas de las judías, la elodea y las imágenes de referencia. Las defensas del cuerpo usa WebP en el lavabo, el corte y las piezas estáticas. El viaje de la sangre usa las texturas de intercambio y los dibujos de sustancias, órganos y actividad. Los sentidos, Explora el cuerpo y El viaje de la savia reutilizan WebP en miniaturas, utensilios y escenas compatibles con el encuadre.
- **Explora el cuerpo:** las escenas táctiles y el fondo del brazo se han exportado desde Flutter a los WebP `linterna-*.webp` de `assets/ilustraciones/cuerpo/`. Los archivos miden 900 × 1200 px y conservan el encuadre de 300 × 400 puntos de las zonas táctiles. La consulta y la radiografía comparten la posición del cuerpo. El visor amplía estos WebP y Flutter recorta la radiografía al descubrir cada parte.
- **Laboratorios:** el escáner del cuerpo usa una silueta WebP en las coordenadas del atlas. El simulador de fotosíntesis usa una capa WebP para la mesa y la maceta, y la expedición usa otra para el terreno. Flutter ajusta la iluminación, mueve las partículas y los animales, y pinta los efectos del escáner y la linterna.
- **Arte fijo exportado desde Flutter:** los fotogramas y objetos estáticos de Así empieza una vida, las cartas de Memoria de las plantas, los retratos de Árbol, arbusto o hierba, las piezas sueltas y los pliegos del Herbario, y los fondos del Aula cargan WebP. También se exportaron la silueta, el hígado y los riñones del atlas, las capas fijas de la fiambrera y el tarro, los platos, los emblemas del día, las insignias y las hojas del logotipo. Flutter sigue dibujando los resaltados, el crecimiento, los elementos que se mueven y la personalización de Natu.

- **Del huerto a la mesa:** las 18 plantas usan capas transparentes en `assets/ilustraciones/huerto/`. El fondo y las capas comparten las coordenadas del tablero. Los resaltados de la cosecha se calculan con las formas que sirven para tocar las partes.
- **¿Vivo o no vivo?:** el parque, los dos aumentos de cada muestra, los emblemas y los iconos de alimentación usan WebP.
- **Picos, dientes y huellas, Polen y semillas viajeras y Los árboles y las estaciones:** las lupas usan WebP. El climograma, las semillas que se mueven y los indicadores se dibujan encima cuando la herramienta los necesita.
- **Grupos de animales:** las lupas de huesos, piel y recuento usan WebP. El recuento conserva el resaltado de las extremidades. El diario de temperaturas combina seis paisajes con el cielo, la cámara térmica y la gráfica del juego.
- **Guardas de la reserva, Monta el ecosistema, Carrera de relevos y Laboratorio de germinación:** los fondos y piezas de los juegos tienen ilustraciones WebP.

## Inventario de ilustraciones

Cada línea indica la ubicación de los archivos y la sección que describe las ilustraciones.

**Cromos del álbum**

- [x] **Cromos previstos en la sección 1:** todos tienen ilustración propia en `assets/cromos/<id>.webp`.
- [x] **Generados con código, para sustituir (2):** `aparato-excretor` y `transpiracion` (sección 1).
- [x] **Ajustados a su nivel (3):** `herbivoro`, `pico-garra` y `recursos-plantas` (sección 2).
- [x] **Enciclopedia de Natu (24):** cada cromo de la sección 17 tiene su propio WebP.

**La reserva (animales)**

- [x] **Animales nuevos de «Cada uno a su hogar» (7):** `fenec-desierto`, `oso-polar`, `escorpion-desierto`, `foca-hielo`, `perezoso-selva`, `morsa-hielo`, `escarabajo-niebla` → `assets/ilustraciones/retos/<id>.webp` (sección 4).
- [x] **Guardas de la reserva:** los mapas `mapa-monte`, `mapa-bosque`, `mapa-dehesa`, `mapa-rio` y el fondo `bosque-rio` → `assets/ilustraciones/reserva/` (sección 5).
- [x] **Monta el ecosistema:** el fondo del claro, los 8 recursos, los seres de la red y el visón americano (sección 6).
- [x] **¿Vivo o no vivo?:** `vivo-alga` → `assets/ilustraciones/vivo/vivo-alga.webp` (sección 7).
- [x] **¿Cómo respira?:** `ballena` y `tortuga-marina` (sección 8).
- [x] **¿Huevo o barriga?:** `pollito`, `gallina`, `cachorro`, `perro`, `huevo-gallina`, `huevos-saltamontes`, `ninfa`, `tiburon`, `ovoviviparo` → `assets/ilustraciones/nacimiento/<id>.webp` (sección 9).
- [x] **Tarjetas de dificultad:** el icono `temp-sangre` → `assets/ilustraciones/retos/temp-sangre.webp` (sección 10).

**El invernadero (plantas)**

- [x] **Polen y semillas viajeras:** `bellota-ardilla` y `enebro-galbulo` → `assets/ilustraciones/retos/<id>.webp` (sección 11).

**Dentro de mí (cuerpo humano)**

- [x] **¿Cómo me siento?:** las 12 situaciones tienen WebP (sección 12).
- [x] **Símbolo de vergüenza:** se ajustó la expresión de la ilustración WebP (sección 12).
- [x] **Un día con Natu:** los fondos del día, las 11 opciones y los emblemas usan WebP (sección 13).
- [x] **El viaje de la comida:** los bocados `nutrientes` y `restos` (sección 14).
- [x] **Así empieza una vida:** las escenas fijas, los objetos y las frutas se exportaron a WebP desde Flutter (sección 15).
- [x] **Un plato que cuida:** `plato-agua`, `plato-huevo`, `plato-patata`, `plato-avena`, `plato-zumo`, `plato-cepillo`, `plato-mantequilla`, `plato-manteca` → `assets/ilustraciones/plato/<id>.webp` (sección 16).

**Portadas**

- [x] Rehacer `assets/mundos/hogar.webp`, `assets/mundos/grupos.webp` y las de Carrera de relevos, Explora el cuerpo y El laboratorio de la luz (sección 3).

## 1. Cromos incorporados (21)

Estos cromos tienen ilustración propia en WebP. Los cromos que cambiaron de tema conservan su id y el progreso guardado.

- **Dónde:** `assets/cromos/<id>.webp`, con el estilo común de arriba.
- Para añadir un cromo, registra su id en `_cromosConWebp`, en [arte_webp.dart](../lib/ui/arte_webp.dart), y marca `"arteCromo": true` en su ficha del [catálogo](../content/catalog.json).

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
| `planta-adaptada` | Herbario desmontable, Medio | Cada planta, su casa | Tres plantas en fila, cada una en su sitio: un cactus de tallo gordo en la arena, un nenúfar con hojas anchas flotando en una charca y una planta en cojín pegada a las piedras de la alta montaña. |
| `plantas-con-truco` | Herbario desmontable, Difícil | Plantas con truco | Una drosera en primer plano, con sus hojas en cuchara llenas de gotitas pegajosas y un mosquito atrapado; detrás, más pequeñas, una salicornia en el barro salado y una retama de varas verdes. |
| `platanera` | Árbol, arbusto o hierba, Difícil | Platanera | Una platanera muy alta junto a un niño, con su «tronco» de vainas enrolladas, hojas enormes rasgadas por el viento y un racimo de plátanos verdes con la flor morada colgando. |
| `manos-y-pies` | Explora el cuerpo, Fácil | Manos y pies | Una mano abierta vista por la palma junto a la huella de un pie descalzo en la arena; en la yema del índice se ven las líneas de la huella dactilar. |
| `higado` | Cada pieza en su sitio, Difícil | Hígado | El hígado, granate y grande, debajo de las costillas del lado derecho, con la vesícula verde asomando por debajo; sin cara. |
| `herida-cura` | Las defensas del cuerpo, Medio | Una herida que se cura | Una rodilla con un rasguño en tres viñetas: la herida que sangra un poco, la costra oscura y la piel nueva y rosada. |
| `celula` | Así empieza una vida, Difícil | De una célula a billones | Una célula redonda que se divide en dos, en cuatro y en ocho, en fila de izquierda a derecha. |
| `de-semilla-a-semilla` | La película de la planta, Difícil | Plantas sin semillas | Una fresera con su estolón corriendo por el suelo y una plantita hija enraizando al final. |
| `necesidades-seres-vivos` | Monta el ecosistema, Fácil | Lo que necesitan los seres vivos | Un claro con sol, una charca, hierba verde, un conejo comiendo y la entrada de una madriguera. |
| `especie-invasora` | Monta el ecosistema, Difícil | El equilibrio del claro | Un claro con hierba, conejos y zorros en una balanza de madera; en la orilla del río, un visón americano oscuro llega y la desequilibra. |

**Cromos regenerados.** Estas ilustraciones sustituyeron las exportaciones provisionales del dibujo del juego.

| id | Qué dibujar |
| --- | --- |
| `aparato-excretor` | Como el cromo del aparato circulatorio: la silueta de un niño de frente y, dentro, los dos riñones con forma de judía, los dos tubitos (uréteres) que bajan y la vejiga con un poco de orina amarilla. |
| `transpiracion` | Una hoja grande al sol con unos estomas como boquitas abiertas y volutas de vapor de agua que suben de ellos. |

## 2. Cromos ajustados a su nivel (3)

Las ilustraciones de estos cromos se sustituyeron en `assets/cromos/<id>.webp` para reflejar ejemplos de cada nivel.

| id | Juego y nivel | Título | Qué dibujar |
| --- | --- | --- | --- |
| `herbivoro` | Picos, dientes y huellas, Fácil | Herbívoros, carnívoros y omnívoros | Un ciervo comiendo hierba, un lobo con un hueso y un jabalí hozando bellotas, juntos en un claro del bosque. |
| `pico-garra` | Picos, dientes y huellas, Medio | Picos, dientes y garras | Un águila real con el pico en gancho, una garza real con el pico largo en el agua y una ardilla roja royendo una piña. |
| `recursos-plantas` | Del huerto a la mesa, Difícil | De la planta al producto | El trigo y el pan, el olivo y el aceite, la remolacha y el azúcar, y el algodón y una camiseta. |

## 3. Portadas

Están en `assets/mundos/`. Mantienen el formato de libro abierto y llevan ilustraciones con el estilo de los cromos en las páginas.

- **Cada uno a su hogar** (`hogar.webp`): un zorro junto a su madriguera, un pingüino junto al hielo y un camello en las dunas.
- **Grupos de animales** (`grupos.webp`): vertebrados en la página izquierda e invertebrados en la derecha.
- **Carrera de relevos**, **Explora el cuerpo** (antes Linterna y microscopio: sin la linterna) y **El laboratorio de la luz** (antes La planta a oscuras: con las dos macetas, una en la ventana y otra en el armario).

## 4. Animales nuevos de «Cada uno a su hogar» (7)

Los siete animales usan ilustraciones WebP de `assets/ilustraciones/retos/`, con fondos transparentes para que el hábitat lo indique el tablero.

| Id | Nivel | Qué dibujar |
| --- | --- | --- |
| `fenec-desierto` | Fácil | Un fénec de perfil, pequeño y color arena, con las orejas enormes, el hocico fino y la cola espesa con la punta oscura. |
| `oso-polar` | Fácil | Un oso polar de perfil caminando, blanco crema, con la cabeza alargada, las orejas pequeñas y la nariz negra. |
| `escorpion-desierto` | Medio | Un escorpión amarillo pálido visto de lado y un poco desde arriba, con las pinzas delante, ocho patas y la cola curvada con el aguijón. |
| `foca-hielo` | Medio | Una foca gris con manchas, tumbada, con las aletas y los bigotes. Puede llevar debajo un borde de hielo, sin paisaje. |
| `perezoso-selva` | Difícil | Un perezoso de tres dedos colgado boca abajo de una rama, con el antifaz oscuro, las garras en gancho y el pelo con un toque verdoso de algas. |
| `morsa-hielo` | Difícil | Una morsa sentada, marrón rosada, con los colmillos largos, el bigote espeso y las aletas delanteras. |
| `escarabajo-niebla` | Difícil | El escarabajo del Namib, negro y de patas largas, con el lomo levantado hacia la niebla y unas gotas de agua resbalando hacia la boca. Puede llevar un borde de duna y un poco de niebla. |

## 5. Guardas de la reserva: mapas y fondo

Los mapas y los fondos fijos usan WebP. Flutter actualiza las fichas de amenazas y medidas cuando se aplica una intervención.

- **Mapas:** `assets/ilustraciones/reserva/mapa-<habitat>.webp`, apaisados (1200 × 820 px), sin animales ni elementos del juego, porque estos se colocan encima.

| id | Qué dibujar |
| --- | --- |
| `mapa-monte` | Monte mediterráneo: lomas ocres con matorral, alguna encina y cielo despejado. |
| `mapa-bosque` | Bosque cantábrico de montaña: hayas y robles verdes, ladera húmeda. |
| `mapa-dehesa` | Dehesa: pradera amarilla con encinas sueltas de copa redonda. |
| `mapa-rio` | Río de montaña de agua clara que baja entre orillas verdes. |

- **Fondo de «Cuida la reserva», Fácil** (`assets/ilustraciones/reserva/bosque-rio.webp`, 1200 × 860 px): un bosque con montañas al fondo, una encina grande a la izquierda, un pino a la derecha, un arbusto en el centro derecha y un río con orillas de arena y juncos que cruza la parte de abajo. Sin basura ni animales, que se colocan encima.

## 6. Monta el ecosistema

Los fondos, animales y recursos fijos usan WebP. Flutter representa los cambios de la red, incluidos el crecimiento de la hierba y el paso de las estaciones.

- **Fondo del claro** (`assets/ilustraciones/claro/fondo.webp`, 1200 × 750 px): pradera con unos árboles al fondo, sin animales, sin sol ni charca (se añaden encima cuando el niño los da).
- **Recursos** (cuadrados, 240 × 240 px): sol, nube de lluvia, charca, mata de hierba, conejo, madriguera, piedra, bolsa de patatas fritas.
- **Seres de la red**: hierba verde y hierba pálida, encina con bellotas, hojas caídas y setas sobre la hojarasca. El búho debe ser un búho real (orejas de plumas, ojos naranjas).
- **Visón americano** (`claro:vison`): de perfil, cuerpo alargado marrón muy oscuro, patas cortas, cola larga y una mancha blanca en la barbilla. Mejor como animal detallado (`animal:vison`), con el mismo estilo que el conejo y el zorro.

## 7. ¿Vivo o no vivo?

Las cosas y muestras tienen ilustración en `assets/ilustraciones/vivo/`. Aquí se incluye la ficha del alga.

| id | Qué dibujar |
| --- | --- |
| `vivo-alga` | Un alga verde de una sola célula, ovalada, con un núcleo y dos flagelos para nadar, en una gota de agua. |

## 8. ¿Cómo respira?

La ballena y la tortuga marina usan sus ilustraciones de `assets/ilustraciones/retos/`. Flutter dibuja los movimientos de las vistas de lupa.

| id | Qué dibujar |
| --- | --- |
| `ballena` | Una ballena azul de perfil nadando, con el vientre claro con surcos, la aleta y un chorro saliendo de los dos agujeros de la cabeza. |
| `tortuga-marina` | Una tortuga marina de perfil, nadando, con el caparazón marrón de placas, la cabeza verde y las aletas delanteras largas. |

## 9. ¿Huevo o barriga? (Medio y Difícil)

Las ilustraciones tienen formato cuadrado y fondo transparente en `assets/ilustraciones/nacimiento/`. La interfaz les aplica el mismo marco redondeado que al resto de los pasos.

| Id | Qué dibujar |
| --- | --- |
| `pollito` | Un pollito amarillo de pie, con el plumón, el pico naranja y las patitas. |
| `gallina` | Una gallina de perfil, marrón, con la cresta y la barbilla rojas. |
| `cachorro` | Un cachorro de perro de perfil, con la cabeza grande para su cuerpo y las orejas caídas. |
| `perro` | El mismo perro ya adulto, de perfil, con el mismo pelo que el cachorro para que se vea que es el mismo animal. |
| `huevo-gallina` | Un huevo de gallina entero sobre un poco de paja. |
| `huevos-saltamontes` | La tierra cortada con la puesta del saltamontes enterrada: una cápsula con los huevos alargados dentro. |
| `ninfa` | Un saltamontes joven, pequeño y sin alas (solo unos muñones), con las patas traseras grandes, del mismo verde que `assets/ilustraciones/retos/saltamontes-prado.webp` (el adulto). |
| `tiburon` | Un tiburón blanco de perfil, gris por arriba y blanco por abajo, con la aleta dorsal. |
| `ovoviviparo` | El icono del grupo: el vientre de la madre visto por dentro con un huevo que se está abriendo y la cría dentro, sin cordón. |

## 10. Tarjetas de dificultad de La reserva

| id | Dónde sale | Qué dibujar |
| --- | --- | --- |
| `temp-sangre` (`assets/ilustraciones/retos/temp-sangre.webp`, cuadrado) | Grupos de animales, Difícil | Dos termómetros juntos: uno rojo y alto con un sol pequeño encima (sangre caliente) y otro azul, más bajo, con una flecha que sube y baja (sangre fría). |

Las tarjetas de «Monta el ecosistema» (`lluvia`, `setas`, `sequia`, `invasora`) salen de los recursos y seres de la sección 6.

## 11. Polen y semillas viajeras

Ejemplares nuevos (`assets/ilustraciones/retos/<id>.webp`, mismo estilo que `cadillo-pelo.webp` o `abeto-cono.webp`).

| id | Qué dibujar |
| --- | --- |
| `bellota-ardilla` | Bellota de encina con su capuchón en el suelo del bosque y una ardilla roja que la sujeta para enterrarla. |
| `enebro-galbulo` | Rama de enebro con hojas en aguja pinchudas y varias bolitas azuladas (gálbulos), una de ellas cortada con sus semillas. |

## 12. Situaciones de «¿Cómo me siento?»

- **Dónde:** `assets/ilustraciones/emociones/<id>.webp`, cuadrado de 400 × 400 px.
- **Cuidado:** la cara del niño no debe dar la respuesta. Que se entienda la situación y que sea el niño quien piense cómo se siente.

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

**Símbolo de vergüenza.** El botón de respuesta usa `assets/ilustraciones/emociones/verguenza.webp`. La cara conserva el círculo rosa y la textura de las otras emociones. Las mejillas más rojas, la mirada baja y ladeada y la sonrisa tensa ayudan a reconocer la vergüenza.

## 13. Un día con Natu

Los fondos fijos, las ilustraciones de las opciones, los emblemas y el arte de los bloques de la tarde se cargan desde `assets/ilustraciones/habitos/`. Flutter controla la selección, el estado de cada emblema, el reloj y los medidores. Ninguna escena debe mostrar cuál es la mejor opción.

| id | Qué dibujar |
| --- | --- |
| `despertar` | Escena apaisada (4:1), sin personajes: un dormitorio al amanecer con la ventana (sol saliendo), la cama deshecha, una mesilla con un despertador sonando a las 7:30, una estantería, un armario y una planta. La esquina de arriba a la derecha, despejada para la hora. |
| `desayuno` | La cocina por la mañana: ventana soleada, reloj de pared a las 8, mesa con mantel de cuadros, un plato vacío, una taza que humea y una jarra de agua; al fondo, la nevera y la encimera. |
| `recreo` | El patio del cole a media mañana: el edificio con su reloj a las 11, la valla, un árbol con un banco, una rayuela pintada y una portería, sin balón. |
| `comida` | El comedor del cole: ventanas, un cartel con cubiertos y una mesa larga con bandejas ya vacías. |
| `tarde` | Fuera, por la tarde: cielo anaranjado, una casa con su camino, una valla blanca, árboles y una farola. Sin bici ni balones. |
| `cena` | El comedor de casa al anochecer: ventana con las primeras estrellas, una lámpara que cuelga encima de la mesa puesta (platos vacíos y un vaso) y un aparador. |
| `noche` | El mismo dormitorio de `despertar`, de noche: luna y estrellas por la ventana y la lámpara de la mesilla encendida. |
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

## 14. El viaje de la comida: bocados

Los bocados se cargan desde `assets/ilustraciones/bocados/<id>.webp`. A `bola`, `entero`, `papilla` y `trozos` se añadieron:

- `nutrientes`: bolitas de colores brillantes, como cuentas, con un halo suave;
- `restos`: tres grumos pardos, sin nada que dé asco.

El niño abierto, el hígado, el esófago y el duodeno se quedan con código: se encienden y se apagan al paso de la comida.

## 15. Así empieza una vida

Las piezas fijas de `PintorVida` y las miniaturas de `DibujoPasoVida` se exportaron a `assets/ilustraciones/vida/`. Ver los límites del contenido en [contexto.md](contexto.md). El útero mes a mes (`PintorUtero`) y la división del cigoto (`PintorDivision`) se dibujan en Flutter para conservar su crecimiento y movimiento.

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

## 16. Un plato que cuida

Los alimentos y las capas fijas del plato, el tarro y la fiambrera se cargan como WebP desde `assets/ilustraciones/plato/`. Flutter coloca los alimentos por capas, resalta las porciones y representa la cantidad de terrones. Las referencias de estilo son `plato-manzana` y `plato-yogur`, con un alimento solo, centrado y con una sombra debajo.

| id | Qué dibujar |
| --- | --- |
| `plato-agua` | Un vaso de cristal transparente con agua y alguna burbuja, sin hielo ni pajita. |
| `plato-huevo` | Un huevo de gallina moreno entero y, delante, medio huevo duro cortado con la yema amarilla. |
| `plato-patata` | Una patata cruda, marrón clara, irregular, con unos pocos ojos (hoyitos) sueltos, no en pareja para que no parezca una cara. |
| `plato-avena` | Un cuenco de loza blanco con una franja azul, lleno de copos de avena, y una espiga de avena apoyada detrás. |
| `plato-zumo` | Un brik de zumo de naranja con su pajita, con una naranja dibujada en el envase y sin letras. |
| `plato-cepillo` | Un cepillo de dientes con pasta de dientes encima, inclinado. |
| `plato-mantequilla` | Un bloque de mantequilla amarilla sobre su papel abierto, con la marca de un cuchillo encima. |
| `plato-manteca` | Un tarro de barro lleno de manteca de cerdo blanca, que asoma por la boca. |

## 17. Enciclopedia de Natu (24)

Los 24 cromos se consiguen en sobres y cargan su propia ilustración desde `assets/cromos/`. Sus fichas están en la lista `enciclopedia` del [catálogo](../content/catalog.json). El [registro de decisiones](decisiones.md) explica cómo se desbloquean.

| id | Título | Ilustración |
| --- | --- | --- |
| `domesticos-salvajes` | Domésticos y salvajes | A la izquierda, un perro junto a una caseta y una gallina; a la derecha, un lobo en el monte. Una valla de madera separa las dos mitades. |
| `insectos` | Los insectos | Una hormiga grande vista de lado sobre una hoja, con las tres partes del cuerpo, las seis patas y las dos antenas bien visibles. |
| `aracnidos` | Arañas y escorpiones | Una araña en su tela y, abajo, un escorpión sobre una piedra; se cuentan las ocho patas de cada uno. |
| `moluscos` | Los moluscos | Un caracol, una almeja abierta y un pulpo pequeño sobre una roca de la orilla. |
| `migracion` | Animales que viajan | Una bandada de cigüeñas en V volando sobre el mar, con la costa al fondo. |
| `hibernacion` | Dormir el invierno | Un lirón enroscado y dormido dentro de un hueco de árbol con hojas secas, con nieve fuera. |
| `camuflaje` | Esconderse o avisar | Una rama con un insecto palo casi invisible entre ramitas y, al lado, una salamandra negra y amarilla sobre el musgo. |
| `vida-en-grupo` | Animales que viven en grupo | Un panal con abejas trabajando: unas llevan polen, otras cuidan las celdas con larvas. |
| `anillos-arbol` | Los anillos del árbol | El corte de un tronco visto de frente, con los anillos marcados y unos más anchos que otros, y la corteza alrededor. |
| `plantas-venenosas` | Mirar y no tocar | Una adelfa con flores rosas y unas setas rojas con puntos blancos en el suelo, con una señal de mano abierta de «no tocar». |
| `setas-mohos` | Setas y mohos | Un grupo de setas sobre la tierra del bosque, con los hilos blancos del hongo bajo el suelo en corte, y al lado una rebanada de pan con moho verde. |
| `aromaticas` | Plantas aromáticas | Una maceta de barro con tomillo, otra con menta y un ramito de lavanda, con unas líneas suaves de olor. |
| `compost` | El compost | Un compostador de madera abierto con cáscaras, hojas y una lombriz, y una pala con tierra oscura delante. |
| `trepadoras` | Plantas que trepan | Una mata de guisantes subiendo por una caña, con los zarcillos enroscados y alguna vaina. |
| `algas` | Las algas | Algas verdes y pardas meciéndose bajo el agua del mar, con burbujas de oxígeno y rayos de sol que entran desde arriba. |
| `banco-semillas` | Guardar las semillas | Estanterías con sobres y tarros de semillas etiquetados en un almacén frío, con escarcha en el borde. |
| `piel-pelo-unas` | Piel, pelo y uñas | Una mano y un antebrazo con la piel en corte: el pelo saliendo de su raíz, una gota de sudor y la uña del dedo. |
| `huellas-dactilares` | Huellas únicas | La yema de un dedo muy ampliada con las líneas de su huella y, al lado, una huella estampada en tinta azul. |
| `fiebre` | La fiebre | Un niño en la cama con una manta, un termómetro en la mesilla y un vaso de agua. |
| `cuerpos-distintos` | Todos los cuerpos son distintos | Un grupo de niños y niñas diferentes jugando juntos: alturas y colores de piel distintos, uno con gafas y otra en silla de ruedas. |
| `la-voz` | La voz | Un niño cantando con la mano en el cuello, con unas ondas que salen de su boca. |
| `hormonas` | Las hormonas | Hipófisis, tiroides y páncreas. Las flechas muestran el recorrido de los mensajeros por la sangre. |
| `pubertad` | El cuerpo cambia | Siluetas de un mismo niño a distintas edades, de los 8 a los 15 años, cada vez más alto. Sin detalle del cuerpo. |
| `tabaco-alcohol` | Lo que daña el cuerpo | Un cigarrillo y una copa tachados, con unos pulmones sanos y rosados al lado. |

## Reutilizadas

No hace falta generarlas: `IlustracionEstatica` (`_reutilizadas`, en `lib/ui/ilustracion_estatica.dart`) carga un WebP que ya dibuja lo mismo.

| Pieza | Usa |
| --- | --- |
| `nacimiento/saltamontes` (el adulto de ¿Huevo o barriga?) | `assets/ilustraciones/retos/saltamontes-prado.webp` |
| `retos/trigo-espiga` (Polen y semillas viajeras) | `assets/cromos/trigo.webp` |
| `plato/plato-aceite` (Un plato que cuida) | `assets/ilustraciones/retos/aceituna-aceite.webp` |

Para reutilizar otra, basta con añadir su `grupo/id` a ese mapa.

## Lo que se queda con código

Estos dibujos no se piden como WebP. O ya tienen volumen y se ven bien, o se animan, se tocan por partes o cambian de forma mientras se juega, y una imagen fija no puede hacerlo. Si alguno se quiere cambiar de estilo, la ilustración tendría que ir por piezas y respetar las medidas del código.

| Juego | Dónde | Por qué se queda |
| --- | --- | --- |
| Las defensas del cuerpo | `lib/ui/dibujos_defensas.dart` | Las manos se frotan, el agua corre, las plaquetas bajan al corte, el glóbulo blanco se traga al microbio. |
| El laboratorio de la luz | `lib/ui/dibujos_oscuras.dart` | Las judías crecen día a día, la caja laberinto lleva tabiques que pone el niño, el flexo se mueve y salen burbujas. |
| Laboratorio de germinación | `lib/ui/dibujos_germinacion.dart` | La judía se hincha, se pela por trozos, se abre y germina; la raíz y el tallo se curvan. |
| El viaje de la sangre | `lib/ui/dibujos_circulacion.dart` | El corazón late, el monitor dibuja la línea, la sangre y el aire corren por el circuito. |
| El viaje de la savia | `lib/ui/dibujos_savia.dart` | El agua sube teñida por el tallo, las bolsas se empañan, los estomas se abren y cierran. |
| Los cinco sentidos | `lib/ui/dibujos_laboratorio_sentidos.dart` | El niño se pone el antifaz y la pinza, la regla cae, el compás toca la piel. |
| Plantas sin semillas | `lib/ui/dibujos_vivero.dart` | Cada trozo se planta y crece en el vaso en varios fotogramas. |
| El brazo por dentro | `lib/ui/dibujos_brazo.dart` | El antebrazo gira en el codo y los músculos cambian de forma al arrastrar, sobre un fondo WebP. |
| Del huerto a la mesa | `lib/ui/dibujos_huerto.dart` | Las capas WebP comparten las formas con las que se detectan los toques y se resaltan las partes. |
| Picos, dientes y huellas; Grupos de animales | `lib/ui/lupa_laboratorio.dart`, `lib/ui/lupa_dieta.dart`, `lib/ui/dibujos_grupos.dart`, `lib/ui/laboratorio_temperatura.dart` | Los primeros planos de la lupa y los rayos X se animan al abrirse; los termómetros y la gráfica cambian con la hora. |
| ¿Cómo respira? | `lib/ui/lupa_respiracion.dart` | Las vistas de la lupa se mueven (branquias, chorro, piel que respira). |
| ¿Vivo o no vivo? | `lib/ui/escenas_vivo.dart` | El parque cambia con el tiempo (la semilla brota, el charco se seca), el microscopio enfoca y aumenta. |
| Carrera de relevos | `lib/ui/dibujos_carrera.dart` | Los tramos se encadenan según los elija el niño y los corredores avanzan por encima. |
| Explora el cuerpo | `lib/ui/dibujos_linterna.dart` | Las formas táctiles, el recorte de las ventanas de radiografía y la retícula del visor se calculan sobre los WebP. |
| La película de la planta | `lib/ui/dibujos_pelicula.dart` | 28 fotogramas que se pasan como una película, con el mismo encuadre. |
| Paisajes de Explorar | `lib/ui/explorar/mapa_explorar.dart`, `lib/ui/dibujos_natu/paisajes_explorar.dart` | Cambian con la hora del día y dejan libre el sitio de cada cromo. |
| Los árboles y las estaciones; Polen y semillas viajeras | `lib/ui/lupa_estaciones.dart`, `lib/ui/lupa_plantas.dart` | Los elementos que se mueven y el climograma se dibujan con código. |
| Herbario desmontable | `lib/ui/dibujos_herbario.dart` | Las piezas encajan unas con otras en la escena y la planta se estropea o florece al probarla. |
| Árbol, arbusto o hierba | `lib/ui/dibujos_porte.dart`, `lib/ui/dibujos_porte_especies.dart` | Cada planta se pone a escala real junto al niño. |
| Memoria de las plantas | `lib/ui/dibujos_memoria.dart` | Las cartas se dan la vuelta; los dibujos ya están hechos para no parecerse a su pareja. |
| Cada pieza en su sitio | `lib/ui/cuerpo_atlas.dart` | Las guías y los halos cambian al colocar órganos sobre la silueta WebP. Los músculos se mueven en el escáner. |
| El escáner del cuerpo (laboratorio) | `lib/ui/laboratorio/cuerpo.dart` | Sobre la silueta WebP se animan los órganos, la respiración, el latido, la circulación, la digestión y los demás procesos. |
| Guardas de la reserva (fichas) | `lib/ui/dibujos_guardas.dart` | Cada ficha pasa de la amenaza a cómo queda con su medida. |
