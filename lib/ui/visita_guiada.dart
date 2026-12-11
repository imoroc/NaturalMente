import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/cromos_zona.dart';
import 'package:naturalmente/ui/visita_guiada_motor.dart';
import 'package:naturalmente/ui/zona.dart';

export 'package:naturalmente/ui/visita_guiada_motor.dart';

/// Pantallas que la visita abre encima del mapa.
enum PantallaVisita { mundo, juego, album }

/// El recorrido completo, del mapa a un juego, el álbum y los ajustes.
const pasosVisita = <PasoVisita>[
  PasoVisita(
    titulo: '¡Te enseño la app!',
    texto:
        'Vamos a ver dónde está cada cosa. Toca Siguiente para seguir o '
        'Saltar si ya lo conoces.',
  ),
  PasoVisita(
    titulo: '¿Quién juega?',
    texto:
        'Tócame para cambiar de jugador o añadir otro. Ahí también está tu '
        'llave mágica para llevar tu progreso a otro dispositivo.',
    objetivo: 'abrir-quien-juega',
    siFalta: SiFaltaObjetivo.saltar,
  ),
  PasoVisita(
    titulo: 'Tu curso',
    texto:
        'Los juegos empiezan en el nivel de tu curso. Si cambias de curso, '
        'tócalo aquí.',
    objetivo: 'abrir-curso-inicio',
  ),
  PasoVisita(
    titulo: 'Tu racha',
    texto:
        'Cuenta los días seguidos que completas el reto de hoy. ¡Intenta no '
        'perderla!',
    objetivo: 'abrir-racha-inicio',
  ),
  PasoVisita(
    titulo: 'Los mundos',
    texto: 'Cada mundo tiene sus propios juegos. Vamos a entrar en uno.',
    objetivo: 'zona-{zona}',
  ),
  PasoVisita(
    titulo: 'Jugar y Explorar',
    texto:
        'En Jugar están los juegos de este mundo. En Explorar repasas lo que '
        'has descubierto y los cromos que te faltan.',
    objetivo: 'mundo-jugar',
    pantallas: [PantallaVisita.mundo],
  ),
  PasoVisita(
    titulo: 'Los juegos',
    texto:
        'Toca un juego para empezar. Al superarlo ganas cromos para tu álbum '
        'y semillas.',
    objetivo: 'juego-{juego}',
    pantallas: [PantallaVisita.mundo],
  ),
  PasoVisita(
    titulo: 'Las estrellas',
    texto:
        'Cada juego tiene tres niveles, Fácil, Medio y Difícil. Cada nivel '
        'que superas enciende una estrella.',
    objetivo: 'estrellas-{juego}',
    pantallas: [PantallaVisita.mundo],
  ),
  PasoVisita(
    titulo: 'Elige el nivel',
    texto:
        'Al entrar en un juego eliges el nivel. Te marco el de tu curso, pero '
        'puedes jugar todos y cambiarlo cuando quieras.',
    objetivo: 'recomendado-{nivel}',
    pantallas: [PantallaVisita.mundo, PantallaVisita.juego],
  ),
  PasoVisita(
    titulo: 'Cuando aciertas',
    texto:
        'Verás un check verde. Al terminar el nivel te cuento cómo te ha ido '
        'y eliges si repetir, cambiar de nivel o jugar a otra cosa.',
    pantallas: [PantallaVisita.mundo, PantallaVisita.juego],
  ),
  PasoVisita(
    titulo: 'Reto de hoy',
    texto:
        'Cada día hay un reto nuevo. Al completarlo sigue tu racha y te '
        'acercas a ganar un sobre de cromos.',
    objetivo: 'abrir-expedicion-diaria',
  ),
  PasoVisita(
    titulo: 'Aula',
    texto: 'Aquí están los juegos que prepara tu profe para la clase.',
    objetivo: 'abrir-aula',
  ),
  PasoVisita(
    titulo: 'Mis cromos',
    texto: 'Tu álbum, con los cromos de cada mundo. Vamos a abrirlo.',
    objetivo: 'tarjeta-album-principal',
  ),
  PasoVisita(
    titulo: 'La Enciclopedia',
    texto:
        'Sus cromos no salen en los juegos. Llegan en sobres que ganas con los '
        'retos diarios, y aquí los abres.',
    objetivo: 'album-enciclopedia',
    pantallas: [PantallaVisita.album],
  ),
  PasoVisita(
    titulo: 'Vestir a Natu',
    texto:
        'Con las semillas que ganas me compras ropa y poses en el armario. '
        '¡Me encanta estrenar!',
    objetivo: 'abrir-armario-natu',
  ),
  PasoVisita(
    titulo: 'Ajustes',
    texto:
        'Aquí cambias el idioma, el sonido, la vibración y el modo oscuro. '
        'También puedes repetir esta visita.',
    objetivo: 'selector-idioma',
  ),
  PasoVisita(
    titulo: '¡Ya lo conoces todo!',
    texto: 'Cuando quieras, elige un mundo y a jugar.',
  ),
];

/// La visita de la app. En los pasos, `{zona}` y `{juego}` son el primer
/// mundo y su primer juego, y `{nivel}` el nivel recomendado para el curso.
VisitaGuiada crearVisitaApp(GlobalKey<NavigatorState> navegador) =>
    VisitaGuiada(
      navegador: navegador,
      pasos: pasosVisita,
      construirPantalla: _construir,
      resolverObjetivo: (context, objetivo) {
        final alcance = Alcance.maybeOf(context);
        if (alcance == null) return objetivo;
        final catalogo = alcance.catalogo;
        return objetivo
            .replaceAll('{zona}', catalogo.zonas.firstOrNull?.id ?? '')
            .replaceAll('{juego}', _primerJuego(catalogo)?.id ?? '')
            .replaceAll(
              '{nivel}',
              Progreso.nivelParaCurso(alcance.progreso.curso) ?? 'facil',
            );
      },
    );

Widget _construir(BuildContext context, Object pantalla) {
  final catalogo = Alcance.of(context).catalogo;
  final zona = catalogo.zonas.firstOrNull;
  final juego = _primerJuego(catalogo);
  return switch (pantalla) {
    PantallaVisita.mundo when zona != null => ZonaPage(zona: zona),
    PantallaVisita.juego when juego != null => paginaDeActividad(juego),
    PantallaVisita.album => const AlbumPage(),
    _ => const Scaffold(),
  };
}

Actividad? _primerJuego(Catalogo catalogo) {
  final zona = catalogo.zonas.firstOrNull;
  if (zona == null) return null;
  return ordenarActividadesMundo(
    zona.id,
    catalogo.actividadesDe(zona.id),
  ).firstOrNull;
}
