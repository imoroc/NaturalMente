# Cómo subimos cambios

Una rama por tarea, desde `main`. El nombre lleva quién y qué: `david/mapa`, `alfredo/fichas-reserva`, `alejandro/android`.

Antes de abrir la PR:

- El texto nuevo es nuestro. Nada copiado de las guías de SM.
- Si el juego dice que no, la frase explica qué pasa. No vale «error», «incorrecto», «has fallado» ni «mal hecho».
- Si es una actividad nueva, se ve el curso orientativo y se puede abrir igual.
- Cada juego integra el check de acierto y la victoria con sonido/vibración mediante `FeedbackAcierto`, y presenta automáticamente `FinJuego` al terminar. Es obligatorio en todos sus niveles; sigue [la guía de feedback y cierre](docs/feedback-y-cierre.md) y las instrucciones de [AGENTS.md](AGENTS.md).
- Las preguntas finales cuentan para completar el nivel. El guardado se puede reintentar sin repetir puntuación ni recompensas, y las opciones de cierre funcionan en los tres niveles.
- La respuesta no se deduce buscando la misma palabra o el mismo dibujo: tarjetas de clasificar solo con el nombre del grupo, descriptores sin la categoría y distractores verosímiles de longitud parecida. Ver [preguntas sin pistas](docs/organizacion.md#preguntas-sin-pistas); `test/ui/sin_pistas_test.dart` lo comprueba en todos los juegos y niveles.
- Cada nivel tiene al menos 4 retos y, si se puede, alguna opción se repite para que el último no salga por descarte. Todo texto visible nuevo tiene su traducción en `content/en.json`. Si cambias una frase en español, cambia también su clave en `en.json`: `test/datos/traducciones_huerfanas_test.dart` avisa de las claves que ya no usa nadie.
- Si el juego da cromos, tiene su sitio en Explorar (`lib/ui/explorar/lugares_explorar.dart`).
- No aparece la Tierra como planeta, ni el universo, ni la Luna, ni el relieve, ni las rocas. El suelo de una planta no cuenta.
- El CI de GitHub pasa: «Análisis y pruebas», APK e «IPA sin firmar». Es la comprobación que vale: reparte todas las pruebas en tres máquinas a la vez y compila el APK y la IPA en paralelo, y «Análisis y pruebas» solo pasa si pasan el análisis y las tres partes. En local basta con `dart format lib test`, `dart analyze` sin avisos y las pruebas de lo que has tocado; el CI rechaza el código sin formatear o con avisos del análisis. En Windows fallan siempre las capturas de referencia: pon la etiqueta `capturas` en toda PR que cambie algo que se ve, y el CI las regenera y las sube a la rama. Si el cambio es solo visual, Diego lo ha mirado en un teléfono o en Chrome, también en un móvil estrecho.
- Si el cambio no cabe en `docs/contexto.md` o en `docs/organizacion.md`, se actualizan en la misma PR.
- Si falta una ilustración, se hace un dibujo provisional con código y se apunta en [docs/ilustraciones-pendientes.md](docs/ilustraciones-pendientes.md).
- En todo lo público (docs, fichas de tienda, política de privacidad, PR) el contacto es el correo de la universidad, nunca uno personal.

Revisa el dueño de esa parte (pantallas David, reglas Iván, fichas Alfredo, Android e iOS Alejandro, pruebas Diego). Hace falta una revisión. Iván une a `main` con «Squash and merge». Por eso, una rama que salió de otra PR ya fusionada choca al abrirla: se trae `main` a la rama (`git merge origin/main`), se resuelven los conflictos y se sube. Mejor fusionar las PR de una en una, en el orden en que se abrieron.

El mensaje del commit es una frase en español: `Añade la pista del camello en el polo.`
