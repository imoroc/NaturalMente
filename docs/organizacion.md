# Organización

Organización para todo el proyecto.

Los ficheros de dentro crecerán. La versión actual tiene tres zonas, 97 fichas, treinta actividades y progreso local. Las treinta actividades ofrecen los tres niveles. Monta el ecosistema está en La reserva y su implementación y validación se registran en `docs/plan-ecosistemas.md`.

## Carpetas

```
naturalmente/
  lib/
    ui/            pantallas
    reglas/        qué respuesta vale y qué frase se devuelve. Sin widgets
    datos/         leer content/catalog.json y guardar el progreso en el teléfono
    idiomas/       preferencia local y traducción de textos
    modelo/        clases: zona, ficha, juego, curso orientativo
    main.dart      arranque
  content/         textos. catalog.json es el que lee la app. cobertura.md es la lista de temas
  assets/
    imagenes/      dibujos nuestros
    icono/         icono de la app, cuando lo tengamos
  test/
    reglas/        pruebas de lib/reglas
    ui/            pruebas de pantallas
  android/         identificador, icono, firma. No se reescribe aquí la app
  ios/             igual, para Apple
  web/             versión web (navegador y proyector), publicada en Cloudflare Pages
  docs/
    contexto.md    de qué va, la asignatura y el material de ciencias
    organizacion.md
    decisiones.md  decisiones de alcance, con fecha
    juegos.md      banco de ideas de juegos por zona y nivel
```

`lib/ui` es de David. `lib/reglas` es de Iván. `content/` es de Alfredo. `test/` es de Diego. `android/`, `ios/` y la publicación son de Alejandro. `lib/datos` y `lib/modelo` los toca quien necesite un campo nuevo, y se lo dice al dueño del contenido si cambia el JSON.

Identificador de la app: `com.naturalmente.naturalmente`. Nombre en el móvil: NaturalMente.

## Quién hace qué, de octubre a diciembre

| Persona | Durante todo el proyecto | Horas |
| --- | --- | --- |
| David | Pantallas, colores, movimiento, que se entienda en un móvil y en una tablet | unas 70 |
| Iván | Reglas de los juegos y las frases que oye el niño cuando no acierta | unas 70 |
| Alejandro | Proyecto Flutter, Android, iOS, cuentas de las tiendas, envío del 7 de diciembre | unas 70 |
| Alfredo | Fichas, `catalog.json`, que no falte un tema de `content/cobertura.md` ni sobre uno prohibido | unas 70 |
| Diego | `flutter test`, el guion en un teléfono real, y la pasada de antes de enviar | unas 70 |


## Fechas

No es un cambio de rol. Es cuándo tiene que estar lista cada parte, para no llegar al 7 de diciembre con la tienda sin pedir.

| Fecha | Qué está listo |
| --- | --- |
| Semana del 13 oct | Proyecto Flutter en el repo. Cuentas de Play y de Apple pedidas. Sabemos de qué Mac hay. Colores y personaje. Títulos de las fichas |
| 26 oct | Mapa con los tres sitios, navegable |
| 2 nov | Catálogo con fichas de verdad y curso orientativo |
| 9 nov | Reglas de hábitat, germinación, piezas del cuerpo y «Así empieza una vida», con test |
| 16 nov | Esos juegos se pueden jugar |
| 23 nov | APK instalado en un Android. Compilado al menos una vez en un Mac |
| 27 nov | Textos y reglas quietos. A partir de aquí solo fallos |
| 7 dic | Enviada a Play y a App Store |
| 8–16 dic | Arreglos |

Si nos atrasamos, se mantiene el mapa, las fichas justas, el hábitat, la germinación, las piezas, «Así empieza una vida», la medalla y el envío. Se deja para otra versión lo demás: más animales, etiquetas de alimentos, sonidos, esqueleto, animaciones que no expliquen nada, y las tres frases de energía y palanca.

## Versión que hay ahora

Los juegos salen de `content/catalog.json`. Una pantalla compartida pinta ubicación, controles y ordenación. Herbario tiene su propia pantalla y dibujo. Lo ya hecho se guarda en el dispositivo.

