import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/modelo/info_trajes_natu.dart';
import 'package:naturalmente/modelo/objeto_natu.dart';
import 'package:naturalmente/reglas/sobre_natu.dart';
import 'package:naturalmente/ui/armario_natu/armario_pestanas.dart';
import 'package:naturalmente/ui/cromo_coleccionable.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/sobre_cromos.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// Ficha de cromo que representa un objeto de Natu.
Ficha fichaDeObjetoNatu(ObjetoNatu objeto) => Ficha(
  id: 'natu/${objeto.clave}',
  zona: 'reserva',
  curso: '',
  titulo: nombreDeObjetoNatu(objeto),
  frase: '',
  curiosidad: '',
  acabado: acabadoDeRarezaNatu(objeto.rareza),
);

/// Abre la pantalla del sobre: el mismo paquete y las mismas cartas que los
/// cromos, pero con los dibujos de los accesorios. El sobre ya está cobrado y
/// guardado cuando se llega aquí: esta pantalla solo lo enseña.
Future<void> abrirEscenaSobreNatu(
  BuildContext context,
  ResultadoSobre resultado,
) {
  final reducido = MediaQuery.disableAnimationsOf(context);
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: Duration(milliseconds: reducido ? 0 : 220),
      reverseTransitionDuration: Duration(milliseconds: reducido ? 0 : 220),
      pageBuilder: (_, _, _) => _EscenaSobreNatu(resultado: resultado),
      transitionsBuilder: (_, animacion, _, hijo) =>
          FadeTransition(opacity: animacion, child: hijo),
    ),
  );
}

class _EscenaSobreNatu extends StatefulWidget {
  const _EscenaSobreNatu({required this.resultado});

  final ResultadoSobre resultado;

  @override
  State<_EscenaSobreNatu> createState() => _EscenaSobreNatuState();
}

