# Rarezas y celebración de los cromos

Al terminar un nivel que suma algún cromo al álbum, el jugador abre el sobre con todas las cartas que ese nivel concede, incluidas las que ya tenía. Cada carta sale con el acabado y la animación de su rareza. La última se puede deslizar igual que las demás y da paso a una vista del sobre completo. Las cartas se recogen en el álbum y la app vuelve a la victoria del nivel.

## 1. Rarezas y reparto del catálogo

La rareza pertenece al cromo y es la misma en el sobre, el álbum y la ficha. La frecuencia sale del reparto del catálogo. Cada cromo se sigue consiguiendo al cumplir sus requisitos de juego. Por ejemplo, en «Cada uno a su hogar», el primer nivel ya permite ver un acabado épico con el Pingüino emperador, y el Pulpo legendario espera en Difícil.

| Rareza | Cromos | Proporción | Aspecto de la carta |
| --- | ---: | ---: | --- |
| Común | 49 | 51 % | Papel mate en tonos cálidos, canto neutro y una sombra suave. La ilustración lleva todo el protagonismo. |
| Especial | 27 | 28 % | El acabado de latón actual, con borde dorado satinado y un reflejo cálido al inclinar la carta. |
| Épica | 15 | 15 % | Marco ciruela, ribete lavanda y reflejo violeta con zonas más luminosas en el canto. Los detalles metálicos usan morados y lilas. |
| Legendaria | 6 | 6 % | Material nacarado con bandas de turquesa, rosa y violeta que recorren el borde y las zonas decorativas de la propia carta. El nombre y los datos quedan sobre papel opaco. |

Cada mundo tiene dos legendarias, cinco épicas y nueve especiales. Los tres cromos nacarados actuales, Pulpo, La fotosíntesis e Intestinos, pasan a Legendaria. La siguiente asignación cubre las 97 fichas. Los nombres de las tablas son los IDs que se usarán en el catálogo.

### La reserva

| Rareza | Cromos |
| --- | --- |
| Común | `camello`, `huevo`, `renacuajo`, `herbivoro`, `vertebrado`, `anfibio`, `ser-vivo`, `funciones-vitales`, `reinos`, `lombriz-galeria`, `menos-plasticos`, `separar-residuos`, `pelo-plumas-escamas`, `vuela-nada-anda`, `formas-de-moverse`, `cuerpo-movimiento` |
| Especial | `delfin`, `oso`, `rana`, `claro-bosque`, `pico-garra`, `artropodo`, `trucha-arroyo`, `como-viven-animales`, `vertebrados-invertebrados` |
| Épica | `pinguino`, `tucan`, `mariposa`, `branquias`, `rana-charca` |
| Legendaria | `pulpo`, `especies-amenazadas` |

### El invernadero

| Rareza | Cromos |
| --- | --- |
| Común | `semilla`, `raiz`, `tallo`, `hoja`, `romero`, `trigo`, `helecho-espora`, `hoja-caduca`, `huerta-organos`, `recursos-plantas`, `fotosintesis-hoja`, `savia-elaborada`, `cada-parte-su-trabajo`, `asi-vive-una-planta`, `semilla-brote-planta`, `planta-y-luz` |
| Especial | `huerto`, `flor`, `fruto`, `encina`, `formas-hoja`, `partes-comestibles`, `savia-planta`, `ciclo-de-la-planta`, `crece-hacia-la-luz` |
| Épica | `abeja-polen`, `semilla-viajera`, `bosque-clima`, `la-flor-por-dentro`, `de-semilla-a-semilla` |
| Legendaria | `fotosintesis`, `hoja-fabrica` |

### Dentro de mí

| Rareza | Cromos |
| --- | --- |
| Común | `estomago`, `dientes`, `nutrientes`, `avisos`, `higiene`, `descanso`, `cuidar-sentidos`, `merienda`, `etiqueta`, `fruta-verdura`, `respirar-hondo`, `moverse-cada-dia`, `aparato-circulatorio`, `emociones`, `nombrar-emociones`, `empatia`, `partes-del-cuerpo` |
| Especial | `corazon`, `pulmones`, `esqueleto`, `aparato-digestivo`, `sentidos`, `etapas-vida`, `plato-equilibrado`, `aparato-respiratorio`, `huesos-articulaciones` |
| Épica | `cerebro`, `reflejo`, `una-vida`, `celula`, `sistema-nervioso` |
| Legendaria | `intestinos`, `partes-de-la-celula` |