- La reserva: se arrastra el animal a desierto, mar, polo o bosque.
- El invernadero y el cuerpo usan esa misma pantalla, cada uno con su tipo de juego.
- La medalla sigue ahí al cerrar y volver a abrir.
- Herbario desmontable: Fácil con raíz, tallo y hoja; Medio con cinco partes; Difícil con cinco rótulos y preguntas de función. Se puede arrastrar o jugar mediante toques, consultar las partes y repetir.
- Herbario guarda qué niveles se han superado; completar cualquiera marca la actividad. No cambia los requisitos de la medalla. Salir de una partida incompleta la reinicia al volver.

La implementación y sus comprobaciones se describen en `docs/plan-herbario.md`. Los roles orientan las revisiones y permiten coordinarse; cualquiera puede implementar una tarea.

## Idiomas

El selector de idioma se abre con el botón **Ajustes**, debajo de Mis cromos y Vestir a Natu en el mapa principal. `lib/idiomas/idioma.dart` lee `content/en.json` y guarda la preferencia `idioma` mediante SharedPreferences, aparte del progreso. Español es el idioma inicial. No necesita conexión.

`Texto` presenta los textos traducidos y conserva los estilos existentes. Las etiquetas de accesibilidad y ayudas usan `context.traducir`. El catálogo y las reglas conservan sus textos originales e identificadores: al cambiar de idioma se actualiza la presentación de las rutas abiertas sin reiniciar las partidas.

Al añadir un texto visible, añade su traducción a `content/en.json`. Las claves son las frases originales completas; para textos variables se usan `{0}`, `{1}`, etc., en el mismo orden que los valores del original. Las frases más específicas se resuelven antes que sus prefijos. Los contadores, listas, títulos en mayúsculas y respuestas con pista se componen con las mismas traducciones. Los nombres de idioma se muestran siempre como Español y English.

Comprobaciones: `flutter analyze`, `flutter test` y `flutter build web`. `test/datos/idioma_test.dart` comprueba la persistencia, las composiciones y la cobertura del catálogo; `test/ui/idioma_test.dart` recorre los cinco juegos, el álbum y los cambios de idioma durante una partida en tamaño móvil. La revisión final en teléfono o Chrome por Diego sigue formando parte de la revisión del equipo.

## Apariencia

Los ajustes del mapa incluyen Claro, Oscuro y Según el teléfono; esta última es la opción inicial. `lib/datos/apariencia.dart` contiene `ModoApariencia`, el controlador `Apariencia` y `AparienciaScope`. La clave local `apariencia` guarda `claro`, `oscuro` o `sistema` en SharedPreferences. El controlador serializa escrituras y notifica únicamente las elecciones guardadas. No modifica el idioma, el audio, la vibración ni el progreso.

`lib/ui/tema.dart` define los dos temas Material y `ColoresNaturales`. Los componentes consultan `context.coloresNaturales` y resuelven los matices de la interfaz según su función: `superficie`, `contenido`, `borde` o `sombra`. Así se conservan las paletas de cada zona en claro y se obtienen superficies oscuras con contenido claro. Los colores del dibujo científico no pasan por estas funciones. Los pintores con fondos o rótulos adaptables reciben la extensión y comparan su cambio en `shouldRepaint`.

`NaturalmenteApp` mantiene un único `MaterialApp` durante carga, errores y uso normal. Flutter gestiona el cambio automático con `ThemeMode.system`. La preferencia se lee antes del arranque normal; el splash nativo sigue al teléfono y tiene recursos claros/oscuros en Android e iOS.

Las pruebas de apariencia están en `test/datos/apariencia_test.dart` y `test/ui/apariencia_test.dart`. Las capturas de referencia se guardan en `test/ui/goldens/apariencia/`; se actualizan deliberadamente con `flutter test --update-goldens test/ui/apariencia_test.dart`, siempre en Linux: en Windows y macOS las fuentes se pintan distinto. Para no depender de Docker, pon la etiqueta `capturas` en el PR. El workflow `.github/workflows/capturas.yml` las regenera con la misma versión de Flutter que el CI, las sube a la rama y vuelve a lanzar el CI. Las pruebas de feedback, resultado y cierres recorren ambos temas. Véase [el plan y registro de comprobación](plan-modos-apariencia.md).