class _EscenaSobreNatuState extends State<_EscenaSobreNatu>
    with TickerProviderStateMixin {
  late final _entrada = AnimationController(vsync: this);
  late final _rasgado = AnimationController(vsync: this, upperBound: 2);
  late final _revelacion = AnimationController(vsync: this, value: 1);
  late final _desplazamiento = AnimationController(
    vsync: this,
    lowerBound: -1,
    value: 0,
  );
  late final _iridiscencia = AnimationController(vsync: this, value: 1);

  bool _entradaIniciada = false;
  bool _abierto = false;
  bool _animando = false;
  bool _desdeSobre = false;
  int _direccion = 1;
  int _indice = 0;
  int _ultimoRevelado = 0;

  List<PremioSobre> get _premios => widget.resultado.premios;
  bool get _reducido => MediaQuery.disableAnimationsOf(context);
  bool get _sigueAbierto =>
      mounted && ModalRoute.of(context)?.isCurrent == true;
  bool get _esUltimo => _indice == _premios.length - 1;

  Future<bool> _animar(
    AnimationController controlador,
    double destino,
    int ms, {
    Curve curva = Curves.linear,
  }) async {
    try {
      if (!_sigueAbierto) return false;
      await controlador
          .animateTo(
            destino,
            duration: Duration(milliseconds: ms),
            curve: curva,
          )
          .orCancel;
      return controlador.value == destino && _sigueAbierto;
    } on TickerCanceled {
      // La salida o el cambio de carta cancela el efecto.
    }
    return false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entradaIniciada) return;
    _entradaIniciada = true;
    if (_reducido) {
      _entrada.value = 1;
    } else {
      unawaited(_animar(_entrada, 1, 240, curva: Curves.easeOutCubic));
    }
  }

  @override
  void dispose() {
    _iridiscencia.dispose();
    _entrada.dispose();
    _rasgado.dispose();
    _revelacion.dispose();
    _desplazamiento.dispose();
    super.dispose();
  }

  void _avanzarRasgado(double delta) {
    if (_animando || delta <= 0) return;
    _rasgado.value = math.min(1, _rasgado.value + delta);
    if (_rasgado.value == 1) _abrir();
  }

  Future<void> _abrir() async {
    if (_abierto || _animando) return;
    final reducido = _reducido;
    if (!reducido) context.sonidoRasgado();
    setState(() => _animando = true);
    if (!reducido) {
      if (_rasgado.value < 1 &&
          !await _animar(
            _rasgado,
            1,
            (360 * (1 - _rasgado.value)).round(),
            curva: Curves.easeOutCubic,
          )) {
        return;
      }
      if (!await _animar(_rasgado, 1.36, 108)) return;
    }
    if (!mounted) return;
    setState(() {
      _abierto = true;
      _desdeSobre = true;
      _revelacion.value = reducido ? 1 : 0;
    });
    if (reducido) {
      _rasgado.value = 2;
      await _mostrarCarta(true);
      return;
    }
    await Future.wait<void>([_animar(_rasgado, 2, 192), _mostrarCarta(false)]);
  }

  Future<void> _mostrarCarta(bool reducido) async {
    final premio = _premios[_indice];
    final acabado = acabadoDeRarezaNatu(premio.objeto.rareza);
    if (!reducido) {
      final duracion = switch (acabado) {
        AcabadoCromo.comun => 520,
        AcabadoCromo.especial => 650,
        AcabadoCromo.epica => 760,
        AcabadoCromo.legendaria => premio.repetido ? 680 : 950,
      };
      if (!await _animar(_revelacion, 1, duracion)) return;
      if (acabado == AcabadoCromo.legendaria) {
        _iridiscencia.value = 0;
        unawaited(_animar(_iridiscencia, 1, 1600));
      }
    }
    if (!mounted) return;
    if (_desdeSobre) context.sonidoCromo(acabado);
    setState(() => _animando = false);
  }

  bool _hayCarta(int paso) =>
      _indice + paso >= 0 && _indice + paso < _premios.length;

  Future<void> _mover(int paso) async {
    if (_animando || !_hayCarta(paso)) return;
    final reducido = _reducido;
    if (!reducido || _indice + paso <= _ultimoRevelado) context.sonidoToque();
    setState(() => _animando = true);
    if (!reducido &&
        !await _animar(
          _desplazamiento,
          -paso.sign.toDouble(),
          175,
          curva: Curves.easeInCubic,
        )) {
      return;
    }
    _iridiscencia.value = 1;
    _desplazamiento.value = 0;
    if (!mounted) return;
    setState(() {
      _indice += paso;
      _direccion = paso.sign;
      _desdeSobre = _indice > _ultimoRevelado;
      _ultimoRevelado = math.max(_ultimoRevelado, _indice);
      _revelacion.value = reducido ? 1 : 0;
    });
    await _mostrarCarta(reducido);
  }

  void _centrarCarta() {
    if (_animando) return;
    _desplazamiento.animateTo(
      0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
  }

  void _salir() {
    context.sonidoToque();
    Navigator.of(context).pop();
  }

  TextStyle _titulo(double tamano) => TextStyle(
    color: context.coloresNaturales.tinta,
    fontFamily: 'NunitoInicio',
    fontWeight: FontWeight.w900,
    fontSize: tamano,
    height: 1.13,
  );

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Scaffold(
      backgroundColor: colores.oscuro ? colores.fondo : const Color(0xFFFAF5EC),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: LayoutBuilder(
              builder: (context, medidas) {
                const margen = EdgeInsets.fromLTRB(12, 12, 12, 20);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: margen,
                        child: DefaultTextStyle.merge(
                          style: const TextStyle(fontFamily: 'NunitoInicio'),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: math.max(
                                0,
                                medidas.maxHeight - margen.vertical - 60,
                              ),
                            ),
                            child: Center(child: _contenido(medidas)),
                          ),
                        ),
                      ),
                    ),
                    if (!_abierto) _pie(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _pie() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_reducido)
          const Texto('Desliza para rasgar', textAlign: TextAlign.center),
        FilledButton(
          key: const Key('abrir-paquete-natu'),
          onPressed: _animando ? null : _abrir,
          child: const Texto('Abrir paquete'),
        ),
        TextButton(
          key: const Key('omitir-sobre-natu'),
          onPressed: _salir,
          child: const Texto('Omitir apertura'),
        ),
      ],
    ),
  );

  Widget _contenido(BoxConstraints medidas) {
    final premio = _premios[_indice];
    final objeto = premio.objeto;
    final acabado = acabadoDeRarezaNatu(objeto.rareza);
    final total = _premios.length;
    final ancho = math.min(
      math.max(0.0, medidas.maxWidth - 78),
      (medidas.maxHeight * .48).clamp(252.0, 304.0),
    );
    final rotuloExterior = CromoColeccionable.necesitaRotuloExterior(
      context,
      ancho,
    );
    const nombreArmario = 'Armario de Natu';
    final puedeRasgar = !_abierto && !_animando && !_reducido;
    final puedeDeslizar = _abierto && total > 1 && !_animando;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_abierto)
          Semantics(
            header: true,
            child: Texto(
              total > 1 ? '¡Nuevos objetos!' : '¡Nuevo objeto!',
              textAlign: TextAlign.center,
              style: _titulo(26),
            ),
          ),
        GestureDetector(
          key: const Key('escena-sobre-natu'),
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          dragStartBehavior: DragStartBehavior.down,
          onHorizontalDragUpdate: puedeDeslizar
              ? (detalle) {
                  _desplazamiento.stop();
                  final siguiente =
                      _desplazamiento.value + detalle.delta.dx / (ancho * 1.65);
                  final paso = siguiente < 0 ? 1 : -1;
                  _desplazamiento.value = _hayCarta(paso)
                      ? siguiente
                      : siguiente.clamp(-.06, .06);
                }
              : null,
          onHorizontalDragCancel: puedeDeslizar ? _centrarCarta : null,
          onHorizontalDragEnd: puedeDeslizar
              ? (detalle) {
                  final recorrido = _desplazamiento.value;
                  final velocidad = detalle.primaryVelocity ?? 0;
                  final paso = (recorrido == 0 ? velocidad : recorrido) < 0
                      ? 1
                      : -1;
                  if (_hayCarta(paso) &&
                      (recorrido.abs() >= .16 || velocidad.abs() >= 500)) {
                    _mover(paso);
                  } else {
                    _centrarCarta();
                  }
                }
              : null,
          child: ExcludeSemantics(
            excluding: _animando || !_abierto,
            child: EscenaSobreCromos(
              anchoCarta: ancho,
              entrada: _entrada,
              rasgado: _rasgado,
              revelacion: _revelacion,
              desplazamiento: _desplazamiento,
              conSobre: true,
              abierto: _abierto,
              primeraSalida: _indice == 0 && _desdeSobre,
              desdeSobre: _desdeSobre,
              direccion: _direccion,
              zona: 'reserva',
              nombreZona: nombreArmario,
              onRasgar: puedeRasgar ? _avanzarRasgado : null,
              acabado: acabado,
              pausaLegendaria:
                  _desdeSobre &&
                  !premio.repetido &&
                  acabado == AcabadoCromo.legendaria,
              carta: CromoColeccionable(
                key: ValueKey(objeto.clave),
                ficha: fichaDeObjetoNatu(objeto),
                conseguida: true,
                mundo: nombreArmario,
                ilustracion: DibujoObjetoNatu(objeto, tamano: 180),
                barrido: !_desdeSobre
                    ? null
                    : acabado == AcabadoCromo.legendaria
                    ? _iridiscencia
                    : _revelacion,
              ),
            ),
          ),
        ),
        if (_abierto) ...[
          if (rotuloExterior)
            RotuloExteriorCromo(
              titulo: nombreDeObjetoNatu(objeto),
              mundo: nombreArmario,
              color: context.coloresNaturales.tinta,
            ),
          if (!_animando) ...[
            Center(
              child: premio.repetido
                  ? _EtiquetaRepetido(semillas: premio.semillasDevueltas)
                  : const _EtiquetaObjetoNuevo(),
            ),
            ExcludeSemantics(
              child: Center(
                child: Texto(
                  objeto.rareza.etiqueta,
                  style: TextStyle(
                    color: context.coloresNaturales.tinta,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
          if (total > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  key: const Key('objeto-natu-anterior'),
                  tooltip: context.tr('Objeto anterior'),
                  onPressed: !_animando && _hayCarta(-1)
                      ? () => _mover(-1)
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Flexible(
                  child: ExcludeSemantics(
                    child: Text(
                      '${_indice + 1} / $total',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('objeto-natu-siguiente'),
                  tooltip: context.tr('Objeto siguiente'),
                  onPressed: !_animando && _hayCarta(1)
                      ? () => _mover(1)
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          const SizedBox(height: 8),
          if (!_animando && _esUltimo && widget.resultado.semillasDevueltas > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context
                        .tr('Semillas devueltas: {0}')
                        .replaceFirst(
                          '{0}',
                          '${widget.resultado.semillasDevueltas}',
                        ),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(width: 6),
                  const IconoSemilla(tamano: 16),
                ],
              ),
            ),
          if (_esUltimo)
            FilledButton.icon(
              key: const Key('terminar-sobre-natu'),
              onPressed: _animando ? null : _salir,
              icon: const Icon(Icons.checkroom_rounded),
              label: const Texto('Ir a mi armario'),
            )
          else
            TextButton(
              key: const Key('saltar-sobre-natu'),
              onPressed: _animando ? null : _salir,
              child: const Texto('Continuar'),
            ),
        ],
      ],
    );
  }
}

class _EtiquetaObjetoNuevo extends StatelessWidget {
  const _EtiquetaObjetoNuevo();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFFFFEEE8),
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Texto(
          '¡Nuevo!',
          style: TextStyle(
            color: Color(0xFFA52726),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
      ),
    ),
  );
}

class _EtiquetaRepetido extends StatelessWidget {
  const _EtiquetaRepetido({required this.semillas});

  final int semillas;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        context.tr('Repetido: +{0} semillas').replaceFirst('{0}', '$semillas'),
        style: const TextStyle(
          color: Color(0xFF92400E),
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(width: 5),
      const IconoSemilla(tamano: 15),
    ],
  );
}
