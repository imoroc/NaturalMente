import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujo_savia.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_emociones.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/pregunta_test.dart';
import 'package:naturalmente/ui/texto.dart';

part 'juego/clasificar.dart';
part 'juego/controles.dart';
part 'juego/ordenar.dart';
part 'juego/datos_tarjetas.dart';
part 'juego/inspector_porte.dart';

class JuegoPage extends StatefulWidget {
  const JuegoPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<JuegoPage> createState() => _JuegoPageState();
}

class _JuegoPageState extends State<JuegoPage> with FeedbackAcierto<JuegoPage> {
  int? _nivelIdx;
  var _reto = 0;
  var _listo = false;
  int _intento = 1;
  Resultado? _resultado;
  String? _sitioElegido;
  bool _lugarAcertado = false;
  bool _adaptacionAcertada = false;
  bool _adaptacionVisible = false;
  String? _adaptacionElegida;
  Reto? _ultimoRetoCompletado;
  bool _baseCompletada = false;
  bool _finalVisible = false;
  bool _preguntaFinalAcertada = false;
  String? _preguntaFinalElegida;
  int _etapaGerminacion = 1;
  final Map<String, String> _valores = {};
  final List<String> _orden = [];
  final Set<String> _retosResueltosNivel = {};
  List<Opcion> _sitiosBarajados = const [];
  List<Opcion> _adaptacionOpcionesBarajadas = const [];
  List<Opcion> _finalOpcionesBarajadas = const [];
  List<Opcion> _pasosBarajados = const [];
  List<Control> _controlesBarajados = const [];
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;
  double? _progresoAntesDelPaso;

  bool get _conservarTablero =>
      widget.actividad.id == 'piezas' ||
      widget.actividad.id == 'sentidos' ||
      (widget.actividad.id == 'plato' && _nivelActual?.id != 'dificil');

  double get _progresoLugar =>
      (_retosResueltosNivel.length +
          (_retoCompleto ? 0 : (_lugarAcertado ? .65 : .25))) /
      _retosLugar.length;

  /// Cambia únicamente el reto presentado, después de confirmar el anterior.
  void _presentarSiguienteReto() {
    final siguiente = _siguienteRetoPendiente();
    if (siguiente == null) return;
    _reto = siguiente;
    _intento = 1;
    _resultado = null;
    _sitioElegido = null;
    _lugarAcertado = false;
    _adaptacionAcertada = false;
    _adaptacionElegida = null;
    _prepararBarajadoReto();
  }

