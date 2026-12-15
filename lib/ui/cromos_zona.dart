import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/modelo/zona.dart';
import 'package:naturalmente/ui/accion_natu.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/carta_cromo.dart';
import 'package:naturalmente/ui/cromo_coleccionable.dart';
import 'package:naturalmente/ui/fundido_pantalla.dart';
import 'package:naturalmente/ui/luz_sobre.dart';
import 'package:naturalmente/ui/recogida_cromos.dart';
import 'package:naturalmente/ui/sobre_cromos.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:naturalmente/ui/zona.dart';

const _ambar = Color(0xFFF59E0B);
const _ambarOscuro = Color(0xFF78350F);
const _ambarTexto = Color(0xFF92400E);
const _fondoAmbar = Color(0xFFFFFBEB);

/// Resumen de los cromos de un mundo, en lugar de la lista entera.
/// Al tocarlo se abre la página con todos los cromos del mundo.
class ResumenCromosZona extends StatelessWidget {
  const ResumenCromosZona({
    required this.zona,
    required this.fichas,
    required this.progreso,
    super.key,
  });

  final Zona zona;
  final List<Ficha> fichas;
  final Progreso progreso;

  @override
  Widget build(BuildContext context) {
    final conseguidas = [
      for (final f in fichas)
        if (progreso.fichaDesbloqueada(f.id)) f,
    ];
    final siguiente = fichas
        .where((f) => !progreso.fichaDesbloqueada(f.id))
        .firstOrNull;
    final muestra = [
      ...conseguidas.reversed,
      ...fichas.where((f) => !conseguidas.contains(f)),
    ].take(5).toList();
    final total = fichas.length;

    return Material(
      color: context.coloresNaturales.superficie(_fondoAmbar),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        key: const Key('abrir-cromos-zona'),
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          context.sonidoToque();
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => CromosZonaPage(zona: zona)),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: context.coloresNaturales.borde(_ambar),
              width: 2.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: context.coloresNaturales.superficie(
                        const Color(0xFFFEF3C7),
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.coloresNaturales.borde(
                          const Color(0xFFFBBF24),
                        ),
                      ),
                    ),
                    child: Icon(
                      Icons.auto_stories_rounded,
                      size: 20,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFFB45309),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Texto(
                      'CROMOS · ${conseguidas.length}/$total',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: context.coloresNaturales.contenido(_ambarOscuro),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  Texto(
                    'Ver todos',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: context.coloresNaturales.contenido(
                        const Color(0xFFB45309),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: context.coloresNaturales.contenido(
                      const Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : conseguidas.length / total,
                  minHeight: 8,
                  backgroundColor: context.coloresNaturales.superficie(
                    const Color(0xFFFEF3C7),
                  ),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF16A34A)),
                ),
              ),
              const SizedBox(height: 10),
              // Caben las miniaturas que permita el ancho (en un móvil de
              // 320 px, cuatro) y el resto se resume en «+N».
              LayoutBuilder(
                builder: (context, medidas) {
                  final caben = ((medidas.maxWidth - 40) / 48).floor().clamp(
                    1,
                    muestra.length,
                  );
                  final vistas = muestra.take(caben).toList();
                  return Row(
                    children: [
                      for (final ficha in vistas) ...[
                        _Miniatura(
                          ficha: ficha,
                          desbloqueada: conseguidas.contains(ficha),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (total > vistas.length)
                        Texto(
                          '+${total - vistas.length}',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: context.coloresNaturales.contenido(
                              _ambarTexto,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              Texto(
                siguiente == null
                    ? '¡Has descubierto todos los cromos de este mundo!'
                    : 'Próximo cromo: ${Progreso.pistaDesbloqueoFicha(siguiente.id)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: context.coloresNaturales.contenido(_ambarTexto),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Miniatura extends StatelessWidget {
  const _Miniatura({required this.ficha, required this.desbloqueada});

  final Ficha ficha;
  final bool desbloqueada;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          desbloqueada ? Colors.white : const Color(0xFFE2E8F0),
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.coloresNaturales.borde(
            desbloqueada ? const Color(0xFFFCD34D) : const Color(0xFFCBD5E1),
          ),
          width: 1.5,
        ),
      ),
      child: desbloqueada
          ? IlustracionCromo(ficha, alto: 32)
          : Icon(
              Icons.lock_rounded,
              size: 18,
              color: context.coloresNaturales.contenido(
                const Color(0xFF64748B),
              ),
            ),
    );
  }
}

/// El mismo libro pasa del botón del mapa a la cabecera del álbum.
class LibroAlbum extends StatelessWidget {
  const LibroAlbum({this.enMapa = false, super.key});

  final bool enMapa;

  @override
  Widget build(BuildContext context) {
    final libro = Image.asset(
      'assets/inicio/cromos.webp',
      width: enMapa ? 112 : null,
      height: enMapa ? 76 : 78,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      frameBuilder: aparicionSuave,
    );
    if (MediaQuery.disableAnimationsOf(context)) return libro;
    return Hero(tag: 'libro-album', child: libro);
  }
}

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alcance = Alcance.of(context);
    final catalogo = alcance.catalogo;
    final progreso = alcance.progreso;
    final conseguidos = catalogo.fichas
        .where((f) => progreso.fichaDesbloqueada(f.id))
        .length;

    return _PantallaAlbum(
      titulo: 'Mis cromos',
      construir: (_) => Column(
        children: [
          const LibroAlbum(),
          const SizedBox(height: 8),
          Texto('Elige un mundo', style: _tituloAlbum(context, 28)),
          const SizedBox(height: 4),
          Texto(
            'Cromos conseguidos: $conseguidos de ${catalogo.fichas.length}',
          ),
          const SizedBox(height: 15),
          LayoutBuilder(
            builder: (context, medidas) {
              // Los botones quedan dentro de las páginas del dibujo: sin
              // tocar la tapa, el borde curvo de arriba ni las hojas de abajo.
              final ancho = medidas.maxWidth;
              return DecoratedBox(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: const AssetImage('assets/cromos/libro-abierto.webp'),
                    fit: BoxFit.fill,
                    colorFilter: Theme.of(context).brightness == Brightness.dark
                        ? const ColorFilter.mode(
                            Color(0x88000000),
                            BlendMode.srcATop,
                          )
                        : null,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    ancho * .085,
                    ancho * .085,
                    ancho * .085,
                    ancho * .155,
                  ),
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          for (final zona in catalogo.zonas)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: _EntradaAlbum(
                                zona: zona,
                                total: catalogo
                                    .fichasDe(zona.id)
                                    .where(
                                      (f) => progreso.fichaDesbloqueada(f.id),
                                    )
                                    .length,
                              ),
                            ),
                        ],
                      ),
                      // El pliegue del lomo también pasa por encima de los
                      // botones, como si estuvieran pegados en las páginas.
                      const Positioned.fill(
                        child: IgnorePointer(
                          child: Center(
                            child: FractionallySizedBox(
                              widthFactor: .14,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0x00000000),
                                      Color(0x1F5A3D12),
                                      Color(0x38402A0C),
                                      Color(0x1F5A3D12),
                                      Color(0x00000000),
                                    ],
                                    stops: [0, .38, .5, .62, 1],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          const _EntradaEnciclopedia(),
        ],
      ),
    );
  }
}

class _EntradaAlbum extends StatelessWidget {
  const _EntradaAlbum({required this.zona, required this.total});
  final Zona zona;
  final int total;

  @override
  Widget build(BuildContext context) {
    final (titulo, tono, borde) = switch (zona.id) {
      'reserva' => (
        'Animales',
        const Color(0xFFE4F2D6),
        const Color(0xFF4C9B39),
      ),
      'invernadero' => (
        'Plantas',
        const Color(0xFFFFEDBC),
        const Color(0xFFD38B20),
      ),
      _ => ('Mi cuerpo', const Color(0xFFDDF1FB), const Color(0xFF2E9AC8)),
    };
    final colores = context.coloresNaturales;
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: colores.borde(borde), width: 2),
    );
    return Material(
      color: colores.superficie(tono),
      shape: forma,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('album-${zona.id}'),
        customBorder: forma,
        onTap: () {
          context.sonidoToque();
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => CromosZonaPage(zona: zona)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 9, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(titulo, style: _tituloAlbum(context, 23)),
                    Texto(total == 1 ? '1 conseguido' : '$total conseguidos'),
                  ],
                ),
              ),
              ArteCromo('album-${zona.id}', alto: 86, ancho: 125),
            ],
          ),
        ),
      ),
    );
  }
}

