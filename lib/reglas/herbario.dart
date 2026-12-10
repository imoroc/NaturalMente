import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Ordena una lista de ids (para barajar retos y piezas). Por defecto, no
/// las mueve.
typedef BarajarHerbario = List<String> Function(String clave, List<String> ids);

List<String> _sinBarajar(String _, List<String> ids) => ids;

// Frases comunes de Natu. Son fijas para que se puedan traducir.
const pistaTruco =
    'Busca la parte que es distinta de la de una planta corriente.';

/// Estado de una partida; no depende de widgets ni del almacenamiento.
///
/// Tras cada acierto la interfaz enseña lo que ha pasado y después llama a
/// [avanzar], que pasa al truco, al siguiente reto o a la pregunta final.
class PartidaHerbario {
  PartidaHerbario({required this.nivel, this.barajar = _sinBarajar})
    : _orden = barajar('herbario-retos-${nivel.id}', [
        for (final r in nivel.retos) r.id,
      ]) {
    _prepararReto();
  }

  final NivelHerbario nivel;
  final BarajarHerbario barajar;
  final List<String> _orden;

  int _indice = 0;
  int _hechos = 0;
  int _fallos = 0;
  bool _pendiente = false;
  bool _completa = false;
  Resultado? resultado;

  /// Pieza que hay puesta en cada sitio de la planta.
  final Map<String, String> _puestas = {};

  /// Sitios cuya pieza ya ha pasado la prueba (Medio) y no se cambian.
  final Set<String> _fijos = {};

  /// Cómo se ha estropeado cada sitio en la última prueba.
  final Map<String, String> _cambios = {};

  /// Orden de las piezas entre las que se elige en cada sitio.
  final Map<String, List<String>> _bandejas = {};

  // Difícil.
  bool _enTruco = false;
  final Set<String> _descartados = {};
  String? ultimaParte;

  // Pregunta final.
  String? elegida;

  // ── Consultas ──────────────────────────────────────────────────────────

  RetoHerbario? get reto => _indice < _orden.length
      ? nivel.retos.firstWhere((r) => r.id == _orden[_indice])
      : null;
  int get indiceReto => _indice;
  bool get enPregunta => reto == null && !_completa;
  bool get completa => _completa;
  double get progreso => _hechos / nivel.pasos;

  /// Hay un acierto a la vista y aún no se ha pasado al siguiente paso.
  bool get pendiente => _pendiente;

  Map<String, String> get puestas => Map.unmodifiable(_puestas);
  Set<String> get fijos => Set.unmodifiable(_fijos);
  Map<String, String> get cambios => Map.unmodifiable(_cambios);

  /// La planta ha superado la prueba y se ve sana (y, en Medio, con flor).
  bool get superada => _pendiente && reto is! RetoMisterio;

  /// Las piezas que se pueden poner en [lugar], en el orden de la bandeja.
  List<String> bandeja(String lugar) => _bandejas[lugar] ?? const [];

  /// Los sitios que se eligen en este reto.
  List<String> get lugaresElegibles => switch (reto) {
    RetoPrueba(:final lugar) => [lugar],
    RetoDiseno(:final elecciones) => [for (final e in elecciones) e.lugar],
    _ => const [],
  };

  /// La planta tiene una pieza en cada sitio que se elige.
  bool get lista =>
      lugaresElegibles.isNotEmpty &&
      lugaresElegibles.every(_puestas.containsKey);

  /// Hay algo nuevo que probar: la planta está entera y alguna pieza aún no
  /// se ha probado (repetir la misma prueba no enseña nada nuevo).
  bool get puedeProbar =>
      lista &&
      !_pendiente &&
      lugaresElegibles.any(
        (l) => !_fijos.contains(l) && !_cambios.containsKey(l),
      );

  // Difícil.
  bool get enTruco => _enTruco;
  Set<String> get descartados => Set.unmodifiable(_descartados);

  // ── Acciones ───────────────────────────────────────────────────────────

  /// Pone una pieza en la planta. No se evalúa hasta [probar].
  bool poner(String pieza) {
    if (_pendiente) return false;
    final lugar = _bandejas.entries
        .where((e) => e.value.contains(pieza))
        .firstOrNull
        ?.key;
    if (lugar == null || _fijos.contains(lugar)) return false;
    if (_puestas[lugar] == pieza) return false;
    _puestas[lugar] = pieza;
    // La pieza nueva aún no se ha probado: ya no se ve estropeada.
    _cambios.remove(lugar);
    return true;
  }

