# Aula, panel del profe y perfiles

La decisión y su alcance están en [decisiones.md](decisiones.md) (25 de noviembre de 2026). El plan completo, con las fases que faltan, está en [plan-aula.md](historial/plan-aula.md).

## Qué hay

| Pieza | Dónde | Qué hace |
| --- | --- | --- |
| Perfiles | `lib/datos/perfiles.dart`, `lib/ui/perfiles/` | «¿Quién juega?» se abre tocando a Natu en el inicio. Cada niño tiene su Natu (color del pañuelo, trajes y pose), un mote generado y su propio progreso. El primer perfil usa las claves de siempre. |
| Aula en la app | `lib/datos/aula/`, `lib/ui/aula/` | Juegos que el profe publica para el curso elegido, con caché para jugar sin conexión, cola de resultados pendientes y ranking por curso. |
| Tipos de reto | `lib/modelo/aula/juego_aula.dart` | Diez tipos (ver abajo), en el orden que quiera el profe. La validación es la misma en el panel y en la app. |
| Panel del profe | `lib/main_panel.dart`, `lib/panel/` | Web en Flutter: entrar, crear, publicar, ver resultados y apagar el ranking. La vista previa es la pantalla real del juego. La guía «¿Cómo funciona?» sale sola mientras el profe no tiene juegos. |
| Base de datos | `supabase/migrations/` | Tablas, permisos (RLS), llave mágica y ranking. |
| Pruebas de la base | `supabase/tests/aula_test.sql` | 61 comprobaciones de permisos, versiones, fotos, vínculos, sincronización y limpieza con pgTAP. |

Cada juego de Aula usa `FeedbackAcierto` y `FinJuego` como el resto. Las semillas se dan solo la primera vez que se completa cada versión del juego. La versión solo sube cuando el profe cambia el contenido de un juego ya publicado: los autoguardados de un borrador no cuentan. Su recorrido de cierre está en `test/ui/cierres_juegos_test.dart` (grupo `aula`).

## Tipos de reto

Un juego es una serie de **retos**, de cualquier tipo y en el orden que quiera el profe (`lib/modelo/aula/juego_aula.dart`, pantallas en `lib/ui/aula/retos_aula.dart`, editor en `lib/panel/editor_retos.dart`):

| Tipo | Qué hace el niño | Cómo se evalúa |
| --- | --- | --- |
| Elegir la respuesta | Toca una de 2 a 4 respuestas (texto o imagen) | Al tocar |
| Verdadero o falso | Decide si la frase es verdad | Al tocar |
| Clasificar en grupos | Lleva cada tarjeta (hasta 12) a su grupo (2 a 4) | Con «Comprobar» |
| Ordenar | Toca los pasos (3 a 8) en orden | Con «Comprobar» |
| Unir parejas | Une cada tarjeta con su pareja (2 a 8) | Cada pareja, al tocar |
| Completar la frase | Rellena los huecos `[así]` con palabras, algunas de más | Con «Comprobar» |
| Tocar en la imagen | Toca el sitio correcto de una foto (el profe marca hasta 5 zonas) | Al tocar |
| Adivinar el número | Escribe un número con el teclado | Con «Comprobar» |
| Formar la palabra | Ordena letras desordenadas | Con «Comprobar» |
| Tarjeta para leer | Lee un texto o una imagen | No se puntúa |

Todos usan `FeedbackAcierto`: mover piezas no es un acierto; fallar da la pista del profe sin avanzar; acertar muestra la explicación. Los juegos antiguos (opción múltiple o verdadero/falso) se leen igual.

## Jugadores en dispositivos compartidos

- **Límite:** caben 30 jugadores por dispositivo (móvil, tablet u ordenador). En total no hay límite.
- **Candado (opcional):** cada jugador puede poner en «Mi Natu» tres dibujos secretos (`lib/ui/perfiles/candado.dart`).
  - Se piden al abrir la app, al cambiar a ese jugador y al volver tras 5 minutos fuera.
  - La pantalla tapa toda la app sin cerrar la partida.
  - Si se olvidan, un mayor lo quita resolviendo una multiplicación.
  - El candado se guarda solo en ese dispositivo.