class CromosZonaPage extends StatefulWidget {
  const CromosZonaPage({required this.zona, this.destacado, super.key});
  final Zona zona;
  final String? destacado;

  @override
  State<CromosZonaPage> createState() => _CromosZonaPageState();
}

class _CromosZonaPageState extends State<CromosZonaPage> {
  final _destacado = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.destacado != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final destino = _destacado.currentContext;
        if (mounted && destino != null) {
          Scrollable.ensureVisible(destino, alignment: .12);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final fichas = alcance.catalogo.fichasDe(widget.zona.id);
    final conseguidas = fichas
        .where((f) => progreso.fichaDesbloqueada(f.id))
        .toList();
    final pendientes = fichas
        .where((f) => !progreso.fichaDesbloqueada(f.id))
        .toList();
    final primera = pendientes.firstOrNull;

    return _PantallaAlbum(
      titulo: widget.zona.nombre,
      construir: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto(
            '${conseguidas.length} de ${fichas.length} descubiertos',
            style: _tituloAlbum(context, 25),
          ),
          const SizedBox(height: 14),
          if (conseguidas.isEmpty && primera != null)
            _PistaCromo(ficha: primera, primerCromo: true),
          if (conseguidas.isNotEmpty) ...[
            Texto('Conseguidos', style: _tituloAlbum(context, 21)),
            const SizedBox(height: 8),
            _rejilla(conseguidas, true),
          ],
          if (pendientes.isNotEmpty) ...[
            const SizedBox(height: 18),
            Texto('Por descubrir', style: _tituloAlbum(context, 21)),
            const SizedBox(height: 8),
            _rejilla(pendientes, false),
          ],
        ],
      ),
    );
  }

  Widget _rejilla(List<Ficha> fichas, bool conseguidas) => _RejillaCromos(
    fichas: fichas,
    conseguidas: (_) => conseguidas,
    destacado: widget.destacado,
    claveDestacado: _destacado,
  );
}

class _RejillaCromos extends StatelessWidget {
  const _RejillaCromos({
    required this.fichas,
    required this.conseguidas,
    this.destacado,
    this.claveDestacado,
  });

  final List<Ficha> fichas;

