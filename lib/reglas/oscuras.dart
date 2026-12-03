import 'package:naturalmente/modelo/oscuras.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Lo que mide una planta del sitio [sitio] el día [dia], si al final del
/// experimento ([dias]) mide [alturaFinal] centímetros. Las dos empiezan
/// igual (2 cm); la del armario se estira antes.
double alturaEnDia({
  required String sitio,
  required int dia,
  required int dias,
  required int alturaFinal,
}) {
  const inicial = 2.0;
  final t = (dia / dias).clamp(0.0, 1.0);
  // Sin luz, el tallo se alarga deprisa desde el principio; con luz, crece
  // más despacio al principio y engorda.
  final avance = sitio == 'armario'
      ? 1 - (1 - t) * (1 - t)
      : t * t * .4 + t * .6;
  return inicial + (alturaFinal - inicial) * avance;
}

/// Estado de una partida de «El laboratorio de la luz», sin widgets.
///
/// Mover las macetas, los días, la lámpara, los huecos o los ingredientes no
/// se evalúa. Se evalúa empezar el experimento, elegir la planta más alta o
/// un color, probar el camino, responder, fabricar y comprobar lo que sale.
class PartidaOscuras {
  PartidaOscuras({required this.nivel});

  final NivelOscuras nivel;

  var _indice = 0;
  bool _hecho = false;
  final Map<String, int> _intentos = {};
  Resultado? resultado;

  // colocar
  final Map<String, String?> sitios = {for (final m in macetasLuz) m: null};

  /// Dónde quedaron las macetas al empezar el experimento. Se usa en el resto
  /// de retos del nivel.
  Map<String, String> montaje = const {'a': 'ventana', 'b': 'armario'};

  // medir
  int dia = 0;

  // color
  final Map<String, String> colores = {};

  // camino
  final Map<int, int> huecos = {};

  /// Si el tallo ya ha crecido en la caja (para dibujarlo).
  bool tallo = false;

  // elodea
  int distancia = 20;
  final Map<int, int> medidas = {};

  // fabricar y productos
  final Set<String> metidos = {};

  /// En `fabricar`, si la hoja ya ha fabricado.
  bool fabricado = false;

  int get indice => _indice;
  int get total => nivel.retos.length;
  RetoOscuras get reto => nivel.retos[_indice];
  bool get hecho => _hecho;
  bool get completa => _indice == total - 1 && _hecho;
  double get progreso => (_indice + (_hecho ? 1 : 0)) / total;

  /// El sitio de cada maceta en el reto actual.
  String? sitioDe(String maceta) =>
      reto.tipo == 'colocar' ? sitios[maceta] : montaje[maceta];

  /// La maceta que está en [sitio].
  String macetaEn(String sitio) =>
      montaje.entries.firstWhere((e) => e.value == sitio).key;

  Resultado _fallo(String frase) {
    final intento = (_intentos[reto.id] ?? 0) + 1;
    _intentos[reto.id] = intento;
    return resultado = Resultado(
      acierto: false,
      frase: intento >= 2 ? '$frase ${reto.pista}' : frase,
      estado: 'mal',
      gesto: intento >= 2 ? 'pista' : 'pensando',
    );
  }