  /// Pone a prueba la planta montada (Fácil y Medio).
  void probar() {
    final r = reto;
    if (_pendiente || r == null || r is RetoMisterio) return;
    if (!puedeProbar) return;
    switch (r) {
      case RetoPrueba(:final eleccion):
        final opcion = eleccion.opcion(_puestas[eleccion.lugar]!);
        if (opcion.cambio.isEmpty) {
          _acertar(opcion.frase);
        } else {
          _cambios[eleccion.lugar] = opcion.cambio;
          _fallar(opcion.frase, r.pista);
        }
      case RetoDiseno(:final elecciones):
        String? primerFallo;
        for (final e in elecciones) {
          if (_fijos.contains(e.lugar)) continue;
          final opcion = e.opcion(_puestas[e.lugar]!);
          if (opcion.cambio.isEmpty) {
            _fijos.add(e.lugar);
            _hechos++;
          } else {
            _cambios[e.lugar] = opcion.cambio;
            primerFallo ??= opcion.frase;
          }
        }
        if (primerFallo == null) {
          // El último sitio ya se ha contado al fijarlo.
          _hechos--;
          _acertar(r.descubre);
        } else {
          _fallar(primerFallo, r.pista);
        }
      case RetoMisterio():
        break;
    }
  }

  /// Difícil: dice dónde vive la planta.
  void elegirHabitat(String habitat) {
    final r = reto;
    if (_pendiente || _enTruco || r is! RetoMisterio) return;
    if (!r.candidatos.contains(habitat) || _descartados.contains(habitat)) {
      return;
    }
    final frase = r.frases[habitat]!;
    if (habitat == r.habitat) {
      _acertar(frase);
    } else {
      _descartados.add(habitat);
      _fallar(frase, r.pista);
    }
  }

  /// Difícil: dice qué parte es el truco de la planta.
  void elegirParte(String lugar) {
    final r = reto;
    if (_pendiente || !_enTruco || r is! RetoMisterio) return;
    final frase = r.truco.frases[lugar];
    if (frase == null) return;
    ultimaParte = lugar;
    if (lugar == r.truco.respuesta) {
      _acertar(frase);
    } else {
      _fallar(frase, pistaTruco);
    }
  }

  void responder(String opcion) {
    if (!enPregunta || _pendiente) return;
    elegida = opcion;
    resultado = resolverPreguntaExtra(
      pregunta: nivel.pregunta,
      eleccion: opcion,
    );
    if (resultado!.acierto) {
      _hechos++;
      _completa = true;
    }
  }

  /// Pasa al siguiente paso después de enseñar un acierto.
  void avanzar() {
    if (!_pendiente) return;
    _pendiente = false;
    // Natu vuelve a explicar qué hay que hacer: lo que dijo del paso anterior
    // ya se ha visto y podría dar pistas del siguiente.
    resultado = null;
    if (reto is RetoMisterio && !_enTruco) {
      _enTruco = true;
      _fallos = 0;
      return;
    }
    _indice++;
    _prepararReto();
  }

  // ── Internas ───────────────────────────────────────────────────────────

  void _acertar(String frase) {
    _hechos++;
    _fallos = 0;
    _pendiente = true;
    resultado = Resultado(
      acierto: true,
      frase: frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  void _fallar(String frase, String pista) {
    _fallos++;
    resultado = Resultado(
      acierto: false,
      frase: _fallos >= 2 ? '$frase $pista' : frase,
      estado: 'mal',
      gesto: _fallos >= 2 ? 'pista' : 'pensando',
    );
  }

  void _prepararReto() {
    _fallos = 0;
    _puestas.clear();
    _fijos.clear();
    _cambios.clear();
    _bandejas.clear();
    _descartados.clear();
    _enTruco = false;
    ultimaParte = null;
    switch (reto) {
      case RetoPrueba(:final eleccion, :final fijas, :final id):
        for (final f in fijas) {
          _puestas[_lugarDe(f)] = f;
        }
        _bandejas[eleccion.lugar] = barajar('herbario-piezas-$id', [
          for (final o in eleccion.opciones) o.id,
        ]);
      case RetoDiseno(:final elecciones, :final id):
        for (final e in elecciones) {
          _bandejas[e.lugar] = barajar('herbario-piezas-$id-${e.lugar}', [
            for (final o in e.opciones) o.id,
          ]);
        }
      default:
        break;
    }
  }

  /// Las piezas se llaman `raiz-…`, `tallo-…` u `hojas-…`.
  static String _lugarDe(String pieza) => pieza.split('-').first;
}