  /// Si cada cromo de [fichas] está conseguido.
  final bool Function(Ficha ficha) conseguidas;
  final String? destacado;
  final GlobalKey? claveDestacado;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, medidas) {
      const espacio = 10.0;
      final dosColumnas =
          medidas.maxWidth >= 295 &&
          MediaQuery.textScalerOf(context).scale(16) <= 24;
      final ancho = dosColumnas
          ? (medidas.maxWidth - espacio) / 2
          : medidas.maxWidth;
      return Wrap(
        spacing: espacio,
        runSpacing: espacio,
        children: [
          for (final ficha in fichas)
            if (conseguidas(ficha) case final conseguida)
              SizedBox(
                key: ficha.id == destacado ? claveDestacado : null,
                width: ancho,
                child: Column(
                  children: [
                    Material(
                      key: Key('cromo-${ficha.id}'),
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          context.sonidoToque();
                          Navigator.of(context).push(
                            _rutaCromo(
                              context,
                              _VistaCromo(ficha: ficha, conseguida: conseguida),
                            ),
                          );
                        },
                        child: _CartaEnTransicion(
                          ficha: ficha,
                          child: CartaCromo(
                            ficha: ficha,
                            conseguida: conseguida,
                          ),
                        ),
                      ),
                    ),
                    if (ficha.id == destacado)
                      const Texto(
                        'Recién conseguido',
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
        ],
      );
    },
  );
}

class _CartaEnTransicion extends StatelessWidget {
  const _CartaEnTransicion({required this.ficha, required this.child});

  final Ficha ficha;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return LayoutBuilder(
      builder: (context, medidas) => Hero(
        tag: 'album-${ficha.id}',
        flightShuttleBuilder: _ampliar,
        child: SizedBox(width: medidas.maxWidth, child: child),
      ),
    );
  }

  // La miniatura y el cromo tienen proporciones y rótulos distintos.
  // Se dibujan a sus tamaños finales para no recalcular textos ni decodificar
  // una imagen diferente en cada fotograma del viaje.
  static Widget _ampliar(
    BuildContext context,
    Animation<double> animacion,
    HeroFlightDirection direccion,
    BuildContext origen,
    BuildContext destino,
  ) {
    final abrir = direccion == HeroFlightDirection.push;
    final miniatura = abrir ? origen : destino;
    final carta = abrir ? destino : origen;
    final mezcla = animacion.drive(
      CurveTween(curve: const Interval(.15, .65, curve: Curves.easeInOut)),
    );
    Widget capa(BuildContext heroe) => FittedBox(
      child: DefaultTextStyle(
        style: const TextStyle(fontFamily: 'NunitoInicio'),
        child: (heroe.widget as Hero).child,
      ),
    );
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: ReverseAnimation(mezcla),
            child: capa(miniatura),
          ),
          FadeTransition(opacity: mezcla, child: capa(carta)),
        ],
      ),
    );
  }
}

PageRoute<void> _rutaCromo(BuildContext context, Widget pagina) {
  final reducido = MediaQuery.disableAnimationsOf(context);
  final detalle = pagina is _VistaCromo;
  return PageRouteBuilder<void>(
    transitionDuration: reducido
        ? Duration.zero
        : Duration(milliseconds: detalle ? 460 : 220),
    reverseTransitionDuration: reducido
        ? Duration.zero
        : Duration(milliseconds: detalle ? 350 : 220),
    pageBuilder: (_, _, _) => pagina,
    transitionsBuilder: (_, animacion, _, child) => detalle
        ? FundidoPantalla(
            animacion: animacion,
            fondo: const Color(0xFF10251D),
            child: child,
          )
        : FadeTransition(opacity: animacion, child: child),
  );
}

Future<void> abrirCelebracionCromos(
  BuildContext context,
  List<CromoDelSobre> cromos, {
  bool conSobre = false,
}) {
  if (cromos.isEmpty) return Future.value();
  if (!conSobre) context.sonidoToque();
  return Navigator.of(context).push(
    _rutaCromo(
      context,
      _CelebracionCromos(cromos: List.unmodifiable(cromos), conSobre: conSobre),
    ),
  );
}

class _VistaCromo extends StatelessWidget {
  const _VistaCromo({required this.ficha, required this.conseguida});

  final Ficha ficha;
  final bool conseguida;

  @override
  Widget build(BuildContext context) {
    final zona = Alcance.of(context).catalogo.zonas
        .where((zona) => zona.id == ficha.zona)
        .firstOrNull;
    final reducido = MediaQuery.disableAnimationsOf(context);

    return _PantallaAlbum(
      titulo: 'Mis cromos',
      anchoMaximo: 480,
      centrarContenido: true,
      fondo: _paisajeAlbum(zona?.id),
      construir: (medidas) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 26, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: _anchoCarta(medidas),
                    child: _CartaEnTransicion(
                      ficha: ficha,
                      child: CromoColeccionable(
                        ficha: ficha,
                        conseguida: conseguida,
                        mundo: zona?.nombre,
                        inclinable: true,
                      ),
                    ),
                  ),
                  if (CromoColeccionable.necesitaRotuloExterior(
                    context,
                    _anchoCarta(medidas),
                  ))
                    RotuloExteriorCromo(
                      titulo: ficha.titulo,
                      mundo: conseguida ? zona?.nombre : null,
                      datos: conseguida ? ficha.resumenCromo : const [],
                      color: Colors.white,
                    ),
                  if (conseguida && !reducido) ...[
                    const SizedBox(height: 15),
                    const Texto(
                      'Arrastra para inclinar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFE0EEE5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (conseguida) ...[
                    const SizedBox(height: 7),
                    _EtiquetaAcabado(ficha.acabado),
                  ] else ...[
                    const SizedBox(height: 13),
                    const ExcludeSemantics(
                      child: Texto(
                        'Por descubrir',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFE0EEE5),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (conseguida)
            AccionNatu(
              key: const Key('sobre-este-cromo'),
              arte: 'libro-abierto',
              titulo: 'Sobre este cromo',
              fondo: const Color(0xFFFBF2DA),
              borde: const Color(0xFFC9973E),
              onTap: () =>
                  mostrarDetalleFicha(context, ficha, desbloqueada: true),
            )
          else
            _PistaCromo(ficha: ficha),
        ],
      ),
    );
  }
}

