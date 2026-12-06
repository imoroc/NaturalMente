# Juegos

Banco de ideas de minijuegos y actividades para todo el proyecto. Lo que hay ahora en la app, juego a juego y nivel a nivel, está en la tabla del [README](../README.md#mundos-actividades-y-niveles). No es una lista de cosas que haya que hacer todas: de aquí se eligen las que entran, y en qué orden lo marca la prioridad.

Las reglas de alcance están en `docs/decisiones.md`. Los temas que cada juego tiene que cubrir están en `content/cobertura.md`. Si un juego de aquí choca con alguno de esos dos archivos, mandan ellos.

## Cómo leer cada ficha

- **Prioridad**: **Obligatorio** (tiene que estar en diciembre, ya lo dice `docs/contexto.md`), **MVP** (entra con el MVP, por orden), **Extra** (tema del MVP, pero solo si sobra tiempo) o **Ampliación** (fuera del MVP, ver `docs/decisiones.md`).
- **Mecánica**: qué hace el niño con el dedo.
- **Niveles**: qué cambia entre Fácil, Medio y Difícil. Si no se dice nada, el nivel solo cambia las preguntas.
- **Si no acierta**: quién habla y qué tipo de frase dice. Nunca «error», «incorrecto», «has fallado» ni «mal hecho». La frase explica qué pasa y la segunda vez da una pista sin regalar la respuesta.

## Reglas para todos los juegos

1. Antes de empezar se elige nivel: Fácil, Medio o Difícil. Se recuerda el último que eligió el niño.
2. Ningún juego castiga con vidas ni quitando lo ganado. Como mucho, un medidor de tiempo en Difícil, y siempre se puede apagar.
3. Botones grandes, poco texto en Fácil, y un botón de altavoz que lee el enunciado en voz alta.
4. Cada pregunta o reto del catálogo lleva su `nivel` y su `bloque`. Un mismo juego vale para los tres niveles filtrando.
5. Las mecánicas se repiten a propósito: arrastrar a un sitio, ordenar, elegir entre opciones y mover controles. Así una sola pantalla sirve para varios juegos, como ya hace `lib/ui/juego.dart`.
6. Fotos, dibujos y sonidos son nuestros o tienen una licencia que permita publicarlos en una tienda, y cada uno se apunta en `content/licencias.md`. Nada del libro del colegio.
7. Cada sección evaluada que se resuelve correctamente usa el check verde compartido, con sonido y vibración según los ajustes. Todos los juegos y niveles deben reutilizar `FeedbackAcierto`, no crear su propio efecto.
8. Al terminar el nivel completo, incluidas sus preguntas finales, la animación de victoria da paso automáticamente a `FinJuego`, con el resumen y las opciones disponibles. No basta con dejar «Otra vez» o «Cambiar nivel» al pie del ejercicio. La integración y las comprobaciones obligatorias están en [feedback-y-cierre.md](feedback-y-cierre.md).

## La reserva (animales)

### Cada uno a su hogar
- **Prioridad**: Obligatorio.
- **Mecánica**: arrastrar el animal a su hábitat.
- **Estado**: implementado en La reserva (`hogar`, tipo `lugar`). Cada nivel tiene sus propios animales, para que no se repitan al subir de nivel; los cromos siguen siendo los de siempre (camello, delfín, pingüino y oso en Fácil; rana y tucán en Medio; pulpo e insectos en Difícil).
- **Niveles**: Fácil (1º-2º), cuatro paisajes muy distintos (desierto, mar, polo y bosque) y dos animales por paisaje: camello y fénec, delfín y sardina, pingüino emperador y oso polar, oso pardo y ardilla. Medio (3º-4º), seis hábitats (se añaden selva y río) con escorpión amarillo, caballito de mar, foca, ciervo, rana, tucán y castor; tras acertar el hábitat, una pregunta sobre cómo se adapta su cuerpo (la cubierta dura del escorpión, la cola del caballito de mar, la grasa de la foca, el ciervo que oye y huye en vez de esconderse en una madriguera…). Difícil (5º-6º), se describe al animal por sus rasgos y la pregunta es de ciencia: escarabajo de la niebla del Namib (es un insecto), morsa (por qué es mamífero), perezoso (cómo le bastan las hojas), salamandra (respira por la piel húmeda), garza real (consumidora secundaria), medusa (cómo caza sin perseguir) y pulpo (molusco invertebrado). Los animales con dos hogares posibles (el pingüino, la foca o la morsa, que pescan en el mar pero viven en el hielo) tienen una frase propia que lo explica.
- **Si no acierta**: habla el animal. «¡Aquí paso mucho frío!». A la segunda, pista sobre el sitio: «Busco un sitio seco y con poca agua».

### Enciclopedia de cartas
- **Prioridad**: MVP.
- **Mecánica**: álbum de cartas coleccionables, una por animal, agrupadas en mamíferos, aves, reptiles, anfibios, peces e invertebrados. Empiezan como silueta y se desbloquean al jugar con ese animal en cualquier juego. Al tocar una carta, se gira.
- **Qué trae la carta**: dibujo, hábitat, icono de alimentación (carnívoro, herbívoro u omnívoro), una frase, una curiosidad y un botón grande de sonido.
- **Niveles**: no tiene selector. La carta enseña más líneas según el último nivel jugado (en Difícil sale también si es vertebrado y cómo nace).
- **Por qué**: da sentido a jugar varias veces y hace de fichas de la zona sin una pantalla de lectura.

### Radar sonoro
- **Prioridad**: Extra.
- **Mecánica**: suena un animal y hay que elegir quién es entre varias opciones con dibujo.
- **Niveles**: Fácil, 3 opciones y sin tiempo. Medio, 4 opciones. Difícil, 4 opciones parecidas (búho y lechuza, rana y sapo) y una barra de tiempo que se puede apagar.
- **Si no acierta**: suena el animal que ha elegido, para comparar. «Así suena el lobo. Escucha otra vez».
- **Ojo**: depende de conseguir sonidos con licencia. Si no los hay, se queda fuera.

### Clasificar
- **Prioridad**: MVP.
- **Estado**: cubierto por «Grupos de animales» (`grupos`, tipo `lugar`, en La reserva) con un visor de rayos X, una lupa de piel y un contador de patas; cada herramienta abre un primer plano dibujado (`lib/ui/dibujos_grupos.dart`, que llama `lib/ui/lupa_laboratorio.dart`) con la forma real de cada animal: a rayos X, el cuerpo transparente con sus huesos (cráneo, columna, costillas, patas o alas), la armadura que brilla por fuera en el escarabajo y el cangrejo, y nada en el pulpo; la piel muy de cerca; y el animal entero con las patas, alas, aletas, brazos o pinzas encendidas para contarlas, sin escribir el número. Los grupos están siempre en el mismo sitio; lo que cambia en cada partida es el orden de los animales. Fácil, vertebrado o invertebrado; Medio, los grupos de vertebrados (mamíferos y aves, reptiles y anfibios, peces); Difícil, sangre caliente o sangre fría, con un diario de temperaturas propio (`lib/ui/laboratorio_temperatura.dart`, reglas en `lib/reglas/temperatura.dart`): al elegir un animal pasa un día entero (6, 10, 14, 18 y 22 h) y dos termómetros, en azul el aire (o el agua) y en rojo el animal, suben y bajan mientras la gráfica se dibuja sola. No hay que medir nada a mano para que nadie se atasque: se puede tocar cualquier hora para volver a mirarla o pulsar «Ver el día» para repetirlo, y las respuestas están siempre abiertas y a la vista: van fijas abajo, en un recuadro destacado con la pregunta «¿Sangre caliente o sangre fría?», un dibujo como el de la gráfica (la línea roja recta o siguiendo a la azul) y una frase corta de qué significa cada grupo; si el diario no cabe, se desplaza por encima. La trampa es a propósito: al mediodía la lagartija al sol está a 34 °C, casi como el oso, y la cámara térmica la enseña naranja; lo que la delata es que al amanecer está a 8 °C. Lo que se mira es si la línea roja va recta o sigue a la azul. Animales: lagartija, oso, trucha, búho, saltamontes y rana, con pregunta extra sobre su adaptación (por qué la lagartija toma el sol, dónde pasa la rana el invierno…). Los grupos de invertebrados se quedan en la clave dicotómica de «¿Quién soy?» (Difícil), para no repetirlos. Dibujos e inspector de Fácil y Medio en `lib/ui/dibujos_nuevos_juegos.dart`. Cromos por nivel: Vertebrados e invertebrados, Los cinco grupos de vertebrados y Sangre caliente y sangre fría (conserva el id `artropodo`). «¿Vuela, nada o anda?» no se ha hecho.
- **Mecánica**: arrastrar animales a cajas.
- **Niveles**: Fácil, «¿vuela, nada o anda?». Medio, mamífero, ave, pez, reptil o anfibio. Difícil, vertebrado o invertebrado, y dentro de los invertebrados, insecto, arácnido o molusco (en la app, los invertebrados van en «¿Quién soy?» y aquí, la temperatura del cuerpo).
- **Si no acierta**: la caja explica qué tienen los suyos. «En esta caja todos tienen plumas. ¿Tiene plumas el murciélago?».

### Qué come cada uno
- **Prioridad**: MVP.
- **Estado**: cubierto en parte por «Picos, dientes y huellas» (`dieta`, tipo `lugar`, en La reserva). Fácil clasifica en herbívoro, carnívoro u omnívoro con una lupa dental: rayos X de la dentadura, el menú del plato y cómo mastica, cada uno con su primer plano dibujado (`lib/ui/lupa_laboratorio.dart`). Los grupos están siempre en el mismo sitio; lo que cambia en cada partida es el orden de los animales. La cadena de comida de Difícil la cubre «Monta el ecosistema». Cromo de Fácil: Herbívoros, carnívoros y omnívoros.
- **Mecánica**: Fácil y Medio, dar de comer al animal eligiendo entre tres platos. Difícil, ordenar una cadena de comida (planta, herbívoro, carnívoro).
- **Si no acierta**: el animal rechaza la comida con una razón. «Yo no como carne. Mis dientes son para masticar hierba».

### Así se mueve
- **Prioridad**: Extra.
- **Estado**: implementado como «Carrera de relevos» (`carrera`, tipo `carrera`) con los tres niveles, el cierre común (`FeedbackAcierto` y `FinJuego`), cromos por nivel (Vuela, nada o anda; Formas de moverse; Cada cuerpo, su movimiento) y textos en español e inglés. Modelo en `lib/modelo/carrera.dart`, reglas sin widgets en `lib/reglas/carrera.dart`, pantalla en `lib/ui/carrera.dart` y fondos de los tramos, calle del rival, meta y lupa en `lib/ui/dibujos_carrera.dart`. No cuenta para la medalla.
- **Cómo se juega**: una pista de verdad, de izquierda a derecha: los tramos van seguidos de la salida a la meta (a cuadros) y no cambian de sitio. Debajo corre el equipo rival por su calle. Se arrastra cada corredor del banquillo a un tramo, o se toca el corredor y luego el tramo, y se pulsa «¡Ya!». Colocar no se evalúa, solo la carrera. Cada corredor recibe el testigo al empezar su tramo y lo pasa al acabarlo: en su tramo cruza rápido dando saltitos; fuera de él se atasca, tiembla y lleva un aviso, y el rival, que va a ritmo constante, le adelanta. Al acabar, cada tramo queda marcado y un podio dice quién ha llegado antes. Tres relevos por nivel; el orden del banquillo se baraja en cada uno para que la respuesta no caiga siempre en el mismo hueco.
- **Niveles**: Fácil (1º-2º, «Todos somos animales»), tres tramos: vuela, anda y nada. Medio (3º «Cómo viven los animales»), cinco tramos: vuela, trepa, salta, repta y nada, con despistes como el murciélago o el pingüino. Difícil (5º-6º, vertebrados e invertebrados y adaptaciones), los mismos cinco tramos, pero cada corredor es una parte del cuerpo vista con lupa (alas de piel, uñas curvas, anillos con pelillos…); al llegar a la meta se descubre de qué animal era.
- **Tiempos (`lib/reglas/carrera.dart`)**: un tramo cuesta 1 al que está en su sitio y 4 al que se atasca; el rival tarda 1,5 en cada tramo. Así un relevo perfecto siempre gana y uno con un solo atasco siempre pierde (por eso una pista tiene como mucho cinco tramos; el catálogo se comprueba al cargar). El resultado se cuenta al llegar a la meta, no al pulsar «¡Ya!».
- **Si no acierta (lo que hay en la app)**: gana el rival. Natu explica el primer atasco: qué pide el tramo y cómo se mueve ese corredor («Este tramo es el cielo: hay que volar. Yo nado moviendo la cola y las aletas.»); a la segunda añade su pista. Los que se atascaron vuelven al banquillo marcados; los que corrieron bien se quedan. En Difícil, al ganar se descubre debajo de cada parte de qué animal era.
- **Mecánica**: unir cada animal con su forma de moverse (vuela, nada, repta, salta, anda). En Difícil, unir la parte del cuerpo con el movimiento (aletas, alas, patas palmeadas).
- **Si no acierta**: una animación corta del animal intentándolo. «La serpiente no tiene patas para saltar. Mira cómo se mueve».

### ¿Huevo o barriga?
- **Prioridad**: MVP.
- **Estado**: implementado (`nacimiento`) con los tres niveles, toque o arrastre, cromos por nivel (Huevo o barriga, Del renacuajo a la rana y Mariposa) y textos en español e inglés. Modelo en `lib/modelo/nacimiento.dart`, reglas sin widgets en `lib/reglas/nacimiento.dart`, pantalla en `lib/ui/nacimiento.dart` y dibujos propios en `lib/ui/dibujos_nacimiento.dart`. No cuenta para la medalla.
- **Mecánica**: cada nivel tiene un juego distinto. Fácil, separar los animales que nacen de un huevo de los que nacen de la madre. Medio, emparejar crías con adultos y ordenar un ciclo. Difícil, comparar tipos de desarrollo y separar en tres grupos según cómo nacen.
- **Niveles**:
  - **Fácil (1º-2º)**: seis animales de la reserva (pingüino, tucán y rana; camello, delfín y oso) en dos destinos.
  - **Medio (3º-4º), «¿En qué se convertirá cada cría?»**: se toca una cría y después su adulto, o se arrastra hasta él (renacuajo y rana, oruga y mariposa, pollito y gallina, cachorro y perro). Cada pareja acertada se coloca sola en «Al nacer ya se parece a sus padres» o «Al crecer cambia de forma», y así se descubre quién hace metamorfosis. Después se ordena el ciclo de la rana en cuatro pasos y se responde su pregunta.
  - **Difícil (5º-6º)**: primero, para la mariposa (huevo, larva, pupa, adulto), el saltamontes (huevos, ninfa sin alas, adulto) y la gallina (huevo, pollito, adulta), se miran sus fases dibujadas en una tira y se elige si es metamorfosis completa, incompleta o desarrollo directo; los ya resueltos quedan en «Lo que has comparado» para verlos juntos, con su curiosidad. Después se separan seis animales en ovíparos (pingüino y pulpo), vivíparos (delfín y camello) y ovovivíparos (tiburón blanco y víbora), cada grupo con una explicación corta («El huevo se abre dentro de la madre»). El delfín y el tiburón, que viven en el mar, nacen de forma distinta.
- **Si no acierta**: en Fácil y Difícil explica por qué ese animal no nace así y a la segunda da una pista. En las parejas, el adulto se marca y la frase da una pista sobre la cría («Esta cría tiene pico y plumas»). En los desarrollos, la frase explica el tipo elegido («Busca la pupa…»). En el ciclo, la frase habla del primer paso que no encaja, el hueco se marca en naranja y a la segunda se añade la pista del ciclo.

### Picos y patas
- **Prioridad**: Extra.
- **Estado**: cubierto por los niveles Medio y Difícil de «Picos, dientes y huellas» (`dieta`). Medio relaciona pico, dientes y patas con cómo consigue el alimento, con tres herramientas: «Pico o dientes», «Patas» y «Qué come»; Difícil, la huella y la pata con cómo se desplaza, con pregunta extra. Cromos: Picos, dientes y garras, y Huellas, pezuñas y garras.
- **Mecánica**: cada ave tiene un pico o unas patas, y hay que llevarla a la comida o al sitio que le encaja (pico fuerte para semillas, largo para el néctar, ganchudo para la carne; patas palmeadas para nadar).
- **Niveles**: Fácil, solo picos y 3 aves. Difícil, picos y patas, y por qué.
- **Por qué**: sale de una idea de taller del material del colegio, con dibujos y frases nuestras.

### Cuida la reserva
- **Prioridad**: Extra.
- **Estado**: implementado (`cuida-reserva`, tipo `rescate`) con los tres niveles, el cierre común (`FeedbackAcierto` y `FinJuego`), cromos por nivel (Menos plásticos, Separar residuos y Especies amenazadas) y textos en español e inglés. Modelo en `lib/modelo/rescate.dart`, reglas sin widgets en `lib/reglas/rescate.dart`, pantalla en `lib/ui/rescate.dart` y dibujos de la escena, los residuos y los contenedores en `lib/ui/dibujos_rescate.dart`. No cuenta para la medalla.
- **Mecánica**: Fácil, una escena del bosque y el río donde se toca la basura; los seres vivos y lo que es del bosque se quedan. Medio, llevar cada residuo a su contenedor, tocando o arrastrando. Difícil, «Guardas de la reserva»: en el mapa del hábitat de cada especie se tocan las amenazas reales (hay también cosas sanas que hay que conservar) y después se arrastra a cada amenaza la medida que la soluciona; una medida de la bandeja no sirve para ninguna. Cada amenaza resuelta hace crecer la población y, al resolverlas todas, se pasa sola a la siguiente especie.
- **Niveles**: Fácil (1º, «Todos somos animales»: más animales, menos plásticos). Medio (4º, «Rodeados de cambios»: separar residuos). Difícil (6º, «Seres vivos y ecosistemas»: factores que amenazan la biodiversidad) con el lince ibérico, el oso pardo, el águila imperial y la trucha.
- **Si no acierta**: Natu explica por qué ese ser vivo se queda, a qué contenedor va el residuo, por qué lo tocado no es un peligro o para qué sirve de verdad la medida elegida.

## El invernadero (plantas)

### Laboratorio de germinación
- **Prioridad**: Obligatorio.
- **Estado**: implementado (`germinacion`, tipo propio). El modelo está en `lib/modelo/germinacion.dart`, las reglas en `lib/reglas/germinacion.dart`, la pantalla en `lib/ui/germinacion.dart` y los dibujos en `lib/ui/dibujos_germinacion.dart`. Cromos por nivel, con sus ids de siempre: Semilla de judía (`semilla`), Lo que necesita una semilla (`huerto`) y Raíz abajo, tallo arriba (`fotosintesis`). Sustituye al antiguo motor de controles (agua, luz y suelo por días), que confundía a los niños y repetía lo que ya enseña «El laboratorio de la luz».
- **Qué aporta**: es el único juego sobre la semilla por dentro y sobre lo que necesita para germinar. La luz y el riego de una planta ya crecida van en «El laboratorio de la luz». El ciclo de vida completo va en «La película de la planta».
- **Fácil (1º-2º) «¿Qué hay dentro de una semilla?»**:
  1. Se lleva la judía seca a donde pasará la noche: vaso de agua, ventana al sol o nevera.
  2. Se pela frotando con el dedo.
  3. Se abre arrastrando una mitad.
  4. Se busca la plantita dormida (el embrión) entre las mitades y la piel.
  5. Dos preguntas para razonar: para qué sirven las mitades gordas (son su comida) y qué pasa si se siembra una mitad sin la plantita.
- **Medio (3º-4º) «El huerto detective»**:
  1. Las semillas del huerto de Natu no germinan. Cada maceta enseña las pistas de su problema: tierra reseca y agrietada con un sol fuerte, una semilla al aire con picotazos y un pájaro, escarcha y carámbanos, un charco con burbujas o, en una maceta que parece perfecta, nada a simple vista.
  2. Con la lupa se mira bajo la tierra: la semilla arrugada, el hoyo vacío, la semilla con hielo, la semilla podrida en el agua o la semilla demasiado honda, con un brote pálido que se quedó sin comida antes de llegar arriba.
  3. Se arrastra (o se toca) una herramienta: regar, abrir agujeros, abrigar, tapar con tierra, sembrar menos hondo o poner una lámpara. Pasan los días: si era la buena, el problema desaparece y sale la plantita; si no, no sale nada y Natu explica por qué no servía.
  4. La lámpara no arregla ninguna maceta: bajo tierra siempre está oscuro y las semillas germinan igual.
  5. Cierran dos preguntas para razonar: por qué germinan a oscuras bajo la tierra y cuándo germinan las semillas del desierto.
- **Difícil (5º-6º) «El germinador de cristal»**:
  1. Una judía con su raíz pegada al cristal de un germinador. Natu tumba el bote y el niño predice hacia dónde crecerá la raíz, arrastrando desde su punta o con una flecha. Si acierta, pasan los días y se ve cómo la raíz se curva hacia abajo y el tallo hacia arriba (gravitropismo). Si no, Natu lo dice sin enseñar lo que pasará.
  2. Lo mismo con el bote boca abajo, con la raíz apuntando al techo.
  3. Pregunta: si al sembrar hay que colocar las judías una a una.
  4. Experimento de los cotiledones: tres plantitas recién germinadas, con dos, uno o ningún cotiledón. El niño pone en cada una la marca de lo que cree que crecerá en diez días; si el orden es bueno, se ven crecer mientras los cotiledones se vacían.
  5. Cierran dos preguntas: por qué una pipa de calabaza se puede sembrar más honda que una semilla de zanahoria y de dónde saca el alimento la planta cuando se acaba el de la semilla (fotosíntesis).
- **Evaluación**: pelar, abrir, usar la lupa y mover las marcas de altura no se evalúan. Se evalúan el sitio del remojo, la parte tocada, la herramienta de cada maceta, cada predicción del germinador y cada respuesta.
- **Si no acierta**: Natu explica qué ha pasado: «Ha pasado la noche al sol y sigue igual de dura», «has cambiado más de una cosa: si no germina, ¿cuál tendría la culpa?» o «el brote se ha quedado sin comida». La pista llega al segundo fallo y no da la respuesta.

### Herbario desmontable
- **Prioridad**: MVP.
- **Estado**: implementado con los tres niveles, arrastre y alternativa mediante toques. Las partes colocadas permiten consultar función y curiosidad; en Difícil se desbloquean al acertar su función. El progreso se guarda por nivel y no cuenta para la medalla. Ver `docs/plan-herbario.md` para validación y pendientes.
- **Mecánica**: arrastrar las partes (raíz, tallo, hoja, flor, fruto) o sus rótulos sobre la silueta de una planta. Al acertar, se toca la parte y sale su ficha con una curiosidad: «La raíz toma el agua del suelo, como una pajita».
- **Niveles**: Fácil, tres partes con dibujo. Medio, las cinco partes. Difícil, rótulos sin dibujo y una pregunta de para qué sirve cada parte.
- **Si no acierta**: la parte explica dónde está. «Yo estoy bajo tierra, no en lo alto del tallo».

### Árbol, arbusto o hierba
- **Prioridad**: MVP.
- **Estado**: implementado (`plantas`) en El invernadero con el motor de «Cada uno a su hogar» (tipo `lugar`): arrastrar o tocar el grupo, explicación y pista a la segunda, y en Difícil la pregunta de si es cultivada o silvestre. La planta se ve a su tamaño real junto a un niño de 1,3 m y una regla, con la altura apuntada (`lib/ui/dibujos_porte.dart`; pantalla en `lib/ui/juego/inspector_porte.dart`). Las herramientas se usan si se quiere, nunca hacen falta para contestar, y no hay ninguna ficha que diga cómo es el tallo: se mira. Cromos por nivel: Encina, Romero y Trigo. No cuenta para la medalla.
- **Mecánica**: llegan plantas del entorno (encina, chopo, manzano, romero, tomillo, césped, amapola, trigo y girasol) y se colocan en su grupo.
- **Fácil (1º-2º) «¿Árbol o hierba?»**: 4 plantas. La lupa del tallo enseña la corteza de madera o el tallo verde con pelillos, y al soplar las hierbas se doblan mucho y los árboles apenas se mueven.
- **Medio (3º-4º) «Cuenta los tallos»**: llegan los arbustos (6 plantas). Además, «Mira la base»: un tronco solo, muchos tallos de madera desde el suelo o tallitos verdes. Hacen falta las dos cosas: el trigo y el césped también tienen muchos tallos, pero no son de madera.
- **Difícil (5º-6º) «Casos que engañan»**: el girasol, más alto que el niño, es una hierba (la altura no decide). «Corta el tallo» enseña los anillos de la madera (uno por año), la médula blanda de las hierbas y la caña hueca del trigo; «Pasa un año» deja en pie los árboles y arbustos y seca las hierbas anuales, que solo dejan semillas y plantitas nuevas. Después, cultivada o silvestre.
- **Si no acierta**: «El romero tiene muchos tallos leñosos desde abajo. Un árbol tiene un solo tronco».

### De semilla a semilla
- **Prioridad**: MVP.
- **Estado**: cubierto en parte por «Polen y semillas viajeras» (`polinizacion`, tipo `lugar`, en El invernadero). Fácil, partes de la flor (cáliz y corola, estambres, pistilo); Medio, cómo viajan las semillas (viento, agua, animales), con la bellota que entierran ardillas y arrendajos; Difícil, plantas con fruto, con piñas o con esporas, con pregunta extra, y dos casos que despistan: el trigo (flores sin pétalos que poliniza el viento, y cada grano es un fruto) y el enebro (sus «bayas» son conos carnosos). Cada herramienta del laboratorio abre un primer plano en una lupa (`lib/ui/lupa_plantas.dart`): la flor cortada con la parte señalada, la abeja que lleva el polen y la flor que se convierte en fruto; el ventilador, el río y un animal que pasa, con la misma escena para todas las semillas y sin marcas de acierto, para que se vea qué le pasa a cada una y quien juega deduzca cómo viaja; y el corte, la lupa de semillas o esporas y el hábitat de cada planta. Las respuestas están siempre en el mismo sitio; lo que cambia en cada partida es el orden de las piezas. Cromos: Las partes de la flor, Semillas viajeras y Con flores, con piñas o con esporas. Falta ordenar el ciclo completo de semilla a semilla.
- **Estado**: el ciclo ordenado está implementado como «La película de la planta» (`pelicula`, tipo `pelicula`) con los tres niveles, el cierre común (`FeedbackAcierto` y `FinJuego`), cromos por nivel (De semilla a planta; El ciclo de una planta; Plantas sin semillas, que conserva el id `de-semilla-a-semilla`) y textos en español e inglés. Modelo en `lib/modelo/pelicula.dart`, reglas sin widgets en `lib/reglas/pelicula.dart`, pantalla en `lib/ui/pelicula.dart`, fotogramas en `lib/ui/dibujos_pelicula.dart` y dibujos provisionales de las plantas sin semillas en `lib/ui/dibujos_vivero.dart`. No cuenta para la medalla.
- **Cómo se juega**: una tira de fotogramas vacía y una bandeja de cartas. Se llena la tira de izquierda a derecha: se toca la carta del fotograma que brilla o se arrastra hasta él. Cada carta tiene su sitio fijo en la bandeja mientras dura el rollo; una carta puesta deja su hueco vacío. El sitio de la carta buena cambia de un rollo a otro. Al llenar la tira se proyecta la película en la pantalla y, al acabar, se pasa solo al rollo siguiente. Tres rollos en Fácil y Medio.
- **Niveles (lo que hay en la app)**: Fácil (1º-2º), semilla, brote y planta con la judía, el girasol y la tomatera. Medio (3º-4º), semilla, germina, brote, flor y fruto con semillas. Difícil (5º-6º) «Plantas sin semillas»: la patata (tubérculo), la fresera (estolón), el tulipán (bulbo) y el geranio (esqueje). En la pantalla se ve la planta madre, con la tierra cortada para ver lo que hay debajo; se lleva a la maceta (o se toca) uno de sus tres trozos. Un trozo que no puede crecer se ve seco o podrido en el vaso y Natu explica por qué. El bueno se proyecta en un vaso transparente: el trozo, las raíces, el brote y la planta hija, y al final la madre y la hija juntas, «igual que su madre». Cierra una pregunta: por qué las hijas salen iguales que su madre. Antes, el Difícil era una rueda con el polen y las semillas viajeras, que ya enseña «Polen y semillas viajeras».
- **Si no acierta (lo que hay en la app)**: la carta explica cuándo pasa lo suyo («La flor sale cuando la planta ya es grande y fuerte.») y a la segunda se añade la pista del fotograma («Antes del fruto tiene que haber una flor.»).
- **Mecánica**: ordenar el ciclo de una planta (semilla, brote, planta, flor, fruto con semillas).
- **Niveles**: Fácil, 3 pasos. Medio, 5 pasos. Difícil, la reproducción sin semillas.
- **Si no acierta**: «Antes del fruto tiene que haber una flor».

### Mi huerto
- **Prioridad**: Extra.
- **Estado**: no está hecho tal cual. «Del huerto a la mesa» (`huerta`, tipo `lugar`, en El invernadero) trata el huerto desde otro lado: la planta entera, de la raíz a las semillas, y se toca la parte de verdad. Fácil, «La cosecha»: lo que se cosecha brilla en la planta y hay que ponerle nombre (raíz, tallo, hoja, flor o fruto), arrastrándolo o tocándolo; si se elige mal, se ilumina dónde está de verdad esa parte para comparar. Medio, «El puesto del mercado»: igual, y quien quiera puede abrir el alimento y mirarlo por dentro (semillas, ojos que brotan, capas…) como pista, sin que sea obligatorio para contestar; casi todos sorprenden (pimiento, fruto; patata, tallo; cebolla, hojas; alcachofa, flor; guisantes, semillas; boniato, raíz). Difícil, «De la planta al producto»: elegir de qué planta sale el producto, tocar la parte y responder cómo se fabrica o cómo se cuida el bosque. Cromos: La cosecha del huerto, Las partes que comemos y De la planta al producto.
- **Mecánica**: plantar semillas, regar y esperar varias rondas. Cada planta dice qué necesita. Al final se cosecha.
- **Niveles**: Fácil, una planta y riego. Medio, varias plantas con necesidades distintas. Difícil, elegir qué plantar según la estación.
- **Por qué**: une el huerto de 2º y 3º con la germinación y reutiliza su regla.

### Hoja a hoja
- **Prioridad**: Extra.
- **Estado**: cubierto en parte por «Los árboles y las estaciones» (`estaciones`, tipo `lugar`, en El invernadero) con la lupa grande del laboratorio (`lib/ui/lupa_estaciones.dart`): el árbol de cada especie en primavera, otoño e invierno; la hoja y el fruto, la hoja al sol del verano y la ramita en invierno; y el climograma, la corteza junto a la hoja y la estación más dura de su bosque. Los textos solo describen lo que se ve. Fácil, hoja caduca o perenne; Medio, forma y textura de la hoja; Difícil, a qué bosque pertenece cada árbol según el clima, con pregunta extra. Cromos: Hoja caduca y hoja perenne, Formas y bordes de las hojas y Los bosques y las estaciones.
- **Mecánica**: Fácil, memoria de parejas de hojas. Difícil, unir cada hoja con su árbol.

### El laboratorio de la luz
- **Prioridad**: Extra.
- **Estado**: implementado (`oscuras`, tipo `oscuras`; antes «La planta a oscuras», se conservan el id, el progreso y los cromos Las plantas necesitan luz, Crece hacia la luz y La hoja fabrica el alimento). Modelo en `lib/modelo/oscuras.dart` (incluido el camino del tallo en la caja), reglas sin widgets en `lib/reglas/oscuras.dart`, pantalla en `lib/ui/oscuras.dart`, partes animadas (regadera y elodea) en `lib/ui/laboratorio_vivo.dart` y dibujos en `lib/ui/dibujos_oscuras.dart`. No cuenta para la medalla.
- **Por qué cambió**: elegir dónde va la maceta y mirar el resultado era básico. Ahora cada nivel es un experimento de verdad: montarlo bien, observar y explicar.
- **Método científico**: cada nivel sigue montar → observar → explicar y aplicarlo a casos nuevos. Todo lo que se arrastra se puede hacer también tocando (primero la pieza y luego el sitio).
- **Fácil (1º-2º)**: se monta un experimento justo: se arrastran las dos macetas iguales a los huecos punteados de la ventana y del armario y se riegan las dos. La regadera está en una balda: se coge con el dedo y, al llevarla sobre una maceta, se inclina y suelta gotas que caen por su peso; la tierra se oscurece a medida que se moja y el agua que cae fuera salpica en el alféizar o en el suelo (sin animaciones, la maceta se moja de golpe; tocando la regadera y luego la maceta también se riega); si las dos van al mismo sitio, o una se queda sin agua, Natu explica por qué así no se puede comparar. Se arrastran los días y se observa cómo crecen; al acabar, Natu invita a fijarse en la altura, el tallo y el color (observar no se evalúa). Las preguntas no se responden mirando, sino razonando: qué judía elegiría un jardinero (la del armario es más alta, pero no está mejor), por qué se ha estirado, qué le pasaría tras un mes a oscuras aunque se riegue (sin luz no fabrica su alimento) y qué pasa si vuelve a la luz (se ve cómo se pone verde).
- **Medio (3º-4º)**: la caja laberinto. En tres cajas hay que decidir por qué huecos subirá el tallo: se dibuja el camino con el dedo desde la maceta (si atraviesa el cartón, Natu lo avisa) o se tocan los huecos; pasan los días y se ve crecer. En una caja la respuesta no es el hueco del lado del agujero, sino el camino más corto hacia la luz. Después, qué pasa al girar una maceta que se había inclinado hacia la ventana (las opciones son dibujos de la planta), qué pasa con la caja cerrada y por qué el tallo se dobla.
- **Difícil (5º-6º)**: la elodea. El niño arrastra la lámpara (o elige su distancia, de 10 a 50 cm) y ve subir las burbujas de la planta: cuanto más cerca, más deprisa salen; no hay que contarlas. Tras probar tres distancias explica por qué cambian (cambia la luz que le llega; ni el agua se enfría ni la planta se cansa: se puede volver a acercar la lámpara para comprobarlo). Después lo aplica a casos nuevos: por qué casi no crecen plantas en el fondo de un lago (en el dibujo el agua es igual de clara en todas partes; hay que pensar que el agua frena la luz), qué pasa con la lámpara apagada (la escena se apaga después de responder) y qué gas son las burbujas. Para terminar, la fábrica de la hoja: se arrastra cada cosa (luz, agua, dióxido de carbono, azúcar, oxígeno y tierra, que sobra) a por dónde entra o sale de la hoja, y la hoja se ilumina al completarla.
- **Caja**: el tallo sube o va de lado, nunca baja, y solo cruza un tabique por sus huecos. Se calcula el camino más corto hasta el agujero; el catálogo se comprueba al cargar para que solo haya un camino y cruce todos los tabiques.
- **Si no acierta**: Natu cuenta qué ha pasado (las dos tienen luz y no hay con qué comparar, falta regar una, la más alta no es la más fuerte, el tallo ha ido por otros huecos, por dónde entra cada cosa en la hoja) sin decir la respuesta, y a la segunda añade la pista. En la caja, el tallo crece igual por su camino real para que se vea.

### El viaje de la savia
- **Prioridad**: MVP.
- **Estado**: implementado (`savia`, tipo `savia`; antes una clasificación del motor `clasificar` con un dibujo de la planta, se conservan el id y el progreso; cromos: La savia en Fácil, Las hojas transpiran en Medio, y La savia elaborada y La planta también respira (`fotosintesis-hoja`, antes «La hoja fabrica alimento», que repetía el de «El laboratorio de la luz») en Difícil). Modelo en `lib/modelo/savia.dart`, reglas sin widgets en `lib/reglas/savia.dart`, pantalla en `lib/ui/savia.dart` y dibujos provisionales en `lib/ui/dibujos_savia.dart`. No cuenta para la medalla.
- **Por qué cambió**: clasificar frases sobre la savia no enseñaba cómo viaja. Ahora cada nivel son experimentos que se hacen en clase (regar, el clavel teñido, el apio cortado, la bolsa en la planta, el anillado) y se predice o se razona lo que pasa. No repite la fábrica de la hoja ni la elodea de «El laboratorio de la luz»: aquí el tema es el transporte del agua y del alimento y los gases que pasan por los estomas.
- **Fácil (1º-2º) «La planta tiene sed»**: una planta mustia; se arrastra la regadera (o se toca) a las hojas, el tallo o la tierra. Al regar la tierra se ve el agua entrar por la raíz, subir por el tallo y la planta se levanta. Después se sigue al agua tocando, en orden, raíz, tallo y hojas (en el dibujo o en sus rótulos). Se elige el colorante de un vaso (elegirlo no se evalúa) y se predice cómo estará el clavel blanco mañana, con tres dibujos. Cierran dos preguntas: qué pasa si solo se mojan las hojas y para qué tiene que llegar el agua a las hojas.
- **Medio (3º-4º) «Detectives del agua»**: se corta el apio deslizando el dedo (o con el botón) y una lupa enseña los puntitos de color; entonces aparecen las respuestas (cortar no se evalúa). Se predice el clavel con el tallo partido en dos vasos. Tres plantas con una bolsa (al sol, a la sombra y sin hojas): se elige cuál se empañará más y se ve empañarse cada una a su ritmo. Cierran tres preguntas: por dónde sale el agua (estomas), qué le pasa al agua de abajo cuando las hojas la sueltan (sube, como por una pajita) y qué hace la planta con mucho calor (cerrar los estomas).
- **Difícil (5º-6º) «Dos savias, dos caminos»**: el tallo se ve por dentro con sus dos tubos. Se arrastra la gota de agua o el grano de azúcar (o se toca el vaso) al vaso por el que viaja: agua de la raíz a las hojas por el xilema; azúcar de las hojas al fruto y a la raíz por el floema, y se ve el viaje. Se nombra la savia elaborada, se predice qué le pasa a una rama anillada (se abulta encima del corte) y, en la hoja de día y de noche, se tocan los dos gases que pasan por los estomas (de día entra CO₂ y sale O₂; de noche, al revés). Cierra la pregunta de dormir con una planta en la habitación.
- **Evaluación**: se evalúa cada elección. Al acertar, primero se ve lo que pasa (el riego, el clavel, la bolsa, el viaje por los vasos, la rama) y después llega el check; al fallar, Natu lo dice sin enseñar lo que pasaría y a la segunda añade la pista. En los pasos de varias partes (el camino del agua y los gases), cada toque bueno se queda marcado y Natu dice que falta algo; un toque fuera de orden o un gas equivocado no cuenta. El catálogo se comprueba al cargar (el camino es raíz, tallo y hojas; el agua va por el xilema y el azúcar por el floema; los gases de día y de noche).

## Seres vivos y ecosistemas

«Monta el ecosistema» y «¿Vivo o no vivo?» se integran en La reserva. La ubicación de futuros juegos de este bloque se decidirá por actividad (ver `docs/decisiones.md`).

### ¿Vivo o no vivo?
- **Prioridad**: MVP.
- **Estado**: implementado (`vivo`, tipo `vivo`) en La reserva como un detective de la vida. Modelo en `lib/modelo/vivo.dart`, reglas sin widgets en `lib/reglas/vivo.dart`, pantalla en `lib/ui/vivo.dart`, ilustraciones en `lib/ui/dibujos_vivo.dart` y, con código, el parque, el microscopio y los emblemas de los reinos en `lib/ui/escenas_vivo.dart`. Cromos por nivel: Los seres vivos, Las funciones vitales y Los reinos de la vida. No cuenta para la medalla.
- **Fácil (1º-2º), «El parque a lo largo del tiempo»**: un parque dibujado en el que cada cosa está en su sitio (el robot en un banco, la semilla en un arriate, la mariquita en una flor, el charco en el camino, la seta al pie del árbol) y una barra «Pasa el tiempo» (hoy, 1 semana, 1 mes) que se mueve libremente. Lo vivo cambia como un ser vivo: el árbol crece y se llena de flores, la gata tiene gatitos, de la semilla sale una plantita, salen más setas y la mariquita pone huevos. Lo que no está vivo sigue igual o cambia por otra causa: el charco se evapora (echa vapor y se encoge) y la nube se va con el viento. Se tocan los seres vivos en el orden que se quiera; tocar algo que no está vivo explica por qué.
- **Medio (3º-4º), «Cosas que despistan»**: ocho cosas, una cada vez y en un orden distinto en cada partida, elegidas para hacer dudar: cuatro vivas que no lo parecen (semilla, coral, levadura del pan, seta) y cuatro que parecen vivas y no lo están (fuego, robot de juguete, cristal de sal, nube). Se arrastra la tarjeta a «Está vivo» o «No está vivo», o se toca la respuesta; las dos respuestas cambian de lado, la mitad de los casos a cada lado. Natu explica cada caso: crecer o moverse no basta; un ser vivo se alimenta, se relaciona, se reproduce y está hecho de células.
- **Difícil (5º-6º)**: ocho muestras (helecho, champiñón, levadura, microbios del yogur, paramecio, alga verde del charco, mariquita, cristal de sal) y seis opciones: los cinco reinos (animales, plantas, hongos, protoctistas, bacterias) y «No es un ser vivo». El microscopio sale borroso y hay que enfocarlo con su mando; nítido, enseña cuántas células hay, y a ×100 también el núcleo y los cloroplastos. Cada muestra tiene su propia vista: tejido de ladrillos con cloroplastos (helecho), hilos con tabiques (champiñón), óvalos con yema (levadura), bastoncitos sin núcleo (bacterias), una zapatilla con cilios (paramecio), un óvalo con dos flagelos y un cloroplasto en copa (alga), células redondeadas sin pared (mariquita) y cubos sin nada dentro (sal). Debajo, la «Clave del detective» hace siempre las mismas cinco preguntas (¿se ven células?, ¿tienen núcleo?, ¿absorbe su alimento?, ¿es una sola célula?, ¿tiene cloroplastos?) y se rellena sola al observar; cada salida lleva al emblema de su reino, el mismo que el de su botón. El emblema dibuja el rasgo del reino, no un ejemplo. Se puede elegir el reino en cualquier momento. Una prueba comprueba que cada muestra sigue la clave: sin células, no vivo; sin núcleo, bacteria; absorbe su alimento, hongo; una célula, protoctista; con cloroplastos, planta; si no, animal.
- **Si no acierta**: Natu explica con las pruebas por qué está o no está vivo, o qué observación decide el reino («Es una sola célula, pero absorbe el azúcar como los hongos: la levadura es un hongo»).

### ¿Cómo respira?
- **Estado**: implementado en La reserva (`respiracion`, tipo `respiracion`). Modelo en `lib/modelo/respiracion.dart`, reglas sin widgets en `lib/reglas/respiracion.dart`, pantalla en `lib/ui/respiracion.dart` y dibujos en `lib/ui/dibujos_respiracion.dart` y, con código, la lupa, las cajas, la ballena y la tortuga en `lib/ui/lupa_respiracion.dart`. Cromos por nivel: Las branquias, Respirar por la piel y La rana: pulmones y piel.
- **Mecánica**: sale un animal cada vez (ocho por nivel), en un orden distinto en cada partida para que las respuestas no sigan un patrón. Se arrastra a su forma de respirar o se toca la caja. Al lado del animal está siempre la lupa, sin tener que abrirla, con lo que se observa contado debajo: enseña en el propio animal por dónde le entra el aire o el agua, con flechas (el chorro del delfín, el agua que entra por la boca del pez y sale por debajo de la tapa roja, el sifón del pulpo, los penachos del renacuajo, los agujeritos del saltamontes, la piel mojada de la lombriz, la nariz y la garganta de la rana, la medusa finísima y el agujero junto a la concha del caracol) sin nombrar la caja. Las cajas dibujan el órgano solo y van guardando los animales colocados.
- **Fácil (1º-2º)**: «Pulmones (aire)» o «Branquias (agua)», con animales del agua que despistan: delfín, ballena, pingüino y tortuga marina respiran aire; sardina, trucha, caballito de mar y pulpo, con branquias. El caballito y el pulpo están para que «pez» no sea la única pista: el pulpo no es un pez y también tiene branquias.
- **Medio (3º-4º)**: pulmones, branquias, tráqueas o piel húmeda. Lombriz (piel), saltamontes, abeja y mariposa (tráqueas), cangrejo y renacuajo (branquias), murciélago y caracol de huerta (pulmones: el caracol de tierra respira con un pulmón).
- **Difícil (5º-6º)**: seis cajas: pulmones, branquias, tráqueas, solo la piel, piel y pulmones, y todo el cuerpo. Rana y tritón (piel y pulmones), lombriz (solo la piel: el oxígeno pasa a la sangre), medusa y coral (todo el cuerpo: sin sangre, el oxígeno llega directo a las células), saltamontes, tortuga marina y atún.
- **Ciencia corregida**: los insectos respiran con tráqueas, no por la piel, y la piel de la lombriz se distingue del cuerpo fino de la medusa.
- **Si no acierta**: Natu da una pista que manda mirar con la lupa, sin decir la caja. Sin vidas ni tiempo límite.

### Monta el ecosistema
- **Prioridad**: MVP.
- **Estado**: implementado en La reserva (`ecosistemas`, tipo `ecosistema`). Modelo en `lib/modelo/ecosistema.dart`, reglas y simulación sin widgets en `lib/reglas/ecosistema.dart` y pantalla en `lib/ui/ecosistema.dart`. La primera versión está descrita en `docs/plan-ecosistemas.md`.
- **Fácil, «¿Qué necesita cada uno?»**: llegan la hierba (pálida), el conejo (flaco y con sed) y el zorro (con hambre y sin refugio). El niño les da lo que necesitan de una bandeja de recursos (sol, lluvia, charca, hierba, conejo, madriguera, una piedra y una bolsa de patatas fritas), tocando o arrastrando al claro. Cada ser vivo dice cuántas cosas le faltan («Me faltan dos cosas») sin decir cuáles. El claro cambia con lo que recibe: sale el sol, llueve, aparece la charca, la hierba se pone verde, crece y florece, y los animales van a usar lo que reciben (el conejo salta a la hierba o a la charca, el zorro a su madriguera). Debajo, el cuaderno «Lo que necesitan los seres vivos» se rellena por tipos: luz, agua, alimento y refugio.
- **Medio, «La red del claro»**: ocho seres vivos, cada uno en su hábitat dentro de una escena del claro: el zorro en lo alto de una ladera que baja hasta la pradera, con su madriguera excavada en ella, el búho en una rama de la encina (con sus bellotas en la copa), el conejo junto a su madriguera, el ratón entre las raíces, la hierba alta en la pradera, la hojarasca sobre el suelo y las setas junto a un tocón, con el suelo cortado para ver la tierra, una lombriz y los hilos blancos del micelio que salen de las setas y se meten entre las hojas caídas (así se ve que el hongo vive bajo tierra y descompone la hojarasca). Se arrastra del alimento a quien se lo come (una flecha elástica sigue al dedo), o se tocan los dos, y la flecha queda dibujada con un pulso de energía. Hay siete flechas necesarias; otras relaciones ciertas (el ratón también come semillas de hierba, los hongos descomponen los restos de cualquier ser vivo) se aceptan sin ser obligatorias y se cuentan aparte («+1 extra»), para que ninguna flecha acertada parezca perdida. Al acertar, cada ser vivo descubre su lugar en la cadena con un color: productor, consumidor primario, consumidor secundario o descomponedor. Se usa el lugar en la cadena y no la dieta porque el zorro o el ratón no son solo carnívoros ni solo herbívoros. Los descomponedores son los hongos (la lombriz es un detritívoro, por eso no aparece como descomponedor). Debajo aparecen las cadenas formadas («Hierba → Conejo → Zorro»). Una prueba comprueba que cada flecha necesaria sube un eslabón.
- **Difícil, «El equilibrio»**: cinco sucesos, cada uno con un dibujo hecho con los animales del claro y una señal (el conejo con un termómetro, dos zorros con un más, el zorro que se va, el visón con una alerta; la sequía con un sol abrasador y una planta mustia): sequía de un año, enfermedad de los conejos, llegan más zorros, desaparecen los zorros y llega una especie invasora). En el último, unos visones americanos escapados de una granja llegan al claro: cazan conejos y aquí nadie los caza. Llegan por un río y aparecen en la escena y en la gráfica; se predice que bajan los conejos, que bajan los zorros aunque nadie los caza (les quitan la comida) y que sube la hierba. El visón se compara con los que llegaron, porque antes no había. Una escena del claro muestra el suceso (con sequía, el cielo anaranjado, la tierra agrietada y la hierba seca; con más zorros, más zorros junto a la madriguera) y debajo una ficha por especie marca por dónde entra el suceso, de cuál se pregunta y qué se ha predicho. La predicción se hace con dibujos: la especie de la que se pregunta y tres respuestas que se ven (tres animales y una flecha hacia arriba, dos y una raya, uno y una flecha hacia abajo); la fallida se tacha en rojo. Después se ve la simulación: la hierba se espesa o se seca y los conejos, zorros y visones aparecen o desaparecen estación a estación, mientras una gráfica dibuja los dos años con la línea «Como antes» de referencia. Cada especie tiene un color bien distinto (hierba verde, conejo azul, zorro naranja, visón morado) y su línea termina en el dibujo del animal; la escala crece si una especie pasa del doble, y la sequía se marca con una franja. La sequía dura un año: en la escena se ve la tierra seca las cuatro primeras estaciones y la lluvia al volver; en la gráfica, la hierba se recupera enseguida y los conejos tardan más. Un deslizador de tiempo deja avanzar o retroceder a mano («Año 1 · Primavera»…) y las fichas dicen cuánto hay respecto a antes. Las respuestas salen de un modelo sencillo de presas y cazadores (`SimulacionClaro`), y la pantalla avisa de que es un modelo simplificado y una prueba comprueba que el catálogo dice lo mismo que el modelo.
- **Si no acierta**: lo que no le sirve explica por qué (o da la pista del ser vivo); una flecha al revés recuerda que van del alimento a quien se lo come, y una equivocada dice qué come ese animal. En el segundo intento, la pista. Sin vidas ni tiempo límite.
- **Progreso**: una estrella y un cromo por nivel: Lo que necesitan los seres vivos (Fácil), Un bosque conectado (Medio) y El equilibrio del claro (Difícil, id `especie-invasora`). Superar un nivel da también los cromos de los anteriores. La medalla conserva sus requisitos.
- **Presentación**: ilustraciones vectoriales propias, controles compartidos, animaciones breves y alternativa con movimiento reducido. Español e inglés, sin conexión.

