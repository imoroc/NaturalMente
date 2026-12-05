import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/componentes_juego.dart';
import 'package:naturalmente/ui/dibujos_huerto.dart';
import 'package:naturalmente/ui/tema.dart';

// «Del huerto a la mesa»: la planta entera, de la raíz a las semillas.
//
// - Fácil, «La cosecha»: lo que se cosecha brilla en amarillo y hay que
//   ponerle nombre: raíz, tallo, hoja, flor o fruto. Si se elige mal, se
//   ilumina en naranja dónde está de verdad esa parte, para comparar.
// - Medio, «El puesto del mercado»: igual, pero antes hay que abrir el
//   alimento y mirarlo por dentro: las semillas del pimiento, los ojos que
//   brotan de la patata, las capas de la cebolla… Esa es la pista.
// - Difícil, «De la planta al producto»: primero se busca de qué planta
//   sale el producto (pan, aceite, una camiseta…), después se toca la parte
//   y, al final, la pregunta de cómo se fabrica.
//
// Los nombres se pueden arrastrar hasta la planta o tocar.

/// Los productos del nivel Difícil, que de momento se ven con un icono.
const _iconosProducto = <String, IconData>{
  'trigo': Icons.bakery_dining_rounded,
  'olivo': Icons.water_drop_rounded,
  'remolacha': Icons.cookie_rounded,
  'roble': Icons.table_restaurant_rounded,
  'algodonero': Icons.checkroom_rounded,
  'menta': Icons.emoji_food_beverage_rounded,
};

/// El nombre de cada planta, para elegirla en el Difícil.
const _nombresPlanta = <String, String>{
  'trigo': 'Trigo',
  'olivo': 'Olivo',
  'remolacha': 'Remolacha',
  'roble': 'Roble',
  'algodonero': 'Algodonero',
  'menta': 'Menta',
};

/// Lo que se ve al abrir cada alimento del Medio.
const _porDentro = <String, String>{
  'pimiento': 'Por dentro está hueco y lleno de semillas pequeñas.',
  'patata': 'Tiene ojos, y de uno ya sale un brote con hojitas.',
  'cebolla':
      'Está hecha de capas que, por arriba, siguen como las partes verdes.',
  'alcachofa': 'Por fuera, escamas; dentro, un corazón tierno y unos pelillos morados que acabarían abriéndose.',
  'guisante': 'Cada bolita va pegada a la vaina por un rabito, en fila.',
  'boniato': 'Por dentro es naranja y no tiene ojos; por las puntas le salen pelillos finos.',
};

/// Dónde está cada parte, cuando se ha elegido otra.
String _dondeEsta(ParteHuerto p) => switch (p) {
  ParteHuerto.raiz => 'La raíz es lo que se ilumina en naranja. ¿Coincide con lo que brilla en amarillo?',
  ParteHuerto.tallo => 'El tallo es lo que se ilumina en naranja. ¿Coincide con lo que brilla en amarillo?',
  ParteHuerto.hoja => 'Las hojas son lo que se ilumina en naranja. ¿Coincide con lo que brilla en amarillo?',
  ParteHuerto.flor => 'Las flores son lo que se ilumina en naranja. ¿Coincide con lo que brilla en amarillo?',
  ParteHuerto.fruto => 'Los frutos son lo que se ilumina en naranja. ¿Coincide con lo que brilla en amarillo?',
  ParteHuerto.semilla => 'Las semillas son lo que se ilumina en naranja. ¿Coincide con lo que brilla en amarillo?',
};

/// Las tres plantas entre las que se elige en el Difícil: la buena y las
/// dos que van detrás en la lista del nivel, en un orden que cambia.
List<String> plantasParaElegir(List<Reto> retos, String retoId) {
  final ids = [for (final r in retos) r.id];
  final i = ids.indexOf(retoId);
  if (i < 0 || ids.length < 3) return ids;
  final tres = [ids[i], ids[(i + 1) % ids.length], ids[(i + 2) % ids.length]];
  // La buena no siempre va en el mismo sitio.
  final giro = i % 3;
  return [...tres.skip(giro), ...tres.take(giro)];
}