Widget _paisajeAlbum(String? zona) => Stack(
  children: [
    if (zona != null)
      Positioned.fill(
        child: Image.asset(
          'assets/mundos/paisaje-$zona.webp',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          frameBuilder: aparicionSuave,
        ),
      ),
    const Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, .36, .76, 1],
            colors: [
              Color(0xCA15392B),
              Color(0x83173628),
              Color(0xC810291D),
              Color(0xFF10251D),
            ],
          ),
        ),
      ),
    ),
  ],
);

double _anchoCarta(BoxConstraints medidas) => math.min(
  // La perspectiva necesita margen adicional respecto al panel.
  math.max(0.0, medidas.maxWidth - 78),
  (medidas.maxHeight * .48).clamp(252.0, 304.0),
);

class _PantallaAlbum extends StatelessWidget {
  const _PantallaAlbum({
    required this.titulo,
    required this.construir,
    this.anchoMaximo = 560,
    this.pie,
    this.centrarContenido = false,
    this.fondo,
    super.key,
  });

  final String titulo;
  final Widget Function(BoxConstraints medidas) construir;
  final double anchoMaximo;
  final Widget? pie;
  final bool centrarContenido;

  /// Fondo oscuro a pantalla completa, detrás de la cabecera y el contenido.
  final Widget? fondo;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final fondo = this.fondo;
    final pantalla = Scaffold(
      backgroundColor: fondo != null
          ? const Color(0xFF10251D)
          : colores.oscuro
          ? colores.fondo
          : const Color(0xFFFAF5EC),
      body: Stack(
        children: [
          if (fondo != null) Positioned.fill(child: fondo),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: anchoMaximo),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                      child: CabeceraMundo(
                        titulo: titulo,
                        tamano: 30,
                        mostrarVolver: Navigator.canPop(context),
                        sobreFondo: fondo != null,
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, medidas) {
                          const margen = EdgeInsets.fromLTRB(12, 4, 12, 20);
                          final contenido = construir(medidas);
                          return SingleChildScrollView(
                            padding: margen,
                            child: DefaultTextStyle.merge(
                              style: const TextStyle(
                                fontFamily: 'NunitoInicio',
                              ),
                              child: centrarContenido
                                  ? ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minHeight: math.max(
                                          0,
                                          medidas.maxHeight - margen.vertical,
                                        ),
                                      ),
                                      child: Center(child: contenido),
                                    )
                                  : contenido,
                            ),
                          );
                        },
                      ),
                    ),
                    ?pie,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (fondo == null) return pantalla;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: pantalla,
    );
  }
}

class _EtiquetaAcabado extends StatelessWidget {
  const _EtiquetaAcabado(this.acabado);

  final AcabadoCromo acabado;