### Cadena de comida
- **Prioridad**: Extra.
- **Mecánica**: unir con flechas quién se come a quién.
- **Niveles**: Medio, cadenas de tres. Difícil, una red pequeña con varias flechas.

### Detective de biodiversidad
- **Prioridad**: Extra.
- **Mecánica**: una escena del entorno con seres vivos escondidos. Se buscan con una lupa y se apuntan en un cuaderno.
- **Niveles**: Fácil, pocos y grandes. Difícil, pequeños y camuflados (insectos, líquenes).
- **Por qué**: buscar engancha a los pequeños, y desbloquea cartas de la enciclopedia.

### ¿Qué pasa si...?
- **Prioridad**: Extra.
- **Mecánica**: tarjetas con una acción de las personas (talar, plantar, ensuciar el río, poner un nido) que hay que separar en si ayuda o daña.
- **Niveles**: en Difícil, además, elegir la consecuencia entre varias.

## Dentro de mí (cuerpo humano)

### Cada pieza en su sitio
- **Prioridad**: Obligatorio.
- **Mecánica**: arrastrar órganos a su sitio en una silueta.
- **Niveles**: Fácil, partes grandes del cuerpo y órganos de los sentidos (ojo, oído, nariz, lengua, piel). Medio, corazón, pulmones, estómago e intestinos. Difícil, cerebro, hígado y riñones, y a qué aparato pertenece cada uno.
- **Si no acierta**: habla el órgano. «Si me quedo en la barriga, ¿quién empuja la sangre desde el pecho?».