El panel de ajustes permanece abierto al elegir opciones. Apariencia ofrece tres botones con iconos en la misma fila (Claro, Oscuro y Auto); el nombre completo del modo automático sigue disponible como ayuda y etiqueta accesible. Los botones de idioma y los tres interruptores se actualizan dentro del panel. La selección tiene un check y una respuesta de pulsación breve, que respeta el movimiento reducido. «Listo», la X, atrás y tocar fuera cierran el panel; los errores de guardado se explican dentro de él y permiten volver a elegir. Las operaciones pendientes bloquean únicamente el grupo que se está guardando.

## Explorar

La pestaña Explorar de cada mundo es un paisaje vivo (`lib/ui/explorar/`). Cada juego del mundo tiene un sitio en el dibujo, que enseña su cromo más avanzado o, si aún no hay ninguno, su silueta. Los animales de «Cada uno a su hogar» y los órganos de «Cada pieza en su sitio» tienen cada uno su propio sitio. Al tocar un sitio se ven el cromo, su curiosidad, los demás cromos del juego con la pista para conseguirlos y un botón para jugar.

Los sitios están en `lugares_explorar.dart`. Al añadir un juego con cromos, dale un sitio: `test/ui/explorar_test.dart` falla si falta alguno o si dos sitios se pisan. Mientras tanto, el juego aparece debajo del dibujo para que no se pierda.

Los iconos de la web (`web/icons`, `web/favicon.png`) se generan desde `assets/icono/icono.png` con `python tool/iconos_web.py`.

## Laboratorios e ilustraciones

Cada laboratorio de mundo vive en su propio fichero, como parte de `lib/ui/laboratorio_zona.dart`: `lib/ui/laboratorio/reserva.dart` (linterna), `invernadero.dart` (fotosíntesis) y `cuerpo.dart` (rayos X). La página común y la tarjeta de acceso siguen en `laboratorio_zona.dart`.

Los hábitats de «Cada uno a su hogar» se dibujan con código en `lib/ui/dibujos_habitats.dart`. Los dibujos que aún faltan, con el texto para generarlos y dónde van, están en [ilustraciones-pendientes.md](ilustraciones-pendientes.md). Las situaciones de «¿Cómo me siento?» usan su ilustración en cuanto aparece en `assets/ilustraciones/emociones/`.

## Preguntas sin pistas

Una respuesta tiene que salir de lo que el niño sabe, no de buscar la misma palabra o el mismo dibujo. Al escribir o cambiar un juego:

- **Tarjetas de respuesta.** En los juegos de clasificar llevan solo el nombre del grupo, sin subtítulo con la regla ni dibujo de un ejemplo (`opcionSinDibujo` en `lib/ui/opciones_sin_dibujo.dart`). En «Los cinco sentidos», cada sentido se dibuja con lo que percibe, no con su órgano.
- **Descriptor del reto** (la línea bajo el nombre del espécimen). Describe lo que se observa sin nombrar la categoría ni sus palabras: «Bola rojiza que engorda bajo la tierra», no «Raíz redonda y rojiza».
- **Paneles de laboratorio y de información.** Muestran el resultado de la prueba sin decir la categoría («no tiene flores ni semillas», no «se reproduce por esporas»). Tampoco nombran la parada o el paso siguiente.
- **Enunciados.** No contienen la respuesta («Cuando respiras, el aire llega a los pulmones. ¿Cuál es su trabajo?» → «Toma el aire»). Un enunciado no debe adelantar la respuesta de la pregunta extra que viene después.
- **Opción múltiple.** Los distractores son errores verosímiles que cometen los niños, no disparates, y de longitud parecida a la respuesta correcta. Cada uno explica por qué no es.
- **Ordenar.** Nada en pantalla muestra el orden correcto: ni pestañas ordenadas, ni títulos numerados, ni el primer paso como vista inicial.

`test/datos/catalogo_reglas_test.dart` comprueba lo que se puede comprobar solo: la longitud de las respuestas, que las tarjetas de clasificar no lleven dibujo y que el descriptor no repita las palabras de su respuesta.

