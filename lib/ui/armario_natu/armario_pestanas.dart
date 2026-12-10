import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/ficha.dart';
import 'package:naturalmente/modelo/info_trajes_natu.dart';
import 'package:naturalmente/modelo/objeto_natu.dart';
import 'package:naturalmente/reglas/sobre_natu.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';
import 'package:naturalmente/ui/armario_natu/sobre_enciclopedia.dart';
import 'package:naturalmente/ui/armario_natu/sobre_natu_escena.dart';
import 'package:naturalmente/ui/carta_cromo.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';

/// Acabado de cromo que corresponde a cada rareza, para que los objetos de
/// Natu se vean igual que los cromos de los mundos.
AcabadoCromo acabadoDeRarezaNatu(RarezaNatu rareza) => switch (rareza) {
  RarezaNatu.comun => AcabadoCromo.comun,
  RarezaNatu.especial => AcabadoCromo.especial,
  RarezaNatu.epico => AcabadoCromo.epica,
  RarezaNatu.legendario => AcabadoCromo.legendaria,
};

/// Color de cada rareza: el mismo que el de los cromos.
Color colorRarezaNatu(RarezaNatu rareza) => acabadoDeRarezaNatu(rareza).acento;

/// Rarezas que de verdad pueden tocar ahora, con su porcentaje real. Una
/// rareza sin objetos disponibles no sale y su probabilidad se reparte entre
/// las demás, igual que hace el sorteo.
List<(RarezaNatu, double)> porcentajesDeRareza({
  ConfigSobre config = configSobreNatu,
  Iterable<ObjetoNatu> catalogo = objetosNatu,
}) {
  final hay = {
    for (final objeto in catalogo)
      if (objeto.enSobre) objeto.rareza,
  };
  final pesos = {
    for (final rareza in RarezaNatu.values)
      if (hay.contains(rareza) && (config.pesoRareza[rareza] ?? 0) > 0)
        rareza: config.pesoRareza[rareza]!,
  };
  final total = pesos.values.fold<int>(0, (suma, peso) => suma + peso);
  if (total == 0) return const [];
  return [
    for (final entrada in pesos.entries)
      (entrada.key, 100 * entrada.value / total),
  ];
}

String _porcentaje(double valor) {
  final redondeado = (valor * 10).round() / 10;
  return redondeado == redondeado.roundToDouble()
      ? '${redondeado.round()} %'
      : '$redondeado %';
}

/// Los accesorios que se pueden comprar directamente, sin sobre.
List<ObjetoNatu> objetosDeTienda() => [
  for (final objeto in objetosNatu)
    if (objeto.tipo == TipoObjetoNatu.accesorio &&
        !objeto.porLogro &&
        (objeto.rareza == RarezaNatu.comun ||
            objeto.rareza == RarezaNatu.especial) &&
        (infoDeAccesorio(objeto.id)?.coste ?? 0) > 0)
      objeto,
];

/// Pestañas "Desbloquear" y "Colección", con el mismo aspecto que las de
/// Jugar y Explorar de cada mundo.
class PestanasArmario extends StatelessWidget {
  const PestanasArmario({
    required this.indice,
    required this.duracion,
    required this.seleccionar,
    super.key,
  });

  final int indice;
  final Duration duracion;
  final ValueChanged<int> seleccionar;

