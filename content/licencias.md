# Procedencia de los recursos

Inventario de lo que la app muestra o hace sonar y de dónde sale. Actualizado el 12 de diciembre de 2026.

## Ilustraciones dibujadas con código

Las ilustraciones vectoriales de Natu, los juegos y las fichas se dibujaron expresamente para NaturalMente con código Flutter. No incorporan material de terceros. Las ilustraciones rasterizadas del inicio se registran aparte. El código de los dibujos vectoriales está en el repositorio:

| Archivo | Qué dibuja |
| --- | --- |
| `lib/ui/dibujos.dart` | Animales, hábitats, iconos de sitios y cromos generales |
| `lib/ui/dibujos_natu.dart` | La mascota Natu, sus gestos y la bandeja de «¿Me cuida o no?» |
| `lib/ui/dibujos_nuevos_juegos.dart` | Picos, dientes y huellas; Grupos de animales; Polen y semillas; Los árboles y las estaciones; Del huerto a la mesa |
| `lib/ui/dibujos_nacimiento.dart` | ¿Huevo o barriga? y los ciclos de vida |
| `lib/ui/dibujos_digestion.dart` | El viaje de la comida |
| `lib/ui/dibujos_sentidos.dart` | Los cinco sentidos |
| `lib/ui/dibujos_plantas.dart` y `lib/ui/planta.dart` | Herbario, germinación y grupos de plantas |
| `lib/ui/escena_ecosistema.dart` | Monta el ecosistema: claro del bosque, hierba, conejo y zorro |
| `lib/ui/dibujos_vivo.dart` | ¿Vivo o no vivo? |
| `lib/ui/dibujos_plato.dart` | Un plato que cuida: alimentos, etiquetas, plato y merienda |
| `lib/ui/dibujos_carrera.dart` | Carrera de relevos: fondos de los tramos y la lupa de Difícil |
| `lib/ui/dibujos_linterna.dart` | Linterna y microscopio: el niño, la cara, el esqueleto con rayos X, las células y la oscuridad con la luz |
| `lib/ui/dibujos_pelicula.dart` | La película de la planta: semillas, brotes, plantas, flores, frutos, la abeja, el viento, el pájaro y la ardilla |
| `lib/ui/dibujos_oscuras.dart` | El laboratorio de la luz: el cuarto con ventana y armario, el banco con la regla, la caja laberinto, la elodea con la lámpara, la judía y la hoja |

## Archivos de `assets/`

