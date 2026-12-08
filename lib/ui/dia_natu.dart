import 'package:material_ui/material_ui.dart';

import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/dia_natu.dart';
import 'package:naturalmente/reglas/dia_natu.dart';
import 'package:naturalmente/reglas/resolver.dart';
import 'package:naturalmente/ui/burbuja.dart';
import 'package:naturalmente/ui/marco_juego.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_dia_natu.dart';
import 'package:naturalmente/ui/estilos_juego.dart';
import 'package:naturalmente/ui/feedback_acierto.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/nivel_recomendado.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// «Un día con Natu»: lo que hace Natu en cada momento del día cambia sus
/// medidores; en Medio se reparte el tiempo y en Difícil se investiga una
/// semana entera.
class DiaNatuPage extends StatefulWidget {
  const DiaNatuPage({required this.actividad, super.key});

  final Actividad actividad;

  @override
  State<DiaNatuPage> createState() => _DiaNatuPageState();
}

class _DiaNatuPageState extends State<DiaNatuPage>
    with FeedbackAcierto<DiaNatuPage> {
  PartidaDia? _partida;
  bool _guardando = false;
  bool _guardado = false;
  int _vuelta = 0;
  int _comboActual = 0;
  int _mejorComboSesion = 0;
  int _semillasSesion = 0;
  bool _pistaEnPaso = false;
  int _pistasSesion = 0;
  String? _aviso;

  /// La opción que se acaba de elegir, para marcarla.
  String? _elegida;

  /// El orden en que se ven las opciones de cada paso, barajado una vez por
  /// partida para que la mejor no esté siempre en el mismo sitio.
  final Map<String, List<OpcionDia>> _orden = {};

  List<OpcionDia> _barajadas(
    String clave,
    List<OpcionDia> opciones,
    String respuesta,
  ) => _orden[clave] ??= BarajadorOpciones.ordenRespuestas(
    opciones: opciones,
    idDe: (o) => o.id,
  );

  DiaNatu get _dia => widget.actividad.dia!;

  void _empezar(NivelDia nivel) {
    ocultarAcierto();
    final comboGlobal = Alcance.maybeOf(context)?.progreso.comboActual ?? 0;
    setState(() {
      _vuelta++;
      _partida = PartidaDia(nivel: nivel);
      _guardando = false;
      _guardado = false;
      _comboActual = comboGlobal;
      _mejorComboSesion = comboGlobal;
      _semillasSesion = 0;
      _pistaEnPaso = false;
      _pistasSesion = 0;
      reiniciarPrecisionSesion();
      _aviso = null;
      _elegida = null;
      _orden.clear();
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

  /// Evalúa algo y muestra el resultado.
  void _evaluar(Resultado? Function(PartidaDia p) accion) {
    final p = _partida!;
    if (p.pasoHecho || !iniciarPasoEvaluado()) return;
    Resultado? r;
    setState(() {
      _aviso = null;
      r = accion(p);
    });
    if (r == null) {
      terminarIntentoConPista();
      return;
    }
    _registrarPasoPrecision(r!.acierto);
    if (!r!.acierto) {
      terminarIntentoConPista();
      context.sonidoPista();
      return;
    }
    if (p.completa) {
      mostrarAcierto(finalDeNivel: true);
      _guardar();
      return;
    }
    if (p.pasoHecho) {
      confirmarPaso(
        alContinuar: () {
          p.siguiente();
          _aviso = null;
          _elegida = null;
        },
      );
    } else {
      confirmarPaso(alContinuar: () {}, conservarTablero: true);
    }
  }

  void _cambiar(VoidCallback cambio) {
    final p = _partida!;
    if (p.pasoHecho || pasoBloqueado) return;
    context.sonidoSeleccion();
    setState(() {
      _aviso = null;
      cambio();
    });
  }

  Future<void> _guardar() async {
    final partida = _partida;
    if (partida == null || !partida.completa || _guardando || _guardado) return;
    final progreso = Alcance.of(context).progreso;
    final actividad = widget.actividad;
    final nivel = partida.nivel.id;
    setState(() => _guardando = true);
    await registrarGuardadoFinal(() async {
      try {
        await progreso.marcarNivelJuego(actividad, nivel);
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

  void _cambiarNivel() {
    ocultarAcierto();
    setState(() => _partida = null);
  }

  @override
  DatosFinJuego? construirFinJuego() {
    final p = _partida;
    if (p == null || !p.completa) return null;
    final nivel = p.nivel;
    return DatosFinJuego(
      actividad: widget.actividad.titulo,
      nivel: nivel.nombre,
      siguiente: prepararSiguienteNivel(
        _dia.niveles,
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
      onCambiarNivel: _cambiarNivel,
      onVolver: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _partida;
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
          child: p == null
              ? SingleChildScrollView(
                  key: ValueKey('selector-$_vuelta'),
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: _selector(),
                    ),
                  ),
                )
              : _juego(p),
        ),
      ),
    );
  }

  // --- Selector ---

  Widget _selector() {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final fichas = {for (final f in alcance.catalogo.fichas) f.id: f.titulo};
    final colores = context.coloresNaturales;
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
          for (var i = 0; i < _dia.niveles.length; i++) ...[
            Builder(
              builder: (context) {
                final nivel = _dia.niveles[i];
                final hecho = progreso.nivelJuegoHecho(
                  widget.actividad,
                  nivel.id,
                );
                return TarjetaJuego(
                  claveAccion: Key('nivel-${nivel.id}'),
                  borde: colores.borde(
                    hecho ? EstilosJuego.acierto : const Color(0xFFF59E0B),
                  ),
                  sombra: colores.sombra(
                    hecho ? const Color(0xFF239E56) : const Color(0xFFB45309),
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
                            for (var s = 0; s <= i; s++)
                              Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: colores.contenido(
                                  hecho
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                          ],
                        ),
                        Texto(
                          'Pensado para ${nivel.curso}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        EtiquetaRecomendado(nivelId: nivel.id),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            IconoMomentoDia(
                              momento: switch (nivel.id) {
                                'facil' => 'despertar',
                                'medio' => 'noche',
                                _ => 'semana',
                              },
                              tamano: 40,
                            ),
                            const SizedBox(width: 4),
                            DibujoOpcionDia(
                              id: switch (nivel.id) {
                                'facil' => 'desayuno-completo',
                                'medio' => 'cena-enorme',
                                _ => 'dormir-diez-horas',
                              },
                              tamano: 44,
                            ),
                            const SizedBox(width: 8),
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
                              Texto(
                                'Cromo: ${fichas[fichaId] ?? fichaId}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: colores.contenido(
                                    progreso.fichaDesbloqueada(fichaId)
                                        ? const Color(0xFF92400E)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (hecho) ...[
                          const SizedBox(height: 6),
                          Texto(
                            '✓ Nivel superado',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: colores.contenido(const Color(0xFF15803D)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  // --- Partida ---

  Widget _juego(PartidaDia p) {
    final nivel = p.nivel;
    final paso = p.paso;
    final conMedidores = !const {'diario', 'semana'}.contains(paso.tipo);
    final preview = paso.tipo == 'tarde' && p.tarde.isNotEmpty && !p.pasoHecho
        ? p.efectosTarde
        : p.vistaPrevia;
    // Aquí Natu hace la pregunta de cada momento y responde a lo elegido:
    // va fijo arriba, con la línea del día. Debajo, las opciones.
    return MarcoJuego(
      anchoMaximo: 720,
      claveDesplazamiento: ValueKey('${nivel.id}-$_vuelta-${paso.id}'),
      arriba: [
        CabeceraNivel(
          texto:
              '${nivel.nombre} · Pensado para ${nivel.curso}. Puedes jugarlo igual.',
          claveCambiar: const Key('dia-cambiar-nivel'),
          onCambiarNivel: _guardando ? null : _cambiarNivel,
        ),
        const SizedBox(height: 8),
        ProgresoPaso(
          child: LinearProgressIndicator(
            key: const Key('dia-progreso'),
            value: p.progreso,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            semanticsLabel: context.traducir('Pasos del día'),
            semanticsValue: '${(p.progreso * 100).round()} %',
          ),
        ),
        if (conMedidores) ...[
          const SizedBox(height: 10),
          LineaDelDia(pasos: nivel.pasos, actual: p.indice, hecho: p.pasoHecho),
        ],
        const SizedBox(height: 8),
        AnuncioPaso(
          anunciar: true,
          child: Burbuja(
            quien: widget.actividad.quien,
            frase: _aviso ?? p.resultado?.frase ?? paso.intro,
            gesto: p.resultado?.gesto ?? 'pensando',
            compacta: true,
          ),
        ),
      ],
      centro: (context, ancho, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (conMedidores) ...[
            MedidoresNatu(
              valores: p.medidores,
              vistaPrevia: preview,
              ultimoCambio: p.ultimoCambio,
            ),
            const SizedBox(height: 12),
          ],
          KeyedSubtree(
            key: ValueKey('paso-${paso.id}'),
            child: switch (paso.tipo) {
              'momento' => _momento(p, ancho),
              'repaso' => _repaso(p),
              'tarde' => _tarde(p),
              'dormir' => _dormir(p),
              'diario' => _diario(p, ancho),
              _ => _semana(p, ancho),
            },
          ),
        ],
      ),
      abajo: const [],
    );
  }

  Widget _tarjetaOpcion({
    required Key clave,
    required String dibujo,
    required String nombre,
    required VoidCallback onTap,
    bool marcada = false,
    bool acierto = false,
  }) => TarjetaJuego(
    claveAccion: clave,
    destacada: marcada,
    borde: marcada
        ? (acierto ? EstilosJuego.acierto : const Color(0xFFF59E0B))
        : const Color(0xFFD6CFC0),
    onTap: onTap,
    // En el móvil, tarjetas más bajas para que quepan las tres opciones.
    child: LayoutBuilder(
      builder: (context, c) {
        final movil = c.maxWidth < 560;
        return Padding(
          padding: EdgeInsets.all(movil ? 7 : 10),
          child: Row(
            children: [
              DibujoOpcionDia(id: dibujo, tamano: movil ? 46 : 60),
              const SizedBox(width: 12),
              Expanded(
                child: Texto(
                  nombre,
                  style: TextStyle(
                    fontSize: movil ? 15 : 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  Widget _momento(PartidaDia p, double ancho) {
    final paso = p.paso;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EscenaMomento(momento: paso.momento, hora: paso.hora),
        const SizedBox(height: 12),
        for (final o in _barajadas(
          paso.id,
          paso.opciones,
          paso.opciones.firstWhere((o) => o.mejor).id,
        ))
          _tarjetaOpcion(
            clave: Key('opcion-${o.id}'),
            dibujo: o.dibujo ?? o.id,
            nombre: o.nombre,
            marcada: _elegida == o.id,
            acierto: p.pasoHecho,
            onTap: () {
              setState(() => _elegida = o.id);
              _evaluar((p) => p.elegir(o.id));
            },
          ),
      ],
    );
  }

  Widget _repaso(PartidaDia p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EscenaMomento(momento: 'noche', hora: p.paso.hora),
      const SizedBox(height: 12),
      for (final o in _barajadas(
        p.paso.id,
        p.opcionesRepaso,
        p.respuestaRepaso!.id,
      ))
        _tarjetaOpcion(
          clave: Key('repaso-${o.id}'),
          dibujo: o.dibujo ?? o.id,
          nombre: o.nombre,
          marcada: _elegida == o.id,
          acierto: p.pasoHecho,
          onTap: () {
            setState(() => _elegida = o.id);
            _evaluar((p) => p.responderRepaso(o.id));
          },
        ),
    ],
  );

  // La tarde, por bloques.

  Widget _tarde(PartidaDia p) {
    final paso = p.paso;
    final colores = context.coloresNaturales;
    final quedan = paso.minutos - p.minutosTarde;
    final inicio = horaDecimal(paso.hora);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Texto(
              _textoHora(inicio),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            const Spacer(),
            Texto(
              _textoHora(inicio + paso.minutos / 60),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 54,
          decoration: BoxDecoration(
            color: colores.superficie(const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colores.borde(const Color(0xFFCBD5E1)),
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              for (var i = 0; i < p.tarde.length; i++)
                Builder(
                  builder: (context) {
                    final b = paso.bloques.firstWhere(
                      (b) => b.id == p.tarde[i],
                    );
                    return Expanded(
                      flex: b.minutos,
                      child: Semantics(
                        button: true,
                        label: context.traducir('Quitar ${b.nombre}'),
                        child: GestureDetector(
                          key: Key('tarde-$i'),
                          onTap: () => _cambiar(() => p.quitarBloque(i)),
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: colorBloque(b.tipo),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  iconoBloque(b.tipo, b.id),
                                  size: 18,
                                  color: Colors.white,
                                ),
                                Texto(
                                  b.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              if (quedan > 0)
                Expanded(
                  flex: quedan,
                  child: Center(
                    child: Texto(
                      'Libre: $quedan min',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Texto(
          'Toca un bloque de la tarde para quitarlo.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        // Los bloques, de dos en dos, con el nombre y los minutos.
        LayoutBuilder(
          builder: (context, c) {
            final ancho = c.maxWidth < 520 ? (c.maxWidth - 8) / 2 : 230.0;
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final b in paso.bloques)
                  SizedBox(
                    width: ancho,
                    child: OutlinedButton(
                      key: Key('bloque-${b.id}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        alignment: Alignment.centerLeft,
                      ),
                      onPressed: b.minutos <= quedan
                          ? () => _cambiar(() => p.ponerBloque(b.id))
                          : null,
                      child: Row(
                        children: [
                          Icon(
                            iconoBloque(b.tipo, b.id),
                            size: 20,
                            color: b.minutos <= quedan
                                ? colorBloque(b.tipo)
                                : null,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Texto(
                              '${b.nombre} · ${b.minutos} min',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Center(
          child: FilledButton.icon(
            key: const Key('vivir-tarde'),
            onPressed: p.tardeLlena
                ? () => _evaluar((p) => p.vivirTarde())
                : null,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Texto('Vivir la tarde'),
          ),
        ),
      ],
    );
  }

  // La hora de dormir.

  Widget _dormir(PartidaDia p) {
    final paso = p.paso;
    final desde = horaDecimal(paso.desde);
    final hasta = horaDecimal(paso.hasta);
    final horas = p.horasDormidas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RelojDormir(
          acostarse: p.acostarse,
          despertar: horaDecimal(paso.despertar),
        ),
        const SizedBox(height: 8),
        Texto(
          'Se acuesta a las ${_textoHora(p.acostarse)} · Dormirá ${_textoHoras(horas)}',
          key: const Key('dormir-horas'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        Row(
          children: [
            IconButton.filledTonal(
              key: const Key('dormir-antes'),
              tooltip: context.traducir('Media hora antes'),
              onPressed: p.acostarse > desde
                  ? () => _cambiar(() => p.moverReloj(p.acostarse - .5))
                  : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Slider(
                value: p.acostarse,
                min: desde,
                max: hasta,
                divisions: ((hasta - desde) * 2).round(),
                label: _textoHora(p.acostarse),
                onChanged: (v) => _cambiar(() => p.moverReloj(v)),
              ),
            ),
            IconButton.filledTonal(
              key: const Key('dormir-despues'),
              tooltip: context.traducir('Media hora después'),
              onPressed: p.acostarse < hasta
                  ? () => _cambiar(() => p.moverReloj(p.acostarse + .5))
                  : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: FilledButton.icon(
            key: const Key('a-dormir'),
            onPressed: () => _evaluar((p) => p.irADormir()),
            icon: const Icon(Icons.bedtime_rounded),
            label: const Texto('A dormir'),
          ),
        ),
      ],
    );
  }

  // El diario de la semana.

  Widget _diario(PartidaDia p, double ancho) {
    final paso = p.paso;
    final colores = context.coloresNaturales;
    final porDia = <int, List<EntradaDiario>>{};
    for (final e in paso.entradas) {
      (porDia[e.dia] ??= []).add(e);
    }
    final faltan = p.causasPorEncontrar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          paso.grafica,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        GraficaSemana(valores: paso.valores, alto: 130),
        const SizedBox(height: 12),
        Texto(
          faltan > 1 ? 'Faltan $faltan causas' : 'Busca la causa en el diario',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        for (final MapEntry(key: dia, value: entradas)
            in (porDia.entries.toList()..sort((a, b) => a.key - b.key))) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Texto(
              nombreDia(dia),
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: colores.contenido(const Color(0xFF92400E)),
              ),
            ),
          ),
          for (final e in entradas)
            TarjetaJuego(
              claveAccion: Key('entrada-${e.id}'),
              destacada: p.encontradas.contains(e.id),
              borde: p.encontradas.contains(e.id)
                  ? EstilosJuego.acierto
                  : const Color(0xFFD6CFC0),
              onTap: () => _evaluar((p) => p.tocarEntrada(e.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      p.encontradas.contains(e.id)
                          ? Icons.check_circle_rounded
                          : Icons.edit_note_rounded,
                      color: colores.contenido(
                        p.encontradas.contains(e.id)
                            ? EstilosJuego.acierto
                            : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Texto(
                        e.texto,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }

  // La semana que viene.

  Widget _semana(PartidaDia p, double ancho) {
    final paso = p.paso;
    final dias = p.semana;
    Widget control({
      required String clave,
      required IconData icono,
      required String titulo,
      required String valor,
      required double actual,
      required double min,
      required double max,
      required double paso,
      required void Function(double) cambiar,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icono, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Texto(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Texto(
                valor,
                key: Key('$clave-valor'),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          Row(
            children: [
              IconButton.filledTonal(
                key: Key('$clave-menos'),
                tooltip: context.traducir('Menos'),
                onPressed: actual > min
                    ? () => _cambiar(() => cambiar(actual - paso))
                    : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Expanded(
                child: Slider(
                  value: actual,
                  min: min,
                  max: max,
                  divisions: ((max - min) / paso).round(),
                  onChanged: (v) =>
                      _cambiar(() => cambiar((v / paso).round() * paso)),
                ),
              ),
              IconButton.filledTonal(
                key: Key('$clave-mas'),
                tooltip: context.traducir('Más'),
                onPressed: actual < max
                    ? () => _cambiar(() => cambiar(actual + paso))
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Texto(
          'Energía de Natu cada día',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        GraficaSemana(
          valores: [for (final d in dias) d.energia],
          meta: paso.meta,
          alto: 130,
        ),
        const SizedBox(height: 12),
        control(
          clave: 'acostarse',
          icono: Icons.bedtime_rounded,
          titulo: 'Se acuesta a las',
          valor: _textoHora(p.acostarseSemana),
          actual: p.acostarseSemana,
          min: 20,
          max: 24,
          paso: .5,
          cambiar: (v) => p.ajustarSemana(acostarse: v.clamp(20, 24)),
        ),
        control(
          clave: 'actividad',
          icono: Icons.directions_run_rounded,
          titulo: 'Se mueve cada día',
          valor: '${p.actividad} min',
          actual: p.actividad.toDouble(),
          min: 0,
          max: 180,
          paso: 15,
          cambiar: (v) => p.ajustarSemana(actividad: v.round().clamp(0, 180)),
        ),
        control(
          clave: 'pantallas',
          icono: Icons.tablet_android_rounded,
          titulo: 'Pantallas cada día',
          valor: _textoHoras(p.pantallas),
          actual: p.pantallas,
          min: 0,
          max: 4,
          paso: .5,
          cambiar: (v) => p.ajustarSemana(pantallas: v.clamp(0, 4)),
        ),
        const SizedBox(height: 6),
        Center(
          child: FilledButton.icon(
            key: const Key('probar-semana'),
            onPressed: () => _evaluar((p) => p.probarSemana()),
            icon: const Icon(Icons.check_rounded),
            label: const Texto('Probar esta semana'),
          ),
        ),
      ],
    );
  }
}

String _textoHora(double h) {
  final total = (h * 60).round() % (24 * 60);
  final horas = total ~/ 60;
  final minutos = total % 60;
  return '$horas:${minutos.toString().padLeft(2, '0')}';
}

String _textoHoras(double h) {
  final enteras = h.floor();
  final minutos = ((h - enteras) * 60).round();
  if (enteras == 0) return '$minutos min';
  return minutos == 0 ? '$enteras h' : '$enteras h $minutos min';
}
