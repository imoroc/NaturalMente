# Organización

Organización para todo el proyecto.

La versión actual tiene tres mundos, 105 cromos (más 24 de la Enciclopedia de Natu) y treinta actividades, todas con los tres niveles. Se juega sin conexión, en Android, iOS y el navegador. La sección opcional Aula usa Supabase para los juegos del profesor, el ranking y el progreso en varios dispositivos ([aula.md](aula.md)).

## Carpetas

```
naturalmente/
  lib/
    ui/              pantallas, juegos e ilustraciones (CustomPainter)
      explorar/      paisaje de Explorar de cada mundo
      laboratorio/   laboratorios de cada mundo
      aula/          Aula, juegos del profesor y ranking
      perfiles/      «¿Quién juega?», llave mágica y candado
    reglas/          qué respuesta vale y qué frase se devuelve. Sin widgets
    datos/           catálogo, progreso por perfil, perfiles y Aula (repositorio y caché)
    idiomas/         preferencia local, traducción y lectura en voz alta
    modelo/          clases: zona, ficha, actividad, juegos de Aula
    panel/           panel web del profesor (punto de entrada: main_panel.dart)
    web/             audio en el navegador
    main.dart        arranque de la app
  content/           catalog.json (lo que lee la app), en.json (inglés), cobertura y licencias
  assets/
    cromos/          ilustraciones de los cromos
    ilustraciones/   dibujos de los retos, por juego
    mundos/, inicio/ dibujos de los mundos y del inicio
    icono/           icono original (lo usan flutter_launcher_icons y tool/iconos_web.py)
    sonidos/, fuentes/
  supabase/          migraciones, permisos (RLS), pruebas pgTAP y script del profesor
  test/
    datos/           catálogo, reglas de contenido, progreso, idiomas
    reglas/          pruebas de lib/reglas
    ui/              pantallas, cierres de los 30 juegos, pantallas estrechas y capturas
    panel/           panel del profesor
    integracion/     la app contra un Supabase local
  tool/              iconos de la web y compilación release para Android
  .github/workflows/ CI, publicación web, capturas de referencia y mantenimiento de Supabase
  android/, ios/     identificador, icono, firma. No se reescribe aquí la app
  web/               versión web (navegador y proyector), publicada en Cloudflare Pages
  docs/              contexto, organización, decisiones y guías
    historial/       planes y maquetas de mejoras ya hechas (solo historia)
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

- **Inicio:** los tres mundos, Aula, el reto de hoy, el álbum y el armario de Natu. En la cabecera, la Natu del jugador (abre «¿Quién juega?»), el curso y la racha.
- **Cada mundo:** pestaña Jugar, con sus diez juegos, y Explorar, con el paisaje vivo, el laboratorio del mundo y el resumen de cromos.
- **Juegos:** salen de `content/catalog.json`. Una pantalla compartida (`lib/ui/juego.dart`) pinta las mecánicas de clasificar, controles y ordenar; los demás juegos tienen su propia pantalla (herbario, ecosistema, digestión, linterna…). Todos usan `FeedbackAcierto` y `FinJuego`.
- **Progreso:** se guarda en el dispositivo para cada jugador. Con la llave mágica, también en la nube.
- **Curso:** recomienda un nivel; todos siguen abiertos.

Los roles orientan las revisiones y permiten coordinarse; cualquiera puede implementar una tarea.

## Idiomas

El selector de idioma se abre con el botón **Ajustes**, debajo de Mis cromos y Vestir a Natu en el mapa principal. `lib/idiomas/idioma.dart` lee `content/en.json` y guarda la preferencia `idioma` mediante SharedPreferences, aparte del progreso. Español es el idioma inicial. No necesita conexión.

`Texto` presenta los textos traducidos y conserva los estilos existentes. Las etiquetas de accesibilidad y ayudas usan `context.traducir`. El catálogo y las reglas conservan sus textos originales e identificadores: al cambiar de idioma se actualiza la presentación de las rutas abiertas sin reiniciar las partidas.

Al añadir un texto visible, añade su traducción a `content/en.json`. Las claves son las frases originales completas, y una clave que ya no usa ningún texto se borra; para textos variables se usan `{0}`, `{1}`, etc., en el mismo orden que los valores del original. Las frases más específicas se resuelven antes que sus prefijos. Los contadores, listas, títulos en mayúsculas y respuestas con pista se componen con las mismas traducciones. Los nombres de idioma se muestran siempre como Español y English.

Comprobaciones: `dart format lib test`, `dart analyze`, `flutter test` y `flutter build web`. `test/datos/idioma_test.dart` comprueba la persistencia, las composiciones y la cobertura del catálogo; `test/ui/idioma_test.dart` recorre los cinco juegos, el álbum y los cambios de idioma durante una partida en tamaño móvil. La revisión final en teléfono o Chrome por Diego sigue formando parte de la revisión del equipo.

## Apariencia

Los ajustes del mapa incluyen Claro, Oscuro y Según el teléfono; esta última es la opción inicial. `lib/datos/apariencia.dart` contiene `ModoApariencia`, el controlador `Apariencia` y `AparienciaScope`. La clave local `apariencia` guarda `claro`, `oscuro` o `sistema` en SharedPreferences. El controlador serializa escrituras y notifica únicamente las elecciones guardadas. No modifica el idioma, el audio, la vibración ni el progreso.

`lib/ui/tema.dart` define los dos temas Material y `ColoresNaturales`. Los componentes consultan `context.coloresNaturales` y resuelven los matices de la interfaz según su función: `superficie`, `contenido`, `borde` o `sombra`. Así se conservan las paletas de cada zona en claro y se obtienen superficies oscuras con contenido claro. Los colores del dibujo científico no pasan por estas funciones. Los pintores con fondos o rótulos adaptables reciben la extensión y comparan su cambio en `shouldRepaint`.

`NaturalmenteApp` mantiene un único `MaterialApp` durante carga, errores y uso normal. Flutter gestiona el cambio automático con `ThemeMode.system`. La preferencia se lee antes del arranque normal; el splash nativo sigue al teléfono y tiene recursos claros/oscuros en Android e iOS.

Las pruebas de apariencia están en `test/datos/apariencia_test.dart` y `test/ui/apariencia_test.dart`. Las capturas de referencia se guardan en `test/ui/goldens/apariencia/`; se actualizan deliberadamente con `flutter test --update-goldens test/ui/apariencia_test.dart`, siempre en Linux: en Windows y macOS las fuentes se pintan distinto. Para no depender de Docker, pon la etiqueta `capturas` en el PR. El workflow `.github/workflows/capturas.yml` las regenera con la misma versión de Flutter que el CI, las sube a la rama y vuelve a lanzar el CI. Las pruebas de feedback, resultado y cierres recorren ambos temas. Véase [el plan y registro de comprobación](historial/plan-modos-apariencia.md).


El panel de ajustes permanece abierto al elegir opciones. Apariencia ofrece tres botones con iconos en la misma fila (Claro, Oscuro y Auto); el nombre completo del modo automático sigue disponible como ayuda y etiqueta accesible. Los botones de idioma y los tres interruptores se actualizan dentro del panel. La selección tiene un check y una respuesta de pulsación breve, que respeta el movimiento reducido. «Listo», la X, atrás y tocar fuera cierran el panel; los errores de guardado se explican dentro de él y permiten volver a elegir. Las operaciones pendientes bloquean únicamente el grupo que se está guardando.

## Explorar

La pestaña Explorar de cada mundo es un paisaje vivo (`lib/ui/explorar/`). Cada juego del mundo tiene un sitio en el dibujo, que enseña su cromo más avanzado o, si aún no hay ninguno, su silueta. Los animales de «Cada uno a su hogar» y los órganos de «Cada pieza en su sitio» tienen cada uno su propio sitio. Al tocar un sitio se ven el cromo, su curiosidad, los demás cromos del juego con la pista para conseguirlos y un botón para jugar.

Arriba, la cabecera cuenta los cromos del mundo y los de cada dificultad (por curso: Fácil 1.º-2.º, Medio 3.º-4.º y Difícil 5.º-6.º). Debajo de cada sitio hay un punto por cromo, del color de su dificultad, que se rellena al conseguirlo. Bajo el dibujo, la «Guía de campo» lista todos los juegos del mundo con sus cromos; al tocar uno se elige su sitio en el mapa. La reserva y el invernadero se pintan con `PintorMapaExplorar` (`lib/ui/explorar/mapa_explorar.dart`), que cambia con la hora (mediodía, atardecer, noche y amanecer); el cuerpo sigue con `PintorBiomasSantuarioDetallado`.

Los sitios están en `lugares_explorar.dart`. Al añadir un juego con cromos, dale un sitio: `test/ui/explorar_test.dart` falla si falta alguno o si dos sitios se pisan. Mientras tanto, el juego aparece debajo del dibujo para que no se pierda.

Los iconos de la web (`web/icons`, `web/favicon.png`, `web/favicon.ico`) se generan desde `assets/icono/icono.png` con `python tool/iconos_web.py`. Al cambiar el icono, sube el `?v=` de sus enlaces en `web/index.html` para que los navegadores no sigan enseñando el antiguo.

## Laboratorios e ilustraciones

Los ficheros grandes se parten con `part`/`part of` en una carpeta con su mismo nombre, sin cambiar su API:

- `lib/ui/juego.dart` guarda la página y su estado; en `lib/ui/juego/` están clasificar, controles, ordenar, los datos de las tarjetas y el inspector de porte.
- `lib/ui/dibujos_nuevos_juegos.dart` deja en `lib/ui/dibujos_nuevos_juegos/` el pintor de iconos y los laboratorios. Los iconos van por secciones (`iconos_*.dart`), cada una como una extensión del pintor que devuelve `false` si el id no es suyo.
- `lib/ui/dibujos_natu.dart` es solo el índice de `lib/ui/dibujos_natu/`: mascota, accesorios y logo, animales, disfraces (por tipo: `disfraces_animales.dart`, `disfraces_plantas.dart`, `disfraces_cuerpo_y_oficios.dart`), fichas, hábitos e insignias, estudio botánico, enciclopedia y paisajes de Explorar.
- `lib/ui/dibujos.dart` deja en `lib/ui/dibujos/` la semilla, los animales del santuario y el ciclo de vida.
- `lib/ui/dibujos_herbario.dart`, `dibujos_huerto.dart` y `dibujos_savia.dart` guardan las formas comunes, y en su carpeta están los escenarios, las plantas por nivel y los pintores de cada nivel.
- `lib/ui/ecosistema.dart` guarda la página, y `lib/ui/ecosistema/` los dibujos del claro y las escenas de la red y el equilibrio.
- `lib/ui/expedicion_diaria.dart` guarda la página del reto diario; al lado están la hoja del armario (`expedicion_diaria_armario.dart`), las preguntas (`expedicion_diaria_bancos.dart` y `expedicion_diaria_retos.dart`) y los botones y etiquetas (`expedicion_diaria_botones.dart`).

Ningún fichero de `lib/` pasa de 3000 líneas. Al partir uno se mueven declaraciones enteras, sin renombrarlas, para no cambiar lo que hace.

Los widgets se importan de `package:material_ui/material_ui.dart` (y de `package:cupertino_ui/cupertino_ui.dart` las traducciones de Cupertino), no de `package:flutter/material.dart`, que está obsoleto desde Flutter 3.50.

Cada laboratorio de mundo vive en su propio fichero, como parte de `lib/ui/laboratorio_zona.dart`: `lib/ui/laboratorio/reserva.dart` («Expedición Día y Noche»: el mapa de la reserva a cuatro horas, con linterna de noche y un cuaderno de campo que descubre si cada animal es diurno, nocturno, crepuscular o activo día y noche), `invernadero.dart` («Simulador de fotosíntesis»: luz, agua y CO₂, burbujas de oxígeno por minuto, el ingrediente que frena y un cuaderno con los resultados anotados) y `cuerpo.dart` («El escáner del cuerpo»: el niño a rayos X durmiendo, en reposo, tras comer o corriendo, con los latidos y las respiraciones por minuto, cada órgano encendido según trabaje poco, normal o mucho, cada aparato por separado con sus partes numeradas y animado —la sangre que va y vuelve, el diafragma, la comida que baja, los mensajes de los nervios, la orina— y un cuaderno que apunta cada actividad y, tras dormir y correr, saca la conclusión). La página común y la tarjeta de acceso siguen en `laboratorio_zona.dart`.

Los primeros planos que se ven con la lupa en los laboratorios de los juegos de clasificar se dibujan con código en `lib/ui/lupa_laboratorio.dart`, con un `part` por juego cuando crece (por ejemplo, `lupa_respiracion.dart` para «¿Cómo respira?»). Cuando el juego tiene lupa (`LupaLaboratorio.tiene`), el inspector (`lib/ui/dibujos_nuevos_juegos/inspector_laboratorio.dart`) la pone en grande y deja el ejemplar en miniatura en una esquina. Elige la disposición según el espacio: en pantallas anchas (desde 560 px), la lupa a la izquierda y las herramientas y la observación a la derecha; en móvil, las herramientas arriba, la lupa en medio y la observación debajo; y si falta altura, la lupa a un lado y el resto al otro, con desplazamiento.

**Si falta una ilustración, no se espera a tenerla.** `IlustracionEstatica` (`lib/ui/ilustracion_estatica.dart`) busca el WebP en `assets/` y, si no está, pinta el dibujo provisional hecho con código. Cada pieza que falte se apunta en [ilustraciones-pendientes.md](ilustraciones-pendientes.md), con su ruta y qué dibujar, y se añade a «Lo que falta por generar». Al llegar el WebP basta con copiarlo en su ruta.

Los hábitats de «Cada uno a su hogar» y las situaciones de «¿Cómo me siento?» cargan sus WebP desde `assets/ilustraciones/habitats/` y `assets/ilustraciones/emociones/`. Los criterios de estilo y formatos están en la [guía de ilustraciones](ilustraciones-pendientes.md).

## Preguntas sin pistas

Una respuesta tiene que salir de lo que el niño sabe, no de buscar la misma palabra o el mismo dibujo. Al escribir o cambiar un juego:

- **Tarjetas de respuesta.** En los juegos de clasificar llevan solo el nombre del grupo, sin subtítulo con la regla ni dibujo de un ejemplo (`opcionSinDibujo` en `lib/ui/opciones_sin_dibujo.dart`).
- **Descriptor del reto** (la línea bajo el nombre del espécimen). Describe lo que se observa sin nombrar la categoría ni sus palabras: «Bola rojiza que engorda bajo la tierra», no «Raíz redonda y rojiza».
- **Paneles de laboratorio y de información.** Muestran el resultado de la prueba sin decir la categoría («no tiene flores ni semillas», no «se reproduce por esporas»). Tampoco nombran la parada o el paso siguiente.
- **Enunciados.** No contienen la respuesta («Cuando respiras, el aire llega a los pulmones. ¿Cuál es su trabajo?» → «Toma el aire»). Un enunciado no debe adelantar la respuesta de la pregunta extra que viene después.
- **Frase de acierto antes de una pregunta extra.** Solo confirma lo acertado («¡Eso es! El pino es un árbol»), sin el porqué, si lo que viene después es justamente explicar el porqué. En el catálogo, un reto de tipo `lugar` puede encadenar varias preguntas tras colocarlo: `adaptacion` y, detrás, las de `masPreguntas`, que se hacen en orden.
- **Opción múltiple.** Los distractores son errores verosímiles que cometen los niños, no disparates, y de longitud parecida a la respuesta correcta. Cada uno explica por qué no es.
- **Ordenar.** Nada en pantalla muestra el orden correcto: ni pestañas ordenadas, ni títulos numerados, ni el primer paso como vista inicial. Las instrucciones tampoco enumeran las fases.
- **Simulaciones.** La guía de cada día pregunta qué necesita la planta; no dice qué control elegir. Tras un fallo, la frase sí puede explicar qué cambiar.

`test/datos/catalogo_reglas_test.dart` comprueba lo que se puede comprobar solo: la longitud de las respuestas, que las tarjetas de clasificar no lleven dibujo y que el descriptor no repita las palabras de su respuesta.

`test/ui/sin_pistas_test.dart` juega los 30 juegos en sus tres niveles y, justo antes de cada respuesta, mira lo que hay en pantalla:

- **eco:** una palabra de la pregunta que solo repite la opción correcta;
- **larga:** la respuesta correcta mide más de vez y media que la más larga del resto;
- **posición:** la respuesta correcta cae siempre en el mismo sitio.

Las respuestas nunca cambian de sitio, para no despistar: `BarajadorOpciones.ordenRespuestas` (`lib/reglas/resolver.dart`) da a cada pregunta un orden fijo calculado a partir de los identificadores de sus respuestas (no el del catálogo, donde la correcta suele ir la primera). Lo que cambia en cada partida es el orden de las preguntas: `BarajadorOpciones.ordenPreguntas` lo usan los juegos de clasificar (`lib/ui/juego.dart`), «¿Quién soy?», la carrera, «Cuida la reserva», los sentidos y la germinación; «¿Vivo o no vivo?» y «¿Cómo respira?» ya barajaban sus casos. Si solo una parte del nivel son preguntas sueltas, el nivel del catálogo lo marca con `barajarDesde` y `barajarHasta` (sin incluirla) y el resto mantiene su sitio; por ejemplo, la primera pregunta que explica cómo se juega o la última que repasa las anteriores. Los niveles con historia, camino o fases mantienen su orden. Las pruebas juegan en el orden del catálogo (`test/flutter_test_config.dart` apaga el barajado) y `test/ui/orden_preguntas_test.dart` comprueba el barajado. Al añadir un juego de preguntas sueltas, crea su partida con `ordenPreguntas`.

Hay casos legítimos («¿Cultivada o silvestre?» nombra las dos opciones, o en ordenar se ven los pasos ya colocados). Esos están revisados uno a uno en `test/ui/sin_pistas_permitidas.txt`; cualquier otro hace fallar el CI. Si la prueba falla, corrige el texto. Si de verdad es legítimo, mira el detalle y regenera la lista:

```bash
flutter test test/ui/sin_pistas_test.dart --dart-define=DETALLE_PISTAS=true
flutter test test/ui/sin_pistas_test.dart --dart-define=ACTUALIZAR_PISTAS=true
```

Revisa el diff de la lista antes de hacer commit: cada línea nueva es algo que has aceptado.

