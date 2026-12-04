import 'package:naturalmente/modelo/cuidados.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Qué día se contagia cada mesa de la clase (−1 si no se contagia; 0 la
/// mesa por donde llega el microbio).
///
/// Cada día, los enfermos que siguen contagiando pasan microbios a las mesas
/// pegadas (a las de al lado con [fuerza] y en diagonal con menos). Cada
/// alumno acumula lo que le llega y se contagia al pasar su umbral. Los
/// vacunados no se contagian ni contagian. Es determinista: la misma
/// clase y las mismas medidas dan siempre lo mismo.
List<int> simularContagio(
  ClaseContagio clase, {
  double fuerza = 1,
  bool casa = false,
  Set<int> vacunados = const {},
}) {
  final dia = List<int>.filled(clase.total, -1);
  final carga = List<double>.filled(clase.total, 0);
  dia[clase.cero] = 0;
  final diasContagio = casa ? clase.diasContagioCasa : clase.diasContagio;
  for (var d = 1; d <= clase.dias; d++) {
    final contagian = [
      for (var i = 0; i < clase.total; i++)
        if (dia[i] >= 0 && d - 1 - dia[i] < diasContagio) i,
    ];
    if (contagian.isEmpty) break;
    final nuevos = <int>[];
    for (var i = 0; i < clase.total; i++) {
      if (dia[i] >= 0 || vacunados.contains(i)) continue;
      final f = i ~/ clase.columnas;
      final c = i % clase.columnas;
      var llega = 0.0;
      for (final j in contagian) {
        final df = (j ~/ clase.columnas - f).abs();
        final dc = (j % clase.columnas - c).abs();
        if (df > 1 || dc > 1) continue;
        llega += fuerza * (df + dc == 1 ? 1 : clase.diagonal);
      }
      carga[i] += llega;
      if (carga[i] >= clase.umbrales[i] - 1e-9) nuevos.add(i);
    }
    for (final i in nuevos) {
      dia[i] = d;
    }
  }
  return dia;
}

/// Cuántos enfermos hay cada día, del día 0 al último.
List<int> enfermosPorDia(ClaseContagio clase, List<int> dias) => [
  for (var d = 0; d <= clase.dias; d++)
    dias.where((x) => x >= 0 && x <= d).length,
];

/// Estado de una partida de «Las defensas del cuerpo», sin widgets.
///
/// Mover la lupa, elegir con qué lavarse, frotar antes de terminar, marcar
/// medidas, poner vacunas o marcar cifras en el teléfono no se evalúa. Se
/// evalúa tocar un objeto o una célula, colocar una pieza, terminar de
/// frotar, responder, ver cómo acaba el contagio, cada paso de una
/// emergencia y la llamada.
class PartidaDefensas {
  PartidaDefensas({required this.nivel});

  final NivelCuidados nivel;

  var _indice = 0;
  bool _retoHecho = false;
  final Map<String, int> _intentos = {};
  Resultado? resultado;

  // buscar, cazar y taponar
  final Set<String> encontrados = {};
  int colocadas = 0;

  // lavar
  String? herramienta;
  double microbios = 1;
  int frotes = 0;

  // elegir y predecir
  String? elegida;

  // contagio
  final Set<String> medidasElegidas = {};
  final Set<int> vacunados = {};

  /// Lo último que se ha simulado, para dibujarlo.
  List<int>? contagio;

  // emergencia
  final List<String> pasosHechos = [];
  String marcado = '';
  bool llamado = false;

  /// En qué parte de la emergencia se está: `pasos`, `telefono` o `llamada`.
  String get fase => pasosHechos.length < reto.pasos.length
      ? 'pasos'
      : !llamado
      ? 'telefono'
      : 'llamada';

  int get indice => _indice;
  int get total => nivel.retos.length;
  RetoDefensa get reto => nivel.retos[_indice];

  /// El reto está hecho y se espera a pasar al siguiente.
  bool get retoHecho => _retoHecho;

  bool get completa => _indice == total - 1 && _retoHecho;