Añadir la rareza explícita a las 97 entradas y resolver la etiqueta y el acabado en un lugar compartido. Revisar la lectura de `AcabadoCromo` en `Ficha`, incluida la compatibilidad con los valores anteriores `laton` y `nacar` y con el valor por defecto de fichas antiguas. Los cromos ya guardados se identifican por su ID y adoptan su nuevo acabado al mostrarse. Aplicar las cuatro variantes a la carta grande, la miniatura del álbum, la etiqueta de detalle y el icono del cierre. Una carta legendaria abierta en el álbum puede reaccionar al inclinarla. Las miniaturas usan una muestra estática del material. [Catálogo](../../content/catalog.json) · [Modelo Ficha](../../lib/modelo/ficha.dart) · [Carta grande](../../lib/ui/cromo_coleccionable.dart) · [Miniaturas](../../lib/ui/carta_cromo.dart) · [Álbum y detalle](../../lib/ui/cromos_zona.dart) · [FinJuego](../../lib/ui/fin_juego.dart).

## 2. Qué entra en el sobre

1. **Preparar la lista del nivel.** Compartir entre el desbloqueo y la celebración la resolución de los cromos que el nivel concede. Partir de `Progreso.fichasDeNivel` y contemplar las reglas de niveles superiores que también conceden fichas anteriores, así como las concesiones acumuladas durante la partida. Incluir únicamente IDs presentes en el catálogo, una vez cada uno. Usar un orden estable y colocar los cromos nuevos al final, manteniendo el orden de catálogo dentro de cada grupo. Así el sobre mixto termina en algo que el jugador acaba de descubrir.
2. **Confirmar qué es nuevo.** Conservar en `FeedbackAcierto` los desbloqueos que `Progreso.observarCromosDePartida` confirma durante esta sesión, incluidos los guardados intermedios. Tras guardar el cierre, formar una lista inmutable de cartas con su indicador de novedad. Si un primer intento guardó parte del progreso, conservar esos desbloqueos al reintentar. El registro del guardado final sigue inmediatamente a `mostrarAcierto(finalDeNivel: true)`, después de contestar las preguntas finales.
3. **Presentar la recompensa.** Con al menos un desbloqueo confirmado, `FinJuego` abre el sobre una vez. Con cero, muestra directamente las acciones de victoria. La etiqueta **¡Nueva!** aparece pequeña, en rojo oscuro sobre una base clara, junto al nombre de la carta que se acaba de conseguir. Se ve al asentarse la carta y también al volver a ella en la escena. El lector de pantalla anuncia la novedad en esa misma carta. Las repetidas cuentan para la posición dentro del sobre y conservan su rareza. El botón de victoria sigue en singular o plural según el número de cromos nuevos y permite revisar esos cromos directamente.
4. **Caso de cuatro cartas.** Si en «Cada uno a su hogar» Fácil ya están Camello, Delfín y Pingüino emperador, el sobre presenta las cuatro cartas. Solo Oso pardo lleva **¡Nueva!**. El resumen muestra «1 cromo nuevo» y la colección crece en uno. Si se vence de nuevo con las cuatro en el álbum, se abre directamente la victoria.

El sobre, su resumen y la consulta desde la victoria son vistas de un guardado confirmado. Atrás, Omitir y la recogida al álbum terminan la presentación. El reto diario conserva su límite y las acciones para volver al mapa y abrir el armario. [Progreso](../../lib/datos/progreso.dart) · [FeedbackAcierto](../../lib/ui/feedback_acierto.dart) · [FinJuego](../../lib/ui/fin_juego.dart) · [Guía de feedback y cierre](../feedback-y-cierre.md).

## 3. Dirección de la animación

La victoria reconoce el nivel superado. El sobre tiene su propio ritmo y centra la atención primero en el gesto de abrirlo, después en cada ilustración y por último en la colección. Mantener el fondo estable y bajar suavemente su luz solo en una revelación legendaria. Los tiempos de abajo son valores de partida para ajustar en teléfono.

### Del sello a la primera carta

1. **Entrada.** Cuando el guardado queda confirmado, el sobre entra en unos 240 ms y se posa en el centro. Conservar «Desliza para rasgar», **Abrir paquete** y **Omitir apertura**. El color del sobre identifica el mundo y mantiene la sorpresa sobre las cartas.
2. **Rasgado.** El sello sigue el dedo, permite soltar a mitad y retomar desde el borde suelto. El botón completa desde el mismo punto. Al llegar al extremo, la tira se aparta y revela el interior. El borde del sobre tapa la parte de carta que sigue dentro.
3. **Salida.** La carta asoma inclinada, asciende y se pone de frente al centro. El sobre baja al fondo. Los efectos de rareza comienzan mientras la carta despeja el borde, de modo que se vea de dónde nace la luz. Las partículas quedan fuera del área de lectura y el reflejo dentro de la carta se recorta al marco y a los detalles decorativos.
4. **Asentamiento.** La carta frena y deja quietos la ilustración, el rótulo y el contador. Aparece **¡Nueva!** cuando corresponda y se habilitan los controles. Cada carta se queda en pantalla hasta que el jugador decide seguir. Un único anuncio accesible reúne nombre, rareza, posición y novedad.

