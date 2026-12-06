import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/nacimiento.dart';
import 'package:naturalmente/reglas/nacimiento.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_nacimiento.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/pregunta_test.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/texto.dart';

class NacimientoPage extends StatefulWidget {
  const NacimientoPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<NacimientoPage> createState() => _NacimientoPageState();
}

class _NacimientoPageState extends State<NacimientoPage>
    with FeedbackAcierto<NacimientoPage> {
  NivelNacimiento? _nivel;
  PartidaClasificar? _clasificar;
  PartidaCiclos? _ciclos;
  PartidaParejas? _parejas;
  PartidaDesarrollos? _desarrollos;
  List<String> _criasBandeja = const [];
  List<String> _adultosBandeja = const [];
  final Map<String, List<Opcion>> _tiposBarajados = {};
  final _pregunta = GlobalKey();
  bool _preguntaCicloVisible = false;
  bool _guardando = false;
  bool _guardado = false;
  int _ronda = 0;
  List<String> _animalesBandeja = const [];
  final Map<String, List<Opcion>> _pasosBandeja = {};
  final Map<String, List<Opcion>> _opcionesPregunta = {};
  final Map<String, String> _elegidas = {};
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;

  Nacimiento get _nacimiento => widget.actividad.nacimiento!;

  bool get _completa =>
      _clasificar?.completa == true || _ciclos?.completa == true;

  /// En qué parte del nivel está el niño.
  String get _fase => _clasificar != null
      ? 'separar'
      : _ciclos != null
      ? 'ciclo'
      : _parejas != null
      ? 'parejas'
      : 'desarrollos';

  void _empezar(NivelNacimiento nivel) {
    ocultarAcierto();
    final pasos = <String, List<Opcion>>{};
    final opciones = <String, List<Opcion>>{};
    final tipos = <String, List<Opcion>>{
      for (final d in nivel.desarrollos)
        d.id: BarajadorOpciones.ordenRespuestas<Opcion>(
          opciones: nivel.tipos,
          idDe: (o) => o.id,
        ),
    };
    for (final ciclo in nivel.ciclos) {
      pasos[ciclo.id] = BarajadorOpciones.barajarPasos(
        clave: 'nacimiento-pasos-${nivel.id}-${ciclo.id}',
        pasos: ciclo.pasos,
        ordenCorrecto: ciclo.respuesta,
      );
      opciones[ciclo.id] = BarajadorOpciones.ordenRespuestas<Opcion>(
        opciones: ciclo.pregunta.opciones,
        idDe: (o) => o.id,
      );
    }
    setState(() {
      _ronda += 1;
      _nivel = nivel;
      _preguntaCicloVisible = false;
      // Fácil separa animales; Medio empieza por las parejas y sigue con el
      // ciclo; Difícil empieza por los desarrollos y sigue separando.
      _clasificar = nivel.separaAnimales
          ? PartidaClasificar(nacimiento: _nacimiento, nivel: nivel)
          : null;
      _parejas = nivel.parejas.isEmpty ? null : PartidaParejas(nivel: nivel);
      _ciclos = nivel.ordenaCiclos && nivel.parejas.isEmpty
          ? PartidaCiclos(nivel: nivel)
          : null;
      _desarrollos = nivel.desarrollos.isEmpty
          ? null
          : PartidaDesarrollos(nivel: nivel);
      _animalesBandeja = BarajadorOpciones.barajarIds(
        clave: 'nacimiento-animales-${nivel.id}',
        ids: nivel.separaAnimales
            ? nivel.animales
            : [for (final ser in nivel.seres) ser.id],
      );
      _criasBandeja = BarajadorOpciones.barajarIds(
        clave: 'nacimiento-crias-${nivel.id}',
        ids: [for (final p in nivel.parejas) p.id],
      );
      _adultosBandeja = BarajadorOpciones.barajarIds(
        clave: 'nacimiento-adultos-${nivel.id}',
        ids: [for (final p in nivel.parejas) p.adulto.id],
      );
      _tiposBarajados
        ..clear()
        ..addAll(tipos);
      _pasosBandeja
        ..clear()
        ..addAll(pasos);
      _opcionesPregunta
        ..clear()
        ..addAll(opciones);
      _elegidas.clear();
      final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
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

  void _salirAlSelector() {
    ocultarAcierto();
    context.sonidoToque();
    setState(() {
      _nivel = null;
      _clasificar = null;
      _ciclos = null;
      _parejas = null;
      _desarrollos = null;
    });
  }

  Future<void> _guardarSiCompleta() async {
    final partida = _nivel;
    if (partida == null || !_completa || _guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividadGuardada = widget.actividad;
    final nivelGuardado = partida.id;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelJuego(actividadGuardada, nivelGuardado);
        if (mounted && identical(partida, _nivel)) setState(() => _guardado = true);
        return true;
      } catch (_) {
        return false;
      } finally {
        if (mounted && identical(partida, _nivel)) setState(() => _guardando = false);
      }
    });
    if (mounted && identical(partida, _nivel)) setState(() => _guardando = false);
  }

  void _verPregunta() => mostrarDestinoPaso(_pregunta);

  // ----- Fácil: separar animales -----

  void _colocarAnimal(String animal, String nido) {
    if (!iniciarPasoEvaluado()) return;
    setState(() => _clasificar!.colocar(animal, nido));
    final acierto = _clasificar!.resultado?.acierto ?? false;
    _registrarPasoPrecision(acierto);
    if (acierto) {
      if (_completa) {
        mostrarAcierto(finalDeNivel: true);
      } else {
        confirmarPaso(alContinuar: () {}, conservarTablero: true);
      }
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
    _guardarSiCompleta();
  }

  void _tocarNido(String nido) {
    if (pasoBloqueado) return;
    final partida = _clasificar!;
    final elegido = partida.seleccionado;
    if (elegido == null) {
      context.sonidoPista();
      setState(() {
        partida.resultado = const Resultado(
          acierto: false,
          frase: 'Elige primero un animal.',
          estado: 'falta',
          gesto: 'hola',
        );
      });
      return;
    }
    _colocarAnimal(elegido, nido);
  }

  // ----- Medio: emparejar cada cría con su adulto -----

  void _emparejar(String cria, String adulto) {
    final partida = _parejas!;
    if (partida.emparejadas.containsKey(cria) ||
        !partida.adultoLibre(adulto) ||
        !iniciarPasoEvaluado()) {
      return;
    }
    setState(() => partida.emparejar(cria, adulto));
    final acierto = partida.resultado?.acierto ?? false;
    _registrarPasoPrecision(acierto);
    if (acierto && partida.completa) {
      // Con todas las parejas hechas, se pasa a ordenar el ciclo.
      final nivel = _nivel!;
      confirmarPaso(alContinuar: () => _ciclos = PartidaCiclos(nivel: nivel));
    } else if (acierto) {
      confirmarPaso(alContinuar: () {}, conservarTablero: true);
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  void _tocarAdulto(String adulto) {
    if (pasoBloqueado) return;
    final partida = _parejas!;
    final cria = partida.seleccionada;
    if (cria == null) {
      context.sonidoPista();
      setState(() {
        partida.resultado = const Resultado(
          acierto: false,
          frase: 'Elige primero una cría.',
          estado: 'falta',
          gesto: 'hola',
        );
      });
      return;
    }
    _emparejar(cria, adulto);
  }

  // ----- Difícil: qué desarrollo tiene cada animal -----

  void _elegirDesarrollo(String tipo) {
    final partida = _desarrollos!;
    if (partida.acertado ||
        partida.fallidos.contains(tipo) ||
        !iniciarPasoEvaluado()) {
      return;
    }
    setState(() => partida.elegir(tipo));
    final acierto = partida.acertado;
    _registrarPasoPrecision(acierto);
    if (acierto && partida.hayOtro) {
      confirmarPaso(alContinuar: partida.siguiente);
    } else if (acierto) {
      // Después de los desarrollos se separan los animales según nacen.
      final nivel = _nivel!;
      confirmarPaso(
        alContinuar: () => _clasificar = PartidaClasificar(
          nacimiento: _nacimiento,
          nivel: nivel,
        ),
      );
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  // ----- Medio: ordenar el ciclo -----

  void _comprobarCiclo() {
    if (_ciclos!.cicloOrdenado || !iniciarPasoEvaluado()) return;
    setState(() => _ciclos!.comprobar());
    final acierto = _ciclos!.resultado?.acierto ?? false;
    _registrarPasoPrecision(acierto);
    if (acierto) {
      confirmarPaso(
        alContinuar: () {
          _preguntaCicloVisible = true;
          _verPregunta();
        },
        conservarTablero: true,
      );
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  void _responder(String opcion) {
    final ciclos = _ciclos!;
    if (!ciclos.cicloOrdenado ||
        ciclos.preguntaAcertada ||
        !iniciarPasoEvaluado()) {
      return;
    }
    setState(() {
      _elegidas[ciclos.ciclo.id] = opcion;
      ciclos.responder(opcion);
    });
    final acierto = ciclos.resultado?.acierto ?? false;
    _registrarPasoPrecision(acierto);
    if (acierto && _completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardarSiCompleta();
    } else if (acierto) {
      confirmarPaso(
        alContinuar: () {
          ciclos.siguiente();
          _preguntaCicloVisible = false;
        },
      );
    } else {
      terminarIntentoConPista();
      context.sonidoPista();
    }
  }

  void _mostrarCuriosidad({
    required Widget dibujo,
    required String titulo,
    required String curiosidad,
  }) {
    context.sonidoDescubrimiento();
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
                  dibujo,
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

  @override
  DatosFinJuego? construirFinJuego() {
    if (!(_completa)) return null;
    final nivel = _nivel!;
    return DatosFinJuego(
      actividad: widget.actividad.titulo,
      nivel: nivel.nombre,
      siguiente: prepararSiguienteNivel(
        _nacimiento.niveles,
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
      onCambiarNivel: _salirAlSelector,
      onVolver: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nivel = _nivel;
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
            builder: (context, constraints) => nivel == null
                ? SingleChildScrollView(
                    key: ValueKey('selector-$_ronda'),
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 780),
                        child: _selector(),
                      ),
                    ),
                  )
                : _juego(nivel, math.min(constraints.maxWidth - 32, 780)),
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
    final niveles = _nacimiento.niveles;
    return ListenableBuilder(
      listenable: progreso,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Burbuja(
            quien: widget.actividad.quien,
            frase: 'Elige un nivel. Cada dificultad desbloquea un cromo sobre cómo nacen y crecen los animales.',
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
    NivelNacimiento nivel, {
    required int estrellas,
    required bool hecho,
    required Progreso progreso,
    required Map<String, String> fichasCatalogo,
  }) {
    final etiqueta = switch (nivel.id) {
      'facil' => 'Seis animales para separar',
      'medio' => 'Parejas de crías y un ciclo de vida',
      _ => 'Tipos de desarrollo y de nacimiento',
    };
    return TarjetaJuego(
      claveAccion: Key('nivel-${nivel.id}'),
      borde: context.coloresNaturales.borde(
        hecho ? EstilosJuego.acierto : const Color(0xFF38BDF8),
      ),
      sombra: context.coloresNaturales.sombra(
        hecho ? const Color(0xFF239E56) : const Color(0xFF0284C7),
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
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var s = 0; s < estrellas; s++)
                      Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: context.coloresNaturales.contenido(
                          hecho
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                  ],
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
                for (final id in _muestrasNivel(nivel)) ...[
                  DibujoNacimiento(id: id, tamano: 34),
                  const SizedBox(width: 6),
                ],
                const SizedBox(width: 2),
                Expanded(
                  child: Texto(
                    etiqueta,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            if (nivel.resumen.isNotEmpty) ...[
              const SizedBox(height: 6),
              Texto(nivel.resumen),
            ],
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

  List<String> _muestrasNivel(NivelNacimiento nivel) => switch (nivel.id) {
    'facil' => const ['huevo', 'barriga'],
    'medio' => const ['renacuajo', 'pollito'],
    _ => const ['ninfa', 'ovoviviparo'],
  };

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

  Widget _juego(NivelNacimiento nivel, double ancho) {
    final partes = _clasificar != null
        ? _juegoClasificar(_clasificar!, ancho)
        : _ciclos != null
        ? _juegoCiclos(_ciclos!, ancho)
        : _parejas != null
        ? _juegoParejas(_parejas!, ancho)
        : _juegoDesarrollos(_desarrollos!, ancho);
    // Arriba, la pregunta y el progreso (hasta la marca); abajo, Natu; en
    // medio, el resto.
    final corte = partes.indexOf(_corteCentro);
    final natu = partes.indexWhere((w) => w.key == _pregunta);
    final centro = [
      for (var k = corte + 1; k < partes.length; k++)
        if (k != natu) partes[k],
    ];
    return MarcoJuego(
      // Al cambiar de nivel, de ronda o de ciclo la pantalla vuelve arriba.
      claveDesplazamiento: ValueKey(
        '${nivel.id}-$_ronda-$_fase-'
        '${_ciclos?.indice ?? 0}-${_desarrollos?.indice ?? 0}',
      ),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('nacimiento-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _salirAlSelector,
        ),
        const SizedBox(height: 6),
        ...partes.take(corte),
      ],
      centro: (context, _, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...centro,
          if (_completa) ...[
            const SizedBox(height: 16),
            AnuncioPaso(
              child: Texto(
                switch (nivel.id) {
                  'facil' => '¡Has separado a todos los animales!',
                  'medio' => '¡Has descubierto cómo crecen las crías!',
                  _ => '¡Has comparado cómo nacen y crecen!',
                },
                key: const Key('nacimiento-completo'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('nacimiento-otra-vez'),
              style: EstilosJuego.accion,
              onPressed: _guardando
                  ? null
                  : () {
                      context.sonidoToque();
                      _empezar(nivel);
                    },
              child: const Texto('Otra vez'),
            ),
          ],
        ],
      ),
      abajo: [if (natu >= 0) partes[natu]],
    );
  }

  /// Marca, en la lista de cada parte del juego, dónde acaba lo que va fijo
  /// arriba (la pregunta y el progreso).
  static const _corteCentro = SizedBox.shrink(key: Key('corte-centro'));

  Widget _barra(double valor) => ProgresoPaso(
    child: LinearProgressIndicator(
      key: const Key('nacimiento-progreso'),
      value: valor,
      minHeight: 10,
      borderRadius: BorderRadius.circular(10),
      semanticsLabel: context.traducir('Progreso de ¿Huevo o barriga?'),
      semanticsValue: '${(valor * 100).round()} %',
    ),
  );

  Widget _burbuja(Resultado? resultado, String inicial) => AnuncioPaso(
    anunciar: true,
    child: Burbuja(
      quien: widget.actividad.quien,
      frase: resultado?.frase ?? inicial,
      gesto: resultado?.gesto ?? 'hola',
      compacta: true,
    ),
  );

  List<Widget> _juegoClasificar(PartidaClasificar partida, double ancho) {
    final nivel = partida.nivel;
    final seleccionado = partida.seleccionado;
    final nidos = partida.nidos;
    // Con tres sitios en una pantalla estrecha, uno debajo de otro.
    final enColumna = nidos.length > 2 && ancho < 560;
    // En Difícil esta es la segunda mitad del nivel.
    final avance = nivel.separaAnimales
        ? partida.progreso
        : .5 + partida.progreso / 2;
    return [
      Texto(
        partida.completa
            ? '¡Cada animal está en su sitio!'
            : nivel.separaAnimales
            ? '¿Nace de un huevo o de la barriga de su madre?'
            : '¿Cómo nace cada animal?',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 8),
      AnuncioPaso(
        child: Texto(
          'Animales colocados: ${partida.colocados.length} de ${partida.ids.length}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(height: 8),
      _barra(avance),
      _corteCentro,
      if (enColumna)
        for (final nido in nidos) ...[
          if (nido != nidos.first) const SizedBox(height: 10),
          _nido(nido, partida, compacto: true),
        ]
      else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final nido in nidos) ...[
              if (nido != nidos.first) const SizedBox(width: 12),
              Expanded(child: _nido(nido, partida)),
            ],
          ],
        ),
      const SizedBox(height: 12),
      if (!partida.completa) ...[
        Texto(
          seleccionado == null
              ? 'Elige un animal y toca cómo nace, o arrástralo.'
              : 'Seleccionado: ${partida.animal(seleccionado).nombre}. Toca cómo nace.',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final id
                in _animalesBandeja.isNotEmpty
                    ? _animalesBandeja
                    : partida.ids)
              if (!partida.colocados.containsKey(id))
                _tarjetaAnimal(partida.animal(id), partida, ancho),
          ],
        ),
      ],
      if (partida.colocados.isNotEmpty) ...[
        const SizedBox(height: 8),
        const Texto('Toca un animal colocado para leer su curiosidad.'),
      ],
      const SizedBox(height: 12),
      KeyedSubtree(
        key: _pregunta,
        child: _burbuja(
          partida.resultado,
          nivel.separaAnimales
              ? nivel.intro
              : 'Elige un animal y llévalo a cómo nace.',
        ),
      ),
    ];
  }

  /// El dibujo de un animal para separar. El tiburón y la víbora no tienen
  /// cromo propio: se dibujan con los de este juego y los de la reserva.
  Widget _dibujoAnimal(String id, double alto) => switch (id) {
    'tiburon' => DibujoNacimiento(id: id, tamano: alto),
    'serpiente' => SpriteEspecieSantuario(id: id, alto: alto),
    _ => IlustracionFicha(id: id, alto: alto),
  };

  Widget _nido(
    Opcion nido,
    PartidaClasificar partida, {
    bool compacto = false,
  }) {
    final (fondo, borde) = coloresNacimiento(nido.id);
    final fallo = partida.falloColocacion && partida.ultimoNido == nido.id;
    final colocados = partida.enNido(nido.id);
    return DragTarget<String>(
      onWillAcceptWithDetails: (detalles) =>
          !partida.colocados.containsKey(detalles.data),
      onAcceptWithDetails: (detalles) => _colocarAnimal(detalles.data, nido.id),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        final nombres = [
          for (final id in colocados) context.traducir(partida.animal(id).nombre),
        ].join(', ');
        final explicacion = partida.nivel.explicaciones[nido.id];
        Widget dibujo(double tamano) => Stack(
          clipBehavior: Clip.none,
          children: [
            DibujoNacimiento(id: nido.id, tamano: tamano),
            if (fallo)
              Positioned(
                right: -6,
                top: -6,
                child: CircleAvatar(
                  radius: 13,
                  backgroundColor: context.coloresNaturales.superficie(
                    EstilosJuego.fallo,
                  ),
                  child: Icon(
                    Icons.replay_rounded,
                    size: 16,
                    color: context.coloresNaturales.contenido(Colors.white),
                  ),
                ),
              ),
          ],
        );
        final alineado = compacto ? TextAlign.start : TextAlign.center;
        final titulo = Texto(
          nido.nombre,
          textAlign: alineado,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            color: context.coloresNaturales.contenido(const Color(0xFF1B3022)),
          ),
        );
        final detalle = explicacion == null
            ? null
            : Texto(
                explicacion,
                textAlign: alineado,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF475569),
                  ),
                ),
              );
        final animales = Wrap(
          spacing: 4,
          runSpacing: 4,
          alignment: compacto ? WrapAlignment.start : WrapAlignment.center,
          children: [
            for (final id in colocados) _animalColocado(partida.animal(id)),
          ],
        );
        return Semantics(
          button: true,
          label: fallo
              ? context.traducir('${nido.nombre}. Prueba otro sitio')
              : context.traducir(
                  '${nido.nombre}. Colocados: ${colocados.length}',
                ),
          value: nombres,
          child: TarjetaJuego(
            claveAccion: Key('nido-${nido.id}'),
            onTap: () => _tocarNido(nido.id),
            borde: context.coloresNaturales.borde(
              fallo
                  ? EstilosJuego.fallo
                  : encima || partida.seleccionado != null
                  ? Theme.of(context).colorScheme.primary
                  : borde,
            ),
            fondo: context.coloresNaturales.superficie(
              encima ? Colors.white : fondo,
            ),
            destacada: encima || partida.seleccionado != null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: compacto ? 0 : 170),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: compacto
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          dibujo(56),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                titulo,
                                ?detalle,
                                if (colocados.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  animales,
                                ],
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          dibujo(76),
                          const SizedBox(height: 6),
                          titulo,
                          if (detalle != null) ...[
                            const SizedBox(height: 2),
                            detalle,
                          ],
                          const SizedBox(height: 8),
                          animales,
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _animalColocado(Reto animal) {
    return Tooltip(
      message: context.traducir(animal.nombre),
      child: Material(
        color: context.coloresNaturales.superficie(Colors.white),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: Key('colocado-${animal.id}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => _mostrarCuriosidad(
            dibujo: _dibujoAnimal(animal.id, 64),
            titulo: animal.nombre,
            curiosidad: animal.curiosidad,
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: _dibujoAnimal(animal.id, 40),
          ),
        ),
      ),
    );
  }

  Widget _tarjetaAnimal(
    Reto animal,
    PartidaClasificar partida,
    double disponible,
  ) {
    final seleccionado = partida.seleccionado == animal.id;
    final textoGrande = MediaQuery.textScalerOf(context).scale(14) > 20;
    final ancho = textoGrande
        ? math.min(340.0, disponible)
        : math.min(240.0, (disponible - 8) / 2);
    // Tarjeta estrecha (móvil): sin el icono de la mano y con el dibujo algo
    // menor, para que los nombres no se partan a media palabra.
    final estrecha = ancho < 200;
    Widget tarjeta({VoidCallback? onTap, Key? clave}) => SizedBox(
      width: ancho,
      child: TarjetaJuego(
        claveAccion: clave,
        onTap: onTap,
        borde: context.coloresNaturales.borde(
          seleccionado
              ? Theme.of(context).colorScheme.primary
              : EstilosJuego.borde,
        ),
        fondo: context.coloresNaturales.superficie(
          seleccionado
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.white,
        ),
        destacada: seleccionado,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: estrecha ? 56 : 64),
          child: Padding(
            padding: EdgeInsets.all(estrecha ? 8 : 10),
            child: Row(
              children: [
                _dibujoAnimal(animal.id, estrecha ? 38 : 46),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Texto(
                        animal.nombre,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: estrecha ? 14 : null,
                            ),
                      ),
                      if (seleccionado)
                        Texto(
                          'Seleccionado',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                if (!estrecha || seleccionado) ...[
                const SizedBox(width: 6),
                Icon(
                  seleccionado ? Icons.check_circle : Icons.touch_app_outlined,
                  color: context.coloresNaturales.contenido(
                    Theme.of(context).colorScheme.primary,
                  ),
                  size: 20,
                ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return Draggable<String>(
      data: animal.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      onDragStarted: () {
        context.sonidoSeleccion();
        if (!pasoBloqueado) setState(() => partida.seleccionar(animal.id));
      },
      feedback: Material(
        color: context.coloresNaturales.superficie(Colors.transparent),
        child: Transform.translate(
          offset: const Offset(-48, -48),
          child: _dibujoAnimal(animal.id, 96),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta()),
      child: Semantics(
        selected: seleccionado,
        label: context.traducir('Animal ${animal.nombre}'),
        child: tarjeta(
          clave: Key('animal-${animal.id}'),
          onTap: () {
            context.sonidoSeleccion();
            if (!pasoBloqueado) setState(() => partida.seleccionar(animal.id));
          },
        ),
      ),
    );
  }

  List<Widget> _juegoCiclos(PartidaCiclos partida, double ancho) {
    final ciclo = partida.ciclo;
    final total = partida.nivel.ciclos.length;
    // En Medio el ciclo es la segunda mitad del nivel, después de las parejas.
    final avance = partida.nivel.parejas.isEmpty
        ? partida.progreso
        : .5 + partida.progreso / 2;
    final textoGrande = MediaQuery.textScalerOf(context).scale(14) > 20;
    final columnas = textoGrande || ancho < 300 ? 1 : 2;
    final anchoHueco = (ancho - 10 * (columnas - 1)) / columnas;
    final bandeja = _pasosBandeja[ciclo.id] ?? ciclo.pasos;
    final opciones = _opcionesPregunta[ciclo.id] ?? ciclo.pregunta.opciones;
    return [
      Texto(
        'Ciclo ${partida.indice + 1} de $total: ${ciclo.nombre}',
        key: Key('ciclo-${ciclo.id}'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 4),
      Texto(ciclo.intro),
      const SizedBox(height: 8),
      AnuncioPaso(
        child: Texto(
          'Pasos colocados: ${partida.colocados} de ${ciclo.pasos.length}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(height: 8),
      _barra(avance),
      _corteCentro,
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (var i = 0; i < ciclo.pasos.length; i++)
            SizedBox(width: anchoHueco, child: _hueco(partida, i)),
        ],
      ),
      if (partida.cicloOrdenado) ...[
        const SizedBox(height: 8),
        Texto(
          '↻ El adulto pone huevos y el ciclo vuelve a empezar.',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: context.coloresNaturales.contenido(Color(0xFF15803D)),
          ),
        ),
      ] else ...[
        if (partida.colocados < ciclo.pasos.length) ...[
          const SizedBox(height: 12),
          const Texto(
            'Toca un paso para ponerlo en el primer hueco libre, o arrástralo a su hueco.',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final paso in bandeja)
                if (!partida.estaColocado(paso.id))
                  _tarjetaPaso(paso, partida, ancho),
            ],
          ),
        ],
        if (partida.colocados > 0) ...[
          const SizedBox(height: 8),
          const Texto('Toca un hueco ocupado para devolver el paso.'),
        ],
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('comprobar-ciclo'),
          style: EstilosJuego.accion,
          onPressed: _comprobarCiclo,
          child: const Texto('Comprobar'),
        ),
      ],
      const SizedBox(height: 12),
      KeyedSubtree(
        key: _pregunta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _burbuja(partida.resultado, ciclo.intro),
            if (_preguntaCicloVisible) ...[
              const SizedBox(height: 16),
              PreguntaTest(
                key: ValueKey('pregunta-test-${ciclo.id}-$_ronda'),
                etiqueta: 'Pregunta del ciclo',
                contexto: '✓ Ciclo ordenado',
                enunciado: ciclo.pregunta.enunciado,
                claveEnunciado: Key('pregunta-${ciclo.id}'),
                opciones: [
                  for (final opcion in opciones)
                    OpcionTest(id: opcion.id, texto: opcion.nombre),
                ],
                respuesta: ciclo.pregunta.respuesta,
                elegida: _elegidas[ciclo.id],
                claveOpcion: (id) => Key('respuesta-${ciclo.id}-$id'),
                onResponder: _responder,
              ),
            ],
          ],
        ),
      ),
      if (partida.cicloOrdenado) ...[
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('curiosidad-ciclo'),
          style: EstilosJuego.accion,
          onPressed: () => _mostrarCuriosidad(
            dibujo: DibujoNacimiento(id: ciclo.respuesta[1], tamano: 64),
            titulo: ciclo.nombre,
            curiosidad: ciclo.curiosidad,
          ),
          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
          label: const Texto('Ver curiosidad'),
        ),
      ],
    ];
  }

  Widget _hueco(PartidaCiclos partida, int indice) {
    final ciclo = partida.ciclo;
    final pasoId = partida.orden[indice];
    final ordenado = partida.cicloOrdenado;
    final fallo = partida.primerFallo == indice;
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !ordenado,
      onAcceptWithDetails: (detalles) {
          setState(() => partida.colocarEn(detalles.data, indice));
          context.sonidoPaso(partida.colocados);
        },
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        final borde = ordenado
            ? EstilosJuego.acierto
            : fallo
            ? EstilosJuego.fallo
            : encima
            ? Theme.of(context).colorScheme.primary
            : pasoId == null
            ? const Color(0xFFCBD5E1)
            : const Color(0xFF38BDF8);
        final nombre = pasoId == null ? null : ciclo.paso(pasoId).nombre;
        return Semantics(
          button: pasoId != null && !ordenado,
          label: nombre == null
              ? context.traducir('Hueco ${indice + 1} vacío')
              : context.traducir('Hueco ${indice + 1}: $nombre'),
          hint: fallo ? context.traducir('Prueba otro paso aquí') : null,
          child: TarjetaJuego(
            claveAccion: Key('hueco-$indice'),
            onTap: pasoId == null || ordenado
                ? null
                : () {
                    setState(() => partida.quitar(indice));
                    context.sonidoQuitar();
                  },
            borde: context.coloresNaturales.borde(borde),
            fondo: context.coloresNaturales.superficie(
              ordenado
                  ? const Color(0xFFECFDF5)
                  : encima
                  ? const Color(0xFFE0F2FE)
                  : Colors.white,
            ),
            destacada: encima || fallo,
            radio: 18,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Padding(
                padding: const EdgeInsets.all(8),
                // Dibujo arriba y nombre debajo, a lo ancho del hueco, para
                // que palabras como «Renacuajo» no se partan en el móvil.
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: context.coloresNaturales.superficie(
                            ordenado
                                ? EstilosJuego.acierto
                                : const Color(0xFFF1F5F9),
                          ),
                          child: Texto(
                            '${indice + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                              color: context.coloresNaturales.contenido(
                                ordenado
                                    ? Colors.white
                                    : const Color(0xFF475569),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: pasoId == null
                                ? const SizedBox(height: 52)
                                : DibujoNacimiento(id: pasoId, tamano: 52),
                          ),
                        ),
                        SizedBox(
                          width: 26,
                          child: pasoId == null || ordenado
                              ? null
                              : Icon(
                                  fallo
                                      ? Icons.replay_rounded
                                      : Icons.close_rounded,
                                  size: 18,
                                  color: context.coloresNaturales.contenido(
                                    fallo
                                        ? EstilosJuego.fallo
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Texto(
                      nombre ?? 'Paso ${indice + 1}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: nombre == null
                            ? FontWeight.w700
                            : FontWeight.w800,
                        fontSize: 13.5,
                        color: context.coloresNaturales.contenido(
                          nombre == null
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tarjetaPaso(Opcion paso, PartidaCiclos partida, double disponible) {
    final textoGrande = MediaQuery.textScalerOf(context).scale(14) > 20;
    final ancho = textoGrande
        ? math.min(340.0, disponible)
        : math.min(240.0, (disponible - 8) / 2);
    Widget tarjeta({VoidCallback? onTap, Key? clave}) => SizedBox(
      width: ancho,
      child: TarjetaJuego(
        claveAccion: clave,
        onTap: onTap,
        borde: context.coloresNaturales.borde(const Color(0xFFBAE6FD)),
        radio: 18,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                DibujoNacimiento(id: paso.id, tamano: 48),
                const SizedBox(width: 8),
                Expanded(
                  child: Texto(
                    paso.nombre,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: context.coloresNaturales.contenido(
                        Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.add_circle_rounded,
                  color: context.coloresNaturales.contenido(Color(0xFF0284C7)),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Draggable<String>(
      data: paso.id,
      onDragStarted: () => context.sonidoSeleccion(),
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: context.coloresNaturales.superficie(Colors.transparent),
        child: Transform.translate(
          offset: const Offset(-36, -36),
          child: DibujoNacimiento(id: paso.id, tamano: 72),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta()),
      child: Semantics(
        label: context.traducir('Paso ${paso.nombre}'),
        child: tarjeta(
          clave: Key('paso-${paso.id}'),
          onTap: () {
            setState(() => partida.anadir(paso.id));
            context.sonidoPaso(partida.colocados);
          },
        ),
      ),
    );
  }

  // ----- Medio: parejas de crías y adultos -----

  List<Widget> _juegoParejas(PartidaParejas partida, double ancho) {
    final nivel = partida.nivel;
    final hechas = partida.emparejadas.length;
    final crias = [
      for (final id in _criasBandeja)
        if (!partida.emparejadas.containsKey(id)) partida.pareja(id),
    ];
    final adultos = [
      for (final id in _adultosBandeja)
        if (partida.adultoLibre(id))
          nivel.parejas.firstWhere((p) => p.adulto.id == id).adulto,
    ];
    final estrecho = ancho < 520;
    return [
      Texto(
        '¿En qué se convertirá cada cría?',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 8),
      AnuncioPaso(
        child: Texto(
          'Parejas: $hechas de ${nivel.parejas.length}',
          key: const Key('nacimiento-parejas'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(height: 8),
      _barra(partida.progreso / 2),
      _corteCentro,
      if (crias.isNotEmpty) ...[
        const Texto(
          'Toca una cría y después su adulto, o arrástrala hasta él.',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        _rotuloParejas('Crías', Icons.egg_alt_rounded),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final p in crias) _tarjetaCria(p, partida, ancho)],
        ),
        const SizedBox(height: 14),
        _rotuloParejas('Adultos', Icons.pets_rounded),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in adultos) _tarjetaAdulto(a, partida, ancho),
          ],
        ),
        const SizedBox(height: 16),
      ],
      // Lo que se va descubriendo: quién se parece y quién cambia.
      if (estrecho) ...[
        _columnaParejas(partida, cambia: false),
        const SizedBox(height: 10),
        _columnaParejas(partida, cambia: true),
      ] else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _columnaParejas(partida, cambia: false)),
            const SizedBox(width: 12),
            Expanded(child: _columnaParejas(partida, cambia: true)),
          ],
        ),
      const SizedBox(height: 12),
      KeyedSubtree(
        key: _pregunta,
        child: _burbuja(partida.resultado, nivel.intro),
      ),
    ];
  }

  Widget _rotuloParejas(String texto, IconData icono) => Row(
    children: [
      Icon(
        icono,
        size: 18,
        color: context.coloresNaturales.contenido(const Color(0xFF0369A1)),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Texto(
          texto,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: context.coloresNaturales.contenido(const Color(0xFF0369A1)),
          ),
        ),
      ),
    ],
  );

  double _anchoTarjeta(double disponible) {
    final textoGrande = MediaQuery.textScalerOf(context).scale(14) > 20;
    return textoGrande
        ? math.min(340.0, disponible)
        : math.min(240.0, (disponible - 8) / 2);
  }

  Widget _tarjetaCria(ParejaCria pareja, PartidaParejas partida, double ancho) {
    final seleccionada = partida.seleccionada == pareja.id;
    final estrecha = _anchoTarjeta(ancho) < 200;
    Widget tarjeta({VoidCallback? onTap, Key? clave}) => SizedBox(
      width: _anchoTarjeta(ancho),
      child: TarjetaJuego(
        claveAccion: clave,
        onTap: onTap,
        borde: context.coloresNaturales.borde(
          seleccionada
              ? Theme.of(context).colorScheme.primary
              : EstilosJuego.borde,
        ),
        fondo: context.coloresNaturales.superficie(
          seleccionada
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.white,
        ),
        destacada: seleccionada,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              DibujoNacimiento(id: pareja.id, tamano: estrecha ? 40 : 48),
              const SizedBox(width: 8),
              Expanded(
                child: Texto(
                  pareja.nombre,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: estrecha ? 14 : null,
                  ),
                ),
              ),
              // En el móvil la mano no cabe: solo se ve la marca al elegir.
              if (!estrecha || seleccionada)
                Icon(
                  seleccionada ? Icons.check_circle : Icons.touch_app_outlined,
                  size: 20,
                  color: context.coloresNaturales.contenido(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    void elegir() {
      context.sonidoSeleccion();
      if (!pasoBloqueado) setState(() => partida.seleccionar(pareja.id));
    }

    return Draggable<String>(
      data: pareja.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      onDragStarted: elegir,
      feedback: Material(
        color: context.coloresNaturales.superficie(Colors.transparent),
        child: Transform.translate(
          offset: const Offset(-40, -40),
          child: DibujoNacimiento(id: pareja.id, tamano: 80),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta()),
      child: Semantics(
        selected: seleccionada,
        label: context.traducir('Cría ${pareja.nombre}'),
        child: tarjeta(clave: Key('cria-${pareja.id}'), onTap: elegir),
      ),
    );
  }

  Widget _tarjetaAdulto(Opcion adulto, PartidaParejas partida, double ancho) {
    final fallo = partida.adultoFallido == adulto.id;
    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => !partida.emparejadas.containsKey(d.data),
      onAcceptWithDetails: (d) => _emparejar(d.data, adulto.id),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        final destacada = encima || partida.seleccionada != null;
        return Semantics(
          button: true,
          label: context.traducir('Adulto ${adulto.nombre}'),
          hint: fallo ? context.traducir('Prueba otro sitio') : null,
          child: SizedBox(
            width: _anchoTarjeta(ancho),
            child: TarjetaJuego(
              claveAccion: Key('adulto-${adulto.id}'),
              onTap: () => _tocarAdulto(adulto.id),
              borde: context.coloresNaturales.borde(
                fallo
                    ? EstilosJuego.fallo
                    : destacada
                    ? Theme.of(context).colorScheme.primary
                    : const Color(0xFFBAE6FD),
              ),
              fondo: context.coloresNaturales.superficie(
                encima ? const Color(0xFFE0F2FE) : Colors.white,
              ),
              destacada: destacada,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    DibujoNacimiento(
                      id: adulto.id,
                      tamano: _anchoTarjeta(ancho) < 200 ? 40 : 48,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Texto(
                        adulto.nombre,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: _anchoTarjeta(ancho) < 200 ? 14 : null,
                            ),
                      ),
                    ),
                    if (fallo)
                      Icon(
                        Icons.replay_rounded,
                        size: 20,
                        color: context.coloresNaturales.contenido(
                          EstilosJuego.fallo,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Las parejas ya hechas, separadas según si la cría ya se parecía a sus
  /// padres o si cambia de forma al crecer.
  Widget _columnaParejas(PartidaParejas partida, {required bool cambia}) {
    final parejas = [
      for (final p in partida.nivel.parejas)
        if (p.cambia == cambia && partida.emparejadas.containsKey(p.id)) p,
    ];
    final color = cambia ? const Color(0xFF9333EA) : const Color(0xFFD97706);
    Widget ser(String id, String nombre) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DibujoNacimiento(id: id, tamano: 50),
        const SizedBox(height: 2),
        Texto(
          nombre,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
        ),
      ],
    );
    return Container(
      key: Key('columna-${cambia ? 'cambia' : 'se-parece'}'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          cambia ? const Color(0xFFFAF5FF) : const Color(0xFFFFFBEB),
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.coloresNaturales.borde(color.withValues(alpha: .5)),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                cambia ? Icons.autorenew_rounded : Icons.family_restroom_rounded,
                size: 20,
                color: context.coloresNaturales.contenido(color),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  cambia
                      ? 'Al crecer cambia de forma'
                      : 'Al nacer ya se parece a sus padres',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: context.coloresNaturales.contenido(color),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (parejas.isEmpty)
            SizedBox(
              height: 40,
              child: Icon(
                Icons.more_horiz_rounded,
                color: context.coloresNaturales.contenido(
                  color.withValues(alpha: .5),
                ),
              ),
            ),
          for (final p in parejas)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Semantics(
                label: context.traducir(
                  '${p.nombre} se convierte en ${p.adulto.nombre}',
                ),
                child: ExcludeSemantics(
                  child: Row(
                    key: Key('pareja-${p.id}'),
                    children: [
                      Expanded(child: ser(p.id, p.nombre)),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: context.coloresNaturales.contenido(color),
                      ),
                      Expanded(child: ser(p.adulto.id, p.adulto.nombre)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ----- Difícil: cómo crece cada animal -----

  List<Widget> _juegoDesarrollos(PartidaDesarrollos partida, double ancho) {
    final animal = partida.actual;
    final total = partida.nivel.desarrollos.length;
    final opciones = _tiposBarajados[animal.id] ?? partida.nivel.tipos;
    return [
      Texto(
        'Animal ${partida.indice + 1} de $total: ${animal.nombre}',
        key: Key('desarrollo-${animal.id}'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 4),
      Texto(partida.nivel.intro),
      const SizedBox(height: 8),
      _barra(partida.progreso / 2),
      _corteCentro,
      _tiraEtapas(animal, ancho),
      const SizedBox(height: 14),
      PreguntaTest(
        key: ValueKey('desarrollo-test-${animal.id}-$_ronda'),
        etiqueta: 'Cómo crece',
        enunciado: '¿Cómo cambia al crecer?',
        claveEnunciado: Key('pregunta-desarrollo-${animal.id}'),
        opciones: [
          for (final o in opciones) OpcionTest(id: o.id, texto: o.nombre),
        ],
        respuesta: animal.tipo,
        elegida: partida.resultado?.estado,
        claveOpcion: (id) => Key('tipo-${animal.id}-$id'),
        onResponder: _elegirDesarrollo,
      ),
      const SizedBox(height: 12),
      KeyedSubtree(
        key: _pregunta,
        child: _burbuja(partida.resultado, partida.nivel.intro),
      ),
      // Los animales ya resueltos se quedan a la vista para compararlos.
      if (partida.indice > 0 || partida.acertado) ...[
        const SizedBox(height: 16),
        Texto(
          'Lo que has comparado',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        for (final d in partida.nivel.desarrollos.take(
          partida.indice + (partida.acertado ? 1 : 0),
        )) ...[
          _filaComparada(d, partida.nivel),
          const SizedBox(height: 8),
        ],
      ],
    ];
  }

  Widget _filaComparada(DesarrolloAnimal d, NivelNacimiento nivel) {
    final tipo = nivel.tipos.firstWhere((t) => t.id == d.tipo).nombre;
    return TarjetaJuego(
      claveAccion: Key('comparado-${d.id}'),
      onTap: () => _mostrarCuriosidad(
        dibujo: DibujoNacimiento(id: d.etapas.last.id, tamano: 64),
        titulo: d.nombre,
        curiosidad: d.curiosidad,
      ),
      borde: context.coloresNaturales.borde(EstilosJuego.acierto),
      fondo: context.coloresNaturales.superficie(const Color(0xFFF0FDF4)),
      radio: 16,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Texto(
                    d.nombre,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: context.coloresNaturales.contenido(
                    const Color(0xFF15803D),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 2,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (i, etapa) in d.etapas.indexed) ...[
                  if (i > 0)
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFF94A3B8),
                      ),
                    ),
                  DibujoNacimiento(id: etapa.id, tamano: 34),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Texto(
              tipo,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF15803D),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Las fases del animal, en orden y con flechas, para mirarlas antes de
  /// decidir qué desarrollo tiene.
  Widget _tiraEtapas(DesarrolloAnimal animal, double ancho) {
    // Que quepan todas en una fila: el relleno y el borde de la caja, una
    // flecha entre cada dos fases y la separación del Wrap entre piezas.
    final n = animal.etapas.length;
    final disponible = ancho - 28 - (n - 1) * 22 - (2 * n - 2) * 2;
    final tamano = (disponible / n - 6).clamp(48.0, 92.0);
    return Container(
      key: Key('etapas-${animal.id}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(Colors.white),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
          width: 2,
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 2,
        runSpacing: 10,
        children: [
          for (final (i, etapa) in animal.etapas.indexed) ...[
            if (i > 0)
              Icon(
                Icons.arrow_forward_rounded,
                size: 22,
                color: context.coloresNaturales.contenido(
                  const Color(0xFF94A3B8),
                ),
              ),
            SizedBox(
              width: tamano + 6,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DibujoNacimiento(id: etapa.id, tamano: tamano),
                  const SizedBox(height: 4),
                  Texto(
                    etapa.nombre,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