  @override
  Widget build(BuildContext context) {
    final color = acabado.luz;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: .10),
          border: Border.all(color: color.withValues(alpha: .50)),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Texto(
            acabado.nombre,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _CelebracionCromos extends StatefulWidget {
  const _CelebracionCromos({required this.cromos, required this.conSobre});

  final List<CromoDelSobre> cromos;
  final bool conSobre;

  @override
  State<_CelebracionCromos> createState() => _CelebracionCromosState();
}

class _CelebracionCromosState extends State<_CelebracionCromos>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final _entrada = AnimationController(vsync: this);
  late final _rasgado = AnimationController(vsync: this, upperBound: 2);
  late final _revelacion = AnimationController(vsync: this, value: 1);
  late final _desplazamiento = AnimationController(
    vsync: this,
    lowerBound: -1,
    value: 0,
  );

  late final _estela = AnimationController(vsync: this, value: 1);
  late final _recogida = AnimationController(vsync: this);

  final _animaciones = <AnimationController>{};
  Completer<void>? _reanudar;
  bool _entradaIniciada = false;
  (double, double)? _medidasPrecargadas;
  bool _recogiendo = false;
  late bool _abierto = !widget.conSobre;
  bool _animando = false;
  bool _desdeSobre = false;
  int _direccion = 1;
  int _indice = 0;
  int _ultimoRevelado = 0;

  bool get _reducido => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) {
      _reanudar?.complete();
      _reanudar = null;
    } else if (_reanudar == null) {
      _reanudar = Completer<void>();
      for (final animacion in _animaciones) {
        animacion.stop(canceled: false);
      }
    }
  }

  bool get _sigueAbierto =>
      mounted && ModalRoute.of(context)?.isCurrent == true;

  Future<bool> _animar(
    AnimationController controlador,
    double destino,
    int ms, {
    Curve curva = Curves.linear,
  }) async {
    var duracion = Duration(milliseconds: ms);
    try {
      while (_sigueAbierto) {
        if (_reanudar case final Completer<void> pausa) {
          await pausa.future;
          continue;
        }
        final inicio = controlador.value;
        _animaciones.add(controlador);
        await controlador
            .animateTo(destino, duration: duracion, curve: curva)
            .orCancel;
        if (controlador.value == destino) return _sigueAbierto;
        // La suspensión deja el controlador en su último fotograma.
        duracion *= ((destino - controlador.value) / (destino - inicio)).abs();
      }
    } on TickerCanceled {
      // La salida o el cambio de carta cancela el efecto.
    } finally {
      _animaciones.remove(controlador);
    }
    return false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entradaIniciada) return;
    _entradaIniciada = true;
    if (_reducido || !widget.conSobre) {
      _entrada.value = 1;
    } else {
      unawaited(_animar(_entrada, 1, 820));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reanudar?.complete();
    _recogida.dispose();
    _estela.dispose();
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
      // La boca queda libre antes de que la tira termine de caer.
      if (!await _animar(_rasgado, 1.36, 108)) return;
    }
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
    final cromo = widget.cromos[_indice];
    final acabado = cromo.ficha.acabado;
    if (reducido && _desdeSobre) context.sonidoCromo(acabado);
    if (!reducido) {
      final duracionBase = !_desdeSobre
          ? 220
          : switch (acabado) {
              AcabadoCromo.comun => 900,
              AcabadoCromo.especial => 1300,
              AcabadoCromo.epica => 1700,
              AcabadoCromo.legendaria => cromo.nueva ? 2300 : 1250,
            };
      final duracion = _desdeSobre && _indice > 0
          ? (duracionBase * .68).round()
          : duracionBase;
      final giro = _desdeSobre ? (duracion * finGiroCromo).round() : 0;
      if (_desdeSobre) {
        if (!await _animar(_revelacion, finGiroCromo, giro) || !mounted) return;
        context.sonidoCromo(acabado);
      }
      if (!await _animar(_revelacion, 1, duracion - giro)) return;
      if (_desdeSobre) {
        _estela.value = 0;
        unawaited(_animar(_estela, 1, 1600));
      }
    }
    setState(() => _animando = false);
  }

  bool _hayCarta(int paso) =>
      _indice + paso >= 0 && _indice + paso < widget.cromos.length;

  bool get _esUltima => _indice == widget.cromos.length - 1;
  bool get _puedeRecoger => widget.conSobre && _esUltima;

  bool _puedeMover(int paso) => _hayCarta(paso) || (paso == 1 && _puedeRecoger);

  Future<void> _mover(int paso) async {
    if (_animando || !_puedeMover(paso)) return;
    final recoger = paso == 1 && _puedeRecoger;
    final direccion = paso.sign;
    final reducido = _reducido;
    if (!reducido ||
        recoger ||
        !widget.conSobre ||
        _indice + paso <= _ultimoRevelado) {
      context.sonidoToque();
    }
    setState(() => _animando = true);
    if (!reducido &&
        !await _animar(
          _desplazamiento,
          -direccion.toDouble(),
          175,
          curva: Curves.easeInCubic,
        )) {
      return;
    }
    _estela.value = 1;
    if (recoger) {
      setState(() => _recogiendo = true);
      if (!reducido && await _animar(_recogida, 1, 1725) && mounted) {
        if (_sigueAbierto) Navigator.of(context).pop();
      }
      return;
    }
    _desplazamiento.value = 0;
    setState(() {
      _indice += paso;
      _direccion = direccion;
      _desdeSobre = widget.conSobre && _indice > _ultimoRevelado;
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

  @override
  Widget build(BuildContext context) {
    final escena = LayoutBuilder(builder: _construirCelebracion);
    return widget.conSobre
        ? Theme(data: TemaNatural.crear(Brightness.dark), child: escena)
        : escena;
  }

  void _precargarCartas(double ancho) {
    final medidas = (ancho, MediaQuery.devicePixelRatioOf(context));
    if (!widget.conSobre || _medidasPrecargadas == medidas) return;
    _medidasPrecargadas = medidas;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _medidasPrecargadas != medidas) return;
      for (final cromo in widget.cromos) {
        unawaited(CromoColeccionable.precargar(context, cromo.ficha, ancho));
      }
    });
  }

  Widget _construirRecogida(BuildContext context) {
    final nuevos = widget.cromos.where((cromo) => cromo.nueva).length;
    return _PantallaAlbum(
      key: const Key('recogida-cromos'),
      fondo: _paisajeAlbum(widget.cromos.first.ficha.zona),
      titulo: 'Mis cromos',
      anchoMaximo: 480,
      centrarContenido: true,
      pie: _reducido
          ? Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: AccionNatu(
                arte: 'siguiente',
                titulo: 'Continuar',
                onTap: _salir,
              ),
            )
          : null,
      construir: (medidas) => Column(
        children: [
          Semantics(
            liveRegion: true,
            header: true,
            child: Texto(
              nuevos == 1 ? '1 cromo nuevo' : '$nuevos cromos nuevos',
              textAlign: TextAlign.center,
              style: _tituloAlbum(context, 26),
            ),
          ),
          const SizedBox(height: 12),
          RecogidaCromos(
            cromos: widget.cromos,
            progreso: _recogida,
            reducido: _reducido,
            compacto: medidas.maxHeight < 340,
          ),
        ],
      ),
    );
  }

  Widget _construirCelebracion(BuildContext context, BoxConstraints pantalla) {
    if (_recogiendo) return _construirRecogida(context);
    final cromo = widget.cromos[_indice];
    final ficha = cromo.ficha;
    final acabado = ficha.acabado;
    final total = widget.cromos.length;
    final zonas = Alcance.of(context).catalogo.zonas;
    final zona = zonas.where((z) => z.id == ficha.zona).firstOrNull;
    final deEnciclopedia = Alcance.of(context).catalogo.enciclopedia
        .any((f) => f.id == ficha.id);
    final zonaPaquete = widget.cromos.first.ficha.zona;
    final altoPantalla =
        pantalla.maxHeight - MediaQuery.paddingOf(context).vertical;
    // Con texto grande el pie fijo dejaría el paquete sin espacio.
    final controlesEnContenido =
        altoPantalla < 480 || MediaQuery.textScalerOf(context).scale(18) > 27;
    final avanzar = AccionNatu(
      key: Key(
        _puedeRecoger
            ? 'celebracion-recoger-cromos'
            : 'celebracion-sacar-cromo',
      ),
      arte: _puedeRecoger ? 'libro-abierto' : 'siguiente',
      titulo: _puedeRecoger ? 'Llevar a mi álbum' : 'Siguiente cromo',
      onTap: _animando ? null : () => _mover(1),
    );
    final abrir = AccionNatu(
      key: const Key('abrir-sobre-cromos'),
      icono: Icons.auto_awesome_rounded,
      titulo: 'Abrir paquete',
      onTap: _animando ? null : _abrir,
    );
    final indicacion = _reducido
        ? null
        : const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Texto(
              'Desliza para rasgar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'NunitoInicio',
                fontSize: 15,
                color: Colors.white,
              ),
            ),
          );
    return _PantallaAlbum(
      titulo: 'Mis cromos',
      anchoMaximo: 480,
      centrarContenido: true,
      key: const Key('celebracion-cromos'),
      fondo: widget.conSobre
          ? RepaintBoundary(
              child: CustomPaint(
                foregroundPainter: LuzSobreCromos(
                  zona: ficha.zona,
                  acabado: acabado,
                  entrada: _entrada,
                  rasgado: _rasgado,
                  revelacion: _revelacion,
                  estela: _estela,
                  desdeSobre: _desdeSobre,
                  abierto: _abierto,
                  reducido: _reducido,
                ),
                child: RepaintBoundary(child: _paisajeAlbum(zona?.id)),
              ),
            )
          : null,
      pie: _abierto
          ? widget.conSobre && !controlesEnContenido
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
                    child: avanzar,
                  )
                : null
          : Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!controlesEnContenido) ...[?indicacion, abrir],
                  TextButton(
                    key: const Key('omitir-sobre-cromos'),
                    onPressed: _salir,
                    child: const Texto('Omitir apertura'),
                  ),
                ],
              ),
            ),
      construir: (medidas) {
        final ancho = math.min(
          _anchoCarta(medidas.copyWith(maxHeight: altoPantalla)),
          math.max(120.0, altoPantalla * .38),
        );
        _precargarCartas(ancho);
        final rotuloExterior = CromoColeccionable.necesitaRotuloExterior(
          context,
          ancho,
        );
        final titulo = Semantics(
          header: true,
          child: Texto(
            !_abierto && total > 1 ? '¡Nuevos cromos!' : '¡Nuevo cromo!',
            textAlign: TextAlign.center,
            style: _tituloAlbum(context, 26),
          ),
        );
        final puedeRasgar = !_abierto && !_animando && !_reducido;
        final puedeDeslizar =
            _abierto && (total > 1 || _puedeRecoger) && !_animando;
        final posicion = 'Cromo ${_indice + 1} de $total';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_abierto || cromo.nueva) titulo,
            if (!_abierto && controlesEnContenido) ...[?indicacion, abrir],
            GestureDetector(
              key: const Key('escena-sobre-cromos'),
              behavior: HitTestBehavior.opaque,
              onTap: !_abierto && !_animando
                  ? _abrir
                  : widget.conSobre && puedeDeslizar && _hayCarta(1)
                  ? () => _mover(1)
                  : null,
              excludeFromSemantics: true,
              dragStartBehavior: DragStartBehavior.down,
              onHorizontalDragUpdate: puedeDeslizar
                  ? (detalle) {
                      _desplazamiento.stop();
                      final siguiente =
                          _desplazamiento.value +
                          detalle.delta.dx / (ancho * 1.65);
                      final paso = siguiente < 0 ? 1 : -1;
                      _desplazamiento.value = _puedeMover(paso)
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
                      if (_puedeMover(paso) &&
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
                  cinematica: widget.conSobre,
                  anchoCarta: ancho,
                  entrada: _entrada,
                  rasgado: _rasgado,
                  revelacion: _revelacion,
                  desplazamiento: _desplazamiento,
                  conSobre: widget.conSobre,
                  abierto: _abierto,
                  primeraSalida: _indice == 0 && _desdeSobre,
                  desdeSobre: _desdeSobre,
                  direccion: _direccion,
                  zona: zonaPaquete,
                  nombreZona: zonas
                      .where((z) => z.id == zonaPaquete)
                      .firstOrNull
                      ?.nombre,
                  onRasgar: puedeRasgar ? _avanzarRasgado : null,
                  acabado: acabado,
                  pausaLegendaria:
                      _desdeSobre &&
                      cromo.nueva &&
                      acabado == AcabadoCromo.legendaria,
                  carta: CromoColeccionable(
                    key: ValueKey(ficha.id),
                    ficha: ficha,
                    conseguida: true,
                    mundo: zona?.nombre,
                    nueva: _abierto && !_animando && cromo.nueva,
                    etiquetaPosicion: _abierto && !_animando ? posicion : null,
                    barrido: !_desdeSobre
                        ? null
                        : acabado == AcabadoCromo.legendaria
                        ? _estela
                        : _revelacion,
                  ),
                ),
              ),
            ),
            // Compensar el espacio de las acciones al retirarse el pie del sobre.
            if (!_abierto && !controlesEnContenido && !_reducido)
              SizedBox(height: total == 1 ? 80 : 60),
            if (_abierto) ...[
              if (rotuloExterior)
                RotuloExteriorCromo(
                  titulo: ficha.titulo,
                  mundo: zona?.nombre,
                  datos: ficha.resumenCromo,
                  color: context.coloresNaturales.tinta,
                ),
              if (rotuloExterior && !_animando && cromo.nueva)
                const Center(child: EtiquetaCromoNuevo()),
              if (!_animando && widget.conSobre)
                Center(child: _EtiquetaAcabado(acabado))
              else if (!_animando)
                ExcludeSemantics(
                  child: Center(
                    child: Texto(
                      acabado.nombre,
                      style: TextStyle(
                        color: context.coloresNaturales.tinta,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 27),
              if (total > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.conSobre && !_hayCarta(-1))
                      const SizedBox.square(dimension: 48)
                    else
                      IconButton(
                        key: const Key('cromo-nuevo-anterior'),
                        tooltip: context.tr('Cromo anterior'),
                        onPressed: !_animando && _hayCarta(-1)
                            ? () => _mover(-1)
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                    Flexible(
                      child: ExcludeSemantics(
                        child: Texto(posicion, textAlign: TextAlign.center),
                      ),
                    ),
                    if (widget.conSobre)
                      const SizedBox(width: 48)
                    else
                      IconButton(
                        key: const Key('cromo-nuevo-siguiente'),
                        tooltip: context.tr('Siguiente cromo'),
                        onPressed: !_animando && _hayCarta(1)
                            ? () => _mover(1)
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              if (widget.conSobre) ...[
                if (controlesEnContenido) avanzar,
              ] else ...[
                if (zona != null)
                  AccionNatu(
                    key: const Key('celebracion-abrir-album'),
                    onTap: _animando
                        ? null
                        : () {
                            context.sonidoToque();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => deEnciclopedia
                                    ? EnciclopediaPage(destacado: ficha.id)
                                    : CromosZonaPage(
                                        zona: zona,
                                        destacado: ficha.id,
                                      ),
                              ),
                            );
                          },
                    arte: 'libro-abierto',
                    titulo: 'Ver en mi álbum',
                  ),
                TextButton(
                  key: const Key('celebracion-continuar'),
                  onPressed: _salir,
                  child: const Texto('Continuar'),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _PistaCromo extends StatelessWidget {
  const _PistaCromo({required this.ficha, this.primerCromo = false});

  final Ficha ficha;
  final bool primerCromo;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final catalogo = Alcance.of(context).catalogo;
    final actividad = catalogo
        .actividadesDe(ficha.zona)
        .where((a) => a.titulo == ficha.juego)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colores.fondoPista,
            border: Border.all(color: colores.borde(_ambar), width: 2),
            borderRadius: BorderRadius.circular(19),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (primerCromo) ...[
                  Texto('Tu próximo cromo', style: _tituloAlbum(context, 19)),
                  const SizedBox(height: 5),
                ],
                Texto(
                  Progreso.pistaDesbloqueoFicha(ficha.id),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colores.pista,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (actividad case final Actividad juego) ...[
          const SizedBox(height: 10),
          AccionNatu(
            arte: 'siguiente',
            titulo: 'Ir al juego',
            onTap: () => abrirActividad(context, juego),
          ),
        ],
      ],
    );
  }
}

TextStyle _tituloAlbum(BuildContext context, double tamano) => TextStyle(
  color: context.coloresNaturales.tinta,
  fontFamily: 'NunitoInicio',
  fontWeight: FontWeight.w900,
  fontSize: tamano,
  height: 1.13,
);

const _violeta = Color(0xFF7C3AED);
const _violetaOscuro = Color(0xFF5B21B6);

/// Abre un sobre de la Enciclopedia de Natu y enseña el cromo que ha salido.
/// Con [comprado] se paga en la tienda; si no, gasta un sobre gratis.
Future<bool> abrirSobreDeEnciclopedia(
  BuildContext context, {
  bool comprado = false,
}) async {
  final alcance = Alcance.of(context);
  final fichas = alcance.catalogo.enciclopedia;
  final id = await alcance.progreso.abrirSobreEnciclopedia(
    ids: [for (final ficha in fichas) ficha.id],
    comprado: comprado,
  );
  if (!context.mounted) return false;
  final ficha = fichas.where((f) => f.id == id).firstOrNull;
  if (ficha == null) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          context.tr('No se ha podido abrir el sobre. No se ha cobrado nada.'),
        ),
      ),
    );
    return false;
  }
  await abrirCelebracionCromos(context, [
    (ficha: ficha, nueva: true),
  ], conSobre: true);
  return true;
}

