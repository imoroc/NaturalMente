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
/// Predecir, mover las macetas, regar, pasar los días, mover la marca de la
/// regla, la lámpara o los huecos no se evalúa. Se evalúa empezar el
/// experimento, anotar una medida, elegir un color, probar el camino,
/// responder y llevar cada cosa a su sitio en la fábrica de la hoja.
class PartidaOscuras {
  PartidaOscuras({required this.nivel});

  final NivelOscuras nivel;

  var _indice = 0;
  bool _hecho = false;
  final Map<String, int> _intentos = {};
  Resultado? resultado;

  /// Lo que predijo el niño en `hipotesis`.
  String? prediccion;

  // colocar
  final Map<String, String?> sitios = {for (final m in macetasLuz) m: null};
  final Set<String> regadas = {};

  /// Dónde quedaron las macetas al empezar el experimento. Se usa en el resto
  /// de retos del nivel.
  Map<String, String> montaje = const {'a': 'ventana', 'b': 'armario'};

  // medir
  int dia = 0;

  /// Dónde está la marca de la regla de cada maceta, en centímetros.
  final Map<String, int> marcas = {for (final m in macetasLuz) m: 0};

  /// Las medidas ya anotadas.
  final Map<String, int> anotadas = {};

  // color
  final Map<String, String> colores = {};

  // camino
  final Map<int, int> huecos = {};

  /// Si el tallo ya ha crecido en la caja (para dibujarlo).
  bool tallo = false;

  // elodea. Las medidas se conservan para los retos siguientes.
  late int distancia = _distanciaInicial;
  final Map<int, int> medidas = {};

  // fotosintesis: ranura → ingrediente ya colocado.
  final Map<String, String> colocados = {};

  int get _distanciaInicial {
    final medibles = reto.medibles;
    return medibles.isEmpty ? 20 : medibles.first;
  }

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

  // --- Predecir ---

  /// Guarda la predicción y pasa al reto siguiente. No se evalúa.
  bool predecir(String opcion) {
    if (!_es('hipotesis') || _indice == total - 1) return false;
    if (!reto.opciones.any((o) => o.id == opcion)) return false;
    prediccion = opcion;
    _indice++;
    resultado = null;
    return true;
  }

  // --- Colocar ---

  void colocar(String maceta, String sitio) {
    if (!_es('colocar')) return;
    sitios[maceta] = sitio;
    resultado = null;
  }

  void regar(String maceta) {
    if (!_es('colocar')) return;
    regadas.add(maceta);
    resultado = null;
  }

  bool get colocadas => sitios.values.every((s) => s != null);

  Resultado? empezarExperimento() {
    if (!_es('colocar') || !colocadas) return null;
    final lugares = sitios.values.toSet();
    if (lugares.length == 1) return _fallo(reto.frases[lugares.single]!);
    if (regadas.isEmpty) return _fallo(reto.frases['seca']!);
    if (regadas.length < macetasLuz.length) {
      return _fallo(reto.frases['agua']!);
    }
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

  /// Hasta dónde llega la regla, en centímetros.
  int get largoRegla => 16;

  void moverMarca(String maceta, int cm) {
    if (!_es('medir') || anotadas.containsKey(maceta)) return;
    marcas[maceta] = cm.clamp(0, largoRegla);
    resultado = null;
  }

  /// Anota lo que marca la regla de [maceta]. Vale si coincide con la punta.
  Resultado? anotar(String maceta) {
    if (!_es('medir') || !diasCumplidos || anotadas.containsKey(maceta)) {
      return null;
    }
    final real = reto.alturas[montaje[maceta]]!;
    if (marcas[maceta] != real) return _fallo(reto.mal);
    anotadas[maceta] = real;
    if (anotadas.length == macetasLuz.length) {
      return _acierto(reto.frases[prediccion] ?? reto.bien);
    }
    return resultado = Resultado(
      acierto: true,
      frase: '$real cm',
      estado: 'bien',
      gesto: 'feliz',
    );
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

  /// Usa un camino dibujado con el dedo. Devuelve `false` si atraviesa el
  /// cartón; entonces no cambia nada.
  bool trazar(List<(int, int)> celdas) {
    if (!_es('camino')) return false;
    final elegidos = huecosDeTrazo(reto.caja!, celdas);
    if (elegidos == null) return false;
    huecos.addAll(elegidos);
    tallo = false;
    resultado = null;
    return true;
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
    if (!_es('elodea') || !reto.medibles.contains(cm)) return;
    distancia = cm;
    resultado = null;
  }

  /// Las burbujas que salen en un minuto con la lámpara donde está.
  int get burbujasAhora => reto.burbujas[distancia] ?? 0;

  /// Anota lo que ha contado el niño con la lámpara donde está.
  void anotarBurbujas() {
    if (!_es('elodea')) return;
    medidas[distancia] = burbujasAhora;
    resultado = null;
  }

  bool get medidasSuficientes =>
      reto.tipo != 'elodea' || medidas.length >= reto.medidasMinimas;

  // --- Preguntas ---

  Resultado? responder(String opcionId) {
    if (_hecho || !const {'pregunta', 'elodea'}.contains(reto.tipo)) {
      return null;
    }
    if (!medidasSuficientes) return null;
    if (opcionId == reto.respuesta) {
      if (reto.escena == 'grafica') {
        final elodea = nivel.retos.firstWhere((r) => r.tipo == 'elodea');
        medidas[reto.distancia] = elodea.burbujas[reto.distancia]!;
      }
      return _acierto(reto.bien);
    }
    return _fallo(reto.opciones.firstWhere((o) => o.id == opcionId).frase);
  }

  // --- Fábrica de la hoja ---

  /// Lleva [ingrediente] a [ranura].
  Resultado? llevar(String ingrediente, String ranura) {
    if (!_es('fotosintesis') || colocados.containsKey(ranura)) return null;
    if (colocados.containsValue(ingrediente)) return null;
    final sitio = reto.ranuras.firstWhere((r) => r.id == ranura);
    if (sitio.respuesta != ingrediente) {
      final sobra = !reto.ranuras.any((r) => r.respuesta == ingrediente);
      final frase = sobra
          ? reto.ingredientes.firstWhere((i) => i.id == ingrediente).aviso
          : sitio.mal;
      return _fallo(frase);
    }
    colocados[ranura] = ingrediente;
    if (colocados.length == reto.ranuras.length) return _acierto(reto.bien);
    return resultado = Resultado(
      acierto: true,
      frase: sitio.nombre,
      estado: 'bien',
      gesto: 'feliz',
    );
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
    distancia = _distanciaInicial;
    colocados.clear();
  }
}
