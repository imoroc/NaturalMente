import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/carrera.dart';
import 'package:naturalmente/reglas/carrera.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_carrera.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Carrera de relevos»: se coloca a cada corredor en un tramo de la pista y
/// al pulsar «¡Ya!» el equipo corre el relevo contra un equipo rival. Cada
/// corredor recibe el testigo, cruza su tramo (rápido si es el suyo, atascado
/// si no) y lo pasa. Los tramos no cambian de sitio; lo que se baraja es el
/// orden de los corredores en el banquillo.
class CarreraPage extends StatefulWidget {
  const CarreraPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<CarreraPage> createState() => _CarreraPageState();
}

class _CarreraPageState extends State<CarreraPage>
    with FeedbackAcierto<CarreraPage>, SingleTickerProviderStateMixin {
  PartidaCarrera? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;

  /// Orden de los corredores en la salida, por ronda.
  final Map<String, List<String>> _orden = {};

  /// Si la carrera está en marcha: el resultado se cuenta al llegar.
  bool _enMarcha = false;

  /// Si se ve cómo acabó la última carrera (hasta que se mueva a alguien).
  bool _carreraVista = false;

  late final AnimationController _relevo = AnimationController(vsync: this);

  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  Carrera get _carrera => widget.actividad.carrera!;

  @override
  void dispose() {
    _relevo.dispose();
    super.dispose();
  }

  void _empezar(NivelCarrera nivel) {
    ocultarAcierto();
    final orden = <String, List<String>>{};
    for (final ronda in nivel.rondas) {
      // Los corredores son las piezas que se colocan: salen en otro orden en
      // cada partida. Los tramos (las respuestas) no se mueven.
      orden[ronda.id] = BarajadorOpciones.barajarIds(
        clave: 'carrera-${ronda.id}',
        ids: [for (final c in ronda.corredores) c.id],
      );
    }
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    _relevo.value = 0;
    setState(() {
      _vuelta += 1;
      _partida = PartidaCarrera(
        nivel: nivel,
        rondas: BarajadorOpciones.ordenPreguntas(
          clave: 'carrera-${nivel.id}',
          preguntas: nivel.rondas,
        ),
      );
      _orden
        ..clear()
        ..addAll(orden);
      _enMarcha = false;
      _carreraVista = false;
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

  void _registrarPasoPrecision(bool acierto) {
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
  }

  /// Colocar, seleccionar o quitar no se evalúa: solo mueve piezas.
  void _mover(void Function(PartidaCarrera partida) accion) {
    final partida = _partida;
    if (partida == null || partida.completa || pasoBloqueado || _enMarcha) {
      return;
    }
    context.sonidoSeleccion();
    setState(() {
      accion(partida);
      _carreraVista = false;
    });
  }

  void _salir() {
    final partida = _partida!;
    if (partida.completa || !partida.listo || _enMarcha) return;
    if (!iniciarPasoEvaluado()) return;
    final anterior = partida.resultado;
    setState(() {
      partida.salir();
      _enMarcha = true;
      _carreraVista = true;
    });
    final resultado = partida.resultado;
    if (resultado == null || identical(resultado, anterior)) {
      setState(() => _enMarcha = false);
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(resultado.acierto);
    final total = math.max(partida.tiempoEquipo, partida.tiempoRivalTotal);
    if (MediaQuery.disableAnimationsOf(context)) {
      _relevo.value = 1;
      _llegar(partida, resultado);
      return;
    }
    _relevo.duration = Duration(milliseconds: (total * 600).round());
    _relevo.forward(from: 0).whenCompleteOrCancel(() {
      if (mounted && identical(partida, _partida)) _llegar(partida, resultado);
    });
  }

  /// Cuando los dos equipos han llegado a la meta, se cuenta el resultado.
  void _llegar(PartidaCarrera partida, Resultado resultado) {
    if (!_enMarcha) return;
    setState(() => _enMarcha = false);
    if (partida.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardarSiCompleta();
    } else if (resultado.acierto) {
      confirmarPaso(
        alContinuar: () {
          partida.siguiente();
          _carreraVista = false;
          _relevo.value = 0;
        },
        // En Difícil se descubre de quién era cada parte: se deja leer.
        esperarContinuar: partida.nivel.lupa,
      );
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  Future<void> _guardarSiCompleta() async {
    final partida = _partida;
    if (partida == null || !partida.completa || _guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividadGuardada = widget.actividad;
    final nivelGuardado = partida.nivel.id;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelJuego(actividadGuardada, nivelGuardado);
        if (mounted && identical(partida, _partida)) {
          setState(() => _guardado = true);
        }
        return true;
      } catch (_) {
        return false;
      } finally {
        if (mounted && identical(partida, _partida)) {
          setState(() => _guardando = false);
        }
      }
    });
    if (mounted && identical(partida, _partida)) {
      setState(() => _guardando = false);
    }
  }

  void _mostrarCuriosidad(NivelCarrera nivel) {
    context.sonidoDescubrimiento();
    final fichas = Progreso.fichasDeNivel(widget.actividad.id, nivel.id);
    final fichaId = fichas.isEmpty ? 'vuela-nada-anda' : fichas.first;
    final titulo =
        Alcance.of(context).catalogo.fichas
            .where((f) => f.id == fichaId)
            .firstOrNull
            ?.titulo ??
        widget.actividad.titulo;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.coloresNaturales.superficie(
        const Color(0xFFFDFBF7),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IlustracionFicha(id: fichaId, alto: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Texto(
                          'CUADERNO DE NATU',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                            color: context.coloresNaturales.contenido(
                              const Color(0xFF15803D),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Texto(
                          titulo,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Burbuja(
                quien: 'Dato curioso de Natu',
                frase: nivel.curiosidad,
                gesto: 'feliz',
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('cerrar-curiosidad'),
                onPressed: () {
                  context.sonidoToque();
                  Navigator.of(context).pop();
                },
                child: const Texto('¡Qué interesante!'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  DatosFinJuego? construirFinJuego() {
    if (!(_partida?.completa == true)) return null;
    final nivel = _partida!.nivel;
    return DatosFinJuego(
      actividad: widget.actividad.titulo,
      nivel: nivel.nombre,
      siguiente: prepararSiguienteNivel(
        _carrera.niveles,
        nivel,
        (nivel) => nivel.nombre,
        _empezar,
      ),
      resumen: ResumenPrecisionFinal(
        semillasGanadas: _semillasSesion,
        mejorComboSesion: _mejorComboSesion,
        aciertosALaPrimera: aciertosALaPrimeraSesion,
        totalPasos: pasosSesion,
        sinPistas: _pistasSesion == 0,
      ),
      onRepetir: () => _empezar(nivel),
      onCambiarNivel: () {
        ocultarAcierto();
        setState(() => _partida = null);
      },
      onVolver: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final partida = _partida;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Texto(
          widget.actividad.titulo,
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
            builder: (context, constraints) => partida == null
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: _selector(),
                      ),
                    ),
                  )
                : _juego(partida),
          ),
        ),
      ),
    );
  }

  // --- Selector de nivel ---

  Widget _selector() {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final fichasCatalogo = {
      for (final f in alcance.catalogo.fichas) f.id: f.titulo,
    };
    final niveles = _carrera.niveles;
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Burbuja(
            quien: widget.actividad.quien,
            frase: widget.actividad.intro,
            gesto: 'hola',
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < niveles.length; i++) ...[
            _tarjetaNivel(
              niveles[i],
              estrellas: i + 1,
              hecho: progreso.nivelJuegoHecho(widget.actividad, niveles[i].id),
              progreso: progreso,
              fichasCatalogo: fichasCatalogo,
            ),
            const SizedBox(height: EstilosJuego.separacion + 4),
          ],
        ],
      ),
    );
  }

  Widget _tarjetaNivel(
    NivelCarrera nivel, {
    required int estrellas,
    required bool hecho,
    required Progreso progreso,
    required Map<String, String> fichasCatalogo,
  }) {
    final primera = nivel.rondas.first.corredores;
    final muestras = <Widget>[
      for (final corredor in primera.take(2))
        nivel.lupa && corredor.lupa != null
            ? LupaParte(
                dibujo: corredor.dibujo,
                lupa: corredor.lupa!,
                tamano: 38,
              )
            : DibujoCorredor(id: corredor.dibujo, tamano: 38),
    ];
    return TarjetaJuego(
      claveAccion: Key('nivel-${nivel.id}'),
      borde: context.coloresNaturales.borde(
        hecho ? EstilosJuego.acierto : const Color(0xFF4ADE80),
      ),
      sombra: context.coloresNaturales.sombra(
        hecho ? const Color(0xFF239E56) : const Color(0xFF15803D),
      ),
      radio: 20,
      onTap: () => _empezar(nivel),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Texto(
                    nivel.nombre,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                for (var s = 0; s < estrellas; s++)
                  Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: context.coloresNaturales.contenido(
                      hecho ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
                    ),
                  ),
              ],
            ),
            Texto(
              'Pensado para ${nivel.curso}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            EtiquetaRecomendado(nivelId: nivel.id),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final m in muestras) ...[m, const SizedBox(width: 4)],
                const SizedBox(width: 6),
                Expanded(child: Texto(nivel.resumen)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final fichaId in Progreso.fichasDeNivel(
                  widget.actividad.id,
                  nivel.id,
                ))
                  _chipCromo(
                    fichasCatalogo[fichaId] ?? fichaId,
                    progreso.fichaDesbloqueada(fichaId),
                  ),
              ],
            ),
            if (hecho) ...[
              const SizedBox(height: 6),
              Texto(
                '✓ Nivel superado',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF15803D),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chipCromo(String titulo, bool desbloqueado) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          desbloqueado ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: context.coloresNaturales.borde(
            desbloqueado ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            desbloqueado
                ? Icons.auto_stories_rounded
                : Icons.lock_outline_rounded,
            size: 13,
            color: context.coloresNaturales.contenido(
              desbloqueado ? const Color(0xFFB45309) : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Texto(
              'Cromo: $titulo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: context.coloresNaturales.contenido(
                  desbloqueado
                      ? const Color(0xFF92400E)
                      : const Color(0xFF475569),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- La carrera ---

  Widget _juego(PartidaCarrera partida) {
    final nivel = partida.nivel;
    final ronda = partida.rondaActual;
    final String frase;
    if (_enMarcha) {
      frase = '¡Allá van! Mira cómo se pasan el testigo.';
    } else if (partida.resultado case final r?) {
      frase = r.frase;
    } else if (partida.seleccionado case final elegido?) {
      frase = context
          .traducir('Toca un tramo para colocar a {0}.')
          .replaceFirst(
            '{0}',
            context.traducir(_nombreVisible(partida, elegido)),
          );
    } else {
      frase = nivel.intro;
    }
    return MarcoJuego(
      anchoMaximo: 640,
      claveDesplazamiento: ValueKey('${partida.nivel.id}-$_vuelta'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('carrera-cambiar-nivel'),
          onCambiarNivel: _guardando
              ? null
              : () {
                  ocultarAcierto();
                  _relevo.value = 0;
                  setState(() {
                    _partida = null;
                    _enMarcha = false;
                    _carreraVista = false;
                  });
                },
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('carrera-progreso'),
            value: partida.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso de la carrera'),
            semanticsValue: '${(partida.progreso * 100).round()} %',
          ),
        ),
        const SizedBox(height: 10),
        Texto(
          'Relevos: ${partida.rondasHechas} de ${nivel.rondas.length}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        AnuncioPaso(
          anunciar: !_enMarcha,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: frase,
            gesto: _enMarcha ? 'feliz' : partida.resultado?.gesto ?? 'hola',
            compacta: true,
          ),
        ),
      ],
      // La pista se reparte en el ancho que recibe el centro: si el centro se
      // encoge para caber, ese ancho es mayor que el de la pantalla.
      centro: (context, ancho, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        if (ronda != null) ...[
          _pista(partida, ancho),
          if (_carreraVista && !_enMarcha) ...[
            const SizedBox(height: 10),
            _podio(partida),
          ],
          const SizedBox(height: 10),
          _salida(partida, ronda),
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const Key('carrera-ya'),
            style: EstilosJuego.accion,
            onPressed: partida.listo && !partida.completa && !_enMarcha
                ? _salir
                : null,
            icon: const Icon(Icons.flag_rounded),
            label: const Texto('¡Ya!'),
          ),
        ],
        if (partida.completa) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('curiosidad-carrera'),
            style: EstilosJuego.accion,
            onPressed: () => _mostrarCuriosidad(nivel),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Texto('Ver curiosidad'),
          ),
        ],
        ],
      ),
      abajo: const [],
    );
  }

  /// En Difícil se ve la parte del cuerpo hasta ganar la carrera.
  String _nombreVisible(PartidaCarrera partida, String corredorId) {
    final corredor = partida.rondaActual!.corredores.firstWhere(
      (c) => c.id == corredorId,
    );
    return partida.nivel.lupa && !partida.descubierto
        ? corredor.parte
        : corredor.nombre;
  }

  // La pista: los tramos uno detrás de otro, de la salida a la meta, y debajo
  // la calle del equipo rival.

  static const _altoRival = 34.0;

  double _tamanoFigura(PartidaCarrera partida, double columna) =>
      math.min(columna - 16, partida.nivel.tramos.length >= 5 ? 46.0 : 64.0);

  Widget _pista(PartidaCarrera partida, double ancho) {
    final tramos = partida.nivel.tramos;
    final columna = ancho / tramos.length;
    final figura = _tamanoFigura(partida, columna);
    final altoCarril = figura + 84;
    final arco = (columna - 10).clamp(0.0, 48.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: altoCarril + _altoRival,
        child: AnimatedBuilder(
          animation: _relevo,
          builder: (context, _) {
            final vista = _carreraVista && partida.parciales.isNotEmpty;
            final total = math.max(
              partida.tiempoEquipo,
              partida.tiempoRivalTotal,
            );
            final t = vista ? _relevo.value * total : 0.0;
            return Stack(
              children: [
                for (var i = 0; i < tramos.length; i++)
                  Positioned(
                    left: i * columna,
                    top: 0,
                    width: columna,
                    height: altoCarril,
                    child: ExcludeSemantics(
                      child: FondoTramo(id: tramos[i].id),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: altoCarril,
                  height: _altoRival,
                  child: const ExcludeSemantics(child: CalleRival()),
                ),
                const Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 10,
                  child: ExcludeSemantics(child: LineaMeta()),
                ),
                Positioned(
                  right: 10,
                  bottom: _altoRival + 2,
                  width: arco,
                  height: arco,
                  child: const IgnorePointer(
                    child: ExcludeSemantics(child: PorticoMeta()),
                  ),
                ),
                for (var i = 0; i < tramos.length; i++)
                  Positioned(
                    left: i * columna,
                    top: 0,
                    width: columna,
                    height: altoCarril,
                    child: _tramo(
                      partida,
                      tramos[i],
                      figura,
                      columna,
                      vista: vista,
                    ),
                  ),
                if (vista)
                  for (var i = 0; i < partida.parciales.length; i++) ...[
                    _enCarrera(
                      partida,
                      i,
                      t,
                      columna: columna,
                      figura: figura,
                      altoCarril: altoCarril,
                    ),
                    // En Difícil, al ganar, ahí va el nombre del animal.
                    if (t >= partida.parciales[i].fin &&
                        !(partida.nivel.lupa && partida.descubierto))
                      Positioned(
                        left: (i + .5) * columna - 11,
                        top: altoCarril - 26,
                        child: _marcaTramo(partida.parciales[i].bien),
                      ),
                  ],
                _rival(partida, t, ancho, altoCarril, vista: vista),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Un tramo: su nombre arriba y el corredor o el hueco en medio. Recibe a
  /// los corredores que se arrastran o se tocan.
  Widget _tramo(
    PartidaCarrera partida,
    TramoCarrera tramo,
    double figura,
    double columna, {
    required bool vista,
  }) {
    final colores = context.coloresNaturales;
    final corredor = partida.enTramo(tramo.id);
    final nombreTramo = context.traducir(tramo.nombre);
    return Semantics(
      button: true,
      label: corredor == null
          ? context.traducir('Tramo: {0}').replaceFirst('{0}', nombreTramo)
          : context
                .traducir('{0} en el tramo {1}')
                .replaceFirst(
                  '{0}',
                  context.traducir(_nombreVisible(partida, corredor.id)),
                )
                .replaceFirst('{1}', nombreTramo),
      child: DragTarget<String>(
        onAcceptWithDetails: (detalles) =>
            _mover((p) => p.colocar(detalles.data, tramo.id)),
        builder: (context, candidatos, _) => GestureDetector(
          key: Key('tramo-${tramo.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _mover((p) => p.tocarTramo(tramo.id)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: candidatos.isEmpty
                  ? Colors.transparent
                  : EstilosJuego.acierto.withValues(alpha: .18),
            ),
            child: Column(
              children: [
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colores
                          .superficie(Colors.white)
                          .withValues(alpha: .9),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            iconoTramo(tramo.id),
                            size: 14,
                            color: colores.contenido(const Color(0xFF334155)),
                          ),
                          const SizedBox(width: 3),
                          Texto(
                            tramo.nombre,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                              color: colores.contenido(const Color(0xFF1E293B)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: vista
                        ? const SizedBox.shrink()
                        : corredor == null
                        ? _hueco(partida, figura)
                        : _enPista(partida, corredor, figura, columna),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _hueco(PartidaCarrera partida, double figura) {
    final colores = context.coloresNaturales;
    final elegido = partida.seleccionado != null;
    return Container(
      width: figura + 8,
      height: figura + 8,
      decoration: BoxDecoration(
        color: colores.superficie(Colors.white).withValues(alpha: .55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colores.borde(
            elegido ? EstilosJuego.acierto : const Color(0xFF94A3B8),
          ),
          width: elegido ? 3 : 2,
        ),
      ),
      child: Icon(
        Icons.add_rounded,
        color: colores.contenido(const Color(0xFF64748B)),
      ),
    );
  }

  /// Un corredor ya colocado en su tramo, antes de la salida.
  Widget _enPista(
    PartidaCarrera partida,
    CorredorCarrera corredor,
    double figura,
    double columna,
  ) {
    final colores = context.coloresNaturales;
    final elegido = partida.seleccionado == corredor.id;
    final contenido = GestureDetector(
      key: Key('corredor-${corredor.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _mover((p) => p.tocarTramo(p.tramoDe(corredor.id)!)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _figura(partida, corredor, figura),
          const SizedBox(height: 2),
          Container(
            width: columna - 8,
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            decoration: BoxDecoration(
              color: colores
                  .superficie(elegido ? const Color(0xFFECFDF3) : Colors.white)
                  .withValues(alpha: .92),
              borderRadius: BorderRadius.circular(8),
              border: elegido
                  ? Border.all(color: EstilosJuego.acierto, width: 2)
                  : null,
            ),
            child: Texto(
              _nombreVisible(partida, corredor.id),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 10.5,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
    return _arrastrable(partida, corredor, contenido);
  }

  /// Dónde va el corredor del tramo [i] en el momento [t] de la carrera: en
  /// su tramo corre y da saltitos; fuera de él se atasca y tiembla. Lleva el
  /// testigo mientras corre.
  Widget _enCarrera(
    PartidaCarrera partida,
    int i,
    double t, {
    required double columna,
    required double figura,
    required double altoCarril,
  }) {
    final parcial = partida.parciales[i];
    final inicioX = i * columna + 4;
    final finX = (i + 1) * columna - figura - 6;
    final avance = ((t - parcial.inicio) / (parcial.fin - parcial.inicio))
        .clamp(0.0, 1.0);
    final corre = t >= parcial.inicio && t < parcial.fin;
    final hecho = t >= parcial.fin;
    final ultimo = i == partida.parciales.length - 1;
    var x = inicioX + (finX - inicioX) * avance;
    var y = (altoCarril - figura) / 2 + 6;
    var giro = 0.0;
    if (corre && parcial.bien) {
      y -= (math.sin(avance * math.pi * 5)).abs() * 8;
    } else if (corre) {
      x += math.sin(t * 40) * 3;
      giro = math.sin(t * 22) * .25;
    }
    final testigo = corre || (hecho && ultimo && partida.ganada);
    // Al ganar en Difícil se descubre de quién era cada parte.
    final revelar = partida.descubierto && !_enMarcha;
    return Positioned(
      left: x,
      top: y,
      width: figura,
      height: figura,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Opacity(
            opacity: hecho && !ultimo && !revelar ? .55 : 1,
            child: Transform.rotate(
              angle: giro,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _figura(partida, parcial.corredor, figura),
                  if (testigo)
                    Positioned(
                      right: -8,
                      top: figura * .45,
                      child: Container(
                        width: 16,
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: const Color(0xFF92400E),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  if (revelar && partida.nivel.lupa)
                    Positioned(
                      top: figura - 4,
                      left: -8,
                      width: figura + 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .92),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Texto(
                          parcial.corredor.nombre,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontWeight: FontWeight.w900,
                            fontSize: 10.5,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  if (corre && !parcial.bien)
                    Positioned(
                      top: -12,
                      left: figura / 2 - 10,
                      child: _marcaTramo(false),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _marcaTramo(bool bien) => ExcludeSemantics(
    child: Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: bien ? EstilosJuego.acierto : EstilosJuego.fallo,
          width: 2,
        ),
      ),
      child: Icon(
        bien ? Icons.check_rounded : Icons.priority_high_rounded,
        size: 15,
        color: bien ? EstilosJuego.acierto : EstilosJuego.fallo,
      ),
    ),
  );

  /// El equipo rival corre a ritmo constante por su calle.
  Widget _rival(
    PartidaCarrera partida,
    double t,
    double ancho,
    double altoCarril, {
    required bool vista,
  }) {
    final avance = vista ? (t / partida.tiempoRivalTotal).clamp(0.0, 1.0) : 0.0;
    final x = 4 + (ancho - 42) * avance;
    return Positioned(
      left: x,
      top: altoCarril + 4,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.directions_run_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
            if (avance == 0) ...[
              const SizedBox(width: 6),
              const Texto(
                'Equipo rival',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Quién ha llegado antes a la meta.
  Widget _podio(PartidaCarrera partida) {
    final colores = context.coloresNaturales;
    Widget puesto(
      String quien,
      IconData icono,
      Color color,
      bool primero,
    ) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, color: colores.contenido(color), size: 26),
        Texto(quien, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Container(
          width: 110,
          height: primero ? 44 : 26,
          decoration: BoxDecoration(
            color: primero ? const Color(0xFFFACC15) : const Color(0xFFCBD5E1),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          ),
          child: Icon(
            Icons.workspace_premium_rounded,
            color: primero ? const Color(0xFF854D0E) : const Color(0xFF475569),
          ),
        ),
      ],
    );
    final equipo = puesto(
      'Tu equipo',
      Icons.emoji_events_rounded,
      const Color(0xFF15803D),
      partida.ganada,
    );
    final rival = puesto(
      'Equipo rival',
      Icons.directions_run_rounded,
      const Color(0xFF7C3AED),
      !partida.ganada,
    );
    return Semantics(
      label: context.traducir(
        partida.ganada ? '¡Tu equipo gana la carrera!' : 'Gana el equipo rival',
      ),
      child: ExcludeSemantics(
        child: Row(
          key: const Key('carrera-podio'),
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: partida.ganada ? [equipo, rival] : [rival, equipo],
        ),
      ),
    );
  }

  // El banquillo: los corredores que aún no tienen tramo.

  Widget _salida(PartidaCarrera partida, RondaCarrera ronda) {
    final orden = _orden[ronda.id] ?? [for (final c in ronda.corredores) c.id];
    final enSalida = {for (final c in partida.enSalida) c.id: c};
    return DragTarget<String>(
      onAcceptWithDetails: (detalles) => _mover((p) => p.quitar(detalles.data)),
      builder: (context, _, _) => Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFF8F5EC)),
          borderRadius: BorderRadius.circular(EstilosJuego.radio),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Texto(
              partida.nivel.lupa ? 'Partes del cuerpo' : 'Corredores',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: .6,
                color: context.coloresNaturales.contenido(
                  const Color(0xFFB45309),
                ),
              ),
            ),
            const SizedBox(height: 6),
            if (enSalida.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Texto(
                  '¡Todos en su sitio!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, c) {
                  // Todos los corredores en una fila si caben; si no, en dos.
                  final n = ronda.corredores.length;
                  final enFila = (c.maxWidth - 6 * (n - 1)) / n;
                  final ancho = enFila >= 60
                      ? math.min(enFila, 88.0)
                      : math.min((c.maxWidth - 6 * 2) / 3, 88.0);
                  return Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final id in orden)
                        if (enSalida[id] case final corredor?)
                          _arrastrable(
                            partida,
                            corredor,
                            _tarjetaCorredor(partida, corredor, ancho),
                          ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _arrastrable(
    PartidaCarrera partida,
    CorredorCarrera corredor,
    Widget tarjeta,
  ) {
    return Draggable<String>(
      data: corredor.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.translate(
          offset: const Offset(-36, -36),
          child: _figura(partida, corredor, 72),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta),
      onDragStarted: () {
        if (partida.seleccionado != corredor.id) {
          setState(() => partida.seleccionado = null);
        }
      },
      child: tarjeta,
    );
  }

  Widget _figura(PartidaCarrera partida, CorredorCarrera corredor, double t) {
    if (partida.nivel.lupa && !partida.descubierto && corredor.lupa != null) {
      return LupaParte(
        dibujo: corredor.dibujo,
        lupa: corredor.lupa!,
        tamano: t,
      );
    }
    return DibujoCorredor(id: corredor.dibujo, tamano: t);
  }

  Widget _tarjetaCorredor(
    PartidaCarrera partida,
    CorredorCarrera corredor,
    double ancho,
  ) {
    final elegido = partida.seleccionado == corredor.id;
    final atascado = partida.fallados.contains(corredor.id);
    final colores = context.coloresNaturales;
    final nombre = _nombreVisible(partida, corredor.id);
    final estilo = TextStyle(
      fontWeight: FontWeight.w900,
      fontSize: partida.nivel.lupa || ancho < 72 ? 10.5 : 12,
      height: 1.1,
    );
    return Semantics(
      button: true,
      selected: elegido,
      label: context.traducir(nombre),
      child: GestureDetector(
        key: Key('corredor-${corredor.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _mover((p) => p.seleccionar(corredor.id)),
        child: AnimatedContainer(
          duration: duracionSeleccionPaso(context),
          width: ancho,
          padding: const EdgeInsets.fromLTRB(3, 5, 3, 5),
          decoration: BoxDecoration(
            color: colores.superficie(
              elegido ? const Color(0xFFECFDF3) : Colors.white,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colores.borde(
                elegido
                    ? EstilosJuego.acierto
                    : atascado
                    ? EstilosJuego.fallo
                    : const Color(0xFFE2DEC9),
              ),
              width: elegido || atascado ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: colores.sombra(const Color(0xFFD0C9B8)),
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _figura(
                partida,
                corredor,
                math.min(ancho - 14, partida.nivel.lupa ? 44.0 : 48.0),
              ),
              const SizedBox(height: 2),
              // Una sola palabra no se parte: se encoge un poco si no cabe.
              if (!context.traducir(nombre).contains(' '))
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Texto(nombre, maxLines: 1, style: estilo),
                )
              else
                Texto(
                  nombre,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: estilo,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