| Rareza | Qué se ve y cuándo | Tiempo desde que empieza a subir |
| --- | --- | ---: |
| Común | Sale con la inclinación física de la carta y se asienta con una sombra corta. Borde e ilustración mates durante todo el movimiento. | 520 ms |
| Especial | Al despejar el borde, un reflejo dorado recorre el marco una vez. Unos destellos pequeños cerca de las esquinas desaparecen al asentarse. | 650 ms |
| Épica | Al asomar, el interior toma un tono violeta. Un halo morado acompaña la salida y unos destellos lilas se abren hacia los lados. Un reflejo lavanda termina su recorrido por el canto con la carta de frente. | 760 ms |
| Legendaria | El borde asoma y se detiene unos 140 ms mientras aparece un arco de luz nacarada en la abertura. La carta emerge, el fondo baja de intensidad y unos destellos se abren alrededor. Con la carta de frente, bandas iridiscentes recorren su marco y detalles durante unos 1.600 ms a intensidad decreciente. Como el material sigue cambiando de color con la carta quieta, se distingue del halo de la salida. El jugador puede avanzar durante ese último barrido. | 950 ms hasta habilitar el gesto |

El primer pase de cada carta muestra su efecto de rareza. Una legendaria repetida conserva su iridiscencia y usa una salida abreviada, sin la pausa de expectación. Así el momento más largo señala un descubrimiento. Al regresar a una carta ya presentada, entra desde el lateral en unos 220 ms con su aspecto en reposo. El sonido de victoria existente sigue siendo el principal. Si se incorpora un sonido de rasgado, va unido al sello y respeta el ajuste de sonido. [Escena del sobre](../../lib/ui/sobre_cromos.dart) · [Celebración](../../lib/ui/cromos_zona.dart).

### De una carta a la siguiente

La carta sigue el dedo. Un gesto corto la devuelve al centro en unos 180 ms. Un gesto hacia la izquierda que supera el umbral vigente, por distancia o velocidad, saca la carta en unos 175 ms. Una carta que se ve por primera vez sale del sobre. El gesto inverso trae la anterior desde el lateral. **Cromo anterior**, **Siguiente cromo** y **Sacar otro cromo** usan las mismas transiciones. Durante una salida o entrada, se acepta un solo avance y los siguientes gestos esperan a que la carta se asiente.

En la última, incluso en un sobre de una carta, se mantiene el recorrido completo del gesto hacia la izquierda. Mostrar **Llevar a mi álbum** como acción principal equivalente, con indicación del deslizamiento cuando proceda. El gesto contrario sigue permitiendo revisar las cartas anteriores si las hay. **Continuar** y Atrás permiten regresar a la victoria antes de completar el recorrido. La consulta de cartas desde la victoria conserva navegación y acceso directo al álbum.

### Del último gesto al álbum

| Tiempo desde el último gesto confirmado | Imagen en pantalla |
| --- | --- |
| 0–180 ms | La última carta termina el desplazamiento del dedo. El sobre y el contador se retiran mientras se abre sitio para la vista de conjunto. |
| 180–400 ms | Reaparecen las cartas del sobre en un pequeño abanico o en una cuadrícula si el ancho es justo. Los marcos distinguen las rarezas y las etiquetas rojas señalan las nuevas. Debajo entra el álbum del mundo, abierto y con espacio para recibir las cartas. |
| 400–1.100 ms | El conjunto queda quieto unos 700 ms para reconocer las ilustraciones y leer «1 cromo nuevo» o «N cromos nuevos». Con un solo cromo, la carta ocupa el centro y conserva el mismo tiempo de lectura. |
| 1.100–1.650 ms | Las cartas se recogen hacia el icono. Cada una desciende con una curva corta y se reduce al aproximarse. Un desfase breve deja ver qué carta cae primero. La boca del álbum tapa cada carta al llegar. Con más cartas se ajusta el desfase a la misma ventana para mantener el ritmo. |
| 1.650–1.900 ms | El álbum se asienta con un cierre suave y una confirmación visual breve. Al terminar la animación, se cierra la ruta del sobre y reaparece la misma pantalla de victoria, con su resumen y sus acciones. |