| Archivo | Añadido | Procedencia y licencia |
| --- | --- | --- |
| `assets/icono/icono.png` | 23 de octubre de 2026 (Iván) | Pendiente de confirmar origen y licencia |
| `assets/mundos/*.webp` | 22 de noviembre de 2026 | Ilustraciones de OpenAI ImageGen. El paisaje de La reserva, los botones de pestaña y cuatro portadas se recortaron de los bocetos seleccionados. Los otros paisajes y portadas se generaron con la misma referencia visual. |
| `assets/mundos/{carrera,linterna,pelicula,oscuras}.webp` | 1 de diciembre de 2026 | OpenAI ImageGen reinterpretó los motivos de las portadas anteriores con el cromo del Camello como referencia de estilo y el mismo formato de libro abierto. |
| `assets/mundos/explorar.webp` | 26 de noviembre de 2026 | OpenAI ImageGen recompuso los prismáticos y los destellos del icono original. Se exportó con margen transparente para la pestaña de los mundos. |
| `assets/cromos/*.webp` | 23 de noviembre de 2026 | Arte de OpenAI ImageGen, generado o recortado de los bocetos seleccionados para el cierre, la portada del álbum y el cromo del camello. |
| `assets/cromos/{siguiente,repetir,volver}.webp` | 1 de diciembre de 2026 | OpenAI ImageGen renovó los tres iconos de acción del cierre a partir de sus motivos originales. Exportados con transparencia para los temas claro y oscuro. |
| `assets/cromos/{pulpo,fotosintesis,intestinos}.webp` | 25 de noviembre de 2026 | Ilustraciones de OpenAI ImageGen generadas con el Camello de NaturalMente como referencia de estilo. Exportadas a WebP con fondo transparente para el álbum. |
| Otras 81 ilustraciones de ficha en `assets/cromos/` | 25 de noviembre de 2026 | OpenAI ImageGen generó las ilustraciones en nueve láminas con el Camello original como referencia de estilo. Se revisaron por tema y se exportaron como WebP individuales con transparencia. Los IDs que las usan están en [el catálogo](catalog.json). |
| 12 cromos de Linterna y microscopio, La película de la planta, La planta a oscuras y Carrera de relevos en `assets/cromos/` | 1 de diciembre de 2026 | Ilustraciones individuales de OpenAI ImageGen con el Camello como referencia de estilo. Se exportaron como WebP con transparencia y se asociaron por ID en [el catálogo](catalog.json). |
| `assets/cromos/paquete-{reserva,invernadero,cuerpo,sello-dorado}.webp` | 1 de diciembre de 2026 | OpenAI ImageGen generó tres sobres a partir de la maqueta satinada de NaturalMente. Los frontales y el sello dorado se recortaron y exportaron como WebP con transparencia para animarlos por separado en Flutter. |
| 18 efectos MP3 en `assets/sonidos/` | 12 de diciembre de 2026 | Composiciones y síntesis originales para NaturalMente. [Generador](../tool/sonidos.py) con osciladores y ruido, sin grabaciones ni muestras externas. |
| `assets/sonidos/musica.mp3` | 23 de octubre de 2026 (Iván) | Pista de fondo recuperada del historial. Pendiente de confirmar origen y licencia. |
| `assets/inicio/*.webp` | 18 de noviembre de 2026 | Ilustraciones creadas con OpenAI ImageGen a partir del boceto aprobado de NaturalMente, incluida la llama de racha. Siluetas recortadas y exportadas a WebP con transparencia para ambos temas. |
| `assets/inicio/aula.webp` | 1 de diciembre de 2026 | Ilustración de OpenAI ImageGen basada en el motivo original de Aula y el estilo del icono del reto diario. Exportada a WebP con transparencia. |
| `assets/ilustraciones/*/*.webp` | 27 de noviembre de 2026 | Ilustraciones estáticas de OpenAI ImageGen con los cromos de NaturalMente como referencia de estilo y los dibujos Flutter como guía de contenido. Revisadas y exportadas a WebP con transparencia para los minijuegos. |
| 14 situaciones en `assets/ilustraciones/emociones/` y seis paisajes en `assets/ilustraciones/habitats/` | 1 de diciembre de 2026 | Ilustraciones individuales de OpenAI ImageGen con los cromos Empatía y Camello como referencias de estilo. Exportadas a WebP para «¿Cómo me siento?» y «Cada uno a su hogar». |
| 27 WebP de [portadas, piezas, animales y cromos](../docs/plan-regeneracion-ilustraciones.md) | 10 de diciembre de 2026 | Regenerados con OpenAI ImageGen usando las ilustraciones de NaturalMente indicadas en el inventario como referencias de estilo. Exportados en los tamaños originales, con transparencia en las piezas aisladas y fondos continuos para las dos escenas del vivero. |
| 30 cromos y 40 piezas de la [migración a WebP](../docs/ilustraciones-pendientes.md) | Diciembre de 2026 | OpenAI ImageGen creó las ilustraciones de seis cromos del álbum, 24 de la Enciclopedia y las piezas de emociones, hábitos, bocados, alimentos y accesorios de logro usando arte de NaturalMente como referencia visual. |
| `assets/ilustraciones/emociones/verguenza.webp` | 11 de diciembre de 2026 | OpenAI ImageGen retocó la expresión del dibujo original con las demás caras del juego como referencias. Se conservó su formato WebP transparente de 288 × 288 px. |
| WebP del [inventario de ilustraciones](../docs/ilustraciones-pendientes.md) exportados desde Flutter | 11 de diciembre de 2026 | Arte original de NaturalMente rasterizado para los fondos de Aula, las fichas de Vida y Memoria, Herbario, los retratos de Porte, el atlas de órganos, las escenas calibradas de Explora el cuerpo, las capas fijas de los laboratorios, las capas fijas del plato, los emblemas del día y las insignias. |
| `assets/fuentes/Nunito-*.ttf` | 18 de noviembre de 2026 | Nunito, descargada del repositorio Google Fonts y convertida en pesos estáticos 600 y 900 para el inicio. SIL Open Font License 1.1, incluida en [Nunito-OFL.txt](../assets/fuentes/Nunito-OFL.txt). |

Antes de subir la app a las tiendas hay que confirmar la procedencia, la licencia y los requisitos de atribución del icono y de la música de fondo.

Las imágenes `assets/imagenes/brote_*.png` que citaba la versión anterior de este archivo se retiraron el 23 de octubre de 2026, al rediseñar a Natu con código.