class HuertoPlantas extends StatefulWidget {
  const HuertoPlantas({
    super.key,
    required this.nivel,
    required this.opciones,
    required this.retos,
    required this.respuestas,
    required this.seleccionado,
    this.sitioElegido,
    required this.lugarAcertado,
    this.bloqueado = false,
    required this.alSeleccionar,
    required this.alAsignar,
  });

  final String nivel;
  final List<Opcion> opciones;
  final List<Reto> retos;
  final Map<String, String> respuestas;
  final String seleccionado;
  final String? sitioElegido;
  final bool lugarAcertado;
  final bool bloqueado;
  final ValueChanged<String> alSeleccionar;
  final void Function(String retoId, String sitioId) alAsignar;

  @override
  State<HuertoPlantas> createState() => _HuertoPlantasState();
}

class _HuertoPlantasState extends State<HuertoPlantas> {
  /// Las plantas ya encontradas en el Difícil.
  final _plantasHalladas = <String>{};
  String? _plantaFallida;

  /// Los alimentos ya abiertos en el Medio.
  final _abiertos = <String>{};
  bool _avisoAbrir = false;

  Reto get _reto => widget.retos.firstWhere(
    (r) => r.id == widget.seleccionado,
    orElse: () => widget.retos.first,
  );

  bool get _dificil => widget.nivel == 'dificil';
  bool get _medio => widget.nivel == 'medio';

  bool get _plantaALaVista =>
      !_dificil ||
      _plantasHalladas.contains(_reto.id) ||
      widget.respuestas.containsKey(_reto.id);

  bool get _abierto =>
      !_medio ||
      _abiertos.contains(_reto.id) ||
      widget.respuestas.containsKey(_reto.id);

