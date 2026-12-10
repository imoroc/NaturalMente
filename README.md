<div align="center">

<img src="assets/icono/icono.png" alt="Natu, guía de NaturalMente" width="110" />

# NaturalMente

**Ciencias de la Naturaleza interactivas para Educación Primaria (1.º a 6.º curso)**

[![Flutter](https://img.shields.io/badge/Flutter-Stable-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Web](https://img.shields.io/badge/Web-naturalmente.pages.dev-F38020?logo=cloudflare&logoColor=white)](https://naturalmente.pages.dev)
[![Plataformas](https://img.shields.io/badge/Plataformas-Android%20%7C%20iOS%20%7C%20Web-2E7D32)](#comandos-de-desarrollo-y-compilación)
[![Modo](https://img.shields.io/badge/Arquitectura-Sin%20conexi%C3%B3n%20%C2%B7%20Ni%C3%B1os%20sin%20cuentas-15803D)](#arquitectura-del-proyecto)

</div>

---

## Descripción general

**NaturalMente** es una aplicación educativa de Ciencias de la Naturaleza para niños y niñas de Educación Primaria (**6 a 12 años**), desarrollada en **Flutter** con una única base de código para **Android**, **iOS** y el **navegador** (https://naturalmente.pages.dev, pensada también para el proyector y la pizarra digital). Todos los minijuegos funcionan **sin conexión** y sin cuentas, sin anuncios y sin recoger datos personales de los niños. La sección opcional **Aula** se conecta a Supabase (alojado en la UE) para mostrar los juegos que crea el profesor y un ranking por curso. Los niños aparecen solo con un mote generado y su Natu, y varios pueden compartir un dispositivo con su propio perfil. El profesor crea esos juegos desde un panel web (https://naturalmente-profe.pages.dev). Ver [`docs/aula.md`](docs/aula.md).

Guiados por **Natu**, los alumnos exploran **3 mundos**, recorren **30 actividades interactivas**, cada una con **3 niveles de dificultad adaptados por ciclo** (`Fácil · 1.º-2.º`, `Medio · 3.º-4.º` y `Difícil · 5.º-6.º`), que suman **90 combinaciones de actividad y nivel**, y coleccionan **99 cromos** con curiosidades científicas en su álbum personal. En la pestaña **Explorar** de cada mundo, cada juego despierta un habitante de un paisaje vivo.

### Principios de diseño pedagógico y técnico

- **Aprendizaje sin frustración**: cuando el alumno se equivoca, la app nunca utiliza palabras punitivas (*«error»*, *«incorrecto»*, *«has fallado»*, *«mal hecho»*). En el primer intento fallido ofrece una observación razonada sobre lo elegido; en el segundo intento aporta una pista directa para guiar hacia la respuesta.
- **Progresión real por ciclo escolar**:
  - **Fácil (1.º-2.º)**: identificación visual directa, vocabulario cercano y mecánicas accesibles.
  - **Medio (3.º-4.º)**: ampliación de elementos y preguntas de comprensión tras resolver cada reto.
  - **Difícil (5.º-6.º)**: vocabulario científico de tercer ciclo (vertebrados e invertebrados, fotosíntesis, aparatos y sistemas, cigoto y multiplicación celular) y retos de razonamiento.
- **Contenido y traducciones**: el catálogo [`content/catalog.json`](content/catalog.json) reúne las fichas y la configuración de las actividades; [`content/en.json`](content/en.json) contiene sus traducciones al inglés. Los módulos de reglas (`lib/reglas/`) y las pantallas (`lib/ui/`) consumen esos datos. Las mecánicas especializadas también generan algunos mensajes de estado desde su propio código.
- **Preguntas sin pistas**: la respuesta sale de lo que el niño sabe, no de buscar la misma palabra o el mismo dibujo. Las tarjetas de clasificar llevan solo el nombre del grupo, los distractores son errores verosímiles y las reglas automáticas del catálogo lo vigilan (ver [`docs/organizacion.md`](docs/organizacion.md#preguntas-sin-pistas)).
- **Ilustración vectorial e interactividad propia**: escenarios, laboratorio de germinación, modelo anatómico con colocación por arrastre o toque (*drag & drop* + *tap*) y visor de etapas de la vida renderizados mediante `CustomPainter` en Flutter.

---

## Mundos, actividades y niveles

| Mundo | Actividad | Mecánica principal | Fácil (1.º-2.º) | Medio (3.º-4.º) | Difícil (5.º-6.º) | Cromos (101) |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| **La reserva**<br>*(Animales)* | **Cada uno a su hogar** (`hogar`) | Clasificación de animales en su hábitat y adaptaciones al medio | 4 hábitats y 6 animales (*camello, delfín, pingüino, oso, ardilla, sardina*) | 6 hábitats (+ *selva, río*) y 6 animales (+ *rana, tucán*) con pregunta de adaptación | 6 ecosistemas y 7 animales (+ *pulpo*, invertebrado marino) con preguntas de clasificación científica | 7 |
| **La reserva**<br>*(Animales)* | **¿Huevo o barriga?** (`nacimiento`) | Separar animales por cómo nacen y ordenar ciclos de vida, por arrastre o toque | 6 animales al *huevo* o a la *barriga de su madre* (*pingüino, tucán, rana · camello, delfín, oso*) | Ciclos de la *rana* y la *mariposa* en 4 pasos + pregunta de comprensión por ciclo | Metamorfosis de la *rana* en 5 fases y de la *mariposa* (larva, pupa, adulto) + preguntas de razonamiento (anfibio, en qué se parecen) | 3 |
| **La reserva**<br>*(Animales)* | **Picos, dientes y huellas** (`dieta`) | Investigar cada animal con lupa dental, probador de picos y molde de huellas | Herbívoro, carnívoro u omnívoro (*ciervo, lobo, jabalí, conejo, lince, oso pardo*) | Cómo consigue el alimento según pico, dientes y patas (*águila, garza, ardilla, búho, pato cuchara, castor*) | Cómo se desplaza según la huella y la pata + pregunta extra | 3 |
| **La reserva**<br>*(Animales)* | **Grupos de animales** (`grupos`) | Clasificar con visor de rayos X, lupa de piel, contador de patas y termómetros | Vertebrado o invertebrado (6 animales) | Grupos de vertebrados (*mamíferos y aves, reptiles y anfibios, peces*) | Sangre caliente o sangre fría: medir a distintas horas y leer la gráfica + pregunta extra | 3 |
| **La reserva**<br>*(Ecosistemas)* | **Monta el ecosistema** (`ecosistemas`) | Montar un claro del bosque y verlo funcionar | Dar a la hierba, el conejo y el zorro lo que necesitan | Dibujar la red de quién se come a quién, con descomponedores | Predecir qué pasa tras cinco sucesos, entre ellos una especie invasora (el visón americano), y verlo en una gráfica de dos años | 3 |
| **La reserva**<br>*(Seres vivos)* | **¿Vivo o no vivo?** (`vivo`) | Detective de la vida: observar y razonar si algo está vivo | Un parque en el que se hace pasar el tiempo para encontrar lo vivo | 8 cosas que despistan (*semilla, coral, levadura, seta, fuego, robot, cristal de sal, nube*): ¿vivo o no vivo? | 8 muestras al microscopio (enfocar y aumentar) en 6 opciones: los cinco reinos o «no es un ser vivo» | 3 |
| **La reserva**<br>*(Animales y conservación)* | **Cuida la reserva** (`cuida-reserva`) | Proteger el bosque y el río, clasificar residuos y conocer especies amenazadas | Recoger residuos de una escena natural | Separar residuos en cuatro contenedores | Identificar amenazas y medidas de protección para cuatro especies | 3 |
| **La reserva**<br>*(Animales)* | **¿Cómo respira?** (`respiracion`) | Relacionar animales con sus órganos o mecanismos de respiración | Distinguir animales que respiran aire o bajo el agua | 5 animales: también la respiración por la piel (*lombriz*) y las branquias del *pulpo* y el *cangrejo* | Identificar mecanismos como las tráqueas y la respiración cutánea | 3 |
| **La reserva**<br>*(Animales)* | **¿Quién soy?** (`quien-soy`) | Adivinar animales a partir de pistas sobre su aspecto y su forma de vivir | Identificar mamíferos, aves y peces con tres opciones ilustradas | Relacionar pistas con alimentación, desplazamiento y nacimiento | Clasificar vertebrados e invertebrados con una clave dicotómica | 3 |
| **La reserva**<br>*(Animales)* | **Carrera de relevos** (`carrera`) | Colocar a cada corredor en el tramo donde mejor se mueve y correr el relevo contra un equipo rival | Tres tramos: cielo, prado y agua | Cinco tramos: volar, trepar, saltar, reptar y nadar | Con la lupa solo se ve una parte del cuerpo: ¿para qué movimiento sirve? | 3 |
| **El invernadero**<br>*(Plantas)* | **Laboratorio de germinación** (`germinacion`) | Investigar la semilla: qué hay dentro, qué necesita para germinar y cómo crece bajo tierra | Remojar, pelar y abrir una judía para encontrar la plantita y sus reservas | Hacer de detective en el huerto: buscar pistas, mirar bajo la tierra con la lupa y arreglar cada maceta (agua, aire, calor, profundidad; la luz no hace falta) | Predecir en un germinador de cristal hacia dónde crece la raíz al girar el bote y cuánto crecen plantitas con y sin cotiledones + preguntas sobre la siembra y la fotosíntesis | 3 |
| **El invernadero**<br>*(Plantas)* | **Herbario desmontable** (`herbario`) | Montar plantas pieza a pieza y ponerlas a prueba en su sitio para descubrir para qué sirve cada parte | Una parte cada vez contra el viento, una cabra y la sombra | Diseñar una planta para el desierto, la charca y la alta montaña | Plantas reales con truco: dónde viven y qué parte se lo permite | 5 |
| **El invernadero**<br>*(Plantas)* | **Árbol, arbusto o hierba** (`plantas`) | Llevar plantas del entorno a su grupo | Árbol o hierba (*encina, chopo, césped, amapola*) | Árbol, arbusto o hierba | Además, cultivada o silvestre | 3 |
| **El invernadero**<br>*(Plantas)* | **Polen y semillas viajeras** (`polinizacion`) | Lupa floral, túnel de viento y agua y vuelo de la abeja | Partes de la flor (*cáliz y corola, estambres, pistilo*) | Cómo viaja cada semilla (*viento, agua, animales*) | Con fruto, con piñas o con esporas + pregunta extra | 3 |
| **El invernadero**<br>*(Plantas)* | **Los árboles y las estaciones** (`estaciones`) | Rueda de estaciones, lupa de hojas y climograma | Hoja caduca o perenne (6 árboles) | Forma y textura de la hoja (ancha, dura con cera, aguja) | A qué bosque pertenece cada árbol según el clima + pregunta extra | 3 |
| **El invernadero**<br>*(Plantas)* | **Del huerto a la mesa** (`huerta`) | La planta entera, de la raíz a las semillas, con lo que se cosecha iluminado | La cosecha: ponerle nombre a lo que cosechamos (raíz, tallo, hoja, flor o fruto); al fallar se ilumina dónde está esa parte | El puesto del mercado: abrir el alimento, mirarlo por dentro y nombrar la parte (el pimiento es fruto, la patata tallo, la cebolla hojas…) | De la planta al producto: elegir la planta, tocar la parte y explicar cómo se fabrica (pan, aceite, azúcar, madera, algodón, infusión) | 3 |
| **El invernadero**<br>*(Plantas)* | **El viaje de la savia** (`savia`) | Experimentos sobre cómo viajan el agua y el alimento por dentro de la planta | Regar la planta mustia, seguir al agua y predecir el clavel teñido | Cortar el apio, el clavel partido y la bolsa que se empaña | Llevar agua y azúcar por xilema y floema, el anillado y los gases de día y de noche | 4 |
| **El invernadero**<br>*(Plantas)* | **Memoria de las plantas** (`memoria-plantas`) | Juego de memoria que empareja dibujos con funciones de la planta | 6 cartas sobre partes de la planta y sus funciones | 10 cartas sobre polinización, savia y hojas | 12 cartas sobre nutrición y reproducción vegetal | 3 |
| **El invernadero**<br>*(Plantas)* | **La película de la planta** (`pelicula`) | Poner cada fotograma de la vida de la planta en su sitio | Tres fotogramas: semilla, brote y planta | Cinco fotogramas: germina, crece, florece y da fruto | Plantas sin semillas: patata, fresera, tulipán y geranio | 3 |
| **El invernadero**<br>*(Plantas)* | **El laboratorio de la luz** (`oscuras`) | Montar un experimento, observar a la planta y explicar qué ha pasado | Montar un experimento justo con dos macetas, regarlas con una regadera de verdad, observar y explicar por qué la más alta no es la más sana | La caja laberinto: dibujar con el dedo por dónde sube el tallo hacia la luz | La elodea: mover la lámpara y ver cómo cambian sus burbujas, explicar por qué, aplicarlo a un lago y montar la fábrica de la hoja | 3 |
| **El cuerpo**<br>*(Cuerpo humano)* | **Cada pieza en su sitio** (`piezas`) | Atlas anatómico interactivo: arrastrar o tocar órganos hacia su cavidad | 4 órganos en 3 zonas: *cerebro* (Cabeza), *corazón* y *pulmones* (Pecho) y *estómago* (Abdomen) | 5 piezas en 4 zonas (+ *músculos y huesos* en Extremidades) + reto de función | 6 piezas (+ *intestinos* en Abdomen) + preguntas sobre aparatos y sistemas del cuerpo humano | 7 |
| **El cuerpo**<br>*(Cuerpo humano)* | **El viaje de la comida** (`digestion`) | Llevar un bocado por el aparato digestivo tocando el cuerpo, los botones o arrastrándolo | *Boca* y *barriga*, con tres mordiscos para masticar y el pulmón como despiste | 4 paradas (*boca, esófago, estómago, intestino*) con pulmones y corazón como despistes + pregunta final | 5 partes (+ *intestino delgado y grueso*) + qué pasa en cada parada (*bolo, quimo, absorción, heces*) | 3 |
| **El cuerpo**<br>*(Cuerpo humano)* | **Así empieza una vida** (`vida`) | Ruta de retos: línea de la vida, útero mes a mes, elegir, clasificar, división del cigoto y preguntas | 5 retos: *la historia de un bebé, los nueve meses, qué necesita al nacer, el ombligo y la primera respiración* | 6 retos: *del cigoto al bebé, mes a mes, la placenta y el cordón, el primer año, las etapas de la vida y su comida* | 8 retos: *gametos, 23 + 23 cromosomas, división del cigoto, células especializadas, embrión y feto, la placenta como filtro, el parto y una sola célula* | 3 |
| **El cuerpo**<br>*(Cuerpo humano)* | **Los cinco sentidos** (`sentidos`) | Laboratorio con pruebas de verdad sobre los sentidos y el sistema nervioso | Con un antifaz, llevar cada cosa a la parte del cuerpo que la nota | Peligros que avisan, la prueba de la nariz tapada y la del compás en la piel | La prueba de la regla (tiempo de reacción), el camino del aviso, el reflejo y el punto ciego | 3 |
| **El cuerpo**<br>*(Cuerpo humano)* | **Un plato que cuida** (`plato`) | Llevar alimentos a su sitio, por arrastre o toque, mientras se llena la bandeja | Merienda «para cada día» o «de vez en cuando» (*manzana, bollo, yogur, chuches, bocadillo, refresco*) | Llenar el plato por partes: mitad verduras y frutas, un cuarto proteínas, un cuarto cereales | Leer etiquetas (azúcar, sal y grasa en 100 g) + comparar con otro producto | 3 |
| **El cuerpo**<br>*(Cuerpo humano)* | **Un día con Natu** (`habitos`) | Elegir qué hace Natu en cada momento del día y ver cómo cambian sus medidores | Un día de 7:30 a 20:30 y repaso de la noche | Repartir la tarde, cenar y elegir la hora de dormir | Buscar en un diario la causa de un día malo y ajustar una semana | 3 |
| **El cuerpo**<br>*(Cuerpo humano)* | **Las defensas del cuerpo** (`cuidados`) | Descubrir los microbios y cómo se defiende el cuerpo | Buscar microbios con la lupa, lavarse las manos y estornudar en el codo | Una herida: limpiarla, cerrarla con plaquetas y cazar microbios con glóbulos blancos; y una emergencia: proteger, avisar al 112 y socorrer | Una gripe en clase: predecir, elegir medidas y poner vacunas | 3 |
| **El cuerpo**<br>*(Cuerpo humano)* | **El viaje de la sangre** (`organos`) | Seguir a la sangre por el cuerpo: el corazón, el circuito y los aparatos que trabajan en equipo para la nutrición | Buscar el corazón con el fonendo y predecir cómo late al dormir, andar y correr + 2 preguntas | Llevar un glóbulo rojo por el circuito, cargar y soltar oxígeno y dióxido de carbono, y mover el diafragma al respirar | Paradas en pulmones, intestino, riñón y músculo: qué recoge o deja la sangre y a qué aparato pertenece cada órgano + preguntas sobre los riñones y el sudor | 3 |
| **El cuerpo**<br>*(Cuerpo humano)* | **¿Cómo me siento?** (`emociones`) | Reconocer emociones en situaciones cotidianas y pensar cómo apoyar a otras personas | Alegría, tristeza, enfado y miedo | Añadir vergüenza y nervios | Identificar emociones ajenas y elegir formas de ayudar | 3 |

| **El cuerpo**<br>*(Cuerpo humano)* | **Explora el cuerpo** (`linterna`) | Mover un visor que amplía y señalar la parte que se pide; lo encontrado queda rotulado | Con lupa: 16 partes del cuerpo y de la cara | Rayos X: huesos y articulaciones, qué órgano protege cada hueso y un brazo que se dobla para ver el bíceps, el tríceps y los tendones | Microscopio: 14 partes de la célula y niveles de organización | 3 |
---

## Arquitectura del proyecto

El proyecto organiza el contenido curricular y sus traducciones, los modelos de dominio, la lógica de las actividades y la capa de presentación. El catálogo concentra los datos reutilizables; las mecánicas especializadas también pueden generar mensajes específicos desde sus módulos de reglas o de interfaz.

```mermaid
flowchart LR
  subgraph Datos["1. Contenido y Persistencia"]
    JSON["content/catalog.json\n(Fichas y actividades)"]
    EN["content/en.json\n(Traducciones al inglés)"]
    PREFS["SharedPreferences\n(Progreso y preferencias locales)"]
  end

  subgraph Dominio["2. Modelo y Acceso a Datos"]
    CAT["lib/datos/catalogo.dart"]
    PROG["lib/datos/progreso.dart"]
    IDIOMA["lib/idiomas/idioma.dart"]
    MOD["lib/modelo/\n(Zona, Actividad, Ficha, Herbario)"]
  end

  subgraph Reglas["3. Reglas y lógica de las actividades"]
    RES["lib/reglas/\n(Evaluación y resolución específica)"]
  end

  subgraph Interfaz["4. Interfaz Gráfica (Flutter UI)"]
    MAPA["lib/ui/mapa.dart\n(Mundos, Aula, reto y álbum de 99 cromos)"]
    ZONA["lib/ui/zona.dart y lib/ui/explorar/\n(Jugar y Explorar en cada mundo)"]
    JUEGO["lib/ui/juego.dart y módulos específicos\n(30 actividades · 90 combinaciones de actividad y nivel)"]
    DIB["lib/ui/dibujos.dart y módulos de ilustración\n(CustomPainters e ilustraciones)"]
  end

  JSON --> CAT
  EN --> IDIOMA
  PREFS <--> PROG
  PREFS <--> IDIOMA
  CAT --> MOD
  MOD --> RES
  MOD --> Interfaz
  PROG --> Interfaz
  IDIOMA --> Interfaz
  RES --> JUEGO
  DIB --> JUEGO
  DIB --> MAPA
```

### Flujo de navegación y aprendizaje

```mermaid
flowchart TD
  A["Mapa principal (MapaPage)\nProgreso por nivel · Álbum (99 cromos) · Aula"] --> B["Pantalla de Mundo (ZonaPage)\nLa reserva · El invernadero · El cuerpo"]
  A --> C["Álbum de Cromos\nFiltro por mundo · Estado bloqueado/desbloqueado · Curiosidades"]
  B --> D["Selector de dificultad\nFácil (1.º-2.º) · Medio (3.º-4.º) · Difícil (5.º-6.º)"]
  D --> E["Actividad interactiva\nArrastrar / Tocar / Experimentar / Ordenar"]
  E -->|1.º fallo| F["Observación contextual razonada"]
  E -->|2.º fallo| G["Pista pedagógica directa de Natu"]
  F --> E
  G --> E
  E -->|Acierto| H["Pregunta de comprensión (Medio/Difícil)\ny Cuaderno de Natu"]
  H --> I["Nivel superado\nSe guarda estrella y se desbloquean cromos del nivel"]
  I --> C
```

---

## Estructura de carpetas y responsabilidades

| Ruta | Propósito | Responsable |
| :--- | :--- | :--- |
| [`lib/ui/`](lib/ui/) | Pantallas, navegación, animaciones e ilustraciones vectoriales (`CustomPainter`) | David |
| [`lib/reglas/`](lib/reglas/) | Evaluación de respuestas, progresión de pistas y barajado sin repetir posición (sin widgets) | Iván |
| [`lib/datos/`](lib/datos/) y [`lib/modelo/`](lib/modelo/) | Carga de `catalog.json`, modelos inmutables y persistencia local de estrellas y cromos | Alfredo / Equipo |
| [`content/`](content/) | Catálogo de juegos, textos pedagógicos (`catalog.json`) y mapa de cobertura (`cobertura.md`) | Alfredo |
| [`lib/ui/dibujos.dart`](lib/ui/dibujos.dart) y [`assets/icono/`](assets/icono/) | Ilustraciones vectoriales de personajes (`Natu`, animales) e icono de la aplicación | David |
| [`test/`](test/) | Pruebas unitarias de catálogo/reglas (`test/datos/`) y pruebas de integración de UI (`test/ui/`) | Diego |
| [`android/`](android/) e [`ios/`](ios/) | Configuración nativa, identificador (`com.naturalmente.naturalmente`), iconos y firmas | Alejandro |
| [`web/`](web/) | App en el navegador (https://naturalmente.pages.dev), pantalla de carga, iconos y política de privacidad | Equipo |
| [`lib/ui/explorar/`](lib/ui/explorar/) | Paisaje de Explorar: un sitio por juego en cada mundo | Equipo |
| [`lib/ui/aula/`](lib/ui/aula/), [`lib/datos/aula/`](lib/datos/aula/) y [`lib/ui/perfiles/`](lib/ui/perfiles/) | Aula, ranking, «¿Quién juega?», llave mágica y candado | Equipo |
| [`lib/panel/`](lib/panel/) y [`lib/main_panel.dart`](lib/main_panel.dart) | Panel web del profesor (https://naturalmente-profe.pages.dev) | Equipo |
| [`supabase/`](supabase/) | Base de datos de Aula: migraciones, permisos (RLS), pruebas pgTAP y script para crear al profesor | Equipo |
| [`tool/`](tool/) y [`.github/workflows/`](.github/workflows/) | Generador de iconos web y CI: pruebas, compilaciones, publicación web y capturas de referencia | Equipo |
| [`docs/`](docs/) | Documentación de contexto, organización, decisiones de alcance y diseño de juegos | Todos |

### Documentación adicional en `docs/`

- **[`docs/contexto.md`](docs/contexto.md)**: objetivos de la asignatura, adecuación curricular y criterios pedagógicos.
- **[`docs/organizacion.md`](docs/organizacion.md)**: estructura del proyecto, reparto de tareas, idiomas, apariencia, Explorar y la guía de **preguntas sin pistas**.
- **[`docs/decisiones.md`](docs/decisiones.md)**: registro fechado de decisiones de alcance. Si algo choca con otro documento, manda este.
- **[`docs/feedback-y-cierre.md`](docs/feedback-y-cierre.md)**: cómo integra cada juego el check de acierto y la pantalla final (obligatorio).
- **[`docs/aula.md`](docs/aula.md)**: Aula, panel del profesor, perfiles, llave mágica, sincronización y versión web.
- **[`docs/ilustraciones-pendientes.md`](docs/ilustraciones-pendientes.md)**: estilo, formatos y referencias de las ilustraciones de los juegos.
- **[`docs/juegos.md`](docs/juegos.md)**: banco de ideas de juegos por mundo y ciclo (lo que hay ahora está en la tabla de arriba).
- **`docs/plan-*.md`**: planes y registros de comprobación de cada mejora ya hecha (herbario, ecosistemas, apariencia, Aula…). Se conservan como historia.

---

## Requisitos previos e instalación

Para la app sin Aula no hace falta ninguna base de datos ni servidor externo. Basta con disponer de **Flutter** y, según dónde se quiera ejecutar, **Google Chrome** o el **SDK de Android**. Para Aula y el panel del profesor, consulta [`docs/aula.md`](docs/aula.md).

1. **Git** instalado en el sistema.
2. **Flutter SDK** (canal `stable`, con Dart `^3.13.5`). Guía oficial: [docs.flutter.dev/install](https://docs.flutter.dev/install).
3. Añadir la carpeta `bin` de Flutter al `PATH` del usuario. En PowerShell para la sesión actual:

   ```powershell
   $env:Path = "C:\Users\TU_USUARIO\flutter\bin;" + $env:Path
   ```

4. **Google Chrome** (para depuración rápida en web) o **Android Studio / Android SDK** (para emulador Android o generación de APK/AAB). En macOS, **Xcode** para compilar en iOS.

Verifica el entorno ejecutando:

```powershell
flutter doctor
```

Si es la primera vez que usas el SDK de Android en el equipo, acepta las licencias:

```powershell
flutter doctor --android-licenses
```

---

## Comandos de desarrollo y compilación

Desde la raíz del repositorio:

### 1. Instalar dependencias, analizar código y ejecutar tests

```powershell
flutter pub get
dart analyze
flutter test
```

- `flutter pub get`: descarga las dependencias declaradas en [`pubspec.yaml`](pubspec.yaml).
- `dart analyze` / `flutter analyze`: comprueba el tipado estático y las reglas de estilo (`flutter_lints`).
- `flutter test`: ejecuta las pruebas del catálogo y las reglas, los recorridos de cierre de las 30 actividades en sus tres niveles y los flujos de progreso, guardado y accesibilidad.

### 2. Ejecutar la aplicación en local

Para lanzarla rápidamente en **Chrome** durante el desarrollo:

```powershell
flutter run -d chrome
```

*(Con la app en marcha: pulsa `r` para recarga rápida, `R` para reinicio completo y `q` para salir).*

Para lanzarla en un **emulador de Android** o dispositivo conectado por USB:

```powershell
flutter emulators
flutter emulators --launch <id_emulador>
flutter devices
flutter run -d android
```

### 3. Versión web y panel del profesor

```powershell
flutter build web --release --wasm -o build/app_web
flutter build web --release -t lib/main_panel.dart -o build/panel
```

Al fusionar en `main`, el workflow [`web.yml`](.github/workflows/web.yml) compila los dos y los publica en Cloudflare Pages. Para que Aula funcione hay que pasar `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_ANON_KEY=…` (ver [`docs/aula.md`](docs/aula.md)).

### 4. Capturas de referencia

Las capturas de `test/ui/goldens/` se generan en Linux. Si un cambio visual las altera, pon la etiqueta `capturas` en el PR: el workflow [`capturas.yml`](.github/workflows/capturas.yml) las regenera, las sube a la rama y vuelve a lanzar el CI. En Windows esas pruebas fallan siempre por cómo se pintan las fuentes.

### 5. Generar paquetes de distribución (Release)

Para compilar, instalar y abrir una versión optimizada en el Android conectado,
desde Bash (Linux/macOS, con Flutter y el SDK de Android):

```bash
./run-android-release.sh
# Si hay varios dispositivos:
./run-android-release.sh ID_DEL_DISPOSITIVO
```

El [script](run-android-release.sh) usa `--release`, compila solo para la
arquitectura del dispositivo, elimina iconos sin usar, ofusca Dart y separa sus
símbolos. Flutter activa R8 y la reducción de recursos en release. Permite
configurar `FLUTTER_BIN`, `ANDROID_HOME` (o `ANDROID_SDK_ROOT`) y `ANDROID_DEVICE`.
Busca Flutter en `PATH` y, si no está, en `.fvm/flutter_sdk`,
`${XDG_DATA_HOME:-$HOME/.local/share}/flutter`, `~/develop/flutter` y `~/flutter`,
en ese orden. Instala el SDK en una carpeta persistente, fuera de `/tmp`.
Para otra ubicación, usa `FLUTTER_BIN=/ruta/al/flutter/bin/flutter ./run-android-release.sh`.
Instala mediante `adb install -r`, conservando el progreso; si falla por firma o
versión, termina sin desinstalar ni borrar datos.

Cada ejecución guarda el APK, los símbolos Dart y los mapas R8 disponibles en
una carpeta propia bajo `build/android-release/`. Conserva esa carpeta para
interpretar errores de esa compilación; `flutter clean` elimina `build/`.
La configuración actual de Gradle firma release con la clave de desarrollo.
Esta versión permite probar las optimizaciones de producción, pero publicar en
Google Play requiere configurar la firma de producción y generar un AAB.

- **APK de Android** (para instalar directamente en un dispositivo o compartir el archivo):

  ```powershell
  flutter build apk
  ```
  *(Salida generada en `build/app/outputs/flutter-apk/app-release.apk`).*

- **Android App Bundle** (formato oficial para publicar en Google Play):

  ```powershell
  flutter build appbundle
  ```

- **Archivo IPA para iOS** (requiere macOS con Xcode):

  ```powershell
  flutter build ipa
  ```

---

<div align="center">
  <sub>Identificador de paquete: <code>com.naturalmente.naturalmente</code> · Nombre de la aplicación: <strong>NaturalMente</strong></sub>
</div>

### Idioma de la app

El menú **Ajustes de Natu**, situado en la cabecera del mapa principal, permite elegir **Español** o **English** y activar o desactivar los efectos de sonido, la música de fondo y la vibración. El idioma elegido se guarda en el dispositivo y se aplica a las fichas, las pistas, las actividades y el álbum sin borrar el progreso. Español es el idioma inicial.

### Monta el ecosistema

Un claro del bosque que se monta y se ve funcionar: en Fácil cada ser vivo muestra lo que le falta, en Medio se dibuja la red trófica con el dedo y en Difícil se predice y se simula qué pasa cuando algo cambia. Su [primer plan](docs/plan-ecosistemas.md) describe la versión anterior; la actual está en [juegos.md](docs/juegos.md#monta-el-ecosistema). Funciona en ambos idiomas y conserva los requisitos de la medalla.

### Cierre de los juegos

Este comportamiento es obligatorio para todos los juegos y niveles, incluidos los nuevos. Los agentes deben consultar [AGENTS.md](AGENTS.md) y la [guía de implementación de feedback y cierre](docs/feedback-y-cierre.md).

Al superar un nivel, la animación del check verde, el sonido y la vibración dan paso automáticamente a una pantalla de resultado. Muestra el resumen y mantiene visibles las opciones **Cambiar nivel**, **Otra vez** y **Volver al mundo**. El botón de cerrar permite seguir explorando las explicaciones y curiosidades del ejercicio.

Las acciones esperan al guardado; si falla, se ofrece **Guardar de nuevo** sin repetir respuestas ni recompensas. El reto diario conserva su límite de una misión por día y ofrece **Volver al mapa** y **Armario de Natu**. Las pruebas recorren los tres niveles de las 30 actividades y el reto diario, además del guardado, la repetición y la accesibilidad del cierre.
