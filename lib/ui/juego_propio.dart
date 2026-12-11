import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/registro_errores.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/tarjeta_nivel.dart';
import 'package:naturalmente/ui/texto.dart';

/// Datos de un nivel que necesita el armazón común de los juegos propios.
class NivelJuegoPropio {
  const NivelJuegoPropio({
    required this.id,
    required this.nombre,
    required this.curso,
    required this.resumen,
    required this.muestras,
  });

  final String id;
  final String nombre;
  final String curso;
  final String resumen;

  /// Dibujos pequeños que salen en la tarjeta del nivel.
  final List<Widget> muestras;
}

/// Armazón común de «Memoria de las plantas» y «¿Quién soy?»: selector de
/// nivel, precisión y semillas, guardado y cierre con
/// [FeedbackAcierto] y [FinJuego], igual que en los demás juegos propios.
///
/// Cada juego implementa la partida ([construirJuego]) y avisa de cada jugada
/// evaluada con [registrarJugada].
mixin JuegoPropio<T extends StatefulWidget> on State<T>, FeedbackAcierto<T> {
  Actividad get actividad;
  List<NivelJuegoPropio> get nivelesJuego;

  /// Nivel en juego, o null en el selector.
  String? get nivelActual;
  bool get partidaCompleta;

  /// Prepara una partida nueva del nivel. Se llama ya dentro de setState.
  void iniciarPartida(String nivelId);

  /// Quita la partida y vuelve al selector. Se llama ya dentro de setState.
  void quitarPartida();

  Widget construirJuego(BuildContext context, double ancho);

  String? get explicacionFinal => null;

  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  NivelJuegoPropio get _nivel =>
      nivelesJuego.firstWhere((n) => n.id == nivelActual);

  void empezar(String nivelId) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta += 1;
      iniciarPartida(nivelId);
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      reiniciarPrecisionSesion();
    });
  }

  /// Marca que en esta jugada se ha usado ayuda, sin contarla como fallo.
  void usarAyuda() {
    if (_pistaEnPaso) return;
    setState(() {
      _pistaEnPaso = true;
      _pistasSesion++;
    });
  }

  /// Se llama después de cada jugada evaluada, con la partida ya cambiada.
  void registrarJugada({
    required bool acierto,
    required bool estabaCompleta,
    VoidCallback? alContinuar,
    bool observar = false,
    bool conservarTablero = true,
  }) {
    final prog = Alcance.maybeOf(context)?.progreso;
    final baseCombo = prog?.comboActual ?? _comboActual;
    if (acierto) {
      final aLaPrimera = !_pistaEnPaso;
      final nuevoCombo = aLaPrimera ? baseCombo + 1 : 1;
      final ganadas = aLaPrimera
          ? (nuevoCombo >= 3 ? 3 : (nuevoCombo == 2 ? 2 : 1))
          : 1;
      setState(() {
        _comboActual = nuevoCombo;
        if (nuevoCombo > _mejorComboSesion) _mejorComboSesion = nuevoCombo;
        _semillasSesion += ganadas;
        _pistaEnPaso = false;
      });
      guardarPrecisionPaso(
        acierto: true,
        aLaPrimera: aLaPrimera,
        comboActual: nuevoCombo,
      );
    } else {
      setState(() {
        _comboActual = 0;
        _pistaEnPaso = true;
        _pistasSesion++;
      });
      guardarPrecisionPaso(acierto: false);
    }
    if (partidaCompleta && !estabaCompleta) {
      mostrarAcierto(finalDeNivel: true);
      _guardarSiCompleta();
    } else if (acierto) {
      confirmarPaso(
        alContinuar: alContinuar ?? () {},
        esperarContinuar: observar,
        conservarTablero: conservarTablero,
      );
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  Future<void> _guardarSiCompleta() async {
    final partida = nivelActual;
    if (partida == null || !partidaCompleta || _guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividadGuardada = actividad;
    final nivelGuardado = partida;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelJuego(actividadGuardada, nivelGuardado);
        if (mounted && partida == nivelActual) setState(() => _guardado = true);
        return true;
      } catch (error, pila) {
        registrarError(error, pila, 'JuegoPropio._guardarSiCompleta');
        return false;
      } finally {
        if (mounted && partida == nivelActual) {
          setState(() => _guardando = false);
        }
      }
    });
    if (mounted && partida == nivelActual) setState(() => _guardando = false);
  }

  void _cambiarNivel() {
    ocultarAcierto();
    setState(quitarPartida);
  }

  @override
  DatosFinJuego? construirFinJuego() {
    final nivelId = nivelActual;
    if (nivelId == null || !partidaCompleta) return null;
    // Una sola lista: si cada llamada creara la suya, indexOf no encontraría
    // el nivel actual y no se ofrecería el siguiente.
    final niveles = nivelesJuego;
    final nivel = niveles.firstWhere((n) => n.id == nivelId);
    return DatosFinJuego(
      actividad: actividad.titulo,
      nivel: nivel.nombre,
      siguiente: prepararSiguienteNivel(
        niveles,
        nivel,
        (nivel) => nivel.nombre,
        (nivel) => empezar(nivel.id),
      ),
      resumen: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ResumenPrecisionFinal(
            semillasGanadas: _semillasSesion,
            mejorComboSesion: _mejorComboSesion,
            aciertosALaPrimera: aciertosALaPrimeraSesion,
            totalPasos: pasosSesion,
            sinPistas: _pistasSesion == 0,
          ),
          if (explicacionFinal != null) ...[
            const SizedBox(height: 12),
            Texto(explicacionFinal!, textAlign: TextAlign.center),
          ],
        ],
      ),
      onRepetir: () => empezar(nivelId),
      onCambiarNivel: _cambiarNivel,
      onVolver: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget construirPantalla(BuildContext context) {
    final enJuego = nivelActual != null;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Texto(
          actividad.titulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          InsigniaPrecisionAppBar(
            combo: presentarCombo(_comboActual),
            discreta: true,
            semillasSesion: _semillasSesion,
          ),
        ],
      ),
      body: construirContenidoPaso(
        SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              key: ValueKey('${nivelActual ?? 'selector'}-$_vuelta'),
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: enJuego
                      ? _juego(context, constraints.maxWidth - 32)
                      : _selector(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _juego(BuildContext context, double ancho) {
    final nivel = _nivel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: Key('${actividad.id}-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 12),
        construirJuego(context, ancho.clamp(0, 780).toDouble()),
      ],
    );
  }

  Widget _selector(BuildContext context) {
    final progreso = Alcance.of(context).progreso;
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Burbuja(
            quien: actividad.quien,
            frase: actividad.intro,
            gesto: 'hola',
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < nivelesJuego.length; i++) ...[
            TarjetaNivel(
              actividadId: actividad.id,
              nivelId: nivelesJuego[i].id,
              nombre: nombreDificultad(nivelesJuego[i].id),
              titulo: tituloPropioNivel(
                nivelesJuego[i].id,
                nivelesJuego[i].nombre,
              ),
              curso: nivelesJuego[i].curso,
              resumen: nivelesJuego[i].resumen,
              estrellas: i + 1,
              hecho: progreso.nivelJuegoHecho(actividad, nivelesJuego[i].id),
              muestras: nivelesJuego[i].muestras,
              onTap: () => empezar(nivelesJuego[i].id),
            ),
            const SizedBox(height: EstilosJuego.separacion + 4),
          ],
        ],
      ),
    );
  }
}