  @override
  void didUpdateWidget(covariant HuertoPlantas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.respuestas.isEmpty && oldWidget.respuestas.isNotEmpty) {
      _plantasHalladas.clear();
      _abiertos.clear();
    }
    if (widget.seleccionado != oldWidget.seleccionado) {
      _plantaFallida = null;
      _avisoAbrir = false;
    }
  }

  /// Fácil y Medio: se elige el nombre de la parte que brilla.
  void _nombrar(String sitioId) {
    if (widget.bloqueado) return;
    if (!_abierto) {
      setState(() => _avisoAbrir = true);
      return;
    }
    widget.alAsignar(_reto.id, sitioId);
  }

  /// Difícil: se toca la parte en la planta.
  void _elegirParte(ParteHuerto parte) {
    if (widget.bloqueado || !_plantaALaVista) return;
    final id = idParteHuerto(parte);
    if (!widget.opciones.any((o) => o.id == id)) return;
    widget.alAsignar(_reto.id, id);
  }

  void _elegirPlanta(String planta) {
    if (widget.bloqueado) return;
    setState(() {
      if (planta == _reto.id) {
        _plantasHalladas.add(planta);
        _plantaFallida = null;
      } else {
        _plantaFallida = planta;
      }
    });
  }

  /// Toca en [local], en las medidas del widget de [tamano].
  void _tocarEn(Offset local, Size tamano) {
    final punto = Offset(
      local.dx * anchoHuerto / tamano.width,
      local.dy * altoHuerto / tamano.height,
    );
    final parte = parteHuertoEn(_reto.id, punto);
    if (parte != null) _elegirParte(parte);
  }

  ParteHuerto? get _elegida => widget.sitioElegido == null
      ? null
      : parteHuertoDeId(widget.sitioElegido!);

  bool get _hayAviso =>
      _plantaFallida != null ||
      _avisoAbrir ||
      (_elegida != null && !widget.lugarAcertado);

  String _nota(BuildContext context) {
    String t(String s) => context.traducir(s);
    if (_dificil) {
      if (!_plantaALaVista) {
        return _plantaFallida != null
            ? t('Con esa planta no se hace. Piensa en otra.')
            : t('Primero, ¿de qué planta sale?');
      }
      if (_elegida != null && !widget.lugarAcertado) {
        return t('Prueba con otra parte de la planta.');
      }
      return t('Ahora toca la parte de la planta que se usa.');
    }
    if (_avisoAbrir && !_abierto) {
      return t('Primero ábrelo y mira cómo es por dentro.');
    }
    final elegida = _elegida;
    if (elegida != null && !widget.lugarAcertado) {
      return formasPlantaHuerto(_reto.id).containsKey(elegida)
          ? t(_dondeEsta(elegida))
          : t('Esa parte no se ve en esta planta. Prueba con otra.');
    }
    if (!_abierto) return t('Ábrelo para ver cómo es por dentro.');
    return t(
      'Lo que brilla en amarillo es lo que cosechamos. ¿Qué parte de la planta es? Arrastra su nombre o tócalo.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final reto = _reto;
    final colores = context.coloresNaturales;
    final contenido = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final r in widget.retos)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _Pastilla(
                    clave: Key('pieza-${r.id}'),
                    icono: widget.respuestas.containsKey(r.id)
                        ? Icons.check_circle_rounded
                        : null,
                    texto: context.traducir(r.nombre),
                    elegida: r.id == reto.id,
                    alTocar: widget.bloqueado
                        ? null
                        : () => widget.alSeleccionar(r.id),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_dificil) ...[_Producto(reto: reto), const SizedBox(height: 8)],
        if (_medio) ...[
          _PorDentro(
            reto: reto,
            abierto: _abierto,
            alAbrir: () => setState(() {
              _abiertos.add(reto.id);
              _avisoAbrir = false;
            }),
          ),
          const SizedBox(height: 8),
        ],
        if (_plantaALaVista)
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: _dificil ? 300 : 260),
              child: AspectRatio(
                aspectRatio: anchoHuerto / altoHuerto,
                child: _Planta(
                  planta: reto.id,
                  resaltada: _elegida,
                  buena: widget.lugarAcertado,
                  nombrar: !_dificil,
                  alTocar: _tocarEn,
                  alElegir: _elegirParte,
                  alNombrar: _nombrar,
                ),
              ),
            ),
          )
        else
          Row(
            children: [
              for (final (i, p) in plantasParaElegir(
                widget.retos,
                reto.id,
              ).indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _TarjetaPlanta(
                    planta: p,
                    fallida: p == _plantaFallida,
                    alTocar: () => _elegirPlanta(p),
                  ),
                ),
              ],
            ],
          ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: colores.superficie(
              _hayAviso ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _nota(context),
            key: const Key('nota-huerto'),
            style: TextStyle(
              fontSize: 12.5,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: colores.contenido(const Color(0xFF334155)),
            ),
          ),
        ),
        if (!_dificil) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final o in widget.opciones)
                _Etiqueta(
                  opcion: o,
                  elegida: widget.sitioElegido == o.id,
                  acertada: widget.sitioElegido == o.id && widget.lugarAcertado,
                  cerrada: !_abierto,
                  bloqueada: widget.bloqueado,
                  alTocar: () => _nombrar(o.id),
                ),
            ],
          ),
        ],
        if (widget.nivel == 'facil' && widget.respuestas.isNotEmpty) ...[
          const SizedBox(height: 8),
          _Cesta(
            cosechado: [
              for (final r in widget.retos)
                if (widget.respuestas.containsKey(r.id))
                  context.traducir(r.nombre),
            ],
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, c) => c.hasBoundedHeight
          ? SingleChildScrollView(child: contenido)
          : contenido,
    );
  }
}

/// La planta. En el Fácil y el Medio recibe el nombre que se arrastra; en el
/// Difícil se toca la parte.
class _Planta extends StatelessWidget {
  const _Planta({
    required this.planta,
    required this.resaltada,
    required this.buena,
    required this.nombrar,
    required this.alTocar,
    required this.alElegir,
    required this.alNombrar,
  });

