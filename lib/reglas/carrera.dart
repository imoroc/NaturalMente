import 'package:naturalmente/modelo/carrera.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Lo que tarda un corredor en cruzar un tramo donde se mueve bien.
const tiempoEnSuTramo = 1.0;

/// Lo que tarda en cruzar un tramo que no es el suyo: se atasca.
const tiempoAtascado = 4.0;

/// Lo que tarda el equipo rival en cada tramo. Gana a un relevo con un solo
/// atasco (en pistas de menos de seis tramos) y pierde contra uno perfecto.
const tiempoRival = 1.5;

/// Cómo le fue a un corredor en su tramo durante la carrera. [inicio] y
/// [fin] son el momento en que recibe y pasa el testigo.
class ParcialCarrera {
  const ParcialCarrera({
    required this.tramo,
    required this.corredor,
    required this.bien,
    required this.inicio,
    required this.fin,
  });

  final TramoCarrera tramo;
  final CorredorCarrera corredor;
  final bool bien;
  final double inicio;
  final double fin;
}

/// Estado de una partida de «Carrera de relevos», sin widgets.
///
/// Colocar corredores en los tramos no se evalúa. Al pulsar «¡Ya!» el equipo
/// corre el relevo contra el equipo rival: cada corredor recibe el testigo al
/// empezar su tramo y lo pasa al acabarlo. En su tramo va rápido; fuera de
/// él se atasca y el rival adelanta. Si todos están en su tramo, se gana la
/// carrera y la ronda es un acierto. Si no, Natu explica el primer atasco y
/// los que se atascaron vuelven al banquillo; los demás se quedan.
class PartidaCarrera {
  PartidaCarrera({required this.nivel, List<RondaCarrera>? rondas})
    : rondas = rondas ?? nivel.rondas;

  final NivelCarrera nivel;

  /// Las carreras en el orden de esta partida (por defecto, el del catálogo).
  final List<RondaCarrera> rondas;

  var _ronda = 0;
  bool _avancePendiente = false;
  final Map<String, String> _colocados = {};
  final Map<String, int> _intentos = {};

  Resultado? resultado;

  /// Corredor tocado para colocarlo con un segundo toque en un tramo.
  String? seleccionado;

  /// Corredores que se atascaron en la última carrera.
  final Set<String> fallados = {};

  /// Cómo fue la última carrera, tramo a tramo.
  List<ParcialCarrera> parciales = const [];

  /// Si la última carrera la ganó el equipo.
  bool ganada = false;

  /// Cuántas veces se ha pulsado «¡Ya!» en esta partida, para animar.
  int salidas = 0;

  RondaCarrera? get rondaActual =>
      _ronda < rondas.length ? rondas[_ronda] : null;

  int get rondasHechas => _ronda + (_avancePendiente ? 1 : 0);

  /// En Difícil, los nombres se descubren cuando el relevo llega a la meta.
  bool get descubierto => _avancePendiente;

  bool get completa => rondasHechas == rondas.length;

  double get progreso => rondasHechas / rondas.length;

  String? tramoDe(String corredorId) => _colocados[corredorId];

  CorredorCarrera? enTramo(String tramoId) {
    final ronda = rondaActual;
    if (ronda == null) return null;
    for (final corredor in ronda.corredores) {
      if (_colocados[corredor.id] == tramoId) return corredor;
    }
    return null;
  }

  List<CorredorCarrera> get enSalida => [
    for (final corredor in rondaActual?.corredores ?? const <CorredorCarrera>[])
      if (!_colocados.containsKey(corredor.id)) corredor,
  ];

  /// Todos los corredores están en un tramo.
  bool get listo {
    final ronda = rondaActual;
    return ronda != null &&
        !_avancePendiente &&
        ronda.corredores.every((c) => _colocados.containsKey(c.id));
  }

  bool get _bloqueada => _avancePendiente || rondaActual == null;

  CorredorCarrera _corredor(String id) => rondaActual!.corredores.firstWhere(
    (c) => c.id == id,
    orElse: () => throw ArgumentError('El corredor $id no está en la ronda.'),
  );

