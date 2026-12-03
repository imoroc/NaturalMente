import 'package:naturalmente/modelo/germinacion.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Cómo fue la última siembra de Difícil.
class SiembraSemilla {
  const SiembraSemilla({
    required this.profundidad,
    required this.subida,
    required this.salio,
  });

  /// A qué profundidad estaba la semilla, en cm.
  final double profundidad;

  /// Cuánto llegó a subir el brote antes de quedarse sin comida (o de salir).
  final double subida;

  /// Si el brote llegó a la luz.
  final bool salio;
}

/// Estado de una partida del «Laboratorio de germinación», sin widgets.
///
/// Pelar, abrir, pasar los días, elegir el primer bote y mover la semilla no
/// se evalúa. Se evalúa dónde se remoja la judía, qué parte se toca al
/// buscar la plantita, cada pareja de botes, cada siembra y cada respuesta.
class PartidaSemilla {
  PartidaSemilla({required this.nivel});

  final NivelSemilla nivel;

  var _indice = 0;
  bool _hecho = false;
  final Map<String, int> _intentos = {};
  Resultado? resultado;

  /// Lo que se ha descubierto con un paso que no se evalúa. Natu lo dice
  /// antes de la pregunta del reto siguiente.
  String? aviso;

  // Fácil
  /// Dónde pasó la noche la judía la última vez.
  String? remojo;
  double pelado = 0;
  double abierto = 0;

  // Medio
  bool diasPasados = false;
  final List<String> elegidos = [];

  // Difícil
  double profundidad = 0;
  SiembraSemilla? siembra;

  int get indice => _indice;
  int get total => nivel.retos.length;
  RetoSemilla get reto => nivel.retos[_indice];
  bool get hecho => _hecho;
  bool get completa => _indice == total - 1 && _hecho;
  double get progreso => (_indice + (_hecho ? 1 : 0)) / total;

  /// Si la judía ya está blanda (después de remojarla bien).
  bool get hinchada =>
      _indice > _indiceDe('remojar') || (reto.tipo == 'remojar' && _hecho);

  int _indiceDe(String tipo) {
    final i = nivel.retos.indexWhere((r) => r.tipo == tipo);
    return i < 0 ? nivel.retos.length : i;
  }

  /// Lo que dice Natu ahora.
  String get frase => resultado?.frase ?? [?aviso, reto.pregunta].join(' ');

  Resultado _fallo(String frase) {
    final intento = (_intentos[reto.id] ?? 0) + 1;
    _intentos[reto.id] = intento;
    aviso = null;
    return resultado = Resultado(
      acierto: false,
      frase: intento >= 2 ? '$frase ${reto.pista}' : frase,
      estado: 'mal',
      gesto: intento >= 2 ? 'pista' : 'pensando',
    );
  }

  Resultado _acierto(String frase) {
    _hecho = true;
    aviso = null;
    if (_indice == total - 1) frase = '$frase ${nivel.despedida}';
    return resultado = Resultado(
      acierto: true,
      frase: frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  bool _es(String tipo) => !_hecho && reto.tipo == tipo;

  /// Pasa al reto siguiente sin evaluar, contando lo que se ha visto.
  void _seguirSinEvaluar() {
    aviso = reto.bien;
    _indice++;
    resultado = null;
  }

  // --- Fácil ---

  /// Deja la judía una noche en [sitio].
  Resultado? remojar(String sitio) {
    if (!_es('remojar')) return null;
    final opcion = reto.opciones.where((o) => o.id == sitio).firstOrNull;
    if (opcion == null) return null;
    remojo = sitio;
    if (sitio == reto.respuesta) return _acierto(reto.bien);
    return _fallo(opcion.frase);
  }

  /// Frota la piel. Al quitarla entera se sigue.
  void pelar(double cuanto) {
    if (!_es('pelar')) return;
    pelado = (pelado + cuanto).clamp(0.0, 1.0);
    resultado = null;
    if (pelado >= 1) _seguirSinEvaluar();
  }

  /// Separa las dos mitades. Al abrirla del todo se sigue.
  void abrir(double cuanto) {
    if (!_es('abrir')) return;
    abierto = (abierto + cuanto).clamp(0.0, 1.0);
    resultado = null;
    if (abierto >= 1) _seguirSinEvaluar();
  }

  /// Toca una parte de la semilla abierta.
  Resultado? buscar(String parte) {
    if (!_es('buscar')) return null;
    return responder(parte, tipo: 'buscar');
  }

  // --- Medio ---

  BoteSemilla bote(String id) => nivel.botes.firstWhere((b) => b.id == id);

  void pasarDias() {
    if (!_es('esperar')) return;
    diasPasados = true;
    _seguirSinEvaluar();
  }

  /// Toca un bote: el primero solo se elige; con el segundo se comprueba la
  /// pareja.
  Resultado? tocarBote(String id) {
    if (!_es('pareja')) return null;
    if (elegidos.contains(id)) {
      elegidos.remove(id);
      resultado = null;
      return null;
    }
    elegidos.add(id);
    if (elegidos.length < 2) {
      resultado = null;
      return null;
    }
    final diferencias = bote(elegidos[0]).diferencias(bote(elegidos[1]));
    if (diferencias.length == 1 && diferencias.single == reto.factor) {
      return _acierto(reto.bien);
    }
    elegidos.clear();
    return _fallo(reto.mal);
  }

  // --- Difícil ---

  /// Pone la semilla a [cm] de profundidad, de medio en medio centímetro.
  void enterrar(double cm) {
    if (!_es('sembrar')) return;
    profundidad = ((cm * 2).round() / 2).clamp(0.0, profundidadMaxima);
    siembra = null;
    resultado = null;
  }

  /// Lo que pasaría al sembrar la semilla de [reto] a [d] cm: demasiado
  /// arriba no germina; demasiado hondo, el brote sube hasta gastar la
  /// comida y se queda bajo tierra.
  static SiembraSemilla simular(RetoSemilla reto, double d) => SiembraSemilla(
    profundidad: d,
    subida: d < reto.minimo ? 0 : (d < reto.maximo ? d : reto.maximo),
    salio: d >= reto.minimo && d <= reto.maximo,
  );

  /// Pasan los días: el brote sube gastando la comida de la semilla.
  Resultado? sembrar() {
    if (!_es('sembrar')) return null;
    final d = profundidad;
    final s = siembra = simular(reto, d);
    if (s.salio) return _acierto(reto.bien);
    return _fallo(d < reto.minimo ? reto.somera : reto.mal);
  }

  // --- Preguntas ---

  Resultado? responder(String opcionId, {String tipo = 'pregunta'}) {
    if (!_es(tipo)) return null;
    final opcion = reto.opciones.where((o) => o.id == opcionId).firstOrNull;
    if (opcion == null) return null;
    if (opcionId == reto.respuesta) return _acierto(reto.bien);
    return _fallo(opcion.frase);
  }

  /// Pasa al reto siguiente después de acertar.
  void siguiente() {
    if (!_hecho || completa) return;
    _indice++;
    _hecho = false;
    resultado = null;
    aviso = null;
    elegidos.clear();
    profundidad = 0;
    siembra = null;
  }
}
