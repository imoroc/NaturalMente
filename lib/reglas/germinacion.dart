import 'package:naturalmente/modelo/germinacion.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Estado de una partida del «Laboratorio de germinación», sin widgets.
///
/// Pelar, abrir y mover las marcas de altura no se evalúa. Se evalúa dónde se
/// remoja la judía, qué parte se toca al buscar la plantita, la herramienta
/// con que se arregla cada maceta, cada predicción del germinador y cada
/// respuesta.
class PartidaSemilla {
  /// [retos] es el orden de esta partida; sin él, el del catálogo.
  PartidaSemilla({required this.nivel, List<RetoSemilla>? retos})
    : retos = retos ?? nivel.retos;

  final NivelSemilla nivel;
  final List<RetoSemilla> retos;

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

  // Difícil
  /// Hasta dónde se predice que crecerá cada plantita del experimento de los
  /// cotiledones, de 0 a [alturaMaxima].
  final Map<String, int> alturas = {for (final p in plantulasCotiledones) p: 0};

  /// Las marcas de altura que se pueden poner en el germinador.
  static const alturaMaxima = 5;

  /// Lo que crece de verdad cada plantita en diez días: cuanta más comida
  /// (cotiledones) conserva, más.
  static const alturasReales = {'dos': 5, 'uno': 3, 'cero': 1};

  int get indice => _indice;
  int get total => retos.length;
  RetoSemilla get reto => retos[_indice];
  bool get hecho => _hecho;
  bool get completa => _indice == total - 1 && _hecho;
  double get progreso => (_indice + (_hecho ? 1 : 0)) / total;

  /// Si la judía ya está blanda (después de remojarla bien).
  bool get hinchada =>
      _indice > _indiceDe('remojar') || (reto.tipo == 'remojar' && _hecho);

  int _indiceDe(String tipo) {
    final i = retos.indexWhere((r) => r.tipo == tipo);
    return i < 0 ? retos.length : i;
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

  /// Usa [herramienta] en la maceta y pasan los días.
  Resultado? usar(String herramienta) {
    if (!_es('detective')) return null;
    final h = nivel.herramientas.where((h) => h.id == herramienta).firstOrNull;
    if (h == null) return null;
    if (herramienta == reto.respuesta) return _acierto(reto.bien);
    return _fallo(h.frase);
  }

  // --- Difícil ---

  /// Hacia dónde apunta la raíz, en la pantalla, después de girar el
  /// germinador [giro] grados en el sentido de las agujas del reloj. Al
  /// empezar apunta hacia abajo.
  static String direccionGirada(int giro) => switch (giro % 360) {
    90 => 'izquierda',
    180 => 'arriba',
    270 => 'derecha',
    _ => 'abajo',
  };

  /// Hacia dónde crece la raíz, esté como esté el germinador: nota la
  /// gravedad.
  static const raizCreceHacia = 'abajo';

  /// Predice hacia dónde crecerá la raíz después de girar el germinador.
  Resultado? predecirRaiz(String direccion) {
    if (!_es('girar') || !direccionesRaiz.contains(direccion)) return null;
    if (direccion == raizCreceHacia) return _acierto(reto.bien);
    return _fallo(
      direccion == direccionGirada(reto.giro) ? reto.recta : reto.mal,
    );
  }

  /// Pone la marca de lo que se cree que crecerá [plantula].
  void predecirAltura(String plantula, int altura) {
    if (!_es('cotiledones') || !alturas.containsKey(plantula)) return;
    alturas[plantula] = altura.clamp(0, alturaMaxima);
    resultado = null;
  }

  /// Si las marcas están en el orden en que crecerán de verdad.
  bool get ordenCotiledones =>
      alturas['dos']! > alturas['uno']! && alturas['uno']! > alturas['cero']!;

  /// Pasan diez días en el germinador de los cotiledones.
  Resultado? comprobarCotiledones() {
    if (!_es('cotiledones')) return null;
    if (ordenCotiledones) return _acierto(reto.bien);
    if (alturas.values.toSet().length < alturas.length) {
      return _fallo(reto.igual);
    }
    return _fallo(reto.mal);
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
    for (final p in plantulasCotiledones) {
      alturas[p] = 0;
    }
  }
}