### Así empieza una vida
- **Prioridad**: Obligatorio.
- **Mecánica**: ordenar cuatro pasos, con la ficha de que el cuerpo de cada persona es suyo.
- **Cromos**: Así empieza una vida (Fácil), Etapas de la vida (Medio) y De una célula a billones (Difícil, id `celula`: el cigoto que se divide; las partes de la célula son de «Explora el cuerpo»).
- **Niveles**: va etiquetado como Difícil, pero se abre desde cualquier nivel y su contenido no cambia. Los límites están en `docs/contexto.md`.

### El viaje de la comida
- **Prioridad**: MVP.
- **Estado**: implementado (`digestion`, tipo `viaje`) con los tres niveles, cromos por nivel (Dientes, Aparato digestivo y Nutrientes) y textos en español e inglés. Modelo en `lib/modelo/digestion.dart`, reglas sin widgets en `lib/reglas/digestion.dart`, pantalla en `lib/ui/digestion.dart` y dibujo propio del cuerpo en `lib/ui/dibujos_digestion.dart`. No cuenta para la medalla.
- **Mecánica**: llevar un bocado por el aparato digestivo, en orden (boca, esófago, estómago, intestino). Se toca la parada en el dibujo o en su botón, o se arrastra la manzana. Las partes ya recorridas se iluminan y el bocado cambia: entero, masticado, papilla y nutrientes.
- **Niveles**: Fácil, solo boca y barriga, con el pulmón como despiste y tres mordiscos para masticar antes de tragar. Medio, los cuatro pasos con pulmones y corazón como despistes, masticar y una pregunta final de para qué sirve el viaje. Difícil, cinco partes (intestino delgado y grueso por separado) y una pregunta de qué pasa en cada parada (bolo, movimientos del esófago, quimo, absorción y heces) antes de seguir.
- **Si no acierta**: el bocado se atasca y dice «Todavía no me han masticado». Si se salta una parada explica cuál falta, si va a un despiste dice para qué sirve ese órgano, y a la segunda añade la pista de la parada.