Reutilizar los álbumes de cada mundo como referencia para el icono. Si el recurso muestra el álbum cerrado, componer una abertura frontal en la capa que oculta las cartas. El destino del descenso es ese icono dentro de la escena. El botón de consulta de la victoria permite ver los cromos después con calma. [Álbum de La reserva](../../assets/cromos/album-reserva.webp) · [Álbum de El invernadero](../../assets/cromos/album-invernadero.webp) · [Álbum de Dentro de mí](../../assets/cromos/album-cuerpo.webp).

## 4. Implementación y accesibilidad

1. **Modelo y datos.** Incorporar el reparto y las etiquetas de rareza. Conectar los acabados compartidos a las superficies existentes y comprobar que el catálogo carga tanto fichas nuevas como datos antiguos.
2. **Sobre y cierre.** Resolver el contenido completo del sobre junto con las reglas de obtención de cromos. Pasar las cartas y sus indicadores de novedad desde el cierre común a la ruta de celebración una vez confirmado el guardado. Conservar el acceso de revisión desde la victoria y las restricciones del reto diario.
3. **Revelación y recogida.** Ampliar las fases de la celebración para distinguir rasgado, salida, carta en reposo, resumen y recogida. Mantener el rasgado y la perspectiva de `EscenaSobreCromos`. Encadenar las transiciones por final de sus controladores, incluidos los casos de salida durante una animación. Aislar el repintado de las bandas y los destellos, precargar las ilustraciones del sobre y animar el material de una sola carta visible. Pausar los efectos al dejar la escena en segundo plano y liberar los controladores al cerrarla.
4. **Acceso equivalente.** Ofrecer botones con foco de teclado y lector de pantalla para todos los gestos. Con movimiento reducido, mostrar el sello abierto al confirmar, la carta de frente, el acabado estático y el resumen del sobre quieto. Dejar que el jugador cierre ese resumen con **Continuar**. Mantener la etiqueta de novedad, la rareza escrita y el recuento en ES y EN, con contraste en ambos temas y espacios legibles en horizontal o con texto ampliado. Coordinar el cierre con los ajustes independientes de audio y vibración. [Traducciones](../../content/en.json).

## 5. Comprobaciones de aceptación

- **Catálogo.** Las 97 fichas tienen una asignación única, con totales 49/27/15/6. Las tres nacaradas originales son legendarias. Un perfil existente conserva sus cromos. La etiqueta y el material coinciden al consultar la misma carta desde el sobre y el álbum.
- **Guardado y contenido.** Probar cero nuevos, un sobre de una carta, cuatro nuevas y un sobre de cuatro con solo una nueva. Cubrir también un nivel superior que concede cromos anteriores y adquisiciones en pasos intermedios. Con guardado lento, fallido o parcial, el sobre espera al éxito y muestra la novedad una sola vez. Tras repetir, cambiar de nivel o volver al mapa, las estrellas, semillas y cromos mantienen sus recuentos correctos.
- **Gestos y regreso.** Probar rasgado parcial, apertura por botón, avance, retroceso, deslizamiento corto en la última carta y gesto completo en un sobre de una o varias cartas. Probar toques rápidos, Atrás y Omitir, salida durante el resumen y regreso automático al mismo `FinJuego`. El resumen incluye todas las cartas y la etiqueta **¡Nueva!** se lee en las correctas. Comprobar el acceso posterior desde la victoria y el cierre del reto diario.
- **Sensación en mano.** Revisar las cuatro entradas en un móvil estrecho y en horizontal. Una carta común debe sentirse física y legible. La Épica se reconoce por el violeta al salir. En la Legendaria se distingue el reflejo que se mueve por la propia carta y el texto sigue siendo legible durante el barrido. En la recogida se deben reconocer el conjunto, el destino y el momento en que entra la última carta. Verificar fluidez, movimiento reducido, lector de pantalla, teclado, texto ampliado, ES/EN y los ajustes de audio y vibración.
- **Pruebas del repositorio.** Actualizar las expectativas del catálogo y los recorridos de FinJuego, cierres y álbum. Si se modifica un juego, adaptar su recorrido compartido y ejecutar también las comprobaciones de preguntas y cierre de la guía. Pasar `dart analyze --fatal-infos` y `flutter test` con la implementación. [Pruebas de catálogo](../../test/datos/catalogo_test.dart) · [Pruebas de progreso](../../test/datos/progreso_test.dart) · [Pruebas de cierres](../../test/ui/cierres_juegos_test.dart) · [Pruebas de álbum](../../test/ui/cromos_zona_test.dart) · [Recorridos](../../test/soporte/recorrido_juegos.dart).