  void seleccionar(String corredorId) {
    if (_bloqueada) return;
    _corredor(corredorId);
    seleccionado = seleccionado == corredorId ? null : corredorId;
  }

  /// Pone al corredor en un tramo. Si el tramo estaba ocupado, el que estaba
  /// pasa al sitio que deja libre el nuevo (o vuelve a la salida).
  void colocar(String corredorId, String tramoId) {
    if (_bloqueada) return;
    _corredor(corredorId);
    if (!nivel.tramos.any((t) => t.id == tramoId)) {
      throw ArgumentError('El tramo $tramoId no existe.');
    }
    final anterior = _colocados[corredorId];
    final ocupante = enTramo(tramoId);
    if (ocupante != null && ocupante.id != corredorId) {
      if (anterior == null) {
        _colocados.remove(ocupante.id);
      } else {
        _colocados[ocupante.id] = anterior;
      }
    }
    _colocados[corredorId] = tramoId;
    seleccionado = null;
    fallados.remove(corredorId);
  }

  /// Toca un tramo: coloca al seleccionado o devuelve a la salida al que
  /// estaba allí.
  void tocarTramo(String tramoId) {
    if (_bloqueada) return;
    final elegido = seleccionado;
    if (elegido != null) {
      colocar(elegido, tramoId);
      return;
    }
    final ocupante = enTramo(tramoId);
    if (ocupante != null) quitar(ocupante.id);
  }

  void quitar(String corredorId) {
    if (_bloqueada) return;
    _colocados.remove(corredorId);
    if (seleccionado == corredorId) seleccionado = null;
  }

  /// Lo que tardó el equipo en la última carrera.
  double get tiempoEquipo => parciales.isEmpty ? 0 : parciales.last.fin;

  /// Lo que tarda el equipo rival en toda la pista.
  double get tiempoRivalTotal => tiempoRival * nivel.tramos.length;

  /// «¡Ya!»: el equipo corre el relevo contra el rival.
  void salir() {
    final ronda = rondaActual;
    if (ronda == null || !listo) return;
    salidas++;
    seleccionado = null;
    var reloj = 0.0;
    parciales = [
      for (final tramo in nivel.tramos)
        () {
          final corredor = enTramo(tramo.id)!;
          final bien = corredor.tramo == tramo.id;
          final inicio = reloj;
          reloj += bien ? tiempoEnSuTramo : tiempoAtascado;
          return ParcialCarrera(
            tramo: tramo,
            corredor: corredor,
            bien: bien,
            inicio: inicio,
            fin: reloj,
          );
        }(),
    ];
    ganada = tiempoEquipo < tiempoRivalTotal;
    fallados
      ..clear()
      ..addAll([
        for (final p in parciales)
          if (!p.bien) p.corredor.id,
      ]);
    if (!ganada) {
      final primero = parciales.firstWhere((p) => !p.bien);
      final intento = (_intentos[ronda.id] ?? 0) + 1;
      _intentos[ronda.id] = intento;
      fallados.forEach(_colocados.remove);
      final explicacion = '${primero.tramo.reto} ${primero.corredor.como}';
      resultado = Resultado(
        acierto: false,
        frase: intento >= 2
            ? '$explicacion ${primero.corredor.pista}'
            : explicacion,
        estado: 'atasco',
        gesto: intento >= 2 ? 'pista' : 'pensando',
      );
      return;
    }
    _avancePendiente = true;
    resultado = Resultado(
      acierto: true,
      frase: completa ? '${ronda.bien} ${nivel.despedida}' : ronda.bien,
      estado: 'meta',
      gesto: 'feliz',
    );
  }

  /// Pasa a la ronda siguiente después de celebrar la anterior.
  void siguiente() {
    if (!_avancePendiente || completa) return;
    _ronda++;
    _avancePendiente = false;
    _colocados.clear();
    seleccionado = null;
    fallados.clear();
    parciales = const [];
    ganada = false;
    resultado = null;
  }
}