### Los cinco sentidos
- **Prioridad**: MVP.
- **Estado**: implementado como laboratorio (`sentidos`, tipo `sentidos`; antes una clasificación del motor `lugar`, se conservan el id, el progreso y los cromos Los cinco sentidos, Los sentidos nos avisan y Acto reflejo). Modelo en `lib/modelo/sentidos.dart`, reglas sin widgets en `lib/reglas/sentidos.dart` (con la caída de la regla y los umbrales del compás), pantalla en `lib/ui/sentidos.dart` y dibujos provisionales en `lib/ui/dibujos_laboratorio_sentidos.dart`; las cosas que se notan y las tarjetas de los órganos usan las ilustraciones de `assets/ilustraciones/sentidos/`. No cuenta para la medalla.
- **Por qué cambió**: unir cada órgano con su sentido se respondía solo con el nombre. Ahora son pruebas que se pueden repetir en clase, y la mayoría se hacen de verdad con el móvil o la tableta.
- **Fácil (1º-2º) «Detective con antifaz»**: llevas un antifaz (se ve en el dibujo de tu cabeza). Llega un tambor, unas flores, un peluche o una fresa y hay que decir qué sentido lo nota: se arrastra a su parte del cuerpo en el propio dibujo (ojos, orejas, nariz, boca o mano) o se toca una de las tarjetas de los cinco sentidos (vista, oído, olfato, gusto y tacto, cada una con el dibujo de su órgano). Al acertar, la cosa vuela hasta esa parte, que se ilumina, y Natu dice el nombre del sentido. Los ojos no sirven mientras llevas el antifaz y Natu dice por qué; al quitártelo, el arcoíris se ve. Cierra una pregunta: cómo has descubierto todo sin ver.
- **Medio (3º-4º) «Los sentidos nos avisan»**: tres peligros (comida quemándose en la cocina, el asa de una cazuela, el semáforo) con la misma cabeza. Después, la prueba de la nariz tapada: con el antifaz, se muerden dos trozos iguales (manzana y patata cruda) sin pinza y con pinza en la nariz; con la pinza no se distinguen. Y la del compás: con las puntas fijas a 1 cm, se lleva el compás (o se toca el sitio) sobre un niño visto de espaldas con el brazo estirado: la espalda, el brazo, la palma o la yema del dedo. Sobre cada sitio probado sale un bocadillo con uno o dos puntos rojos, y debajo la lista «Lo que notas». Hacer las pruebas no se evalúa; las respuestas aparecen al haber comparado (con y sin pinza; un sitio donde se notan dos puntas y otro donde solo una). Cierra una pregunta: por qué sería peligroso no notar el dolor.
- **Difícil (5º-6º) «Rápido como un reflejo»**: la prueba de la regla de verdad: otra mano sujeta la regla por arriba y tus dedos esperan abiertos abajo, junto al cero; con «Preparado», la suelta tras una espera al azar (de 1 a 3 s) y la regla baja entre tus dedos y se atrapa al apoyar el dedo en la pantalla (sin esperar a levantarlo). Cae como una regla real y se ve en qué centímetro la atrapas y tu tiempo de reacción en milisegundos; adelantarse no cuenta y se puede repetir. Después se sigue el aviso tocando en orden ojo, cerebro, médula espinal y músculos, y el del reflejo al tocar una cazuela que quema: piel, médula y músculos, sin pasar por el cerebro. Para terminar, la prueba del punto ciego en la pantalla (una cruz y un punto) y por qué desaparece el punto.
- **Evaluación**: se evalúa cada elección. En los órganos y el camino del aviso, al acertar primero se ve lo que pasa (la cosa llega a su parte; el aviso recorre los nervios) y después llega el check. En el camino, cada toque bueno queda numerado; un toque fuera de orden no cuenta y Natu explica por qué el aviso no pasa por ahí. El catálogo se comprueba al cargar: con el antifaz no se puede responder con los ojos, el aviso va de lo que nota al músculo pasando por la médula, y solo el reflejo se salta el cerebro.

