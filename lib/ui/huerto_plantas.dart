import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/ui/dibujos_huerto.dart';
import 'package:naturalmente/ui/tema.dart';

// «Del huerto a la mesa»: la planta entera, de la raíz a las semillas, y se
// toca la parte de verdad. Cada nivel se juega de una forma:
//
// - Fácil, «La cosecha»: se toca en la planta lo que cosechamos y va a la
//   cesta.
// - Medio, «El puesto del mercado»: el alimento, tal como se vende, se
//   arrastra hasta la parte de la planta de la que sale. Muchos sorprenden:
//   el pimiento es un fruto, la patata un tallo y la cebolla, hojas.
// - Difícil, «De la planta al producto»: primero se busca de qué planta
//   sale el producto (pan, aceite, una camiseta…), después la parte y, al
//   final, la pregunta de cómo se fabrica.
//
// Se puede tocar en cualquier punto de la parte, también en el Medio, para
// quien no pueda arrastrar.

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

  @override
  void didUpdateWidget(covariant HuertoPlantas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.respuestas.isEmpty && oldWidget.respuestas.isNotEmpty) {
      _plantasHalladas.clear();
    }
    if (widget.seleccionado != oldWidget.seleccionado) _plantaFallida = null;
  }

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

  /// Toca o suelta en [local], en las medidas del widget de [tamano].
  void _tocarEn(Offset local, Size tamano) {
    final punto = Offset(
      local.dx * anchoHuerto / tamano.width,
      local.dy * altoHuerto / tamano.height,
    );
    final parte = parteHuertoEn(_reto.id, punto);
    if (parte != null) _elegirParte(parte);
  }

  String _nota(BuildContext context) {
    String t(String s) => context.traducir(s);
    if (_dificil && !_plantaALaVista) {
      if (_plantaFallida != null) {
        return t('Con esa planta no se hace. Piensa en otra.');
      }
      return t('Primero, ¿de qué planta sale?');
    }
    final parte = widget.sitioElegido == null
        ? null
        : parteHuertoDeId(widget.sitioElegido!);
    if (parte != null && !widget.lugarAcertado) {
      return t('Prueba con otra parte de la planta.');
    }
    if (_medio) {
      return t(
        'Arrastra el alimento hasta la parte de la planta de la que sale, o tócala.',
      );
    }
    if (_dificil) return t('Ahora toca la parte de la planta que se usa.');
    return t('Toca en la planta lo que cosechamos.');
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
          Center(
            child: _Alimento(reto: reto, bloqueado: widget.bloqueado),
          ),
          const SizedBox(height: 8),
        ],
        if (_plantaALaVista)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: AspectRatio(
                aspectRatio: anchoHuerto / altoHuerto,
                child: _Planta(
                  planta: reto.id,
                  resaltada: widget.sitioElegido == null
                      ? null
                      : parteHuertoDeId(widget.sitioElegido!),
                  buena: widget.lugarAcertado,
                  medio: _medio,
                  alTocar: _tocarEn,
                  alElegir: _elegirParte,
                ),
              ),
            ),
          )
        else
          Row(
            children: [
              for (final p in plantasParaElegir(widget.retos, reto.id)) ...[
                if (p != plantasParaElegir(widget.retos, reto.id).first)
                  const SizedBox(width: 8),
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
              _plantaFallida != null ||
                      (widget.sitioElegido != null && !widget.lugarAcertado)
                  ? const Color(0xFFFEF3C7)
                  : const Color(0xFFF1F5F9),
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

/// La planta, que se toca (o recibe el alimento) en cualquiera de sus partes.
class _Planta extends StatelessWidget {
  const _Planta({
    required this.planta,
    required this.resaltada,
    required this.buena,
    required this.medio,
    required this.alTocar,
    required this.alElegir,
  });

  final String planta;
  final ParteHuerto? resaltada;
  final bool buena;
  final bool medio;
  final void Function(Offset local, Size tamano) alTocar;
  final ValueChanged<ParteHuerto> alElegir;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final tamano = Size(c.maxWidth, c.maxHeight);
        final escala = tamano.width / anchoHuerto;
        Widget dibujo = ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: CustomPaint(
            key: Key('planta-huerto-$planta'),
            size: tamano,
            painter: PintorPlantaHuerto(
              planta: planta,
              resaltada: resaltada,
              buena: buena,
            ),
          ),
        );
        dibujo = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => alTocar(d.localPosition, tamano),
          child: dibujo,
        );
        final lienzo = Stack(
          children: [
            Positioned.fill(child: dibujo),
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
        if (!medio) return lienzo;
        // El alimento se suelta en cualquier sitio de la planta, también
        // encima de los puntos de cada parte.
        return DragTarget<String>(
          onAcceptWithDetails: (d) {
            final caja = context.findRenderObject() as RenderBox?;
            if (caja == null) return;
            // Cuenta la punta del dedo: el centro de lo arrastrado.
            final local = caja.globalToLocal(d.offset + const Offset(80, 22));
            alTocar(local, tamano);
          },
          builder: (context, candidatos, _) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: candidatos.isEmpty
                  ? null
                  : Border.all(color: const Color(0xFF16A34A), width: 3),
            ),
            child: lienzo,
          ),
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

/// El alimento del mercado, que se arrastra a la planta.
class _Alimento extends StatelessWidget {
  const _Alimento({required this.reto, required this.bloqueado});

  final Reto reto;
  final bool bloqueado;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    Widget tarjeta({bool flotando = false}) => Material(
      color: colores.superficie(const Color(0xFFFFF7ED)),
      elevation: flotando ? 6 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colores.borde(const Color(0xFFFB923C)),
          width: 2,
        ),
      ),
      child: SizedBox(
        width: 160,
        height: 44,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.storefront_rounded,
              size: 20,
              color: colores.contenido(const Color(0xFFC2410C)),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                context.traducir(reto.nombre),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: colores.contenido(const Color(0xFF7C2D12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (bloqueado) return tarjeta();
    return Draggable<String>(
      key: const ValueKey('alimento'),
      data: reto.id,
      feedback: SizedBox(
        width: 160,
        height: 44,
        child: tarjeta(flotando: true),
      ),
      // Se agarra por el centro, para que caiga donde apunta el dedo.
      dragAnchorStrategy: (d, c, p) => const Offset(80, 22),
      childWhenDragging: Opacity(opacity: .35, child: tarjeta()),
      child: tarjeta(),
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