- **Quitar de este dispositivo** (si tiene llave): su progreso sigue en la nube. **Borrar para siempre**: borra también la nube.
- **Llave cambiada en otro dispositivo:** se detecta, sus partidas esperan y se pide la llave nueva, sin duplicar al niño.
- **Inactivos:** cada noche se borran los jugadores que llevan un año sin jugar y los dispositivos anónimos sin uso (`pg_cron`, `private.borrar_inactivos`).
- **Trajes de Aula:** «Birrete de la Clase» (3 juegos completados) y «Medalla del Aula» (10), por logro como los de los mundos.
- **Leer en voz alta:** en los ajustes, desactivado por defecto. Usa la voz del sistema (`flutter_tts`). Si el dispositivo no tiene voz, no hace nada.

## Panel: estado, fechas y ejemplos

- **Cómo va todo:** espacio de fotos y de base de datos frente al plan gratuito, niños y partidas de la semana. Avisa desde el 80 % y, con las fotos llenas (97 %), no deja subir más.
- **Fechas:** cada juego puede verse solo entre dos días. Las reglas de la base de datos ya los ocultan fuera de esas fechas.
- **Ejemplos:** «o empieza con un juego de ejemplo» abre una copia en borrador de uno de tres juegos (`lib/panel/ejemplos.dart`).

## Versión web

- **App para los niños:** https://naturalmente.pages.dev. **Panel del profe:** https://naturalmente-profe.pages.dev.
- **Publicación:** se publican solas al fusionar en `main` (`.github/workflows/web.yml`). Hacen falta los secretos `CLOUDFLARE_API_TOKEN` y `CLOUDFLARE_ACCOUNT_ID`.
- **Compilación:** la app se compila con WebAssembly, y si el navegador no lo admite, usa JavaScript.
- **Primera carga:** son unos 10 MB, que se guardan para las visitas siguientes. Mientras tanto se ve a Natu con «Cargando…» (`web/index.html`).
- **Sonido:** en web usa Web Audio (`lib/web/audio_web.dart`), con el mismo canal `naturalmente/audio` que Android. Los navegadores solo dejan sonar después del primer toque.
- **Fotos de Aula:** en web no se precargan con la caché del móvil; las guarda la caché del propio navegador.

## Pantallas en cualquier tamaño

En pantallas anchas (portátil, pizarra digital):
- el inicio usa dos columnas;
- Aula reparte los juegos en hasta 4 columnas;
- el juego pone la pregunta y las respuestas lado a lado.

Las pantallas de Aula, perfiles, candado y entrada del panel llevan una escena a pantalla completa, sin franjas vacías a los lados.

## Fondos, fotos, llave y progreso en varios dispositivos

- **Fondos**: hay 12 escenas dibujadas con código (`lib/ui/aula/escenas.dart`): pradera, bosque, selva, fondo del mar, playa, desierto, polo, montaña, otoño, granja, jardín y noche. Se adaptan a cualquier pantalla y no gastan datos. Además están las fotos de `assets/mundos` y las que suba el profe.
- **Fotos del profe**: el panel las reduce en el navegador a JPEG de 1600 px como máximo (unos 200 KB) y las sube a Supabase Storage, cada profe a su carpeta. La app las guarda en el dispositivo al abrir Aula, para jugar sin conexión. Al borrar un juego se borran sus fotos si ningún otro las usa. Con el plan gratuito (1 GB) caben unas 5.000.
- **Llave mágica**: en «¿Quién juega?» → «Cambiar mi Natu» → «Crear mi llave». En otra tablet: «Tengo una llave de otra tablet», se elige el mote y se tocan los tres dibujos y el número.
- **Sincronización**: con llave, el progreso de todos los dispositivos del niño se junta solo (`sincronizar_progreso`) al abrir la app, al volver a ella, al cambiar de jugador y al entrar en Aula. Lo automático no se repite antes de 15 minutos por jugador (`Aula.pausaSincronizacion`), para no gastar la cuota gratuita, y sin conexión no avisa de nada. En «Mi llave mágica», **Sincronizar progreso** lo hace a mano y dice si ha ido bien (`SincronizacionAutomatica` en `lib/ui/perfiles/sincronizacion_automatica.dart`). Lo conseguido se suma y las semillas se cuentan por dispositivo, sin duplicar nada. La ropa y el curso siguen el último cambio. Las pruebas están en `test/datos/sincronizacion_test.dart` y en pgTAP.
- **Pantallas adaptables**: en tablets apaisadas y en web, el juego pone la pregunta a un lado y las respuestas al otro, y Aula muestra los juegos en dos o tres columnas.
- **Privacidad**: `web/privacidad.html`, publicada con el panel en `/privacidad.html`.