### Un día con Natu
- **Prioridad**: MVP.
- **Estado**: implementado en Dentro de mí (`habitos`, tipo `dia`; antes «¿Me cuida o no?», se conserva el id para no perder el progreso; cromos: Higiene, Descanso y movimiento y Una semana con energía, que conserva el id `cuidar-sentidos`). Modelo en `lib/modelo/dia_natu.dart`, reglas sin widgets en `lib/reglas/dia_natu.dart` (incluida la simulación de la semana), pantalla en `lib/ui/dia_natu.dart` y dibujos provisionales en `lib/ui/dibujos_dia_natu.dart`. Las opciones reutilizan los dibujos de hábitos. No cuenta para la medalla.
- **Por qué cambió**: separar costumbres en «Me cuida» o «No me cuida» era una clasificación simple. Ahora se ve la consecuencia: lo que hace Natu en cada momento mueve sus medidores (energía, ánimo, descanso, higiene y cuerpo). Las comidas solo aparecen por el momento del día (desayunar o no, cenar ligero): qué alimentos son mejores es de «Un plato que cuida», y los microbios, de «Las defensas del cuerpo».
- **Niveles**: Fácil (1º-2º), una línea del día de 7:30 a 20:30 con seis momentos y tres opciones creíbles en cada uno. Si no elige la mejor, los medidores enseñan qué pasaría y se vuelve a elegir. Por la noche, un repaso: qué de lo que ha hecho le dio más energía. Medio (3º-4º), repartir 3 horas de tarde en bloques (deberes, parque, merienda, pantallas, leer, ducha) y vivirla; después, la cena, el rato antes de dormir y la hora de acostarse en un reloj para dormir entre 9 y 12 horas. Difícil (5º-6º), tres gráficas de la semana con un día malo y un diario en el que buscar la causa (una serie hasta la una, salir sin desayunar y correr sin calentar, una tarde entera de consola); al final, ajustar la hora de acostarse, el movimiento y las pantallas para que la energía no baje de la línea ningún día.
- **Semana**: el sueño que falta se acumula de un día para otro, moverse entre 60 y 120 minutos da energía y cada hora de pantalla por encima de una la quita. Es determinista y las pruebas comprueban que arreglar solo una o dos cosas no basta.
- **Si no acierta**: Natu cuenta qué le pasa con esa elección (le ruge la tripa, bosteza en clase, le escuecen los ojos) sin decir qué hay que hacer, y a la segunda cambia de gesto.

