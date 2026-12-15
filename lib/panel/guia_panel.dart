import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/panel/editor_juego.dart';
import 'package:naturalmente/panel/ejemplos.dart';
import 'package:naturalmente/panel/repositorio_panel.dart';
import 'package:naturalmente/ui/visita_guiada_motor.dart';

/// Pantallas que la guía abre encima del inicio del panel.
enum PantallaGuia { editor }

/// La guía del panel: crear, editar y publicar un juego, y lo que hay en el
/// inicio. Sale sola mientras el profe no tiene juegos y siempre se puede
/// abrir con «¿Cómo funciona?».
const pasosGuiaPanel = <PasoVisita>[
  PasoVisita(
    titulo: 'Te enseño el panel',
    texto:
        'En un par de minutos verás cómo crear un juego, publicarlo para tus '
        'cursos y ver cómo les ha ido. Puedes saltar la guía y repetirla '
        'cuando quieras con «¿Cómo funciona?».',
  ),
  PasoVisita(
    titulo: 'Crear un juego',
    texto:
        'Un juego es una serie de retos. Eliges el tipo del primer reto y '
        'después añades más, de cualquier tipo y en el orden que quieras.',
    objetivo: 'panel-nuevo',
  ),
  PasoVisita(
    titulo: 'Empezar con un ejemplo',
    texto:
        'Si prefieres no partir de cero, abre un juego de ejemplo y cámbialo '
        'a tu gusto. Se abre como borrador, así que nadie lo ve hasta que lo '
        'publiques.',
    objetivo: 'panel-ejemplo',
  ),
  PasoVisita(
    titulo: 'Datos del juego',
    texto:
        'Así se ve un juego por dentro. Arriba van el título, los cursos para '
        'los que es y, si quieres, los días en que se puede jugar.',
    objetivo: 'editor-titulo',
    pantallas: [PantallaGuia.editor],
  ),
  PasoVisita(
    titulo: 'Los retos',
    texto:
        'Cada reto tiene su enunciado y sus respuestas. La pista y la '
        'explicación son opcionales. Puedes cambiar el orden de los retos, '
        'duplicarlos o borrarlos.',
    objetivo: 'editor-enunciado-1',
    pantallas: [PantallaGuia.editor],
  ),
  PasoVisita(
    titulo: 'Añadir retos',
    texto:
        'Añade más retos del tipo que quieras. Un mismo juego puede mezclar '
        'tipos distintos.',
    objetivo: 'editor-anadir-pregunta',
    pantallas: [PantallaGuia.editor],
  ),
  PasoVisita(
    titulo: 'Así lo verán',
    texto:
        'La vista previa es el juego tal como les aparecerá a tus alumnos, y '
        'puedes jugarlo aquí mismo. Cambia a la vez que escribes.',
    objetivo: 'vista-previa',
    pantallas: [PantallaGuia.editor],
  ),
  PasoVisita(
    titulo: 'Guardado automático',
    texto:
        'Mientras es un borrador, cada cambio se guarda solo. Aquí ves si ya '
        'está guardado.',
    objetivo: 'editor-estado',
    pantallas: [PantallaGuia.editor],
  ),
  PasoVisita(
    titulo: 'Publicar',
    texto:
        'Al publicarlo, lo ven en Aula los niños de los cursos elegidos. Si '
        'falta algo, el panel te dice qué antes de publicar.',
    objetivo: 'editor-publicar',
    pantallas: [PantallaGuia.editor],
  ),
  PasoVisita(
    titulo: 'Ranking',
    texto:
        'Decide si los niños ven en la app quién ha jugado más y mejor en su '
        'curso.',
    objetivo: 'panel-ranking',
    siFalta: SiFaltaObjetivo.saltar,
  ),
  PasoVisita(
    titulo: 'Cómo va todo',
    texto:
        'Cuántos niños han jugado esta semana y cuánto espacio queda para '
        'fotos.',
    objetivo: 'panel-estado',
  ),
  PasoVisita(
    titulo: 'Mis juegos',
    texto:
        'Aquí aparecen tus juegos. Desde cada uno puedes editarlo, duplicarlo, '
        'borrarlo y ver los resultados de la clase pregunta a pregunta.',
    objetivo: 'panel-mis-juegos',
  ),
  PasoVisita(
    titulo: 'Ya está',
    texto:
        'Cuando quieras repasarlo, pulsa «¿Cómo funciona?». ¡A crear juegos!',
    objetivo: 'panel-como-funciona',
  ),
];

/// La guía del panel. El editor se abre con el primer ejemplo como borrador
/// sin guardar: durante la guía no se puede tocar, así que no se crea nada.
VisitaGuiada crearGuiaPanel(
  GlobalKey<NavigatorState> navegador,
  RepositorioPanel repositorio,
) => VisitaGuiada(
  navegador: navegador,
  pasos: pasosGuiaPanel,
  textoFinal: 'Terminar',
  construirPantalla: (context, _) => EditorJuegoPage(
    repositorio: repositorio,
    ficha: FichaJuego(
      juego: juegosDeEjemplo.first,
      estado: EstadoJuego.borrador,
      actualizado: DateTime.now(),
    ),
    duplicar: true,
    esEjemplo: true,
  ),
);