  final String planta;
  final ParteHuerto? resaltada;
  final bool buena;
  final bool nombrar;
  final void Function(Offset local, Size tamano) alTocar;
  final ValueChanged<ParteHuerto> alElegir;
  final ValueChanged<String> alNombrar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final tamano = Size(c.maxWidth, c.maxHeight);
        final escala = tamano.width / anchoHuerto;
        final dibujo = ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: CustomPaint(
            key: Key('planta-huerto-$planta'),
            size: tamano,
            painter: PintorPlantaHuerto(
              planta: planta,
              resaltada: resaltada,
              buena: buena,
              cosecha: nombrar,
            ),
          ),
        );
        if (nombrar) {
          return DragTarget<String>(
            onAcceptWithDetails: (d) => alNombrar(d.data),
            builder: (context, candidatos, _) => DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: candidatos.isEmpty
                    ? null
                    : Border.all(color: const Color(0xFF16A34A), width: 3),
              ),
              child: dibujo,
            ),
          );
        }
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => alTocar(d.localPosition, tamano),
                child: dibujo,
              ),
            ),
            // Un punto dentro de cada parte, para quien recorre la pantalla
            // con el lector o con las pruebas.
            for (final MapEntry(key: parte, value: punto) in anclasPlantaHuerto(
              planta,
            ).entries)
              Positioned(
                left: punto.dx * escala - 9,
                top: punto.dy * escala - 9,
                width: 18,
                height: 18,
                child: Semantics(
                  button: true,
                  label: context.traducir(_nombreParte(parte)),
                  child: GestureDetector(
                    key: Key('sitio-${idParteHuerto(parte)}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => alElegir(parte),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

String _nombreParte(ParteHuerto p) => switch (p) {
  ParteHuerto.raiz => 'Raíz',
  ParteHuerto.tallo => 'Tallo',
  ParteHuerto.hoja => 'Hoja',
  ParteHuerto.flor => 'Flor',
  ParteHuerto.fruto => 'Fruto',
  ParteHuerto.semilla => 'Semilla',
};

/// El nombre de una parte, que se arrastra hasta la planta o se toca.
class _Etiqueta extends StatelessWidget {
  const _Etiqueta({
    required this.opcion,
    required this.elegida,
    required this.acertada,
    required this.cerrada,
    required this.bloqueada,
    required this.alTocar,
  });

  final Opcion opcion;
  final bool elegida;
  final bool acertada;
  final bool cerrada;
  final bool bloqueada;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    Widget tarjeta({bool flotando = false}) => SizedBox(
      width: 98,
      height: 58,
      child: TarjetaJuego(
        claveAccion: flotando ? null : Key('sitio-${opcion.id}'),
        onTap: bloqueada ? null : alTocar,
        radio: 14,
        destacada: elegida || flotando,
        fondo: acertada
            ? const Color(0xFFDCFCE7)
            : elegida
            ? const Color(0xFFFFEDD5)
            : cerrada
            ? const Color(0xFFF1F5F9)
            : Colors.white,
        borde: acertada
            ? const Color(0xFF16A34A)
            : elegida
            ? const Color(0xFFEA580C)
            : const Color(0xFF94A3B8),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (cerrada) ...[
                Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: colores.contenido(const Color(0xFF64748B)),
                ),
                const SizedBox(width: 3),
              ],
              Flexible(
                child: Text(
                  context.traducir(opcion.nombre),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: colores.contenido(
                      cerrada
                          ? const Color(0xFF64748B)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (bloqueada || cerrada) return tarjeta();
    return Draggable<String>(
      data: opcion.id,
      feedback: Material(
        type: MaterialType.transparency,
        child: tarjeta(flotando: true),
      ),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta()),
      child: tarjeta(),
    );
  }
}

/// El alimento del Medio: cerrado, con su nombre, o abierto por la mitad.
class _PorDentro extends StatelessWidget {
  const _PorDentro({
    required this.reto,
    required this.abierto,
    required this.alAbrir,
  });

  final Reto reto;
  final bool abierto;
  final VoidCallback alAbrir;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFFF7ED)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colores.borde(const Color(0xFFFB923C)),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            height: 70,
            child: abierto && alimentosPorDentro.contains(reto.id)
                ? CustomPaint(painter: PintorPorDentroHuerto(reto.id))
                : Icon(
                    Icons.storefront_rounded,
                    size: 40,
                    color: colores.contenido(const Color(0xFFC2410C)),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.traducir(reto.nombre),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: colores.contenido(const Color(0xFF7C2D12)),
                  ),
                ),
                const SizedBox(height: 4),
                if (abierto)
                  Text(
                    context.traducir(_porDentro[reto.id] ?? ''),
                    key: const Key('por-dentro'),
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: colores.contenido(const Color(0xFF431407)),
                    ),
                  )
                else
                  FilledButton.icon(
                    key: const Key('abrir-alimento'),
                    onPressed: alAbrir,
                    icon: const Icon(Icons.content_cut_rounded, size: 18),
                    label: Text(context.traducir('Ábrelo')),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// El producto del Difícil: de qué planta y de qué parte sale.
class _Producto extends StatelessWidget {
  const _Producto({required this.reto});

  final Reto reto;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colores.superficie(const Color(0xFFFEF9C3)),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colores.borde(const Color(0xFFEAB308)),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _iconosProducto[reto.id] ?? Icons.inventory_2_rounded,
            size: 30,
            color: colores.contenido(const Color(0xFF854D0E)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.traducir(reto.nombre),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: colores.contenido(const Color(0xFF713F12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Una de las plantas candidatas del Difícil.
class _TarjetaPlanta extends StatelessWidget {
  const _TarjetaPlanta({
    required this.planta,
    required this.fallida,
    required this.alTocar,
  });

  final String planta;
  final bool fallida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Material(
      color: colores.superficie(Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colores.borde(
            fallida ? const Color(0xFFD97706) : const Color(0xFFCBD5E1),
          ),
          width: fallida ? 2.5 : 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('planta-$planta'),
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: anchoHuerto / altoHuerto,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CustomPaint(
                    painter: PintorPlantaHuerto(planta: planta),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.traducir(_nombresPlanta[planta] ?? planta),
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colores.contenido(const Color(0xFF1E293B)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La cesta del Fácil, con lo que ya se ha cosechado.
class _Cesta extends StatelessWidget {
  const _Cesta({required this.cosechado});

  final List<String> cosechado;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Row(
      children: [
        Icon(
          Icons.shopping_basket_rounded,
          color: colores.contenido(const Color(0xFF92400E)),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            cosechado.join(' · '),
            key: const Key('cesta-huerto'),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: colores.contenido(const Color(0xFF78350F)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Un botón redondeado pequeño con el nombre de una planta o un producto.
class _Pastilla extends StatelessWidget {
  const _Pastilla({
    required this.clave,
    required this.texto,
    required this.elegida,
    required this.alTocar,
    this.icono,
  });

  final Key clave;
  final String texto;
  final bool elegida;
  final VoidCallback? alTocar;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final color = elegida ? Colors.white : const Color(0xFF1E293B);
    return Material(
      color: colores.superficie(
        elegida ? const Color(0xFF16A34A) : const Color(0xFFF1F5F9),
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: colores.borde(
            elegida ? const Color(0xFF15803D) : const Color(0xFFCBD5E1),
          ),
          width: 1.5,
        ),
      ),
      child: InkWell(
        key: clave,
        customBorder: const StadiumBorder(),
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) ...[
                Icon(icono, size: 15, color: colores.contenido(color)),
                const SizedBox(width: 3),
              ],
              Text(
                texto,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colores.contenido(color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