### Las defensas del cuerpo
- **Prioridad**: MVP.
- **Estado**: implementado en Dentro de mí (`cuidados`, tipo `cuidados`; antes «¿Qué parte cuido?», se conserva el id para no perder el progreso). Modelo en `lib/modelo/cuidados.dart`, reglas sin widgets en `lib/reglas/cuidados.dart` (incluida la simulación del contagio), pantalla en `lib/ui/cuidados.dart` y dibujos provisionales en `lib/ui/dibujos_defensas.dart`. Cromos por nivel, que conservan los ids de los del juego anterior: Los microbios (`fruta-verdura`), Proteger, avisar y socorrer (`respirar-hondo`) y Las vacunas (`moverse-cada-dia`). Tienen un dibujo provisional hasta que lleguen sus ilustraciones (ver `docs/ilustraciones-pendientes.md`). No cuenta para la medalla.
- **Por qué cambió**: relacionar hábitos con partes del cuerpo se parecía demasiado a «¿Me cuida o no?» y forzaba relaciones sin sentido (lavarse las manos no cuida «las extremidades»). Ahora trata un tema que ningún otro juego toca: los microbios y cómo se defiende el cuerpo.
- **Mecánica**: cada nivel es una serie de retos distintos, y cada uno avanza solo al completarlo.
- **Niveles**: Fácil (1º-2º), buscar con una lupa dónde hay microbios tras el recreo (manos, pomo, pañuelo usado, balón; la manzana lavada y la toalla limpia no), lavarse las manos eligiendo solo agua o agua y jabón y frotando (con agua sola quedan microbios), y dos decisiones con su consecuencia dibujada: dónde estornudar y qué hacer con el pañuelo. Medio (3º-4º), una herida en la rodilla: qué hacer primero, cerrar el corte por dentro con plaquetas (el glóbulo rojo y el blanco no lo cierran), tocar los microbios para que un glóbulo blanco se los coma sin tocar las células del cuerpo, y qué hacer con la costra; y una emergencia en el parque (un niño se cae del tobogán y no contesta): tocar en orden proteger, avisar y socorrer (tocar uno antes de tiempo explica por qué va después), marcar el 112 en un teclado de teléfono (marcar y borrar no se evalúa; llamar sí, y a la segunda Natu dice el número) y, durante la llamada, qué contar (dónde estáis y qué ha pasado; decir solo que es urgente o el nombre no les ayuda a llegar). Difícil (5º-6º), una gripe en una clase de 24 mesas: predecir cuántos enferman sin hacer nada y verlo, elegir 3 medidas para que enfermen 5 o menos (tomar antibióticos e ir abrigado no sirven), poner 5 vacunas para que no enferme nadie más (hay que rodear la mesa por donde llega el virus) y qué hace una vacuna.
- **Contagio**: cada alumno acumula lo que le llega de las mesas pegadas (menos en diagonal) y enferma al pasar su umbral, que está en el catálogo. Cada medida real multiplica la fuerza por 0,65 y quedarse en casa acorta los días que contagia un enfermo. Es determinista y las pruebas comprueban que dos medidas reales no bastan y tres sí.
- **Si no acierta**: Natu cuenta qué pasa con esa elección (adónde van las gotitas, qué hace esa pieza de la sangre, por qué esa medida no sirve) sin decir la respuesta, y a la segunda cambia de gesto.