## Probarlo en local

Hace falta Docker en marcha.

```bash
npx supabase start          # levanta Postgres, Auth y Storage y aplica las migraciones
npx supabase test db        # pruebas de permisos
npx supabase status         # URL, clave publicable y clave de servicio locales
```

Crear al profesor de prueba. El script imprime su usuario y una contraseña de cuatro palabras:

```bash
SUPABASE_URL=http://127.0.0.1:54321 SUPABASE_SERVICE_ROLE_KEY=<SERVICE_ROLE_KEY> \
  node supabase/scripts/crear_profesor.mjs --usuario profe.prueba --nombre "Profe de prueba"
```

Panel y app contra el Supabase local:

```bash
flutter run -d chrome --web-port 5800 -t lib/main_panel.dart \
  --dart-define=SUPABASE_URL=http://127.0.0.1:54321 --dart-define=SUPABASE_ANON_KEY=<PUBLISHABLE_KEY>

flutter run --dart-define=SUPABASE_URL=http://10.0.2.2:54321 --dart-define=SUPABASE_ANON_KEY=<PUBLISHABLE_KEY>
```

En el emulador de Android, `10.0.2.2` es el ordenador. Sin los `--dart-define`, la app funciona igual y Aula dice que no está disponible.

Prueba de la app contra la base real:

```bash
SUPABASE_PRUEBAS_URL=http://127.0.0.1:54321 SUPABASE_PRUEBAS_ANON=<ANON_KEY> \
SUPABASE_PRUEBAS_SERVICE=<SERVICE_ROLE_KEY> flutter test test/integracion
```

## Puesta en marcha (hecha)

El proyecto de Supabase está en la región de Frankfurt, con las migraciones aplicadas, los inicios de sesión anónimos activados y la cuenta del profesor creada. La app y el panel se publican solos al fusionar en `main` (`.github/workflows/web.yml`), con `SUPABASE_URL` y `SUPABASE_ANON_KEY` como variables del repositorio. `supabase-despierto.yml` evita que el plan gratuito se pause tras 7 días sin uso.

Para repetirlo en otro proyecto:

1. Crear el proyecto en la región **Frankfurt (eu-central-1)** y aplicar las migraciones con `npx supabase link` y `npx supabase db push --remote`.
2. En Authentication, activar los inicios de sesión anónimos. Los botones «Entrar con Microsoft» y «Entrar con Google» del panel solo funcionan si además se registran las apps en Azure y Google Cloud y se añade la URL del panel a las redirecciones.
3. Crear la cuenta del profesor con `crear_profesor.mjs` usando la clave de servicio. Esa clave no se sube nunca al repositorio ni se pega en ningún chat.
4. Guardar `SUPABASE_URL` y `SUPABASE_ANON_KEY` (la clave publicable) como variables del repositorio, y `CLOUDFLARE_API_TOKEN` y `CLOUDFLARE_ACCOUNT_ID` como secretos.
5. Compilar la app de las tiendas con los mismos `--dart-define`.

Si el profesor olvida la contraseña: `node supabase/scripts/crear_profesor.mjs --usuario <usuario> --regenerar`.

## Qué datos se guardan

- **De cada niño:** el mote (animal y adjetivo), el color de su Natu, su traje y pose, su curso y sus resultados en Aula (aciertos por pregunta y fecha).
- **De cada dispositivo:** un usuario anónimo.
- **Nada más:** ni nombres, ni correos, ni fechas de nacimiento, ni fotos.
- **Al borrar un jugador** en «¿Quién juega?», se borra primero su perfil de la nube, con sus resultados en cascada, y después lo del dispositivo. Sin conexión no se borra nada y se avisa, para que no queden datos sin dueño.

La llave para recuperar un perfil se guarda cifrada (bcrypt) y no se puede leer desde la app. La política de privacidad está publicada en `/privacidad.html` (`web/privacidad.html`). Antes de publicar en las tiendas falta rellenar las fichas de datos de Google Play (Data safety) y de Apple (etiquetas de privacidad) con lo que dice esta sección.

## Capturas de referencia

Las capturas de `test/ui/goldens/` se generan en Linux, con la misma versión de Flutter que el CI. En Windows las fuentes se pintan distinto y esas pruebas fallan siempre. Si un cambio las altera, pon la etiqueta `capturas` en el PR y el workflow `capturas.yml` las regenera y las sube a la rama.