String _nombreMundo(String zona) => switch (zona) {
  'reserva' => 'Animales',
  'invernadero' => 'Plantas',
  _ => 'Mi cuerpo',
};

/// Entrada del álbum a la Enciclopedia de Natu.
class _EntradaEnciclopedia extends StatelessWidget {
  const _EntradaEnciclopedia();

  @override
  Widget build(BuildContext context) {
    final alcance = Alcance.of(context);
    final fichas = alcance.catalogo.enciclopedia;
    if (fichas.isEmpty) return const SizedBox.shrink();
    final progreso = alcance.progreso;
    final ids = [for (final ficha in fichas) ficha.id];
    final conseguidos = ids.where(progreso.fichaDesbloqueada).length;
    final sobres = progreso.sobresEnciclopedia(ids);
    final colores = context.coloresNaturales;
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: colores.borde(_violeta), width: 2),
    );
    return Material(
      color: colores.superficie(const Color(0xFFEDE9FE)),
      shape: forma,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('album-enciclopedia'),
        customBorder: forma,
        onTap: () {
          context.sonidoToque();
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const EnciclopediaPage()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 40,
                color: colores.contenido(_violetaOscuro),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Texto(
                      'Enciclopedia de Natu',
                      style: _tituloAlbum(context, 21),
                    ),
                    Texto('$conseguidos de ${fichas.length} descubiertos'),
                    if (sobres > 0)
                      Texto(
                        sobres == 1
                            ? '¡Tienes 1 sobre por abrir!'
                            : '¡Tienes $sobres sobres por abrir!',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: colores.contenido(_violetaOscuro),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colores.contenido(_violetaOscuro),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cromos de temas del temario que no trata ningún juego. No se ganan
/// jugando: llegan en sobres que se consiguen con los retos diarios o en la
/// tienda del armario.
class EnciclopediaPage extends StatefulWidget {
  const EnciclopediaPage({this.destacado, super.key});

  final String? destacado;

  @override
  State<EnciclopediaPage> createState() => _EnciclopediaPageState();
}

class _EnciclopediaPageState extends State<EnciclopediaPage> {
  final _destacado = GlobalKey();
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    if (widget.destacado != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final destino = _destacado.currentContext;
        if (mounted && destino != null) {
          Scrollable.ensureVisible(destino, alignment: .12);
        }
      });
    }
  }

  Future<void> _abrir() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      await abrirSobreDeEnciclopedia(context);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alcance = Alcance.of(context);
    final progreso = alcance.progreso;
    final catalogo = alcance.catalogo;
    final fichas = catalogo.enciclopedia;
    final ids = [for (final ficha in fichas) ficha.id];
    final conseguidos = ids.where(progreso.fichaDesbloqueada).length;
    final completa = conseguidos == fichas.length;
    final sobres = progreso.sobresEnciclopedia(ids);
    final faltan = progreso.retosParaSiguienteSobre;
    final colores = context.coloresNaturales;

    return _PantallaAlbum(
      titulo: 'Enciclopedia de Natu',
      construir: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Texto(
            '$conseguidos de ${fichas.length} descubiertos',
            style: _tituloAlbum(context, 25),
          ),
          const SizedBox(height: 4),
          const Texto(
            'Temas que no salen en los juegos. Sus cromos llegan en sobres.',
          ),
          const SizedBox(height: 12),
          Container(
            key: const Key('sobres-enciclopedia'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colores.superficie(const Color(0xFFF5F3FF)),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colores.borde(_violeta), width: 2),
            ),
            child: completa
                ? const Texto(
                    '¡Has completado la Enciclopedia de Natu!',
                    textAlign: TextAlign.center,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Texto(
                        switch (sobres) {
                          0 => 'No tienes sobres por abrir.',
                          1 => 'Tienes 1 sobre por abrir.',
                          _ => 'Tienes $sobres sobres por abrir.',
                        },
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: colores.contenido(_violetaOscuro),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        key: const Key('abrir-sobre-enciclopedia'),
                        onPressed: sobres > 0 && !_ocupado ? _abrir : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: _violetaOscuro,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.redeem_rounded),
                        label: const Texto('Abrir sobre'),
                      ),
                      const SizedBox(height: 8),
                      Texto(
                        faltan == 1
                            ? 'Completa 1 reto diario más para ganar otro sobre.'
                            : 'Completa $faltan retos diarios más para ganar otro sobre.',
                      ),
                      const SizedBox(height: 4),
                      const Texto(
                        'En la tienda del armario de Natu puedes comprar un sobre más cada semana.',
                      ),
                    ],
                  ),
          ),
          for (final zona in catalogo.zonas)
            if (fichas.where((f) => f.zona == zona.id).toList()
                case final delMundo when delMundo.isNotEmpty) ...[
              const SizedBox(height: 18),
              Texto(_nombreMundo(zona.id), style: _tituloAlbum(context, 21)),
              const SizedBox(height: 8),
              _RejillaCromos(
                fichas: delMundo,
                conseguidas: (f) => progreso.fichaDesbloqueada(f.id),
                destacado: widget.destacado,
                claveDestacado: _destacado,
              ),
            ],
        ],
      ),
    );
  }
}
