import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// Qué hacer si el botón que hay que señalar no está en pantalla.
enum SiFaltaObjetivo {
  /// Natu habla en el centro, sin señalar nada.
  centrar,

  /// El paso no tiene sentido sin el botón (por ejemplo, «¿Quién juega?»
  /// cuando todavía no hay jugadores) y se pasa al siguiente.
  saltar,
}

/// Un paso de una visita guiada: lo que se explica, el botón que señala y la pantalla
/// en la que está.
class PasoVisita {
  const PasoVisita({
    required this.titulo,
    required this.texto,
    this.objetivo,
    this.pantallas = const [],
    this.siFalta = SiFaltaObjetivo.centrar,
  });

  final String titulo;
  final String texto;

  /// La clave del botón que se señala. Puede llevar marcas como `{juego}`,
  /// que cambia [VisitaGuiada.resolverObjetivo].
  final String? objetivo;

  /// Las pantallas abiertas encima de la primera, de abajo arriba. Cada visita
  /// usa sus propios valores y sabe construirlas con
  /// [VisitaGuiada.construirPantalla].
  final List<Object> pantallas;
  final SiFaltaObjetivo siFalta;
}

/// Lleva una visita guiada: en qué paso va y qué pantallas ha abierto.
///
/// Las pantallas que abre son las de verdad, pero no se pueden tocar mientras
/// dura la visita, así que no se juega ni se guarda nada. Al terminar o
/// saltar vuelve a la primera pantalla.
class VisitaGuiada extends ChangeNotifier {
  VisitaGuiada({
    required this.navegador,
    required this.pasos,
    required this.construirPantalla,
    this.resolverObjetivo,
    this.textoFinal = '¡A jugar!',
  });

  final GlobalKey<NavigatorState> navegador;
  final List<PasoVisita> pasos;

  /// Construye cada valor de [PasoVisita.pantallas].
  final Widget Function(BuildContext context, Object pantalla)
  construirPantalla;

  /// Cambia las marcas de [PasoVisita.objetivo] por su valor real.
  final String Function(BuildContext context, String objetivo)?
  resolverObjetivo;

  /// El botón del último paso.
  final String textoFinal;

  int? _indice;
  int _sentido = 1;
  Route<dynamic>? _base;
  final List<(Object, Route<void>)> _abiertas = [];

  bool get activa => _indice != null;
  int? get indice => _indice;
  PasoVisita? get paso => _indice == null ? null : pasos[_indice!];

  /// Hacia dónde se movió por última vez: 1 adelante, -1 atrás.
  int get sentido => _sentido;

  /// La pantalla de encima, donde está el botón que se señala.
  Route<dynamic>? get rutaActual =>
      _abiertas.isEmpty ? _base : _abiertas.last.$2;

  /// Si alguien ha cerrado por su cuenta una pantalla de la visita (por
  /// ejemplo, con el botón atrás del sistema).
  bool get rutasPerdidas =>
      (_base != null && !_base!.isActive) ||
      _abiertas.any((abierta) => !abierta.$2.isActive);

  /// Empieza desde el mapa, cerrando lo que hubiera encima (los ajustes, si
  /// se repite desde ahí).
  void iniciar() {
    final nav = navegador.currentState;
    if (nav == null || pasos.isEmpty) return;
    Route<dynamic>? base;
    nav.popUntil((ruta) {
      if (ruta.isFirst) base = ruta;
      return ruta.isFirst;
    });
    _base = base;
    _abiertas.clear();
    _ir(0, 1);
  }

  void siguiente() {
    final i = _indice;
    if (i == null) return;
    if (i >= pasos.length - 1) {
      terminar();
    } else {
      _ir(i + 1, 1);
    }
  }

  void anterior() {
    final i = _indice;
    if (i == null || i == 0) return;
    _ir(i - 1, -1);
  }

  /// Se salta el paso actual en el sentido en que se iba, porque su botón no
  /// está. Si no queda ninguno en ese sentido, termina o vuelve al primero.
  void omitirPaso() {
    final i = _indice;
    if (i == null) return;
    final destino = i + _sentido;
    if (destino >= pasos.length) {
      terminar();
    } else if (destino < 0) {
      _ir(0, 1);
    } else {
      _ir(destino, _sentido);
    }
  }