  Resultado _acierto(String frase) {
    _hecho = true;
    if (_indice == total - 1) frase = '$frase ${nivel.despedida}';
    return resultado = Resultado(
      acierto: true,
      frase: frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  bool _es(String tipo) => !_hecho && reto.tipo == tipo;

  // --- Colocar ---

  void colocar(String maceta, String sitio) {
    if (!_es('colocar')) return;
    sitios[maceta] = sitio;
    resultado = null;
  }

  bool get colocadas => sitios.values.every((s) => s != null);

  Resultado? empezarExperimento() {
    if (!_es('colocar') || !colocadas) return null;
    final lugares = sitios.values.toSet();
    if (lugares.length == 1) return _fallo(reto.frases[lugares.single]!);
    montaje = {for (final m in macetasLuz) m: sitios[m]!};
    return _acierto(reto.bien);
  }

  // --- Medir ---

  /// Lo que mide ahora la planta de [maceta], en centímetros.
  double alturaDe(String maceta) {
    final medir = nivel.retos.firstWhere(
      (r) => r.tipo == 'medir',
      orElse: () => reto,
    );
    final sitio = montaje[maceta]!;
    final hastaHoy = reto.tipo == 'medir' ? dia : medir.dias;
    return alturaEnDia(
      sitio: sitio,
      dia: reto.tipo == 'colocar' ? 0 : hastaHoy,
      dias: medir.dias,
      alturaFinal: medir.alturas[sitio] ?? 8,
    );
  }

  void pasarDias(int hasta) {
    if (!_es('medir')) return;
    dia = hasta.clamp(0, reto.dias);
    resultado = null;
  }

  bool get diasCumplidos => reto.tipo != 'medir' || dia >= reto.dias;

  Resultado? elegirAlta(String maceta) {
    if (!_es('medir') || !diasCumplidos) return null;
    final alta = reto.alturas.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key;
    if (montaje[maceta] != alta) return _fallo(reto.mal);
    return _acierto(reto.bien);
  }

  // --- Color ---

  Resultado? elegirColor(String maceta, String color) {
    if (!_es('color')) return null;
    final sitio = montaje[maceta]!;
    if (colores[maceta] == reto.respuestasColor[sitio]) return null;
    if (color != reto.respuestasColor[sitio]) return _fallo(reto.mal);
    colores[maceta] = color;
    if (macetasLuz.every(
      (m) => colores[m] == reto.respuestasColor[montaje[m]],
    )) {
      return _acierto(reto.bien);
    }
    return resultado = Resultado(
      acierto: true,
      frase: reto.colores.firstWhere((c) => c.id == color).nombre,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  // --- Camino ---

  void elegirHueco(int fila, int columna) {
    if (!_es('camino')) return;
    huecos[fila] = columna;
    tallo = false;
    resultado = null;
  }

  bool get huecosElegidos =>
      reto.tipo == 'camino' &&
      reto.caja!.tabiques.every((t) => huecos.containsKey(t.fila));

  Resultado? probarCamino() {
    if (!_es('camino') || !huecosElegidos) return null;
    tallo = true;
    final reales = huecosDelTallo(reto.caja!);
    final bien = reales.entries.every((e) => huecos[e.key] == e.value);
    if (!bien) return _fallo(reto.mal);
    return _acierto(reto.bien);
  }

  // --- Elodea ---

  void moverLampara(int cm) {
    if (!_es('elodea') || !reto.burbujas.containsKey(cm)) return;
    distancia = cm;
    resultado = null;
  }

  /// Cuenta las burbujas de un minuto con la lámpara donde está y lo anota.
  int contar() {
    final n = reto.burbujas[distancia] ?? 0;
    if (_es('elodea')) medidas[distancia] = n;
    resultado = null;
    return n;
  }

  bool get medidasSuficientes =>
      reto.tipo != 'elodea' || medidas.length >= reto.medidasMinimas;

  // --- Preguntas ---

  Resultado? responder(String opcionId) {
    if (_hecho || !const {'pregunta', 'elodea'}.contains(reto.tipo)) {
      return null;
    }
    if (!medidasSuficientes) return null;
    if (opcionId == reto.respuesta) return _acierto(reto.bien);
    return _fallo(reto.opciones.firstWhere((o) => o.id == opcionId).frase);
  }

  // --- Hoja ---

  void alternar(String id) {
    if (_hecho || !const {'fabricar', 'productos'}.contains(reto.tipo)) return;
    if (!metidos.remove(id)) metidos.add(id);
    resultado = null;
  }

  /// Fabricar (en `fabricar`) o comprobar lo que sale (en `productos`).
  Resultado? probarHoja() {
    if (_hecho ||
        !const {'fabricar', 'productos'}.contains(reto.tipo) ||
        metidos.isEmpty) {
      return null;
    }
    // Primero lo que sobra y luego lo que falta, en el orden del catálogo.
    final sobra = reto.ingredientes
        .where((i) => !i.entra && metidos.contains(i.id))
        .firstOrNull;
    final falta = reto.ingredientes
        .where((i) => i.entra && !metidos.contains(i.id))
        .firstOrNull;
    final culpable = sobra ?? falta;
    if (culpable != null) return _fallo(culpable.aviso);
    fabricado = true;
    return _acierto(reto.bien);
  }

  /// Pasa al reto siguiente.
  void siguiente() {
    if (!_hecho || completa) return;
    _indice++;
    _hecho = false;
    resultado = null;
    dia = 0;
    colores.clear();
    huecos.clear();
    tallo = false;
    medidas.clear();
    distancia = reto.burbujas.isEmpty
        ? 20
        : (reto.burbujas.keys.toList()..sort())[1];
    metidos.clear();
    fabricado = false;
  }
}
