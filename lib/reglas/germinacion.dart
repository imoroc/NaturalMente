import 'package:naturalmente/modelo/germinacion.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Cómo fue una siembra de Difícil.
class SiembraSemilla {
  const SiembraSemilla({
    required this.profundidad,
    required this.subida,
    required this.motivo,
    this.mes,
  });

  /// A qué profundidad estaba la semilla, en cm.
  final double profundidad;

  /// Cuánto llegó a subir el brote antes de quedarse sin comida (o de salir).
  final double subida;

  /// `bien` (salió), `somera` (se secó arriba), `honda` (no llegó a la luz),
  /// `frio` o `caliente` (la tierra no estaba a su temperatura).
  final String motivo;

  /// En qué mes se sembró (de 1 a 12), si se eligió.
  final int? mes;

  /// Si el brote llegó a la luz.
  bool get salio => motivo == 'bien';

  /// Si la semilla ni siquiera despertó.
  bool get dormida => subida == 0;
}

/// Estado de una partida del «Laboratorio de germinación», sin widgets.
///
/// Pelar, abrir, preparar el bote, elegir el mes y mover la semilla no se
/// evalúa. Se evalúa dónde se remoja la judía, qué parte se toca al buscar la
/// plantita, que cada experimento sea justo, cada siembra y cada respuesta.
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
  String contenido = 'mojado';
  String sitio = 'ventana';

  /// Lo descubierto en cada experimento: si la judía necesita cada cosa.
  final Map<String, bool> conclusiones = {};

  // Difícil
  double profundidad = 0;
  int? mes;
  SiembraSemilla? siembra;

  /// Las pruebas de la judía de Difícil, en orden.
  final List<SiembraSemilla> cuaderno = [];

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

  /// El bote que se está preparando.
  BoteSemilla get tuBote => BoteSemilla.preparado(contenido, sitio);

  /// En qué se diferencia el bote preparado del testigo.
  Set<String> get cambios => BoteSemilla.testigo.diferencias(tuBote);

  void elegirContenido(String c) {
    if (!_es('experimento') || !contenidosBote.contains(c)) return;
    contenido = c;
    resultado = null;
  }

  void elegirSitio(String s) {
    if (!_es('experimento') || !sitiosBote.contains(s)) return;
    sitio = s;
    resultado = null;
  }

  /// Si el experimento preparado es justo: solo cambia lo que se investiga.
  bool get experimentoJusto =>
      cambios.length == 1 && cambios.single == reto.factor;

  /// Pasan los días con el bote preparado, después de predecir si [germinara].
  /// Si el experimento no es justo, no se hace.
  Resultado? probar({required bool germinara}) {
    if (!_es('experimento')) return null;
    final c = cambios;
    if (c.isEmpty) return _fallo(reto.igual);
    if (c.length > 1) return _fallo(reto.varias);
    if (c.single != reto.factor) return _fallo(reto.mal);
    final germino = tuBote.germina;
    conclusiones[reto.factor] = !germino;
    final prediccion = germinara == germino
        ? nivel.prediccionBien
        : nivel.prediccionMal;
    return _acierto('${reto.bien} $prediccion');
  }

  // --- Difícil ---

  /// Pone la semilla a [cm] de profundidad, de medio en medio centímetro.
  void enterrar(double cm) {
    if (_hecho || !reto.siembra) return;
    profundidad = ((cm * 2).round() / 2).clamp(0.0, profundidadMaxima);
    siembra = null;
    resultado = null;
  }

  /// Elige el mes de la siembra (de 1 a 12).
  void elegirMes(int m) {
    if (!_es('planificar') || m < 1 || m > 12) return;
    mes = m;
    siembra = null;
    resultado = null;
  }

  /// La temperatura de la tierra en el mes [m].
  int temperaturaEn(int m) => nivel.temperaturas[m - 1];

  /// Lo que pasaría al sembrar la semilla de [reto] a [d] cm con la tierra a
  /// [temperatura] °C (si es null, no importa): fuera de su temperatura no
  /// germina; demasiado arriba se seca; demasiado hondo, el brote sube hasta
  /// gastar la comida y se queda bajo tierra (o, si necesita luz, ni despierta).
  static SiembraSemilla simular(
    RetoSemilla reto,
    double d, {
    int? temperatura,
    int? mes,
  }) {
    String motivo;
    if (temperatura != null && temperatura < reto.temperaturaMinima) {
      motivo = 'frio';
    } else if (temperatura != null && temperatura > reto.temperaturaMaxima) {
      motivo = 'caliente';
    } else if (d < reto.minimo) {
      motivo = 'somera';
    } else if (d > reto.maximo) {
      motivo = 'honda';
    } else {
      motivo = 'bien';
    }
    return SiembraSemilla(
      profundidad: d,
      subida: switch (motivo) {
        'bien' => d,
        'honda' when !reto.luz => reto.maximo,
        _ => 0,
      },
      motivo: motivo,
      mes: mes,
    );
  }

  /// Lo que pasaría con lo elegido ahora, sin evaluarlo.
  SiembraSemilla? get prevision {
    if (!reto.siembra) return null;
    if (reto.tipo == 'planificar') {
      final m = mes;
      if (m == null) return null;
      return simular(reto, profundidad, temperatura: temperaturaEn(m), mes: m);
    }
    return simular(reto, profundidad);
  }

  /// Pasan los días: el brote sube gastando la comida de la semilla.
  Resultado? sembrar() {
    if (_hecho || !reto.siembra) return null;
    final s = prevision;
    if (s == null) return null;
    siembra = s;
    if (reto.tipo == 'sembrar') cuaderno.add(s);
    return switch (s.motivo) {
      'bien' => _acierto(reto.bien),
      'frio' => _fallo(reto.frio),
      'caliente' => _fallo(reto.caliente),
      'somera' => _fallo(reto.somera),
      _ => _fallo(reto.mal),
    };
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
    contenido = 'mojado';
    sitio = 'ventana';
    profundidad = 0;
    mes = null;
    siembra = null;
  }
}