  /// Cierra la visita y las pantallas que había abierto.
  void terminar() {
    if (_indice == null) return;
    _cerrarDesde(0);
    _indice = null;
    _base = null;
    notifyListeners();
  }

  /// La clave del botón del paso actual, ya resuelta.
  String? objetivoActual(BuildContext context) {
    final objetivo = paso?.objetivo;
    if (objetivo == null) return null;
    return resolverObjetivo?.call(context, objetivo) ?? objetivo;
  }

  void _ir(int indice, int sentido) {
    _indice = indice;
    _sentido = sentido;
    _sincronizarPantallas(pasos[indice].pantallas);
    notifyListeners();
  }

  void _sincronizarPantallas(List<Object> deseadas) {
    final nav = navegador.currentState;
    if (nav == null) return;
    var comunes = 0;
    while (comunes < _abiertas.length &&
        comunes < deseadas.length &&
        _abiertas[comunes].$1 == deseadas[comunes] &&
        _abiertas[comunes].$2.isActive) {
      comunes++;
    }
    _cerrarDesde(comunes);
    for (final pantalla in deseadas.skip(comunes)) {
      final ruta = MaterialPageRoute<void>(
        builder: (context) => construirPantalla(context, pantalla),
      );
      _abiertas.add((pantalla, ruta));
      nav.push(ruta);
    }
  }

  void _cerrarDesde(int desde) {
    final nav = navegador.currentState;
    while (_abiertas.length > desde) {
      final (_, ruta) = _abiertas.removeLast();
      if (nav != null && ruta.isActive) nav.removeRoute(ruta);
    }
  }
}

/// Da acceso a la visita desde cualquier pantalla (la bienvenida la empieza
/// y los ajustes la repiten).
class VisitaGuiadaScope extends InheritedNotifier<VisitaGuiada> {
  const VisitaGuiadaScope({
    required VisitaGuiada visita,
    required super.child,
    super.key,
  }) : super(notifier: visita);

  static VisitaGuiada? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<VisitaGuiadaScope>()?.notifier;
}

/// Pone la visita encima de toda la app: oscurece la pantalla menos el botón
/// del que se habla y enseña a Natu explicándolo.
class CapaVisitaGuiada extends StatefulWidget {
  const CapaVisitaGuiada({
    required this.visita,
    required this.child,
    super.key,
  });

  final VisitaGuiada visita;

  /// El navegador de la app.
  final Widget child;

  @override
  State<CapaVisitaGuiada> createState() => _CapaVisitaGuiadaState();
}