  void _registrarPasoPrecision(bool acierto) {
    if (acierto) {
      final aLaPrimera = !_pistaEnPaso;
      final baseCombo =
          Alcance.maybeOf(context)?.progreso.comboActual ?? _comboActual;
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

  bool get _tieneNiveles => widget.actividad.nivelesLugar.isNotEmpty;

  NivelLugar? get _nivelActual => (!_tieneNiveles || _nivelIdx == null)
      ? null
      : widget.actividad.nivelesLugar[_nivelIdx!];

  List<Opcion> get _opcionesLugar =>
      _nivelActual?.opciones.isNotEmpty == true
          ? _nivelActual!.opciones
          : widget.actividad.opciones;

  List<Reto> get _retosLugar =>
      _nivelActual?.retos.isNotEmpty == true
          ? _nivelActual!.retos
          : widget.actividad.retos;

  List<Control> get _controlesActuales =>
      _nivelActual?.controles.isNotEmpty == true
          ? _nivelActual!.controles
          : widget.actividad.controles;

  List<Opcion> get _pasosActuales =>
      _nivelActual?.pasos.isNotEmpty == true
          ? _nivelActual!.pasos
          : widget.actividad.pasos;

  List<String> get _respuestaOrdenActual =>
      _nivelActual?.respuesta.isNotEmpty == true
          ? _nivelActual!.respuesta
          : widget.actividad.respuesta;

  bool get _pideAdaptacion => _nivelActual?.preguntaAdaptacion == true;

  bool get _retoCompleto =>
      _lugarAcertado && (!_pideAdaptacion || _adaptacionAcertada);

  String get _cursoActual => _nivelActual?.curso ?? widget.actividad.curso;

  int? _siguienteRetoPendiente() {
    final retos = _retosLugar;
    for (var step = 1; step <= retos.length; step++) {
      final idx = (_reto + step) % retos.length;
      if (!_retosResueltosNivel.contains(retos[idx].id)) {
        return idx;
      }
    }
    return null;
  }

  PreguntaExtra? get _adaptacionActualBarajada {
    final retos = _retosLugar;
    if (retos.isEmpty || _reto >= retos.length) return null;
    final original = retos[_reto].adaptacion;
    if (original == null) return null;
    return PreguntaExtra(
      enunciado: original.enunciado,
      opciones: _adaptacionOpcionesBarajadas.isNotEmpty
          ? _adaptacionOpcionesBarajadas
          : original.opciones,
      respuesta: original.respuesta,
      frases: original.frases,
    );
  }

  PreguntaExtra? get _preguntaFinalActualBarajada {
    final original = _nivelActual?.preguntaFinal;
    if (original == null) return null;
    return PreguntaExtra(
      enunciado: original.enunciado,
      opciones: _finalOpcionesBarajadas.isNotEmpty
          ? _finalOpcionesBarajadas
          : original.opciones,
      respuesta: original.respuesta,
      frases: original.frases,
    );
  }

  static const _sitiosFijos = {
    'piezas',
    'habitos',
    'dieta',
    'grupos',
    'polinizacion',
    'estaciones',
    'huerta',
    'plato',
    'emociones',
  };

  void _prepararBarajadoReto() {
    _adaptacionVisible = false;
    final retos = _retosLugar;
    if (retos.isEmpty || _reto >= retos.length) {
      _sitiosBarajados = _opcionesLugar;
      _adaptacionOpcionesBarajadas = const [];
      return;
    }
    final retoActual = retos[_reto];
    // En los juegos de clasificar, los grupos no se mueven entre retos:
    // salen siempre en el orden del catálogo.
    _sitiosBarajados = _sitiosFijos.contains(widget.actividad.id)
        ? _opcionesLugar
        : BarajadorOpciones.barajarConRespuesta<Opcion>(
            clave: 'sitios-${widget.actividad.id}-${_nivelActual?.id ?? 'base'}-${retoActual.id}',
            opciones: _opcionesLugar,
            idDe: (o) => o.id,
            respuestaCorrecta: retoActual.respuesta,
          );
    final adaptacion = retoActual.adaptacion;
    _adaptacionOpcionesBarajadas = adaptacion == null
        ? const []
        : BarajadorOpciones.barajarConRespuesta<Opcion>(
            clave: 'adaptacion-${widget.actividad.id}-${retoActual.id}',
            opciones: adaptacion.opciones,
            idDe: (o) => o.id,
            respuestaCorrecta: adaptacion.respuesta,
          );
  }

  void _prepararBarajadoNivel() {
    _prepararBarajadoReto();
    final preguntaFinal = _nivelActual?.preguntaFinal;
    _finalOpcionesBarajadas = preguntaFinal == null
        ? const []
        : BarajadorOpciones.barajarConRespuesta<Opcion>(
            clave: 'final-${widget.actividad.id}-${_nivelActual?.id ?? 'base'}',
            opciones: preguntaFinal.opciones,
            idDe: (o) => o.id,
            respuestaCorrecta: preguntaFinal.respuesta,
          );
    if (_controlesActuales.isNotEmpty) {
      _controlesBarajados = [
        for (final control in _controlesActuales)
          Control(
            id: control.id,
            nombre: control.nombre,
            opciones: BarajadorOpciones.barajarConRespuesta<Opcion>(
              clave:
                  'control-${widget.actividad.id}-${_nivelActual?.id ?? 'base'}-${control.id}',
              opciones: control.opciones,
              idDe: (o) => o.id,
              respuestaCorrecta: respuestaOptimaControl(control.id),
            ),
          ),
      ];
    } else {
      _controlesBarajados = const [];
    }
    if (_pasosActuales.isNotEmpty) {
      _pasosBarajados = BarajadorOpciones.barajarPasos(
        clave: 'pasos-${widget.actividad.id}-${_nivelActual?.id ?? 'base'}',
        pasos: _pasosActuales,
        ordenCorrecto: _respuestaOrdenActual,
      );
    } else {
      _pasosBarajados = const [];
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listo) return;
    _listo = true;
    final actividad = widget.actividad;
    _comboActual = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    if (_tieneNiveles) return;
    if (actividad.tipo == 'lugar' && _retosLugar.isNotEmpty) {
      final progreso = Alcance.of(context).progreso;
      final pendiente = _retosLugar.indexWhere(
        (reto) => !progreso.retoHecho(actividad, reto),
      );
      _reto = pendiente < 0 ? 0 : pendiente;
    }
    _prepararBarajadoNivel();
  }

  @override
  DatosFinJuego? construirFinJuego() {
    final completo = widget.actividad.tipo == 'lugar'
        ? _retoCompleto && _siguienteRetoPendiente() == null
        : _baseCompletada &&
              (_nivelActual?.preguntaFinal == null || _preguntaFinalAcertada);
    if (!completo) return null;
    return DatosFinJuego(
      actividad: widget.actividad.titulo,
      nivel: _nivelActual?.nombre ?? '',
      siguiente: prepararSiguienteNivel(
        widget.actividad.nivelesLugar,
        _nivelActual,
        (nivel) => nivel.nombre,
        (nivel) => _empezarNivel(widget.actividad.nivelesLugar.indexOf(nivel)),
      ),
      resumen: ResumenPrecisionFinal(
        semillasGanadas: _semillasSesion,
        mejorComboSesion: _mejorComboSesion,
        sinPistas: _pistasSesion == 0,
      ),
      onRepetir: () {
        if (_nivelIdx != null) {
          _empezarNivel(_nivelIdx!);
        } else {
          _otraVez();
        }
      },
      onCambiarNivel: _tieneNiveles ? _salirAlSelector : null,
      onVolver: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actividad = widget.actividad;
    final enSelector = _tieneNiveles && _nivelIdx == null;
    final retos = _retosLugar;
    final hayMasRetos = _siguienteRetoPendiente() != null;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Texto(
          enSelector ? actividad.titulo : _titulo(actividad),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          InsigniaPrecisionAppBar(
            combo: presentarCombo(_comboActual),
            semillasSesion: _semillasSesion,
            discreta: !enSelector,
          ),
        ],
      ),
      body: construirContenidoPaso(
        SafeArea(
          top: false,
          child: enSelector
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: _selector(),
                    ),
                  ),
                )
              : switch (actividad.tipo) {
                  'lugar' => _Lugar(
                    actividad: actividad,
                    nivelActual: _nivelActual,
                    curso: _cursoActual,
                    opciones: _sitiosBarajados.isNotEmpty
                        ? _sitiosBarajados
                        : _opcionesLugar,
                    retosNivel: retos,
                    organosColocados: {
                      ..._retosResueltosNivel,
                      if (_lugarAcertado) retos[_reto].id,
                    },
                    reto: retos[_reto],
                    ultimoRetoCompletado: _ultimoRetoCompletado,
                    preguntaAdaptacion: _adaptacionActualBarajada,
                    indice: _reto,
                    total: retos.length,
                    sitioElegido: _sitioElegido,
                    lugarAcertado: _lugarAcertado,
                    mostrarPreguntaAdaptacion: _adaptacionVisible,
                    adaptacionElegida: _adaptacionElegida,
                    retoCompleto: _retoCompleto,
                    resultado: _resultado,
                    progresoPresentado: fasePaso == FasePaso.confirmando
                        ? _progresoAntesDelPaso
                        : _progresoLugar,
                    pie: (_retoCompleto && !hayMasRetos) ? 'Volver' : null,
                    onSalirNivel: _tieneNiveles ? _salirAlSelector : null,
                    onSoltar: _soltar,
                    onSeleccionarReto: _seleccionarReto,
                    onResponderAdaptacion: _responderAdaptacion,
                    onCuriosidad: () => _mostrarCuriosidad(retos[_reto]),
                    onOtraVez: (_retoCompleto && !hayMasRetos)
                        ? () => _empezarNivel(_nivelIdx ?? 0)
                        : null,
                    onPie: _volver,
                  ),
                  'controles' => _Controles(
                    actividad: actividad,
                    nivelActual: _nivelActual,
                    curso: _cursoActual,
                    controles: _controlesBarajados.isNotEmpty
                        ? _controlesBarajados
                        : _controlesActuales,
                    valores: _valores,
                    etapaActual: _etapaGerminacion,
                    resultado: _resultado,
                    baseCompletada: _baseCompletada,
                    frase: _fraseControles(),
                    mostrarPreguntaFinal:
                        _finalVisible &&
                        _nivelActual?.preguntaFinal != null &&
                        !_preguntaFinalAcertada,
                    preguntaFinal: _preguntaFinalActualBarajada,
                    preguntaFinalElegida: _preguntaFinalElegida,
                    onSalirNivel: _tieneNiveles ? _salirAlSelector : null,
                    onElegir: (control, opcion) {
                      context.sonidoSeleccion();
                      setState(() {
                        _valores[control] = opcion;
                        if (_baseCompletada) {
                          _baseCompletada = false;
                          _finalVisible = false;
                          _preguntaFinalAcertada = false;
                          _preguntaFinalElegida = null;
                        }
                        _resultado = null;
                      });
                    },
                    onAvanzar: _avanzar,
                    onReiniciarBote: _otraVez,
                    onResponderFinal: _responderPreguntaFinal,
                    onCuriosidad: (_nivelActual?.curiosidad.isNotEmpty == true)
                        ? _mostrarCuriosidadControles
                        : null,
                    onOtraVez:
                        (_baseCompletada &&
                            (_nivelActual?.preguntaFinal == null ||
                                _preguntaFinalAcertada))
                        ? _otraVez
                        : null,
                    onVolver: _volver,
                  ),
                  _ => _Orden(
                    actividad: actividad,
                    nivelActual: _nivelActual,
                    curso: _cursoActual,
                    pasosTotales: _pasosActuales,
                    pasosDisponibles: _pasosBarajados.isNotEmpty
                        ? _pasosBarajados
                        : _pasosActuales,
                    respuestaCorrecta: _respuestaOrdenActual,
                    orden: _orden,
                    resultado: _resultado,
                    baseCompletada:
                        _baseCompletada &&
                        (_nivelActual?.preguntaFinal == null ||
                            _preguntaFinalAcertada),
                    mostrarPreguntaFinal:
                        _finalVisible &&
                        _nivelActual?.preguntaFinal != null &&
                        !_preguntaFinalAcertada,
                    preguntaFinal: _preguntaFinalActualBarajada,
                    preguntaFinalElegida: _preguntaFinalElegida,
                    onSalirNivel: _tieneNiveles ? _salirAlSelector : null,
                    onAnadir: (id) {
                      setState(() {
                        if (!_orden.contains(id)) {
                          _orden.add(id);
                          _resultado = null;
                        }
                      });
                      context.sonidoPaso(_orden.length);
                    },
                    onColocarEnHueco: (id, indice) {
                      setState(() {
                        final posActual = _orden.indexOf(id);
                        if (posActual >= 0) {
                          _orden.removeAt(posActual);
                        }
                        final destino = indice.clamp(0, _orden.length);
                        _orden.insert(destino, id);
                        _resultado = null;
                      });
                      context.sonidoPaso(_orden.length);
                    },
                    onQuitar: (indice) {
                      context.sonidoQuitar();
                      setState(() {
                        _orden.removeAt(indice);
                        _resultado = null;
                      });
                    },
                    onComprobar: _comprobar,
                    onResponderFinal: _responderPreguntaFinal,
                    onCuriosidad: (_nivelActual?.curiosidad.isNotEmpty == true)
                        ? _mostrarCuriosidadControles
                        : null,
                    onOtraVez: _otraVez,
                    onVolver: _volver,
                  ),
                },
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
    final niveles = widget.actividad.nivelesLugar;
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Burbuja(
            quien: widget.actividad.quien,
            frase:
                'Elige un nivel. Cada dificultad enseña nuevos retos y desbloquea sus propios cromos del cuaderno.',
            gesto: 'hola',
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < niveles.length; i++) ...[
            TarjetaJuego(
              claveAccion: Key('nivel-${niveles[i].id}'),
              borde: context.coloresNaturales.borde(
                progreso.nivelLugarHecho(widget.actividad, niveles[i].id)
                    ? EstilosJuego.acierto
                    : const Color(0xFF38BDF8),
              ),
              sombra: context.coloresNaturales.sombra(
                progreso.nivelLugarHecho(widget.actividad, niveles[i].id)
                    ? const Color(0xFF239E56)
                    : const Color(0xFF0284C7),
              ),
              radio: 20,
              onTap: () => _empezarNivel(i),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Texto(
                            niveles[i].nombre,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: context.coloresNaturales.contenido(
                                Color(0xFF1B3022),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var s = 0; s <= i; s++)
                              Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: context.coloresNaturales.contenido(
                                  progreso.nivelLugarHecho(
                                        widget.actividad,
                                        niveles[i].id,
                                      )
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    Texto('Pensado para ${niveles[i].curso}'),
                    EtiquetaRecomendado(nivelId: niveles[i].id),
                    if (niveles[i].resumen.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Texto(niveles[i].resumen),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final fichaId in Progreso.fichasDeNivel(
                          widget.actividad.id,
                          niveles[i].id,
                        ))
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context.coloresNaturales.superficie(
                                progreso.fichaDesbloqueada(fichaId)
                                    ? const Color(0xFFFEF3C7)
                                    : const Color(0xFFF1F5F9),
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: context.coloresNaturales.borde(
                                  progreso.fichaDesbloqueada(fichaId)
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  progreso.fichaDesbloqueada(fichaId)
                                      ? Icons.auto_stories_rounded
                                      : Icons.lock_outline_rounded,
                                  size: 13,
                                  color: context.coloresNaturales.contenido(
                                    progreso.fichaDesbloqueada(fichaId)
                                        ? const Color(0xFFB45309)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Texto(
                                    'Cromo: ${fichasCatalogo[fichaId] ?? fichaId}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: context.coloresNaturales.contenido(
                                        progreso.fichaDesbloqueada(fichaId)
                                            ? const Color(0xFF92400E)
                                            : const Color(0xFF475569),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (progreso.nivelLugarHecho(
                      widget.actividad,
                      niveles[i].id,
                    )) ...[
                      const SizedBox(height: 6),
                      Texto(
                        '✓ Nivel superado',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: context.coloresNaturales.contenido(
                            Color(0xFF15803D),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  String _titulo(Actividad actividad) {
    if (actividad.tipo != 'lugar') return actividad.titulo;
    return '${actividad.titulo} · ${_reto + 1} de ${_retosLugar.length}';
  }

  String? _fraseControles() {
    final resultado = _resultado;
    if (resultado == null) {
      if (_etapaGerminacion == 2) {
        return 'Día 3: ¡Ya asoma la raíz blanca! Se ha bebido el agua del primer día. ¿Qué necesita hoy para que suba el tallo?';
      }
      if (_etapaGerminacion == 3) {
        return 'Día 5: ¡El tallo ya sube hacia arriba! Decide el agua y la luz que necesita para que salgan sus hojas en el Día 7.';
      }
      if (_etapaGerminacion == 4) {
        return 'Día 7: La planta ha llegado al último día. ¿Qué luz necesitan sus hojas para ponerse verdes?';
      }
      final introNivel = _nivelActual?.intro ?? '';
      if (introNivel.isNotEmpty) return introNivel;
      return widget.actividad.intro.isNotEmpty
          ? widget.actividad.intro
          : 'Elige la base de la maceta, el agua y la luz de la ventana.';
    }
    if (resultado.estado != 'falta') return resultado.frase;
    final faltan = [
      for (final control in _controlesActuales)
        if (!_valores.containsKey(control.id)) control.nombre,
    ];
    if (faltan.isEmpty) return resultado.frase;
    if (faltan.length == 1) return 'Falta preparar ${faltan.single}.';
    return 'Falta preparar ${faltan.join(', ')}.';
  }

  void _empezarNivel(int idx) {
    ocultarAcierto();
    if (idx < 0 || idx >= widget.actividad.nivelesLugar.length) return;
    setState(() {
      _nivelIdx = idx;
      _reto = 0;
      _intento = 1;
      _resultado = null;
      _sitioElegido = null;
      _lugarAcertado = false;
      _adaptacionAcertada = false;
      _adaptacionElegida = null;
      _ultimoRetoCompletado = null;
      _baseCompletada = false;
      _finalVisible = false;
      _preguntaFinalAcertada = false;
      _preguntaFinalElegida = null;
      _etapaGerminacion = 1;
      _valores.clear();
      _orden.clear();
      _retosResueltosNivel.clear();
      _comboActual = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
      _mejorComboSesion = 0;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      _prepararBarajadoNivel();
    });
  }

  void _salirAlSelector() {
    ocultarAcierto();
    context.sonidoToque();
    setState(() {
      _nivelIdx = null;
      _reto = 0;
      _intento = 1;
      _resultado = null;
      _sitioElegido = null;
      _lugarAcertado = false;
      _adaptacionAcertada = false;
      _adaptacionElegida = null;
      _ultimoRetoCompletado = null;
      _baseCompletada = false;
      _finalVisible = false;
      _preguntaFinalAcertada = false;
      _preguntaFinalElegida = null;
      _etapaGerminacion = 1;
      _valores.clear();
      _orden.clear();
      _retosResueltosNivel.clear();
    });
  }

  void _seleccionarReto(String retoId) {
    if (pasoBloqueado) return;
    if (_lugarAcertado && !_retoCompleto) return;
    final retos = _retosLugar;
    final idx = retos.indexWhere((r) => r.id == retoId);
    if (idx < 0) return;
    if (_retosResueltosNivel.contains(retoId)) {
      _mostrarCuriosidad(retos[idx]);
      return;
    }
    if (idx == _reto) return;
    context.sonidoSeleccion();
    setState(() {
      _reto = idx;
      _intento = 1;
      _resultado = null;
      _sitioElegido = null;
      _lugarAcertado = false;
      _adaptacionAcertada = false;
      _adaptacionElegida = null;
      _prepararBarajadoReto();
    });
  }

  Future<void> _soltar(String sitio, {String? organoArrastrado}) async {
    if (pasoBloqueado) return;
    final actividad = widget.actividad;
    final retos = _retosLugar;
    if (_lugarAcertado) {
      if (!_retoCompleto) return;
      if (organoArrastrado != null &&
          !_retosResueltosNivel.contains(organoArrastrado)) {
        final idx = retos.indexWhere((r) => r.id == organoArrastrado);
        if (idx >= 0) {
          _reto = idx;
          _intento = 1;
          _lugarAcertado = false;
          _adaptacionAcertada = false;
          _adaptacionElegida = null;
          _prepararBarajadoReto();
        } else {
          return;
        }
      } else {
        final siguienteIdx = _siguienteRetoPendiente();
        if (siguienteIdx == null) return;
        _reto = siguienteIdx;
        _intento = 1;
        _lugarAcertado = false;
        _adaptacionAcertada = false;
        _adaptacionElegida = null;
        _prepararBarajadoReto();
      }
    } else if (organoArrastrado != null &&
        organoArrastrado != retos[_reto].id &&
        !_retosResueltosNivel.contains(organoArrastrado)) {
      final idx = retos.indexWhere((r) => r.id == organoArrastrado);
      if (idx >= 0) {
        _reto = idx;
        _intento = 1;
        _prepararBarajadoReto();
      }
    }
    final reto = retos[_reto];
    _progresoAntesDelPaso = _progresoLugar;
    if (!iniciarPasoEvaluado()) return;
    final resultado = resolverLugar(
      reto: reto,
      eleccion: sitio,
      intento: _intento,
    );
    setState(() {
      _sitioElegido = sitio;
      _resultado = resultado;
      if (resultado.acierto) {
        _lugarAcertado = true;
        if (!_pideAdaptacion) {
          _adaptacionAcertada = true;
          _retosResueltosNivel.add(reto.id);
          _ultimoRetoCompletado = reto;
        }
      } else {
        _intento += 1;
      }
    });
    if (resultado.acierto) {
      _registrarPasoPrecision(true);
      final terminaNivel = !_pideAdaptacion && _siguienteRetoPendiente() == null;
      if (terminaNivel) {
        mostrarAcierto(finalDeNivel: true);
      } else {
        confirmarPaso(
          conservarTablero: _conservarTablero,
          alContinuar: () {
            if (_pideAdaptacion) {
              _adaptacionVisible = true;
            } else {
              _presentarSiguienteReto();
            }
          },
        );
      }
      final nivelGuardado = _nivelActual;
      final pideAdaptacion = _pideAdaptacion;
      final progreso = Alcance.of(context).progreso;
      Future<bool> guardar() async {
        if (nivelGuardado == null || nivelGuardado.id == 'facil') {
          await progreso.marcarReto(actividad, reto);
        }
        if (!pideAdaptacion &&
            !const {
              'sentidos',
              'porte-planta',
              'plantas',
              'dieta',
              'grupos',
              'polinizacion',
              'estaciones',
              'huerta',
              'plato',
              'cuidados',
              'respiracion',
              'savia',
              'organos',
            }.contains(actividad.id)) {
          await progreso.desbloquearFicha(reto.id);
        }
        if (terminaNivel && nivelGuardado != null) {
          await progreso.marcarNivelLugar(actividad, nivelGuardado.id);
          await progreso.marcarActividad(actividad);
        }
        return true;
      }

      if (terminaNivel) {
        await registrarGuardadoFinal(guardar);
      } else {
        await registrarGuardadoIntermedio('lugar/${reto.id}', guardar);
      }
    } else {
      _registrarPasoPrecision(false);
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  Future<void> _responderAdaptacion(String eleccion) async {
    if (!_lugarAcertado || _adaptacionAcertada || pasoBloqueado) return;
    _progresoAntesDelPaso = _progresoLugar;
    if (!iniciarPasoEvaluado()) return;
    final actividad = widget.actividad;
    final reto = _retosLugar[_reto];
    final resultado = resolverAdaptacion(reto: reto, eleccion: eleccion);
    setState(() {
      _adaptacionElegida = eleccion;
      _resultado = resultado;
      if (resultado.acierto) {
        _adaptacionAcertada = true;
        _retosResueltosNivel.add(reto.id);
        _ultimoRetoCompletado = reto;
      }
    });
    if (resultado.acierto) {
      _registrarPasoPrecision(true);
      final terminaNivel = _siguienteRetoPendiente() == null;
      if (terminaNivel) {
        mostrarAcierto(finalDeNivel: true);
      } else {
        confirmarPaso(
          alContinuar: _presentarSiguienteReto,
          conservarTablero: _conservarTablero,
        );
      }
      final nivelGuardado = _nivelActual;
      final progreso = Alcance.of(context).progreso;
      Future<bool> guardar() async {
        if (!const {
          'sentidos',
          'porte-planta',
          'plantas',
          'dieta',
          'grupos',
          'polinizacion',
          'estaciones',
          'huerta',
          'plato',
          'cuidados',
          'respiracion',
          'savia',
          'organos',
        }.contains(actividad.id)) {
          await progreso.desbloquearFicha(reto.id);
        }
        if (nivelGuardado != null && terminaNivel) {
          await progreso.marcarNivelLugar(actividad, nivelGuardado.id);
          await progreso.marcarActividad(actividad);
        }
        return true;
      }

      if (terminaNivel) {
        await registrarGuardadoFinal(guardar);
      } else {
        await registrarGuardadoIntermedio('adaptacion/${reto.id}', guardar);
      }
    } else {
      _registrarPasoPrecision(false);
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  void _mostrarCuriosidad(Reto reto) {
    if (reto.curiosidad.isEmpty) return;
    context.sonidoDescubrimiento();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.coloresNaturales.superficie(
        const Color(0xFFFDFBF7),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _Miniatura(id: reto.id, tamano: 64),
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
                          reto.nombre,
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
                frase: reto.curiosidad,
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

  void _mostrarCuriosidadControles() {
    final curiosidad = _nivelActual?.curiosidad ?? '';
    if (curiosidad.isEmpty) return;
    context.sonidoDescubrimiento();
    final fichasNivel = Progreso.fichasDeNivel(
      widget.actividad.id,
      _nivelActual?.id ?? 'facil',
    );
    final fichaId = fichasNivel.isNotEmpty
        ? fichasNivel.first
        : (widget.actividad.id == 'vida' ? 'una-vida' : 'semilla');
    final fichasCatalogo = Alcance.of(context).catalogo.fichas;
    final ficha = fichasCatalogo.where((f) => f.id == fichaId).firstOrNull;
    final tituloModal =
        ficha?.titulo ??
        (widget.actividad.sujeto.isNotEmpty
            ? widget.actividad.sujeto
            : widget.actividad.titulo);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.coloresNaturales.superficie(
        const Color(0xFFFDFBF7),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IlustracionFicha(id: fichaId, alto: 58),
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
                          tituloModal,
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
                frase: curiosidad,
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

  void _volver() {
    if (_tieneNiveles && _nivelIdx != null) {
      _salirAlSelector();
      return;
    }
    context.sonidoToque();
    Navigator.of(context).pop();
  }

  Future<void> _avanzar() async {
    if (_baseCompletada || !iniciarPasoEvaluado()) return;
    final actividad = widget.actividad;
    final paso = resolverPasoGerminacion(
      actividad: actividad,
      valores: _valores,
      etapaActual: _etapaGerminacion,
      nivel: _nivelActual,
    );
    final pideFinal = _nivelActual?.preguntaFinal != null;
    setState(() {
      _etapaGerminacion = paso.etapaAlcanzada;
      _resultado = Resultado(
        acierto: paso.experimentoCompletado,
        estado: paso.estado,
        frase: paso.frase,
        gesto: paso.gesto,
      );
      if (paso.avanzaEtapa && paso.etapaAlcanzada < 4) {
        // Al crecer entre días, la semilla bebe el agua del bote
        // para que el alumno vuelva a regarla en el nuevo día.
        // El nuevo riego se solicita después de confirmar la etapa.
      }
      if (paso.experimentoCompletado) {
        _baseCompletada = true;
        if (!pideFinal) {
          _preguntaFinalAcertada = true;
        }
      }
    });
    if (paso.experimentoCompletado) {
      _registrarPasoPrecision(true);
      if (!pideFinal) {
        mostrarAcierto(finalDeNivel: true);
      } else {
        confirmarPaso(
          alContinuar: () {
            _finalVisible = true;
          },
          conservarTablero: true,
        );
      }
    } else if (paso.avanzaEtapa) {
      _registrarPasoPrecision(true);
      confirmarPaso(
        alContinuar: () {
          if (paso.etapaAlcanzada < 4) _valores['agua'] = 'poca';
        },
        conservarTablero: true,
      );
    } else {
      _registrarPasoPrecision(false);
      terminarIntentoConPista();
      context.sonidoPista();
    }
    if (paso.experimentoCompletado && !pideFinal) {
      final nivelGuardado = _nivelActual;
      final progreso = Alcance.of(context).progreso;
      Future<bool> guardar() async {
        if (nivelGuardado != null) {
          await progreso.marcarNivelLugar(actividad, nivelGuardado.id);
        }
        await progreso.marcarActividad(actividad);
        return true;
      }

      await registrarGuardadoFinal(guardar);
    }
  }

  void _otraVez() {
    ocultarAcierto();
    context.sonidoToque();
    setState(() {
      _valores.clear();
      _orden.clear();
      _resultado = null;
      _baseCompletada = false;
      _finalVisible = false;
      _preguntaFinalAcertada = false;
      _preguntaFinalElegida = null;
      _etapaGerminacion = 1;
      _prepararBarajadoNivel();
    });
  }

  Future<void> _comprobar() async {
    if (_baseCompletada || !iniciarPasoEvaluado()) return;
    final actividad = widget.actividad;
    final resultado = resolverOrden(
      actividad: actividad,
      orden: _orden,
      nivel: _nivelActual,
    );
    final pideFinal = _nivelActual?.preguntaFinal != null;
    setState(() {
      _resultado = resultado;
      if (resultado.acierto) {
        _baseCompletada = true;
        if (!pideFinal) {
          _preguntaFinalAcertada = true;
        }
      }
    });
    if (resultado.acierto) {
      _registrarPasoPrecision(true);
      if (!pideFinal) {
        mostrarAcierto(finalDeNivel: true);
      } else {
        confirmarPaso(
          alContinuar: () {
            _finalVisible = true;
          },
          conservarTablero: true,
        );
      }
    } else {
      _registrarPasoPrecision(false);
      terminarIntentoConPista();
      context.sonidoPista();
    }
    if (resultado.acierto && !pideFinal) {
      final nivelGuardado = _nivelActual;
      final progreso = Alcance.of(context).progreso;
      Future<bool> guardar() async {
        if (nivelGuardado != null) {
          await progreso.marcarNivelLugar(actividad, nivelGuardado.id);
        }
        await progreso.marcarActividad(actividad);
        return true;
      }

      await registrarGuardadoFinal(guardar);
    }
  }

  Future<void> _responderPreguntaFinal(String eleccion) async {
    final pregunta = _nivelActual?.preguntaFinal;
    if (!_baseCompletada ||
        _preguntaFinalAcertada ||
        pregunta == null ||
        !iniciarPasoEvaluado()) {
      return;
    }
    final actividad = widget.actividad;
    final resultado = resolverPreguntaExtra(
      pregunta: pregunta,
      eleccion: eleccion,
    );
    setState(() {
      _preguntaFinalElegida = eleccion;
      _resultado = resultado;
      if (resultado.acierto) {
        _preguntaFinalAcertada = true;
      }
    });
    if (resultado.acierto) {
      _registrarPasoPrecision(true);
      mostrarAcierto(finalDeNivel: true);
      final nivelGuardado = _nivelActual;
      final progreso = Alcance.of(context).progreso;
      Future<bool> guardar() async {
        if (nivelGuardado != null) {
          await progreso.marcarNivelLugar(actividad, nivelGuardado.id);
        }
        await progreso.marcarActividad(actividad);
        return true;
      }

      await registrarGuardadoFinal(guardar);
    } else {
      _registrarPasoPrecision(false);
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }
}
