import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/boton_con_relieve.dart';
import 'package:naturalmente/ui/mapa.dart';
import 'package:naturalmente/ui/selector_idioma.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

/// Primera vez en la app: Natu presenta el mapa, los cromos y las semillas,
/// y el niño elige su curso. Se puede saltar en cualquier momento.
class BienvenidaPage extends StatefulWidget {
  const BienvenidaPage({super.key});

  @override
  State<BienvenidaPage> createState() => _BienvenidaPageState();
}

class _BienvenidaPageState extends State<BienvenidaPage>
    with TickerProviderStateMixin {
  static const _paginas = 3;

  final _controlador = PageController();
  // PageView puede preparar la página vecina antes de que se vea.
  // El progreso de cada título se conserva también al volver atrás.
  late final _entradas = [
    for (final ms in [1000, 1050, 1200])
      AnimationController(
        vsync: this,
        duration: Duration(milliseconds: ms),
      ),
  ];

  int _pagina = 0;
  int? _curso;
  bool _saliendo = false;
  bool _error = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      for (final entrada in _entradas) {
        entrada.value = 1;
      }
    } else if (_entradas[_pagina].isDismissed) {
      _entradas[_pagina].forward();
    }
  }

  void _cambiarPagina(int pagina) {
    setState(() => _pagina = pagina);
    if (_entradas[pagina].isDismissed) _entradas[pagina].forward();
  }

  @override
  void dispose() {
    for (final entrada in _entradas) {
      entrada.dispose();
    }
    _controlador.dispose();
    super.dispose();
  }

  Duration get _duracion =>
      Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 320);

  void _irA(int pagina) {
    context.sonidoToque();
    if (_duracion == Duration.zero) {
      _controlador.jumpToPage(pagina);
    } else {
      _controlador.animateToPage(
        pagina,
        duration: _duracion,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _elegirCurso(int curso) {
    context.sonidoSeleccion();
    setState(() {
      _curso = curso;
      _error = false;
    });
  }

  /// Guarda el curso (si hay) y que ya ha visto la bienvenida; luego abre el
  /// mapa. Si falla el guardado del curso, permite reintentar.
  Future<void> _terminar({required bool saltar}) async {
    if (_saliendo) return;
    final progreso = Alcance.of(context).progreso;
    setState(() {
      _saliendo = true;
      _error = false;
    });
    context.sonidoToque();
    var guardado = true;
    final curso = _curso;
    if (!saltar && curso != null) {
      guardado = await progreso.guardarCurso(curso);
    }
    if (guardado) guardado = await progreso.marcarBienvenidaVista();
    if (!mounted) return;
    if (!guardado && !saltar) {
      setState(() {
        _saliendo = false;
        _error = true;
      });
      return;
    }
    final reducido = MediaQuery.disableAnimationsOf(context);
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: Duration(milliseconds: reducido ? 0 : 260),
        pageBuilder: (_, _, _) => const MapaPage(),
        transitionsBuilder: (_, animacion, _, child) =>
            FadeTransition(opacity: animacion, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final ultima = _pagina == _paginas - 1;
    final habilitado = !_saliendo && (!ultima || _curso != null);
    final esquema = Theme.of(context).colorScheme;
    return Scaffold(
      key: const Key('bienvenida'),
      backgroundColor: colores.oscuro ? colores.fondo : const Color(0xFFFAF5EC),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _pagina == 0
                              ? const SizedBox(height: 48)
                              : IconButton(
                                  key: const Key('bienvenida-atras'),
                                  tooltip: context.tr('Atrás'),
                                  onPressed: _saliendo
                                      ? null
                                      : () => _irA(_pagina - 1),
                                  icon: const Icon(Icons.arrow_back_rounded),
                                ),
                        ),
                      ),
                      _Puntos(actual: _pagina, total: _paginas),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            key: const Key('bienvenida-saltar'),
                            onPressed: _saliendo
                                ? null
                                : () => _terminar(saltar: true),
                            child: Texto(
                              'Saltar',
                              style: TextStyle(
                                color: _saliendo ? null : colores.tenue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _controlador,
                    physics: _saliendo
                        ? const NeverScrollableScrollPhysics()
                        : null,
                    onPageChanged: _cambiarPagina,
                    children: [
                      _PaginaMundos(_entradas[0]),
                      _PaginaRecompensas(_entradas[1]),
                      _PaginaCurso(
                        entrada: _entradas[2],
                        curso: _curso,
                        onElegir: _saliendo ? null : _elegirCurso,
                      ),
                    ],
                  ),
                ),
                if (_error && ultima)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Semantics(
                      liveRegion: true,
                      child: Texto(
                        'No se ha podido guardar el curso. Inténtalo de nuevo.',
                        key: const Key('bienvenida-error'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colores.pista, fontSize: 13),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                  child: BotonConRelieve(
                    key: const Key('bienvenida-siguiente'),
                    fondo: habilitado ? esquema.primary : colores.tarjeta,
                    borde: habilitado ? esquema.primary : colores.contorno,
                    sombra: habilitado
                        ? colores.sombra(const Color(0xFF136238))
                        : colores.contorno,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    onTap: !habilitado
                        ? null
                        : ultima
                        ? () => _terminar(saltar: false)
                        : () => _irA(_pagina + 1),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 28),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Texto(
                              ultima ? '¡A jugar!' : 'Siguiente',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: habilitado
                                    ? esquema.onPrimary
                                    : colores.tenue,
                                fontFamily: 'NunitoInicio',
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            ultima
                                ? Icons.play_arrow_rounded
                                : Icons.arrow_forward_rounded,
                            color: habilitado
                                ? esquema.onPrimary
                                : colores.tenue,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Centra el contenido mientras cabe y permite recorrerlo en pantallas bajas.
class _ContenidoPaso extends StatelessWidget {
  const _ContenidoPaso({required this.hijos});

  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espacio) => SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(0, espacio.maxHeight - 28),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: hijos,
        ),
      ),
    ),
  );
}

TextStyle _estiloTitulo(BuildContext context) => TextStyle(
  color: context.coloresNaturales.tinta,
  fontFamily: 'NunitoInicio',
  fontSize: 31,
  fontWeight: FontWeight.w900,
  height: 1.08,
  letterSpacing: -.5,
);

class _Saludo extends StatelessWidget {
  const _Saludo(this.entrada);

  // El primer contacto de bounceOut con el suelo ocurre al 36 %.
  static double _escalaSaludo(double t) {
    const impacto = .36;
    if (t < impacto) {
      return .84 + .31 * Curves.easeInOut.transform(t / impacto);
    }
    return 1 +
        .15 * (1 - Curves.easeInOut.transform((t - impacto) / (1 - impacto)));
  }

  final Animation<double> entrada;

  @override
  Widget build(BuildContext context) {
    final saludo = context.tr('¡Hola! Soy Natu');
    final corte = saludo.indexOf(' ');
    final estilo = _estiloTitulo(context);

    Widget caida(String texto, Interval tramo, {bool destacar = false}) =>
        AnimatedBuilder(
          animation: entrada,
          child: Text(texto, style: estilo),
          builder: (context, hijo) {
            final t = tramo.transform(entrada.value);
            return Opacity(
              opacity: const Interval(
                0,
                .28,
                curve: Curves.easeOut,
              ).transform(t),
              child: Transform.translate(
                offset: Offset(0, -32 * (1 - Curves.bounceOut.transform(t))),
                child: destacar
                    ? Transform.scale(
                        alignment: Alignment.bottomLeft,
                        scale: _escalaSaludo(t),
                        child: hijo,
                      )
                    : hijo,
              ),
            );
          },
        );

    return Semantics(
      header: true,
      label: saludo,
      excludeSemantics: true,
      child: Wrap(
        spacing: MediaQuery.textScalerOf(context).scale(8),
        children: [
          caida(
            saludo.substring(0, corte),
            const Interval(0, .5),
            destacar: true,
          ),
          caida(saludo.substring(corte + 1), const Interval(.5, 1)),
        ],
      ),
    );
  }
}

class _PaginaMundos extends StatelessWidget {
  const _PaginaMundos(this.entrada);
  final Animation<double> entrada;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return _ContenidoPaso(
      hijos: [
        _Saludo(entrada),
        const SizedBox(height: 9),
        const Texto(
          'Vamos a explorar la naturaleza, el cuerpo humano y los animales jugando.',
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: colores.superficie(const Color(0xFFEAF0D8)),
            border: Border.all(color: colores.borde(const Color(0xFFD5DFBF))),
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.only(top: 14),
          child: AspectRatio(
            aspectRatio: 832 / 237,
            child: Image.asset(
              'assets/mundos/paisaje-reserva.webp',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              frameBuilder: aparicionSuave,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const _Mundos(),
        const SizedBox(height: 13),
        const Texto('Toca un mundo del mapa para ver sus juegos.'),
      ],
    );
  }
}

class _Mundos extends StatelessWidget {
  const _Mundos();

  @override
  Widget build(BuildContext context) {
    const mundos = [
      ('La reserva', 'animales', _PaletaBienvenida.reserva),
      ('El invernadero', 'plantas', _PaletaBienvenida.invernadero),
      ('Cuerpo humano', 'cuerpo', _PaletaBienvenida.cuerpo),
    ];
    final colores = context.coloresNaturales;
    final tarjetas = [
      for (final (nombre, dibujo, paleta) in mundos)
        _TarjetaIlustrada(
          paleta: paleta,
          radio: 16,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _DibujoInicio(dibujo, alto: 40),
              const SizedBox(height: 5),
              Texto(
                nombre,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colores.tinta,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
    ];
    if (MediaQuery.textScalerOf(context).scale(12) > 18) {
      return Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: tarjetas,
      );
    }
    return IntrinsicHeight(
      child: Row(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final tarjeta in tarjetas) Expanded(child: tarjeta)],
      ),
    );
  }
}

class _PaginaRecompensas extends StatelessWidget {
  const _PaginaRecompensas(this.entrada);
  final Animation<double> entrada;

  @override
  Widget build(BuildContext context) => _ContenidoPaso(
    hijos: [
      Semantics(
        header: true,
        child: AnimatedBuilder(
          animation: entrada,
          child: Texto('Gana cromos y semillas', style: _estiloTitulo(context)),
          builder: (context, hijo) {
            final t = Curves.easeInOutSine.transform(entrada.value);
            return Opacity(
              opacity: t,
              alwaysIncludeSemantics: true,
              child: Transform.translate(
                offset: Offset(-32 * (1 - t), 0),
                child: hijo,
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 20),
      const _Recompensa(
        titulo: 'Mis cromos',
        texto: 'Cada nivel que superas te da cromos para tu álbum.',
        dibujo: 'cromos',
        paleta: _PaletaBienvenida.reserva,
      ),
      const SizedBox(height: 12),
      const _Recompensa(
        titulo: 'Vestir a Natu',
        texto: 'Con las semillas puedes vestir a Natu en su armario.',
        dibujo: 'armario',
        paleta: _PaletaBienvenida.invernadero,
      ),
    ],
  );
}

class _Recompensa extends StatelessWidget {
  const _Recompensa({
    required this.titulo,
    required this.texto,
    required this.dibujo,
    required this.paleta,
  });

  final String titulo;
  final String texto;
  final String dibujo;
  final _PaletaBienvenida paleta;

  @override
  Widget build(BuildContext context) => _TarjetaIlustrada(
    paleta: paleta,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 100),
      child: Row(
        children: [
          Expanded(flex: 4, child: _DibujoInicio(dibujo, alto: 94)),
          const SizedBox(width: 12),
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(
                  titulo,
                  style: TextStyle(
                    color: context.coloresNaturales.tinta,
                    fontFamily: 'NunitoInicio',
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 5),
                Texto(texto),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

enum _PaletaBienvenida {
  reserva(Color(0xFFEAF0D8), Color(0xFFB6D59E)),
  invernadero(Color(0xFFFFEDD4), Color(0xFFE9BD7A)),
  cuerpo(Color(0xFFE3F1FB), Color(0xFFA4D5E7));

  const _PaletaBienvenida(this.fondo, this.borde);

  final Color fondo;
  final Color borde;
}

class _TarjetaIlustrada extends StatelessWidget {
  const _TarjetaIlustrada({
    required this.paleta,
    required this.child,
    this.radio = 20,
    this.padding = const EdgeInsets.all(14),
  });

  final _PaletaBienvenida paleta;
  final Widget child;
  final double radio;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colores.superficie(paleta.fondo),
        borderRadius: BorderRadius.circular(radio),
        border: Border.all(color: colores.borde(paleta.borde)),
      ),
      child: child,
    );
  }
}

class _DibujoInicio extends StatelessWidget {
  const _DibujoInicio(this.nombre, {required this.alto});

  final String nombre;
  final double alto;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/inicio/$nombre.webp',
    height: alto,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    frameBuilder: aparicionSuave,
  );
}

class _PaginaCurso extends StatelessWidget {
  const _PaginaCurso({
    required this.entrada,
    required this.curso,
    required this.onElegir,
  });

  final Animation<double> entrada;

  final int? curso;
  final ValueChanged<int>? onElegir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return _ContenidoPaso(
      hijos: [
        Image.asset(
          'assets/cromos/natu-victoria.webp',
          height: 80,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          frameBuilder: aparicionSuave,
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: FadeTransition(
            opacity: entrada.drive(CurveTween(curve: Curves.easeInOut)),
            alwaysIncludeSemantics: true,
            child: Texto(
              '¿En qué curso estás?',
              textAlign: TextAlign.center,
              style: _estiloTitulo(context),
            ),
          ),
        ),
        const SizedBox(height: 9),
        const Texto(
          'Así te recomiendo el nivel de cada juego.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, espacio) {
            final textoGrande = MediaQuery.textScalerOf(context).scale(12) > 18;
            final columnas = textoGrande ? 2 : 3;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var c = 1; c <= 6; c++)
                  SizedBox(
                    width: (espacio.maxWidth - 8 * (columnas - 1)) / columnas,
                    child: _BotonCurso(
                      curso: c,
                      seleccionado: curso == c,
                      onTap: onElegir == null ? null : () => onElegir!(c),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: curso == null ? colores.tarjeta : colores.fondoAcierto,
              borderRadius: BorderRadius.circular(13),
            ),
            // Reserva la altura del mensaje más largo en el idioma actual.
            child: IndexedStack(
              key: const Key('bienvenida-recomendacion'),
              alignment: Alignment.center,
              index: curso == null ? 0 : (curso! + 1) ~/ 2,
              children: [
                for (final mensaje in [
                  'Puedes jugar todos los niveles.',
                  for (final c in [1, 3, 5]) textoCursoRecomendado(c),
                ])
                  Texto(
                    mensaje,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colores.tinta, fontSize: 14),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 7),
        const Texto(
          'Podrás cambiarlo en Ajustes de Natu.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13),
        ),
      ],
    );
  }
}

class _BotonCurso extends StatelessWidget {
  const _BotonCurso({
    required this.curso,
    required this.seleccionado,
    required this.onTap,
  });

  final int curso;
  final bool seleccionado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final tono = switch (curso) {
      1 || 2 => const Color(0xFF16A34A),
      3 || 4 => const Color(0xFFF59E0B),
      _ => const Color(0xFFE11D48),
    };
    final color = colores.borde(tono);
    final radio = BorderRadius.circular(15);
    final reducido = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: seleccionado ? 1.0 : 0.0),
      duration: reducido ? Duration.zero : const Duration(milliseconds: 320),
      builder: (context, t, hijo) {
        final impulso = seleccionado && !reducido ? math.sin(math.pi * t) : 0.0;
        return Transform.scale(
          scale: 1 + .045 * impulso,
          transformHitTests: false,
          child: hijo,
        );
      },
      child: Semantics(
        button: true,
        enabled: onTap != null,
        selected: seleccionado,
        inMutuallyExclusiveGroup: true,
        label: context.tr('$cursoº de primaria'),
        child: Material(
          color: seleccionado
              ? colores.superficie(tono.withValues(alpha: .16))
              : colores.tarjeta,
          shape: RoundedRectangleBorder(
            borderRadius: radio,
            side: BorderSide(color: color, width: seleccionado ? 3 : 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('bienvenida-curso-$curso'),
            borderRadius: radio,
            onTap: onTap,
            child: ExcludeSemantics(
              child: Stack(
                children: [
                  Container(
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(minHeight: 70),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 8,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Texto(
                          '$cursoº',
                          style: TextStyle(
                            color: color,
                            fontFamily: 'NunitoInicio',
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Texto(
                          'de primaria',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (seleccionado)
                    PositionedDirectional(
                      top: 5,
                      end: 5,
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: color,
                      ),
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

class _Puntos extends StatelessWidget {
  const _Puntos({required this.actual, required this.total});
  final int actual;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Semantics(
      label: context.tr('Paso ${actual + 1} de $total'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: Duration(
                milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 200,
              ),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == actual ? 22 : 9,
              height: 9,
              decoration: BoxDecoration(
                color: i == actual
                    ? colores.acierto
                    : colores.contorno.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
        ],
      ),
    );
  }
}
