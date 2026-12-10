import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/rescate.dart';
import 'package:naturalmente/reglas/rescate.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_guardas.dart';
import 'package:naturalmente/ui/dibujos_rescate.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/texto.dart';

/// Animales de la escena que ya tienen dibujo en los juegos nuevos.
const _animalesEscena = {'pez': 'trucha-arroyo', 'rana': 'rana-charca'};

class RescatePage extends StatefulWidget {
  const RescatePage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<RescatePage> createState() => _RescatePageState();
}

class _RescatePageState extends State<RescatePage>
    with FeedbackAcierto<RescatePage> {
  PartidaRescate? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  final Map<String, List<Medida>> _medidas = {};

  /// Medida tocada en la bandeja, a la espera de tocar su amenaza en el mapa.
  /// Elegirla no es todavía una respuesta.
  String? _medidaElegida;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  Rescate get _rescate => widget.actividad.rescate!;

  void _empezar(NivelRescate nivel) {
    ocultarAcierto();
    final medidas = <String, List<Medida>>{
      for (final especie in nivel.especies)
        especie.id: BarajadorOpciones.ordenRespuestas<Medida>(
          opciones: especie.medidas,
          idDe: (m) => m.id,
        ),
    };
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta += 1;
      _partida = PartidaRescate(
        nivel: nivel,
        residuos: BarajadorOpciones.ordenPreguntas(
          clave: 'residuos-${nivel.id}',
          preguntas: nivel.residuos,
        ),
        especies: BarajadorOpciones.ordenPreguntas(
          clave: 'especies-${nivel.id}',
          preguntas: nivel.especies,
        ),
      );
      _medidas
        ..clear()
        ..addAll(medidas);
      _medidaElegida = null;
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

  void _cambiar(void Function(PartidaRescate partida) accion) {
    final partida = _partida!;
    final estabaCompleta = partida.completa;
    if (estabaCompleta || !iniciarPasoEvaluado()) return;
    final anterior = partida.resultado;
    setState(() {
      accion(partida);
      _medidaElegida = null;
    });
    final resultado = partida.resultado;
    if (resultado == null || identical(resultado, anterior)) {
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(resultado.acierto);
    if (partida.completa && !estabaCompleta) {
      mostrarAcierto(finalDeNivel: true);
      _guardarSiCompleta();
    } else if (resultado.acierto) {
      // Dentro de una especie el mapa se queda quieto; al pasar a la
      // siguiente especie el tablero cambia con su transición.
      confirmarPaso(
        alContinuar: partida.siguiente,
        conservarTablero:
            partida.nivel.esEscena ||
            (partida.nivel.esEspecies && !partida.especieTerminada),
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
        if (mounted && identical(partida, _partida)) setState(() => _guardado = true);
        return true;
      } catch (_) {
        return false;
      } finally {
        if (mounted && identical(partida, _partida)) setState(() => _guardando = false);
      }
    });
    if (mounted && identical(partida, _partida)) setState(() => _guardando = false);
  }

  void _mostrarCuriosidad(NivelRescate nivel) {
    context.sonidoDescubrimiento();
    final fichas = Progreso.fichasDeNivel(widget.actividad.id, nivel.id);
    final fichaId = fichas.isEmpty ? 'menos-plasticos' : fichas.first;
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
                              Color(0xFF15803D),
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
        _rescate.niveles,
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
                        constraints: const BoxConstraints(maxWidth: 780),
                        child: _selector(),
                      ),
                    ),
                  )
                : _juego(
                          partida,
                          math.min(constraints.maxWidth - 32, 780),
                        ),
          ),
        ),
      ),
    );
  }

  Widget _selector() {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final fichasCatalogo = {
      for (final f in alcance.catalogo.fichas) f.id: f.titulo,
    };
    final niveles = _rescate.niveles;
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
    NivelRescate nivel, {
    required int estrellas,
    required bool hecho,
    required Progreso progreso,
    required Map<String, String> fichasCatalogo,
  }) {
    final muestras = <Widget>[
      if (nivel.esEscena) ...[
        const DibujoResiduo(id: 'botella', tamano: 38),
        const DibujoResiduo(id: 'lata', tamano: 38),
      ],
      if (nivel.esContenedores) ...[
        const DibujoContenedor(id: 'amarillo', tamano: 38),
        const DibujoContenedor(id: 'azul', tamano: 38),
      ],
      if (nivel.esEspecies) ...[
        const DibujoNuevoJuego(id: 'lince-cazador', tamano: 38),
        const DibujoNuevoJuego(id: 'oso-pardo', tamano: 38),
      ],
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
                  color: context.coloresNaturales.contenido(Color(0xFF15803D)),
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

  Widget _juego(PartidaRescate partida, double ancho) {
    final nivel = partida.nivel;
    return MarcoJuego(
      anchoMaximo: 780,
      claveDesplazamiento: ValueKey('${partida.nivel.id}-$_vuelta'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('rescate-cambiar-nivel'),
          onCambiarNivel: _guardando
              ? null
              : () {
                  ocultarAcierto();
                  setState(() => _partida = null);
                },
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('rescate-progreso'),
            value: partida.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Progreso de la reserva'),
            semanticsValue: '${(partida.progreso * 100).round()} %',
          ),
        ),
      ],
      // Los dibujos miden su alto con el ancho de la pantalla y colocan las
      // cosas con su ancho real (ver LayoutBuilder), que es mayor si el
      // centro se encoge.
      centro: (context, _, alto) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        if (nivel.esEscena) ..._escena(partida, ancho),
        if (nivel.esContenedores) ..._contenedores(partida, alto),
        if (nivel.esEspecies) ..._especies(partida, ancho),
        const SizedBox(height: 12),
        if (partida.completa) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('curiosidad-rescate'),
            style: EstilosJuego.accion,
            onPressed: () => _mostrarCuriosidad(nivel),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Texto('Ver curiosidad'),
          ),
        ],
        ],
      ),
      abajo: [
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: partida.resultado?.frase ?? nivel.intro,
            gesto: partida.resultado?.gesto ?? 'hola',
            compacta: true,
          ),
        ),
      ],
    );
  }

  // --- Fácil: la escena del bosque y el río ---

  List<Widget> _escena(PartidaRescate partida, double ancho) {
    final nivel = partida.nivel;
    final alto = math.min(ancho * .72, 420.0);
    final tamano = math.max(44.0, math.min(64.0, ancho / 7));
    return [
      Texto(
        'Basura recogida: ${partida.basuraRecogida} de ${partida.basuraTotal}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: alto,
          child: LayoutBuilder(
            builder: (context, c) => Stack(
              children: [
                const Positioned.fill(child: EscenaReserva()),
                for (final objeto in nivel.objetos)
                  Positioned(
                    left: objeto.x * (c.maxWidth - tamano),
                    top: objeto.y * (alto - tamano),
                    width: tamano,
                    height: tamano,
                    child: _objetoEscena(partida, objeto, tamano),
                  ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  Widget _objetoEscena(
    PartidaRescate partida,
    ObjetoEscena objeto,
    double tamano,
  ) {
    final recogido = partida.recogido(objeto.id);
    final fallo =
        partida.resultado?.acierto == false &&
        partida.ultimaEleccion == objeto.id;
    final animal = _animalesEscena[objeto.id];
    return IgnorePointer(
      ignoring: recogido,
      child: AnimatedOpacity(
        opacity: recogido ? 0 : 1,
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 350,
        ),
        child: Semantics(
          button: true,
          label: context.traducir(objeto.nombre),
          child: GestureDetector(
            key: Key('objeto-${objeto.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _cambiar((p) => p.tocar(objeto.id)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: fallo
                    ? Border.all(
                        color: context.coloresNaturales.borde(
                          EstilosJuego.fallo,
                        ),
                        width: 3,
                      )
                    : null,
              ),
              child: animal == null
                  ? DibujoResiduo(id: objeto.id, tamano: tamano)
                  : DibujoNuevoJuego(id: animal, tamano: tamano),
            ),
          ),
        ),
      ),
    );
  }

  // --- Medio: los contenedores ---

  List<Widget> _contenedores(PartidaRescate partida, double? alto) {
    final nivel = partida.nivel;
    final residuo = partida.residuoActual;
    return [
      Texto(
        'Residuos separados: ${partida.residuosColocados} de ${nivel.residuos.length}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      if (residuo != null)
        Center(
          child: Draggable<String>(
            data: residuo.id,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: Material(
              color: context.coloresNaturales.superficie(Colors.transparent),
              child: Transform.translate(
                offset: const Offset(-40, -40),
                child: DibujoResiduo(id: residuo.id, tamano: 80),
              ),
            ),
            childWhenDragging: Opacity(
              opacity: .35,
              child: _tarjetaResiduo(residuo),
            ),
            child: _tarjetaResiduo(residuo),
          ),
        ),
      const SizedBox(height: 10),
      // Los contenedores en dos filas que ocupan el hueco que deja el
      // residuo, sin pasarse del alto que hay para que no se corte la fila
      // de abajo.
      LayoutBuilder(
        builder: (context, c) {
          const separacion = 8.0;
          // Si no hay alto para dos filas (un móvil en horizontal), van
          // todos en una.
          final filas = alto == null
              ? (c.maxWidth < 600 ? 2 : 1)
              : ((alto - 150 - separacion) / 2 >= 96 || c.maxWidth < 480
                    ? 2
                    : 1);
          final porFila = (nivel.contenedores.length / filas).ceil();
          final anchoCelda =
              (c.maxWidth - separacion * (porFila - 1)) / porFila;
          final altoCelda = math.min(
            alto == null
                ? 150.0
                : ((alto - 150 - separacion * (filas - 1)) / filas).clamp(
                    96.0,
                    260.0,
                  ),
            anchoCelda * 1.1,
          );
          return Column(
            children: [
              for (var fila = 0; fila < filas; fila++) ...[
                if (fila > 0) const SizedBox(height: separacion),
                SizedBox(
                  height: altoCelda,
                  child: Row(
                    children: [
                      for (var i = fila * porFila;
                          i < math.min((fila + 1) * porFila, nivel.contenedores.length);
                          i++) ...[
                        if (i > fila * porFila) const SizedBox(width: separacion),
                        Expanded(
                          child: _botonContenedor(
                            partida,
                            nivel.contenedores[i],
                            math.max(90, altoCelda - 44),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    ];
  }

  Widget _tarjetaResiduo(Residuo residuo) {
    return Container(
      key: ValueKey('residuo-${residuo.id}'),
      width: 200,
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(Colors.white),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(Color(0xFFD0C9B8)),
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          DibujoResiduo(id: residuo.id, tamano: 64),
          const SizedBox(width: 8),
          Expanded(
            child: Texto(
              residuo.nombre,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _botonContenedor(
    PartidaRescate partida,
    Opcion contenedor,
    double lado,
  ) {
    final fallo =
        partida.resultado?.acierto == false &&
        partida.ultimaEleccion == contenedor.id;
    final (claro, oscuro) = coloresContenedor(contenedor.id);
    return DragTarget<String>(
      onAcceptWithDetails: (_) => _cambiar((p) => p.tirar(contenedor.id)),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return Semantics(
          button: true,
          label: context.traducir(contenedor.nombre),
          child: TarjetaJuego(
            claveAccion: Key('contenedor-${contenedor.id}'),
            onTap: () => _cambiar((p) => p.tirar(contenedor.id)),
            borde: context.coloresNaturales.borde(
              fallo
                  ? EstilosJuego.fallo
                  : encima
                  ? EstilosJuego.acierto
                  : oscuro,
            ),
            fondo: context.coloresNaturales.superficie(
              claro.withValues(alpha: encima ? .55 : .25),
            ),
            destacada: encima || fallo,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: DibujoContenedor(id: contenedor.id, tamano: lado),
                  ),
                  Texto(
                    contenedor.nombre,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 11.5,
                      height: 1.1,
                      color: context.coloresNaturales.contenido(
                        Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- Difícil: guardas de la reserva ---

  List<Widget> _especies(PartidaRescate partida, double ancho) {
    final nivel = partida.nivel;
    final especie = partida.especieActual;
    final aSalvo = Texto(
      'Especies a salvo: ${partida.especiesAyudadas} de ${nivel.especies.length}',
      style: const TextStyle(fontWeight: FontWeight.w800),
    );
    if (especie == null) return [aSalvo];
    final total = especie.amenazas.length;
    // El mapa y sus elementos crecen con el ancho, y cada elemento se coloca
    // en proporción, así que el paisaje queda igual en cualquier pantalla.
    final alto = math.min(ancho * .72, 420.0);
    final tamano = (math.min(ancho / 8, alto / 4.4)).clamp(36.0, 60.0);
    final anchoElemento = tamano * 1.75;
    final altoElemento = tamano * 1.35 + 30;
    return [
      aSalvo,
      const SizedBox(height: 6),
      _tarjetaEspecie(partida, especie),
      const SizedBox(height: 8),
      Texto(
        partida.actuando
            ? '2 · Lleva cada medida a la amenaza que soluciona'
            : '1 · Busca en el mapa lo que pone en peligro a esta especie',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w900,
          letterSpacing: .3,
          color: context.coloresNaturales.contenido(const Color(0xFFB45309)),
        ),
      ),
      const SizedBox(height: 2),
      Texto(
        partida.actuando
            ? 'Amenazas resueltas: ${partida.amenazasResueltas} de $total'
            : 'Amenazas encontradas: ${partida.amenazasEncontradas} de $total',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 6),
      ClipRRect(
        key: ValueKey('mapa-${especie.id}'),
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: alto,
          child: LayoutBuilder(
            builder: (context, c) => Stack(
              children: [
                Positioned.fill(
                  child: MapaHabitatReserva(habitat: especie.habitat),
                ),
                for (final elemento in especie.elementos)
                  // Un poco más ancho que el dibujo, para que la etiqueta no
                  // parta las palabras largas.
                  Positioned(
                    left: elemento.x * (c.maxWidth - anchoElemento - 4) - 8,
                    top: elemento.y * (alto - altoElemento - 4) + 4,
                    width: anchoElemento + 24,
                    child: _elementoMapa(partida, especie, elemento, tamano),
                  ),
              ],
            ),
          ),
        ),
      ),
      if (partida.actuando) ...[
        const SizedBox(height: 8),
        Texto(
          'Arrastra una medida hasta su amenaza, o tócala y toca la amenaza.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final medida in _medidas[especie.id] ?? especie.medidas)
              if (partida.medidasDisponibles.contains(medida))
                _tarjetaMedida(medida, ancho),
          ],
        ),
      ],
    ];
  }

  Widget _tarjetaEspecie(PartidaRescate partida, Especie especie) {
    final total = especie.amenazas.length;
    // La población empieza baja y se recupera con cada amenaza resuelta.
    final vivos = 1 + (4 * partida.amenazasResueltas / total).round();
    // Compacta: el dibujo a un lado y, al otro, el nombre, la población y la
    // presentación.
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFF0FDF4)),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFF4ADE80)),
          width: 2.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DibujoNuevoJuego(id: especie.dibujo, tamano: 64),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  especie.nombre,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Texto(
                  especie.presentacion,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Semantics(
                  label: context.traducir('Población'),
                  value: '$vivos / 5',
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Texto(
                        'Población',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            const Color(0xFF166534),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      for (var i = 0; i < 5; i++)
                        AnimatedOpacity(
                          opacity: i < vivos ? 1 : .2,
                          duration: Duration(
                            milliseconds: MediaQuery.disableAnimationsOf(context)
                                ? 0
                                : 450,
                          ),
                          child: DibujoNuevoJuego(id: especie.dibujo, tamano: 22),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _elementoMapa(
    PartidaRescate partida,
    Especie especie,
    ElementoMapa elemento,
    double tamano,
  ) {
    final detectada = partida.detectada(elemento.id);
    final resuelta = partida.resuelta(elemento.id);
    final actuando = partida.actuando;
    final fallo =
        partida.resultado?.acierto == false &&
        partida.ultimaEleccion == elemento.id;
    // En el paso 2 solo se puede actuar sobre las amenazas sin resolver.
    final destino = actuando && detectada && !resuelta;
    final apagado = actuando && !destino && !resuelta;
    final elegida = _medidaElegida;
    final medida = resuelta
        ? especie.medidas.firstWhere((m) => m.id == elemento.medida)
        : null;

    void tocar() {
      if (!actuando) {
        if (!detectada) _cambiar((p) => p.inspeccionar(elemento.id));
        return;
      }
      if (!destino) return;
      if (elegida == null) {
        context.sonidoPista();
        return;
      }
      _cambiar((p) => p.aplicar(elegida, elemento.id));
    }

    final color = resuelta
        ? EstilosJuego.acierto
        : detectada
        ? const Color(0xFFEA580C)
        : const Color(0xFF8D6E63);
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => destino,
      onAcceptWithDetails: (detalles) =>
          _cambiar((p) => p.aplicar(detalles.data, elemento.id)),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return AnimatedOpacity(
          opacity: apagado ? .45 : 1,
          duration: const Duration(milliseconds: 250),
          child: Semantics(
            button: true,
            label: context.traducir(
              resuelta && medida != null ? medida.nombre : elemento.nombre,
            ),
            child: GestureDetector(
              key: Key('mapa-${elemento.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: tocar,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: tamano * 1.75,
                        height: tamano * 1.35,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: resuelta
                              ? const Color(0x66DCFCE7)
                              : detectada
                              ? const Color(0x66FFEDD5)
                              : const Color(0x40FFFFFF),
                          border: Border.all(
                            color: fallo
                                ? EstilosJuego.fallo
                                : detectada || resuelta
                                ? color
                                : const Color(0xCCFFFFFF),
                            width: encima || (destino && elegida != null)
                                ? 4
                                : 2.5,
                          ),
                        ),
                        child: DibujoGuardas(
                          id: elemento.id,
                          remedio: resuelta ? elemento.medida : null,
                          ancho: tamano * 1.75 - 11,
                          alto: tamano * 1.35 - 11,
                        ),
                      ),
                      if (detectada || resuelta)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: CircleAvatar(
                            radius: 10,
                            backgroundColor: context.coloresNaturales.borde(
                              color,
                            ),
                            child: Icon(
                              resuelta
                                  ? Icons.check_rounded
                                  : Icons.priority_high_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.coloresNaturales.superficie(
                        const Color(0xE6FFFFFF),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Texto(
                      resuelta && medida != null
                          ? medida.nombre
                          : elemento.nombre,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: context.coloresNaturales.contenido(
                          const Color(0xFF3E2723),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tarjetaMedida(Medida medida, double ancho) {
    final elegida = _medidaElegida == medida.id;
    final tarjeta = Container(
      width: math.min(150, (ancho - 16) / 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          elegida ? const Color(0xFFE0F2FE) : Colors.white,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.coloresNaturales.borde(
            elegida ? const Color(0xFF0284C7) : const Color(0xFFE2DEC9),
          ),
          width: elegida ? 3 : 2,
        ),
      ),
      child: Row(
        children: [
          DibujoGuardas(id: medida.id, ancho: 40, alto: 34),
          const SizedBox(width: 6),
          Expanded(
            child: Texto(
              medida.nombre,
              maxLines: 3,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      selected: elegida,
      label: context.traducir(medida.nombre),
      child: Draggable<String>(
        data: medida.id,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: () {
          context.sonidoSeleccion();
          setState(() => _medidaElegida = medida.id);
        },
        feedback: Material(
          color: Colors.transparent,
          child: Transform.translate(
            offset: const Offset(-24, -24),
            child: DibujoGuardas(id: medida.id, ancho: 64, alto: 54),
          ),
        ),
        childWhenDragging: Opacity(opacity: .4, child: tarjeta),
        child: GestureDetector(
          key: Key('medida-${medida.id}'),
          onTap: () {
            context.sonidoSeleccion();
            setState(
              () => _medidaElegida = elegida ? null : medida.id,
            );
          },
          child: tarjeta,
        ),
      ),
    );
  }
}