  static const _pestanas = <(String, String, String, IconData)>[
    (
      'desbloquear',
      'Desbloquear',
      'assets/inicio/armario.webp',
      Icons.lock_open,
    ),
    ('coleccion', 'Colección', 'assets/inicio/cromos.webp', Icons.collections),
  ];

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.tarjeta,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colores.contorno, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: LayoutBuilder(
          builder: (context, medidas) => Stack(
            children: [
              Positioned.fill(
                child: AnimatedAlign(
                  alignment: indice == 1
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  duration: duracion,
                  curve: Curves.easeOutCubic,
                  child: SizedBox(
                    width: medidas.maxWidth / 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colores.fondoAcierto,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: colores.acierto, width: 2),
                        boxShadow: [
                          BoxShadow(
                            offset: const Offset(0, 2),
                            color: colores.sombra(colores.acierto),
                          ),
                        ],
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (i, (id, titulo, imagen, icono))
                      in _pestanas.indexed)
                    Expanded(
                      child: Semantics(
                        selected: indice == i,
                        button: true,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            key: Key('armario-pestana-$id'),
                            borderRadius: BorderRadius.circular(17),
                            onTap: () => seleccionar(i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 4,
                              ),
                              child: Center(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  alignment: WrapAlignment.center,
                                  spacing: 6,
                                  runSpacing: 2,
                                  children: [
                                    Image.asset(
                                      imagen,
                                      width: 42,
                                      height: 38,
                                      fit: BoxFit.contain,
                                      excludeFromSemantics: true,
                                      errorBuilder: (_, _, _) => SizedBox(
                                        width: 42,
                                        height: 38,
                                        child: Icon(
                                          icono,
                                          color: colores.tinta,
                                        ),
                                      ),
                                      frameBuilder: aparicionSuave,
                                    ),
                                    Texto(
                                      titulo,
                                      style: TextStyle(
                                        fontFamily: 'NunitoInicio',
                                        color: colores.tinta,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        height: 1.12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta con la rareza de un objeto.
class InsigniaRareza extends StatelessWidget {
  const InsigniaRareza(this.rareza, {super.key});

  final RarezaNatu rareza;

  @override
  Widget build(BuildContext context) {
    final color = colorRarezaNatu(rareza);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.tr(rareza.etiqueta),
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Dibujo de un objeto de Natu: un accesorio suelto o Natu con el disfraz.
class DibujoObjetoNatu extends StatelessWidget {
  const DibujoObjetoNatu(this.objeto, {this.tamano = 52, super.key});

  final ObjetoNatu objeto;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (objeto.tipo == TipoObjetoNatu.accesorio) {
      return IconoAccesorioNatu(id: objeto.id, tamano: tamano);
    }
    return DibujoMascota(tamano: tamano, traje: trajeIdDeDisfraz(objeto.id));
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(
    this.texto,
    this.color, {
    this.tamano = 12,
    this.negrita = true,
  });

  final String texto;
  final Color color;
  final double tamano;
  final bool negrita;

  @override
  Widget build(BuildContext context) => Texto(
    texto,
    style: TextStyle(
      fontSize: tamano,
      fontWeight: negrita ? FontWeight.w900 : FontWeight.w700,
      color: color,
      height: 1.2,
    ),
  );
}

// ---------------------------------------------------------------------------
// Pestaña "Desbloquear"
// ---------------------------------------------------------------------------

class VistaDesbloquearNatu extends StatefulWidget {
  const VistaDesbloquearNatu({
    required this.progreso,
    this.config = configSobreNatu,
    super.key,
  });

  final Progreso progreso;
  final ConfigSobre config;

  @override
  State<VistaDesbloquearNatu> createState() => _VistaDesbloquearNatuState();
}

class _VistaDesbloquearNatuState extends State<VistaDesbloquearNatu> {
  bool _ocupado = false;

  Progreso get progreso => widget.progreso;
  ConfigSobre get config => widget.config;

  Future<void> _abrirSobre() async {
    if (_ocupado) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AvisoSobreNatu(
        config: config,
        sobresSinLegendario: progreso.sobresSinLegendario,
      ),
    );
    if (confirmado != true || !mounted) return;
    setState(() => _ocupado = true);
    ResultadoSobre? resultado;
    try {
      resultado = await progreso.abrirSobre(config: config);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
    if (!mounted) return;
    if (resultado == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'No se ha podido abrir el sobre. No se ha cobrado nada.',
            ),
          ),
        ),
      );
      return;
    }
    await abrirEscenaSobreNatu(context, resultado);
  }

  Future<void> _comprar(ObjetoNatu objeto) async {
    final info = infoDeAccesorio(objeto.id);
    if (info == null || _ocupado) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AvisoCompraNatu(objeto: objeto, coste: info.coste),
    );
    if (confirmado != true || !mounted) return;
    setState(() => _ocupado = true);
    try {
      await progreso.desbloquearTraje(info.id, info.coste);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final semillas = progreso.semillas;
    final puede = semillas >= config.precio;
    final tienda = [
      for (final objeto in objetosDeTienda())
        if (!progreso.tieneObjetoNatu(objeto)) objeto,
    ];
    return ListView(
      key: const PageStorageKey('armario-desbloquear'),
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 4),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colores.tarjeta,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colores.contorno, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/inicio/cromos.webp',
                    width: 64,
                    height: 56,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox(
                      width: 64,
                      height: 56,
                      child: Icon(Icons.redeem_rounded, size: 40),
                    ),
                    frameBuilder: aparicionSuave,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Etiqueta('Sobre de Natu', colores.tinta, tamano: 17),
                        const SizedBox(height: 2),
                        _Etiqueta(
                          'Trae de 2 a 5 objetos al azar. Si ya tienes alguno, te devolvemos semillas.',
                          colores.tenue,
                          tamano: 12,
                          negrita: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('abrir-sobre-natu'),
                onPressed: (puede && !_ocupado) ? _abrirSobre : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.tr('Abrir sobre'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const IconoSemilla(tamano: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${config.precio}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              if (!puede) ...[
                const SizedBox(height: 6),
                Text(
                  context
                      .tr('Te faltan {0} semillas.')
                      .replaceFirst('{0}', '${config.precio - semillas}'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: colores.pista,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        const TarjetaSobreEnciclopedia(),
        const SizedBox(height: 14),
        _Etiqueta('Accesorios a la venta', colores.tinta, tamano: 15),
        const SizedBox(height: 8),
        if (tienda.isEmpty)
          _Etiqueta(
            '¡Ya tienes todos los accesorios de la tienda!',
            colores.tenue,
            negrita: false,
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 150,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
            ),
            itemCount: tienda.length,
            itemBuilder: (context, i) {
              final objeto = tienda[i];
              final info = infoDeAccesorio(objeto.id)!;
              final alcanza = semillas >= info.coste;
              return _TarjetaObjeto(
                key: Key('tienda-natu-${objeto.id}'),
                objeto: objeto,
                estado: alcanza
                    ? _EstadoObjeto.comprable
                    : _EstadoObjeto.sinSemillas,
                coste: info.coste,
                alPulsar: alcanza ? () => _comprar(objeto) : null,
              );
            },
          ),
      ],
    );
  }
}

/// Aviso antes de abrir un sobre: probabilidades reales y que no hay marcha
/// atrás. Se cierra con `true` si el jugador confirma.
class AvisoSobreNatu extends StatelessWidget {
  const AvisoSobreNatu({
    required this.config,
    this.sobresSinLegendario = 0,
    this.catalogo = objetosNatu,
    super.key,
  });

  final ConfigSobre config;

  /// Sobres seguidos abiertos sin legendario, para el contador de la garantía.
  final int sobresSinLegendario;

  /// Objetos que pueden tocar. Solo cambia en las pruebas.
  final Iterable<ObjetoNatu> catalogo;

  @override
  Widget build(BuildContext context) {
    final rarezas = porcentajesDeRareza(config: config, catalogo: catalogo);
    // La garantía solo se anuncia si de verdad pueden tocar legendarios.
    final hayLegendarios = rarezas.any((r) => r.$1 == RarezaNatu.legendario);
    final faltan = hayLegendarios
        ? config.sobresHastaGarantia(sobresSinLegendario)
        : null;
    final totalCantidad = config.cantidades.fold<int>(
      0,
      (suma, c) => suma + (config.pesoCantidad[c] ?? 0),
    );
    return AlertDialog(
      title: Text(context.tr('Antes de abrir el sobre')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context
                  .tr('Cuesta {0} semillas y trae objetos al azar.')
                  .replaceFirst('{0}', '${config.precio}'),
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('Probabilidad de cada objeto'),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            for (final (rareza, porcentaje) in rarezas)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    InsigniaRareza(rareza),
                    const Spacer(),
                    Text(_porcentaje(porcentaje)),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(
              context.tr('Objetos por sobre'),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            for (final cantidad in config.cantidades)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Text('$cantidad ${context.tr('objetos')}'),
                    const Spacer(),
                    Text(
                      _porcentaje(
                        totalCantidad == 0
                            ? 0
                            : 100 *
                                  (config.pesoCantidad[cantidad] ?? 0) /
                                  totalCantidad,
                      ),
                    ),
                  ],
                ),
              ),
            if (faltan != null) ...[
              const SizedBox(height: 12),
              Text(
                context.tr('Garantía de legendario'),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                key: const Key('contador-garantia-sobre'),
                context
                    .tr('Sobre {0} de {1}')
                    .replaceFirst(
                      '{0}',
                      '${config.garantiaLegendario - faltan + 1}',
                    )
                    .replaceFirst('{1}', '${config.garantiaLegendario}'),
              ),
              const SizedBox(height: 4),
              Text(
                faltan == 1
                    ? context.tr('Este sobre trae un legendario seguro.')
                    : context
                          .tr(
                            'Si no te toca ningún legendario antes, el sobre {0} lo trae seguro.',
                          )
                          .replaceFirst('{0}', '${config.garantiaLegendario}'),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              context.tr(
                'Si te toca algo que ya tienes, recibes semillas a cambio.',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('Un sobre abierto no se puede cambiar ni devolver.'),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('cancelar-sobre'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.tr('Cancelar')),
        ),
        FilledButton(
          key: const Key('confirmar-sobre'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.tr('Abrir sobre')),
        ),
      ],
    );
  }
}

/// Aviso antes de comprar un accesorio directamente.
class AvisoCompraNatu extends StatelessWidget {
  const AvisoCompraNatu({required this.objeto, required this.coste, super.key});

  final ObjetoNatu objeto;
  final int coste;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr(nombreDeObjetoNatu(objeto))),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: DibujoObjetoNatu(objeto, tamano: 72)),
          const SizedBox(height: 12),
          Text(
            context
                .tr('¿Comprarlo por {0} semillas?')
                .replaceFirst('{0}', '$coste'),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('Una compra no se puede cambiar ni devolver.'),
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('cancelar-compra'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.tr('Cancelar')),
        ),
        FilledButton(
          key: const Key('confirmar-compra'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.tr('Comprar')),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Pestaña "Colección"
// ---------------------------------------------------------------------------

class VistaColeccionNatu extends StatelessWidget {
  const VistaColeccionNatu({required this.progreso, this.catalogo, super.key});

  final Progreso progreso;
  final Catalogo? catalogo;

  bool _loTiene(ObjetoNatu objeto) {
    if (progreso.tieneObjetoNatu(objeto)) return true;
    if (objeto.tipo == TipoObjetoNatu.accesorio && objeto.porLogro) {
      final actividades = catalogo?.actividades;
      return actividades != null &&
          progreso.logroTrajeCumplido(objeto.id, actividades);
    }
    return false;
  }

  Future<void> _alPulsar(ObjetoNatu objeto) async {
    if (objeto.tipo == TipoObjetoNatu.disfraz) {
      await progreso.alternarTraje(trajeIdDeDisfraz(objeto.id));
      return;
    }
    if (!progreso.trajeDesbloqueado(objeto.id) && catalogo != null) {
      await progreso.sincronizarLogrosTrajes(catalogo!.actividades);
    }
    await progreso.alternarTraje(objeto.id);
  }

  Widget _cuadricula(List<ObjetoNatu> lista) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 150,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.82,
      ),
      itemCount: lista.length,
      itemBuilder: (context, i) {
        final objeto = lista[i];
        final lo = _loTiene(objeto);
        final esAccesorio = objeto.tipo == TipoObjetoNatu.accesorio;
        final equipado = progreso.trajeEstaEquipado(
          esAccesorio ? objeto.id : trajeIdDeDisfraz(objeto.id),
        );
        return _TarjetaObjeto(
          key: Key('coleccion-natu-${objeto.clave.replaceAll('/', '-')}'),
          objeto: objeto,
          estado: !lo
              ? (objeto.porLogro
                    ? _EstadoObjeto.logro
                    : (objeto.disponible
                          ? _EstadoObjeto.bloqueado
                          : _EstadoObjeto.proximamente))
              : (equipado ? _EstadoObjeto.puesto : _EstadoObjeto.tengo),
          alPulsar: lo ? () => _alPulsar(objeto) : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final tiene = [
      for (final o in objetosNatu)
        if (_loTiene(o)) o,
    ];
    // Accesorios primero y después los disfraces por grupos.
    final todos =
        [for (var i = 0; i < objetosNatu.length; i++) (objetosNatu[i], i)]
          ..sort((a, b) {
            final porGrupo = a.$1.ordenColeccion.compareTo(b.$1.ordenColeccion);
            return porGrupo != 0 ? porGrupo : a.$2.compareTo(b.$2);
          });
    return ListView(
      key: const PageStorageKey('armario-coleccion'),
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 4),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context
                    .tr('Tienes {0} de {1}')
                    .replaceFirst('{0}', '${tiene.length}')
                    .replaceFirst('{1}', '${objetosNatu.length}'),
                key: const Key('contador-coleccion-natu'),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: colores.tinta,
                ),
              ),
            ),
            OutlinedButton(
              key: const Key('natu-al-natural'),
              onPressed: progreso.trajeEstaEquipado('ninguno')
                  ? null
                  : () => progreso.equiparTraje('ninguno'),
              child: Text(context.tr('Al natural')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _cuadricula([for (final (o, _) in todos) o]),
      ],
    );
  }
}

enum _EstadoObjeto {
  comprable,
  sinSemillas,
  bloqueado,
  proximamente,
  logro,
  tengo,
  puesto,
}

class _TarjetaObjeto extends StatelessWidget {
  const _TarjetaObjeto({
    required this.objeto,
    required this.estado,
    this.coste,
    this.alPulsar,
    super.key,
  });

  final ObjetoNatu objeto;
  final _EstadoObjeto estado;
  final int? coste;
  final VoidCallback? alPulsar;

  static const _gris = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    final acabado = acabadoDeRarezaNatu(objeto.rareza);
    final color = acabado.acento;
    final bloqueado =
        estado == _EstadoObjeto.bloqueado ||
        estado == _EstadoObjeto.proximamente ||
        estado == _EstadoObjeto.logro;
    final puesto = estado == _EstadoObjeto.puesto;
    final info = objeto.tipo == TipoObjetoNatu.accesorio
        ? infoDeAccesorio(objeto.id)
        : null;
    final pie = switch (estado) {
      _EstadoObjeto.puesto => 'Puesto (toca para quitar)',
      _EstadoObjeto.tengo => 'Equipar',
      _EstadoObjeto.proximamente => 'Próximamente',
      _EstadoObjeto.logro => info?.logroRequerido ?? 'Por logro',
      _EstadoObjeto.bloqueado => 'Sin conseguir',
      _ => null,
    };
    Widget dibujo = DibujoObjetoNatu(objeto, tamano: 52);
    if (bloqueado) {
      dibujo = Opacity(
        opacity: .55,
        child: ColorFiltered(colorFilter: _gris, child: dibujo),
      );
    }
    return Semantics(
      button: alPulsar != null,
      child: Material(
        color: puesto ? colores.fondoAcierto : colores.tarjeta,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: alPulsar,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: (bloqueado || puesto || acabado == AcabadoCromo.comun)
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: acabado.marco.map(colores.superficie).toList(),
                    ),
              border: Border.all(
                color: puesto
                    ? colores.acierto
                    : (bloqueado ? colores.contorno : color),
                width: puesto ? 3 : 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InsigniaRareza(objeto.rareza),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    dibujo,
                    if (bloqueado)
                      Icon(Icons.lock_rounded, size: 20, color: colores.tenue),
                  ],
                ),
                Text(
                  context.tr(nombreDeObjetoNatu(objeto)),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: colores.tinta,
                    height: 1.1,
                  ),
                ),
                if (coste != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const IconoSemilla(tamano: 13),
                      const SizedBox(width: 4),
                      Text(
                        '$coste',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: estado == _EstadoObjeto.sinSemillas
                              ? colores.tenue
                              : const Color(0xFF92400E),
                        ),
                      ),
                    ],
                  )
                else if (pie != null)
                  Text(
                    context.tr(pie),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: puesto ? colores.acierto : colores.tenue,
                      height: 1.1,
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