class _CapaVisitaGuiadaState extends State<CapaVisitaGuiada>
    with WidgetsBindingObserver {
  final _clave = GlobalKey();
  Rect? _hueco;
  Element? _elemento;
  String? _claveElemento;
  int? _pasoMedido;
  bool _vivo = true;

  @override
  void initState() {
    super.initState();
    widget.visita.addListener(_cambio);
    WidgetsBinding.instance.addObserver(this);
    // Se mide después de cada fotograma: así el hueco sigue al botón mientras
    // entra una pantalla o se desplaza la lista, sin pedir fotogramas de más.
    SchedulerBinding.instance.addPersistentFrameCallback(_alDibujar);
  }

  @override
  void didUpdateWidget(CapaVisitaGuiada oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visita != widget.visita) {
      oldWidget.visita.removeListener(_cambio);
      widget.visita.addListener(_cambio);
    }
  }

  @override
  void dispose() {
    _vivo = false;
    widget.visita.removeListener(_cambio);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    if (!widget.visita.activa) return false;
    widget.visita.terminar();
    return true;
  }

  void _cambio() {
    if (!mounted) return;
    setState(() {
      if (!widget.visita.activa) {
        _hueco = null;
        _elemento = null;
        _claveElemento = null;
        _pasoMedido = null;
      }
    });
  }

  void _alDibujar(Duration _) {
    if (!_vivo || !widget.visita.activa) return;
    SchedulerBinding.instance.addPostFrameCallback((_) => _medir());
  }

  void _medir() {
    if (!mounted) return;
    final visita = widget.visita;
    if (!visita.activa) return;
    if (visita.rutasPerdidas) {
      visita.terminar();
      return;
    }
    final clave = visita.objetivoActual(context);
    final primeraVez = _pasoMedido != visita.indice;
    _pasoMedido = visita.indice;

    Rect? hueco;
    if (clave != null) {
      var elemento = _elemento;
      if (elemento == null || !elemento.mounted || _claveElemento != clave) {
        elemento = _buscar(clave, visita.rutaActual);
        _elemento = elemento;
        _claveElemento = clave;
        if (elemento != null) {
          Scrollable.ensureVisible(
            elemento,
            alignment: .5,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          );
        }
      }
      if (elemento == null &&
          primeraVez &&
          visita.paso?.siFalta == SiFaltaObjetivo.saltar) {
        visita.omitirPaso();
        return;
      }
      hueco = elemento == null ? null : _rectangulo(elemento);
    } else {
      _elemento = null;
      _claveElemento = null;
    }
    if (hueco != _hueco) setState(() => _hueco = hueco);
  }

  /// Busca el botón solo en la pantalla de encima, para no señalar uno que
  /// está tapado.
  Element? _buscar(String clave, Route<dynamic>? ruta) {
    final raiz = ruta is ModalRoute ? ruta.subtreeContext : null;
    if (raiz is! Element || !raiz.mounted) return null;
    final buscada = ValueKey<String>(clave);
    Element? hallado;
    void visitar(Element elemento) {
      if (hallado != null) return;
      if (elemento.widget.key == buscada) {
        hallado = elemento;
        return;
      }
      elemento.visitChildElements(visitar);
    }

    raiz.visitChildElements(visitar);
    return hallado;
  }

  Rect? _rectangulo(Element elemento) {
    final caja = elemento.findRenderObject();
    final capa = _clave.currentContext?.findRenderObject();
    if (caja is! RenderBox ||
        capa is! RenderBox ||
        !caja.attached ||
        !caja.hasSize ||
        !capa.hasSize) {
      return null;
    }
    final origen = capa.globalToLocal(caja.localToGlobal(Offset.zero));
    final rect = origen & caja.size;
    // Si el botón está fuera de la pantalla, Natu habla en el centro.
    if (!rect.overlaps(Offset.zero & capa.size)) return null;
    return rect;
  }

  @override
  Widget build(BuildContext context) {
    final visita = widget.visita;
    final paso = visita.paso;
    return VisitaGuiadaScope(
      visita: visita,
      child: Stack(
        key: _clave,
        children: [
          ExcludeFocus(excluding: paso != null, child: widget.child),
          if (paso != null)
            Positioned.fill(
              child: BlockSemantics(
                child: _Capa(
                  paso: paso,
                  indice: visita.indice!,
                  total: visita.pasos.length,
                  hueco: _hueco,
                  visita: visita,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Capa extends StatelessWidget {
  const _Capa({
    required this.paso,
    required this.indice,
    required this.total,
    required this.hueco,
    required this.visita,
  });

  final PasoVisita paso;
  final int indice;
  final int total;
  final Rect? hueco;
  final VisitaGuiada visita;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final hueco = this.hueco?.inflate(8);
    return LayoutBuilder(
      builder: (context, medidas) {
        final pantalla = Offset.zero & medidas.biggest;
        final margen = MediaQuery.paddingOf(context);
        final bocadillo = _Bocadillo(
          key: ValueKey('visita-paso-$indice'),
          paso: paso,
          indice: indice,
          total: total,
          visita: visita,
        );
        Widget colocado;
        if (hueco == null) {
          colocado = Center(
            child: Padding(padding: const EdgeInsets.all(16), child: bocadillo),
          );
        } else {
          // En pantallas anchas, el bocadillo se acerca al botón en horizontal.
          final x = (hueco.center.dx / pantalla.width * 2 - 1).clamp(-1.0, 1.0);
          final arriba = hueco.top - margen.top;
          final abajo = pantalla.height - hueco.bottom - margen.bottom;
          final izquierda = hueco.left;
          final derecha = pantalla.width - hueco.right;
          final y = (hueco.center.dy / pantalla.height * 2 - 1).clamp(
            -1.0,
            1.0,
          );
          final sinSitio = arriba < 250 && abajo < 250;
          colocado = sinSitio && derecha >= 470
              // Un botón muy alto en pantalla ancha: el bocadillo, al lado.
              ? Positioned(
                  left: hueco.right + 12,
                  right: 0,
                  top: margen.top + 8,
                  bottom: margen.bottom + 8,
                  child: Align(alignment: Alignment(-1, y), child: bocadillo),
                )
              : sinSitio && izquierda >= 470
              ? Positioned(
                  left: 0,
                  right: pantalla.width - hueco.left + 12,
                  top: margen.top + 8,
                  bottom: margen.bottom + 8,
                  child: Align(alignment: Alignment(1, y), child: bocadillo),
                )
              : sinSitio
              // No cabe a ningún lado: Natu habla al pie de la pantalla.
              ? Positioned(
                  left: 0,
                  right: 0,
                  top: margen.top + 8,
                  bottom: margen.bottom + 8,
                  child: Align(alignment: Alignment(x, 1), child: bocadillo),
                )
              : abajo >= arriba
              ? Positioned(
                  left: 0,
                  right: 0,
                  top: hueco.bottom + 12,
                  bottom: margen.bottom + 8,
                  child: Align(alignment: Alignment(x, -1), child: bocadillo),
                )
              : Positioned(
                  left: 0,
                  right: 0,
                  top: margen.top + 8,
                  bottom: pantalla.height - hueco.top + 12,
                  child: Align(alignment: Alignment(x, 1), child: bocadillo),
                );
        }
        return Stack(
          children: [
            // Tapa la app: durante la visita solo valen los botones de Natu.
            Positioned.fill(
              child: GestureDetector(
                key: const Key('visita-fondo'),
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: CustomPaint(
                  painter: _PintorFondo(hueco: hueco, borde: colores.acierto),
                ),
              ),
            ),
            if (hueco == null) Positioned.fill(child: colocado) else colocado,
          ],
        );
      },
    );
  }
}

class _Bocadillo extends StatelessWidget {
  const _Bocadillo({
    required this.paso,
    required this.indice,
    required this.total,
    required this.visita,
    super.key,
  });

  final PasoVisita paso;
  final int indice;
  final int total;
  final VisitaGuiada visita;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final ultimo = indice == total - 1;
    final gesto = Alcance.maybeOf(context)?.progreso.poseEquipada ?? 'hola';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440, minHeight: 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Material(
          key: const Key('visita-bocadillo'),
          color: colores.tarjeta,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: colores.acierto, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Si no cabe, solo se desplaza el texto: los botones se
                  // quedan siempre a la vista.
                  Flexible(
                    child: SingleChildScrollView(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExcludeSemantics(
                            child: DibujoMascota(gesto: gesto, tamano: 52),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Texto(
                                    paso.titulo,
                                    style: TextStyle(
                                      color: colores.tinta,
                                      fontFamily: 'NunitoInicio',
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Texto(
                                  paso.texto,
                                  style: TextStyle(
                                    color: colores.tinta,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Texto(
                          'Paso ${indice + 1} de $total',
                          style: TextStyle(
                            color: colores.tenue,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!ultimo)
                        TextButton(
                          key: const Key('visita-saltar'),
                          onPressed: () {
                            context.sonidoToque();
                            visita.terminar();
                          },
                          child: const Texto('Saltar'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (indice > 0) ...[
                        // Sin tooltip: la capa está encima del navegador,
                        // donde no hay Overlay.
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('visita-atras'),
                            onPressed: () {
                              context.sonidoToque();
                              visita.anterior();
                            },
                            child: const Texto(
                              'Atrás',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          key: const Key('visita-siguiente'),
                          onPressed: () {
                            context.sonidoToque();
                            visita.siguiente();
                          },
                          child: Texto(
                            ultimo ? visita.textoFinal : 'Siguiente',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Oscurece todo menos el botón señalado, que queda con un borde.
class _PintorFondo extends CustomPainter {
  const _PintorFondo({required this.hueco, required this.borde});

  final Rect? hueco;
  final Color borde;

  @override
  void paint(Canvas canvas, Size size) {
    final todo = Path()..addRect(Offset.zero & size);
    final hueco = this.hueco;
    final sombra = Paint()..color = const Color(0xA6000000);
    if (hueco == null) {
      canvas.drawPath(todo, sombra);
      return;
    }
    final redondeado = RRect.fromRectAndRadius(
      hueco,
      const Radius.circular(18),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        todo,
        Path()..addRRect(redondeado),
      ),
      sombra,
    );
    canvas.drawRRect(
      redondeado,
      Paint()
        ..color = borde
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_PintorFondo oldDelegate) =>
      oldDelegate.hueco != hueco || oldDelegate.borde != borde;
}