  double get progreso {
    final r = reto;
    final parcial = _retoHecho
        ? 1.0
        : switch (r.tipo) {
            'buscar' || 'cazar' =>
              encontrados.length / r.objetos.where((o) => o.correcto).length,
            'taponar' => colocadas / r.huecos,
            'lavar' => 1 - microbios,
            'emergencia' =>
              (pasosHechos.length + (llamado ? 1 : 0)) / (r.pasos.length + 2),
            _ => 0.0,
          };
    return (_indice + parcial) / total;
  }

  Resultado _fallo(String clave, String frase) {
    final intento = (_intentos[clave] ?? 0) + 1;
    _intentos[clave] = intento;
    return resultado = Resultado(
      acierto: false,
      frase: frase,
      estado: 'mal',
      gesto: intento >= 2 ? 'pista' : 'pensando',
    );
  }

  Resultado _acierto(String frase, {bool terminaReto = false}) {
    if (terminaReto) {
      _retoHecho = true;
      if (_indice == total - 1) frase = '$frase ${nivel.despedida}';
    }
    return resultado = Resultado(
      acierto: true,
      frase: frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  /// Tocar un objeto (`buscar`), una célula (`cazar`) o poner una pieza en la
  /// herida (`taponar`).
  Resultado? tocar(String objetoId) {
    final r = reto;
    if (_retoHecho || !const {'buscar', 'cazar', 'taponar'}.contains(r.tipo)) {
      return null;
    }
    final objeto = r.objetos.firstWhere((o) => o.id == objetoId);
    if (!objeto.correcto) return _fallo('${r.id}/$objetoId', objeto.frase);
    if (r.tipo == 'taponar') {
      colocadas++;
      return _acierto(
        colocadas >= r.huecos ? r.bien : objeto.frase,
        terminaReto: colocadas >= r.huecos,
      );
    }
    if (!encontrados.add(objetoId)) return null;
    final todos = r.objetos
        .where((o) => o.correcto)
        .every((o) => encontrados.contains(o.id));
    return _acierto(todos ? r.bien : objeto.frase, terminaReto: todos);
  }

  /// Elegir con qué lavarse. Vuelve a empezar la cuenta de frotes.
  void elegirHerramienta(String id) {
    if (_retoHecho || reto.tipo != 'lavar') return;
    herramienta = id;
    frotes = 0;
    resultado = null;
  }

  /// Si el próximo frote termina el lavado (y por tanto se evalúa).
  bool get frotarEvalua =>
      herramienta != null && !_retoHecho && frotes + 1 >= reto.frotes;

  /// Frotar una vez. Al último frote se evalúa: si quedan microbios es una
  /// pista y hay que volver a frotar.
  Resultado? frotar() {
    final r = reto;
    final id = herramienta;
    if (_retoHecho || r.tipo != 'lavar' || id == null) return null;
    final opcion = r.opciones.firstWhere((o) => o.id == id);
    final suelo = 1 - opcion.quita;
    frotes++;
    final paso = 1 / r.frotes;
    microbios = microbios - paso < suelo ? suelo : microbios - paso;
    if (microbios < 1e-6) microbios = 0;
    if (frotes < r.frotes) return resultado = null;
    if (microbios <= 0) return _acierto(r.bien, terminaReto: true);
    frotes = 0;
    return _fallo('${r.id}/$id', opcion.frase);
  }

  /// Responder una pregunta (`elegir` o `predecir`), o qué decir en la
  /// llamada de una emergencia.
  Resultado? elegir(String opcionId) {
    final r = reto;
    final llamada = r.tipo == 'emergencia' && fase == 'llamada';
    if (_retoHecho ||
        !(const {'elegir', 'predecir'}.contains(r.tipo) || llamada)) {
      return null;
    }
    final opcion = r.opciones.firstWhere((o) => o.id == opcionId);
    elegida = opcionId;
    if (!opcion.correcta) return _fallo('${r.id}/$opcionId', opcion.frase);
    return _acierto(
      r.tipo == 'elegir' ? opcion.frase : '${opcion.frase} ${r.bien}',
      terminaReto: true,
    );
  }

  /// Tocar un paso de la emergencia. Tiene que ser el que toca ahora.
  Resultado? paso(String pasoId) {
    final r = reto;
    if (_retoHecho || r.tipo != 'emergencia' || fase != 'pasos') return null;
    if (pasosHechos.contains(pasoId)) return null;
    final elegido = r.pasos.firstWhere((o) => o.id == pasoId);
    final toca = r.pasos[pasosHechos.length];
    if (elegido.id != toca.id) {
      return _fallo('${r.id}/${toca.id}', elegido.aviso);
    }
    pasosHechos.add(pasoId);
    return _acierto(elegido.frase);
  }

  /// Marcar una cifra en el teléfono. No se evalúa.
  void marcar(String cifra) {
    if (_retoHecho || reto.tipo != 'emergencia' || fase != 'telefono') return;
    if (marcado.length >= 9) return;
    marcado += cifra;
    resultado = null;
  }

  /// Borrar la última cifra. No se evalúa.
  void borrar() {
    if (marcado.isEmpty || fase != 'telefono') return;
    marcado = marcado.substring(0, marcado.length - 1);
    resultado = null;
  }

  /// Llamar al número marcado. Se evalúa.
  Resultado? llamar() {
    final r = reto;
    if (_retoHecho || r.tipo != 'emergencia' || fase != 'telefono') {
      return null;
    }
    if (marcado.isEmpty) return null;
    if (marcado != r.numero) {
      marcado = '';
      final clave = '${r.id}/numero';
      final segunda = (_intentos[clave] ?? 0) >= 1;
      return _fallo(
        clave,
        segunda ? '${r.numeroMal} ${r.numeroPista}' : r.numeroMal,
      );
    }
    llamado = true;
    return _acierto(r.pregunta);
  }

  void alternarMedida(String id) {
    if (_retoHecho || reto.tipo != 'medidas') return;
    if (!medidasElegidas.remove(id)) {
      if (medidasElegidas.length >= reto.maxMedidas) return;
      medidasElegidas.add(id);
    }
    contagio = null;
    resultado = null;
  }

  void alternarVacuna(int mesa) {
    if (_retoHecho || reto.tipo != 'vacunas' || mesa == nivel.clase!.cero) {
      return;
    }
    if (!vacunados.remove(mesa)) {
      if (vacunados.length >= reto.vacunas) return;
      vacunados.add(mesa);
    }
    contagio = null;
    resultado = null;
  }

  /// Lo que pasaría con las medidas y las vacunas puestas.
  List<int> simular() {
    final clase = nivel.clase!;
    final r = reto;
    var fuerza = 1.0;
    var casa = false;
    if (r.tipo == 'medidas') {
      for (final m in r.medidas.where((m) => medidasElegidas.contains(m.id))) {
        fuerza *= m.factor;
        casa = casa || m.casa;
      }
    }
    return contagio = simularContagio(
      clase,
      fuerza: fuerza,
      casa: casa,
      vacunados: r.tipo == 'vacunas' ? vacunados : const {},
    );
  }

  int get enfermos => contagio?.where((d) => d >= 0).length ?? 0;

  /// Tras ver pasar los días: ¿se ha cumplido la meta?
  Resultado? evaluarContagio() {
    final r = reto;
    if (_retoHecho || contagio == null) return null;
    if (r.tipo == 'medidas') {
      if (enfermos <= r.meta) return _acierto(r.bien, terminaReto: true);
      final inutiles = r.medidas.where(
        (m) => medidasElegidas.contains(m.id) && !m.sirve,
      );
      return _fallo(r.id, inutiles.isNotEmpty ? inutiles.first.frase : r.mal);
    }
    if (r.tipo == 'vacunas') {
      if (enfermos <= r.meta) return _acierto(r.bien, terminaReto: true);
      return _fallo(r.id, r.mal);
    }
    return null;
  }

  /// Pasa al siguiente reto.
  void siguiente() {
    if (!_retoHecho || completa) return;
    _indice++;
    _retoHecho = false;
    resultado = null;
    encontrados.clear();
    colocadas = 0;
    herramienta = null;
    microbios = 1;
    frotes = 0;
    elegida = null;
    medidasElegidas.clear();
    vacunados.clear();
    contagio = null;
    pasosHechos.clear();
    marcado = '';
    llamado = false;
  }
}