### Un plato que cuida
- **Prioridad**: MVP.
- **Mecánica**: montar un plato o una merienda arrastrando alimentos. El plato reacciona según lo equilibrado que esté.
- **Niveles**: Fácil, elegir entre dos meriendas. Medio, llenar el plato por partes (verdura, proteína, cereal). Difícil, leer una etiqueta inventada y comparar dos productos.
- **Si no acierta**: «Este plato da mucha energía, pero no tiene verdura. ¿Qué le falta?».
- **Estado**: implementado (`plato`, tipo `lugar`) en Dentro de mí, con el motor de «Cada uno a su hogar». Fácil separa seis alimentos de merienda en «Para cada día» o «De vez en cuando» y los va poniendo en «Mi merienda»; Medio llena «Mi plato» por partes (la mitad verduras y frutas, un cuarto proteínas, un cuarto cereales); Difícil lee cinco etiquetas inventadas (más de 15 g de azúcar, 1,5 g de sal o 20 g de grasa en 100 g) y compara cada producto con otro. Dibujos y bandeja en `lib/ui/dibujos_plato.dart`. Cromos por nivel: Una merienda que cuida, El plato equilibrado y Leer una etiqueta. No cuenta para la medalla.

### Un día sano
- **Estado**: incluido en «Un día con Natu».

### Arma el esqueleto
- **Prioridad**: Extra.
- **Mecánica**: puzzle de huesos sobre una silueta. Después, tocar un músculo y ver qué mueve.
- **Niveles**: Fácil, cráneo, costillas, brazos y piernas. Difícil, nombres de huesos grandes y qué articulación se dobla.

### ¿Cómo me siento?
- **Prioridad**: Extra.
- **Estado**: implementado (`emociones`, tipo `lugar`) con los tres niveles, el cierre común de `JuegoPage`, cromos por nivel (Las emociones, Ponerle nombre a lo que siento y Empatía) y textos en español e inglés. Caras y situaciones en `lib/ui/dibujos_emociones.dart`. Las caras van siempre en el mismo orden. No cuenta para la medalla.
- **Mecánica**: sale una situación con un dibujo y se toca la cara de la emoción que encaja.
- **Niveles**: Fácil, alegría, tristeza, enfado y miedo (1º, «Cuido mi cuerpo»). Medio, también vergüenza y nervios (4º, «El bienestar»). Difícil, cómo se siente un compañero y, después, qué le ayudaría (6º, «Nos relacionamos»).
- **Si no acierta**: Natu explica cuándo aparece la emoción elegida y, a la segunda, añade la pista. Las situaciones se han elegido para que solo tengan una respuesta clara.

### El viaje de la sangre
- **Estado**: implementado en Dentro de mí (`organos`, tipo `circulacion`). El cuerpo que se explora no es Natu, que solo hace de narrador como en el resto de juegos: los textos hablan en segunda persona (tu corazón, cuando corres) y el dibujo es un niño cualquiera. Sustituye a «Cada órgano, su trabajo», que repetía las funciones de «Cada pieza en su sitio»; conserva el id, el progreso guardado y los cromos Aparato circulatorio y Aparato respiratorio. El cromo Sistema nervioso pasa a «Cada pieza en su sitio» (Difícil) y el Difícil da el nuevo cromo Aparato excretor. Modelo en `lib/modelo/circulacion.dart`, reglas sin widgets en `lib/reglas/circulacion.dart`, pantalla en `lib/ui/circulacion.dart` y dibujos provisionales en `lib/ui/dibujos_circulacion.dart`.
- **Fácil (1º-2º) «Escucha tu corazón»**: se juega a médicos y se toca el cuerpo de un niño para poner el fonendo y buscar dónde se oye el corazón; al encontrarlo, aparece latiendo en el pecho. Después, en segunda persona (cuando duermes, cuando corres, cuando vas andando al cole), se elige el latido entre tres corazones que laten a su ritmo durante unos segundos (despacio, normal, muy deprisa), con un botón para escucharlos otra vez. Cierran dos preguntas: por qué late más deprisa al correr y qué trabajo hace el corazón.
- **Medio (3º-4º) «El circuito de la sangre»**: un glóbulo rojo oscuro sale del corazón. Se arrastra por el propio mapa hasta el sitio adonde va (o se toca ese sitio o su tarjeta) en cada cruce: pulmones, corazón, músculo y vuelta al corazón por las venas. En cada parada se ve la pared fina que separa la sangre del órgano: arriba, lo que hay en el órgano (el aire de los pulmones, el músculo); abajo, lo que lleva la sangre. Se toca o se desliza cada sustancia para que cruce la pared: en los pulmones el oxígeno baja a la sangre (que se pone roja) y el dióxido de carbono sube al aire; en el músculo, al revés. Las tuberías se pintan rojas o azules según lleven oxígeno. Al final, «Respira tú»: se predice hacia dónde va el diafragma al coger aire y al echarlo, deslizándolo con el dedo (el diafragma lo sigue) o con una flecha, y se ve cómo se llenan y vacían los pulmones.
- **Difícil (5º-6º) «Todos en equipo»**: la sangre para en los pulmones, el intestino delgado, el riñón y el músculo. En cada parada, con la misma pared, se hace cruzar lo que pasa del órgano a la sangre o de la sangre al órgano (oxígeno, dióxido de carbono, nutrientes, desechos); lo que no debe cruzar se queda donde está y se dice a qué aparato pertenece el órgano (respiratorio, digestivo, excretor). En el riñón los desechos salen de la sangre y la orina baja a la vejiga; en el músculo cruzan cuatro cosas: el oxígeno y los nutrientes pasan al músculo, y el dióxido de carbono y los desechos pasan a la sangre. Cierran dos preguntas: qué pasa si fallan los riñones (diálisis) y qué sale con el sudor.
- **Evaluación**: se evalúa cada elección y cada sustancia que cruza la pared. Al acertar, primero se ve lo que pasa (el viaje, el latido, el aire, la orina) y después llega el check; al fallar, Natu lo dice sin enseñar lo que pasaría y a la segunda añade la pista. En una parada en la que cruzan varias sustancias, cada cruce bueno se queda hecho y Natu dice que falta algo; el acierto llega con el último. Un cruce equivocado no se mueve y Natu explica por qué esa sustancia no cruza ahí.

