# Rediseño de la bienvenida

La primera vez que se abre NaturalMente, Natu presenta los mundos, explica los cromos y las semillas y pregunta el curso. El objetivo es que esos tres pasos se sientan parte del mismo mapa al que llevan. [Abrir el prototipo navegable](mocks/bienvenida.html).

## Propuesta visual

| Pantalla | Composición | Ilustraciones del proyecto |
| --- | --- | --- |
| ¡Hola! Soy Natu | «Vamos a explorar la naturaleza, el cuerpo humano y los animales jugando.» Debajo de la escena panorámica aparecen los tres mundos. | [Reserva](../../assets/mundos/paisaje-reserva.webp), [animales](../../assets/inicio/animales.webp), [plantas](../../assets/inicio/plantas.webp) y [cuerpo](../../assets/inicio/cuerpo.webp). |
| Gana cromos y semillas | Dos bloques ilustrados, uno para el álbum y otro para el armario. Cada dibujo va junto a la explicación de su recompensa. | [Álbum](../../assets/inicio/cromos.webp) y [armario](../../assets/inicio/armario.webp). |
| ¿En qué curso estás? | Natu al lado de la pregunta. Los cursos se agrupan por color en dos filas de tres. 1.º y 2.º son verdes, 3.º y 4.º son ámbar y 5.º y 6.º son rosas. Al elegir un curso, se resalta con su color y un check y aparece el nivel recomendado debajo. | [Natu saludando](../../assets/cromos/natu-victoria.webp). |

El título y los números de curso usan Nunito, como el mapa. La barra superior reúne Atrás, el indicador de paso y Saltar. «Siguiente» y «¡A jugar!» usan el verde del tema y el [botón con relieve](../../lib/ui/boton_con_relieve.dart) del mapa. La superficie baja al pulsar y vuelve a su sitio al soltar. Con movimiento reducido, la base conserva el relieve y la superficie permanece fija. Los dibujos son WebP existentes y se reservan los iconos para los controles. El prototipo muestra la variante clara en español.

## Implementación en Flutter

1. Reorganizar [BienvenidaPage](../../lib/ui/bienvenida.dart) alrededor de una cabecera y un pie comunes, con contenido desplazable en cada página. Mantener `PageView`, los gestos de navegación y el avance con botones. Adaptar el ancho en tableta y la disposición cuando el texto aumenta.
2. Aplicar [TemaNatural](../../lib/ui/tema.dart), `NunitoInicio` y los componentes de Material que usa la app. Cargar las ilustraciones de la tabla desde los assets que ya están incluidos. Mantener el contraste en claro y oscuro, los controles de al menos 48 dp y las etiquetas para lector de pantalla.
3. Mantener el curso opcional al saltar y el botón «¡A jugar!» desactivado hasta que se elija un curso. Usar la recomendación de [Progreso](../../lib/datos/progreso.dart) y la navegación y persistencia actuales. Conservar la explicación de que se puede cambiar el curso en Ajustes de Natu. Revisar los textos nuevos en [el diccionario inglés](../../content/en.json), el sonido de los controles y el movimiento reducido.
4. Verificar [las pruebas de bienvenida](../../test/ui/bienvenida_test.dart) con Flutter. Comprobar avance, vuelta atrás, selección conservada, salto, guardado, reintento y entrada posterior directa al mapa. Revisar la interfaz en español e inglés, en claro y oscuro, en móvil estrecho y tableta, con texto ampliado y movimiento reducido.