### Zoom: de la célula al cuerpo
- **Prioridad**: Extra.
- **Estado**: implementado como «Explora el cuerpo» (`linterna`, tipo `linterna`; antes «Linterna y microscopio») con los tres niveles, el cierre común (`FeedbackAcierto` y `FinJuego`), cromos por nivel (Las partes del cuerpo; Huesos, articulaciones y músculos; Las partes de la célula) y textos en español e inglés. Modelo en `lib/modelo/linterna.dart`, reglas sin widgets en `lib/reglas/linterna.dart`, pantalla en `lib/ui/linterna.dart` y escenas en `lib/ui/dibujos_linterna.dart`. No cuenta para la medalla.
- **Cómo se juega**: el dibujo se ve entero, sin oscuridad, y encima hay un visor que se arrastra (una lupa en Fácil, el visor de rayos X en Medio y el objetivo del microscopio en Difícil) que amplía lo que hay debajo y marca el punto con una cruz. Moverlo no se evalúa; se contesta con «Señalar aquí» o tocando directamente. Se busca de uno en uno: una tarjeta encima del dibujo dice siempre qué hay que señalar ahora, y la burbuja de Natu explica lo que se acaba de encontrar. Cada parte se detecta por su forma real (`formaObjetivoLinterna`, con las mismas medidas que el dibujo): la mano antes que el brazo, el núcleo antes que el citoplasma. Lo encontrado se queda rotulado, de modo que el dibujo se convierte en un esquema, y al terminar la escena se pasa sola a la siguiente. Una prueba comprueba que cada zona del catálogo cae dentro de la forma de su parte.
- **El brazo que se dobla (Medio)**: una radiografía de perfil del brazo con el húmero, el cúbito y el radio, el bíceps delante, el tríceps detrás y los tendones. Arrastrando la mano (o con «Doblar el brazo» y «Estirar el brazo») el antebrazo gira en el codo, y el músculo que trabaja se ve encogerse: se hace más corto, más gordo y de un rojo más vivo, mientras el otro se relaja. Mover el brazo no se evalúa. Primero se pide doblarlo y señalar qué músculo se ha encogido (el bíceps); después estirarlo y señalar el que se encoge ahora (el tríceps); luego, qué ata el músculo al hueso (un tendón). Hasta que el brazo no está como se pide, tocar el músculo no cuenta y Natu dice qué hacer. Al final, una pregunta: por qué hace falta otro músculo para estirarlo (un músculo puede tirar del hueso, pero no empujarlo; por eso trabajan en pareja). Al contestar bien, se pasa sola a la escena siguiente.
- **Niveles**: Fácil (1º-2º): cabeza, cuello, tronco, brazos y piernas; hombros, codos, manos, rodillas y pies; ojos, cejas, nariz, mejillas, boca y orejas. Medio (3º-4º) en una radiografía: cráneo, costillas, columna, clavícula, pelvis y fémur; hombro, codo, muñeca, cadera, rodilla y tobillo; los músculos de un brazo que se dobla; y «Huesos que protegen»: con los órganos en suave detrás de los huesos, se pregunta qué hueso protege cada uno (el cráneo, el cerebro; las costillas, el corazón y los pulmones; la columna, la médula espinal; la pelvis, la parte baja de la barriga). Dónde está cada órgano se juega en «Cada pieza en su sitio». Difícil (5º-6º) al microscopio: membrana, citoplasma, núcleo y mitocondrias de una célula animal; pared, membrana, cloroplastos, vacuola y núcleo de una célula vegetal; y célula, tejido, órgano, aparato y organismo.
- **Si no acierta (lo que hay en la app)**: tocar donde no hay nada de la lista no cuenta y Natu pide seguir buscando. Tocar otra cosa de la lista cuenta como intento: Natu dice qué es («Eso es el tronco.») y a la segunda añade dónde buscar («Busca arriba del todo, encima del cuello.»).
- **Mecánica**: pellizcando la pantalla se pasa de célula a tejido, órgano, aparato y cuerpo. Después, ordenar esos niveles.
- **Niveles**: solo Difícil.

## Juegos generales

Mezclan bloques. Pueden tener nivel fijo o el mismo selector.

### ¿Quién soy?
- **Prioridad**: MVP.
- **Estado**: implementado en La reserva (`quien-soy`, tipo `adivinanza`), con los tres niveles, el cierre común, cromos por nivel (Pelo, plumas o escamas; Cómo viven los animales; La clave dicotómica, que conserva el id `vertebrados-invertebrados`) y textos en español e inglés. Modelo en `lib/modelo/adivinanza.dart` (con la clave dicotómica y su comprobación: es un árbol que empieza en la primera pareja y llega una vez a cada grupo), reglas en `lib/reglas/adivinanza.dart` y pantalla en `lib/ui/adivinanza.dart`, con los dibujos de animales de los juegos nuevos.
- **Mecánica (Fácil y Medio)**: salen pistas de una en una y se toca el animal. Se puede pedir otra pista; si se falla, el animal se descarta y sale la siguiente pista sola. Acertar sin pedir pistas da más semillas. Al acertar sale el check y se pasa solo al animal siguiente, sin botón «Continuar».
- **Mecánica (Difícil) «Clave dicotómica»**: el animal está a la vista (murciélago, salamandra, araña, caracol, abeja y cangrejo de río) y se clasifica con una clave de nueve parejas de frases, como las de los libros de texto. En cada pareja se elige la frase que lo describe; cada frase dice adónde lleva («Ir a 3» o el nombre del grupo). Una frase que no describe al animal se explica («El murciélago vuela, pero está cubierto de pelo…») y no avanza. Las frases elegidas quedan marcadas como el camino hecho. Al llegar al grupo (mamífero, ave, pez, reptil, anfibio, insecto, arácnido, crustáceo, molusco o anélido) sale el check y se pasa solo al animal siguiente. Ir por buen camino sin llegar al grupo todavía no es un acierto.
- **Niveles**: Fácil, 3 opciones con dibujo (pelo, plumas o escamas, 2º). Medio, 4 opciones (cómo comen, se mueven y nacen, 3º). Difícil, clave dicotómica de vertebrados e invertebrados (5º). Antes eran 6 opciones con pistas, que repetía la mecánica de los otros niveles.

### Repaso relámpago
- **Prioridad**: MVP.
- **Mecánica**: tanda de 10 preguntas de todos los bloques, con dibujo. Al final, lo que se ha aprendido.
- **Niveles**: según el selector. En Difícil, barra de tiempo opcional.
- **Por qué**: reutiliza todas las preguntas del catálogo y sirve para enseñar la app en una presentación.

### Memoria
- **Prioridad**: Extra.
- **Estado**: implementado en El invernadero como «Memoria de las plantas» (`memoria-plantas`, tipo `memoria`), con los tres niveles, el cierre común, cromos por nivel (Cada parte, su trabajo; Así vive una planta; Del pistilo al fruto, que conserva el id `la-flor-por-dentro`) y textos en español e inglés. Modelo en `lib/modelo/memoria.dart`, reglas en `lib/reglas/memoria.dart` y pantalla en `lib/ui/memoria.dart`. Reutiliza los dibujos de partes de la planta, plantas y juegos nuevos.
- **Mecánica**: parejas de cartas boca abajo: un dibujo y lo que hace. Si dos no van juntas, se quedan a la vista hasta tocar otra.
- **Niveles**: Fácil, 6 cartas (partes de la planta y su trabajo, 1º). Medio, 10 cartas (polinización, savia, hoja caduca, 3º). Difícil, 12 cartas (fotosíntesis, estambres, pistilo, cultivadas y silvestres, 5º).

### Verdadero o falso
- **Prioridad**: Extra.
- **Mecánica**: una frase y dos botones grandes. Al contestar sale la explicación.

### Expedición del día
- **Prioridad**: Extra.
- **Mecánica**: cada día propone tres retos cortos de zonas distintas. Se eligen con la fecha del teléfono, sin conexión.
- **Por qué**: da un motivo para volver sin cuentas ni servidor.

## Medalla y progreso

- La medalla Explorador NaturalMente sigue como dice `docs/contexto.md`: hábitat, germinación y piezas del cuerpo.
- Cada zona podría tener una insignia al completar sus juegos MVP en cualquier nivel.
- La enciclopedia de cartas es el progreso que se ve: cuántas cartas hay desbloqueadas.
- Todo se guarda en el teléfono, sin cuentas.

## Ampliación (fuera del MVP)

Solo si el MVP está terminado (ver `docs/decisiones.md`):

- **Flota o se hunde**: predecir si un objeto flota y comprobarlo. Materia.
- **¿De qué está hecho?**: llevar cada objeto a su material y elegir una de las 5R. Materia.
- **Detective de la energía**: encontrar en una casa lo que gasta energía sin necesidad y apagarlo. Energía.
- **Máquinas simples**: usar una palanca o una polea para levantar una caja con menos fuerza. Fuerzas y máquinas.
- **Imanes**: pasar un imán por la escena y ver qué se pega. Fuerzas.

## Descartado

**Observatorio espacial** (planetario, dial de día y noche, fases de la Luna, quiz de la Tierra y el universo). Se pensó al principio, pero no entra: la Tierra y el universo no tienen bloque propio porque el material del colegio no lo trabaja (decisión del 8 de octubre en `docs/decisiones.md`). Si un día se cambia esa decisión, las ideas están aquí.

## Orden propuesto

1. Los cuatro obligatorios.
2. La enciclopedia de cartas, porque los demás juegos la alimentan.
3. Un juego MVP por zona que reutilice las pantallas que ya hay: Clasificar y Herbario (arrastrar), ¿Vivo o no vivo? (arrastrar), El viaje de la comida (ordenar).
4. Los generales ¿Quién soy? y Repaso relámpago.
5. El resto de MVP y después los Extra, según el tiempo que quede antes del 27 de noviembre.
