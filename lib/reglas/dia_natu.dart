import 'package:naturalmente/modelo/dia_natu.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Cómo llega Natu cada día de la semana según su rutina.
class DiaSemana {
  const DiaSemana({
    required this.energia,
    required this.perdidaSueno,
    required this.perdidaActividad,
    required this.perdidaPantallas,
  });

  /// De 0 a 100.
  final int energia;

  /// Cuánta energía le quita cada cosa ese día.
  final double perdidaSueno;
  final double perdidaActividad;
  final double perdidaPantallas;
}

/// Hora a la que se levanta Natu en la semana (7:30).
const despertarSemana = 7.5;

/// Horas de sueño que necesita para no acumular cansancio.
const suenoNecesario = 9.5;

/// La semana de Natu si se acuesta a [acostarse] (en horas, 21,5 son las
/// 21:30), se mueve [actividad] minutos al día y pasa [pantallas] horas al
/// día delante de una pantalla.
///
/// - Dormir menos de lo necesario deja cansancio que se acumula de un día
///   para otro; dormir más lo va quitando.
/// - Moverse entre 60 y 120 minutos da energía; menos, o mucho más, no.
/// - Cada hora de pantalla por encima de una quita energía.
List<DiaSemana> simularSemana({
  required double acostarse,
  required int actividad,
  required double pantallas,
}) {
  final sueno = 24 - acostarse + despertarSemana;
  var deuda = 0.0;
  final semana = <DiaSemana>[];
  for (var d = 0; d < 7; d++) {
    deuda = deuda + suenoNecesario - sueno;
    if (deuda < 0) deuda = 0;
    final bonoActividad = actividad < 60
        ? -(60 - actividad) / 2
        : actividad <= 120
        ? 10.0
        : 10 - (actividad - 120) / 6;
    final perdidaPantallas = pantallas > 1 ? (pantallas - 1) * 16 : 0.0;
    final perdidaSueno = deuda * 12;
    final energia = 80 - perdidaSueno + bonoActividad - perdidaPantallas;
    semana.add(
      DiaSemana(
        energia: energia.clamp(0, 100).round(),
        perdidaSueno: perdidaSueno,
        perdidaActividad: 10 - bonoActividad,
        perdidaPantallas: perdidaPantallas,
      ),
    );
  }
  return semana;
}

/// Horas que duerme quien se acuesta a [acostarse] y se levanta a
/// [despertar] (las dos en horas).
double horasDeSueno(double acostarse, double despertar) =>
    24 - acostarse + despertar;

/// Estado de una partida de «Un día con Natu», sin widgets.
///
/// Organizar la tarde, mover el reloj o los deslizadores no se evalúa. Se
/// evalúa elegir en un momento del día, responder el repaso, tocar una línea
/// del diario, terminar la tarde, irse a dormir y probar la semana.
class PartidaDia {
  PartidaDia({required this.nivel})
    : medidores = {for (final m in medidoresDia) m: nivel.medidores[m] ?? 50};

  final NivelDia nivel;

  /// Cómo está Natu ahora (de 0 a 100).
  final Map<String, int> medidores;

  var _indice = 0;
  bool _pasoHecho = false;
  final Map<String, int> _intentos = {};
  Resultado? resultado;

  /// Lo que habría pasado con la última opción que no era la mejor, para
  /// enseñarlo en los medidores hasta volver a elegir.
  Map<String, int> vistaPrevia = const {};

  /// Lo que cambió en los medidores con lo último que salió bien. Se sigue
  /// viendo en el momento siguiente, hasta que se vuelve a elegir.
  Map<String, int> ultimoCambio = const {};

  /// La opción elegida en cada momento ya superado.
  final Map<String, OpcionDia> elegidas = {};

  /// Los momentos en los que hubo que volver a elegir.
  final Set<String> repetidos = {};

  // tarde
  final List<String> tarde = [];

  // dormir
  late double acostarse = _acostarseInicial;

  // diario
  final Set<String> encontradas = {};

  // semana
  double acostarseSemana = 23;
  int actividad = 20;
  double pantallas = 3;

  int get indice => _indice;
  int get total => nivel.pasos.length;
  PasoDia get paso => nivel.pasos[_indice];
  bool get pasoHecho => _pasoHecho;
  bool get completa => _indice == total - 1 && _pasoHecho;
  double get progreso => (_indice + (_pasoHecho ? 1 : 0)) / total;

  double get _acostarseInicial {
    final dormir = nivel.pasos.where((p) => p.tipo == 'dormir').firstOrNull;
    return dormir == null ? 22 : horaDecimal(dormir.hasta) - 1;
  }

  void _aplicar(Map<String, int> efectos) {
    ultimoCambio = Map.unmodifiable(efectos);
    for (final MapEntry(:key, :value) in efectos.entries) {
      medidores[key] = (medidores[key]! + value).clamp(0, 100);
    }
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

  Resultado _acierto(String frase) {
    _pasoHecho = true;
    vistaPrevia = const {};
    if (_indice == total - 1) frase = '$frase ${nivel.despedida}';
    return resultado = Resultado(
      acierto: true,
      frase: frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  /// Elegir qué hace Natu en un momento del día.
  Resultado? elegir(String opcionId) {
    final p = paso;
    if (_pasoHecho || p.tipo != 'momento') return null;
    final opcion = p.opciones.firstWhere((o) => o.id == opcionId);
    if (!opcion.mejor) {
      vistaPrevia = opcion.efectos;
      ultimoCambio = const {};
      repetidos.add(p.id);
      return _fallo('${p.id}/$opcionId', opcion.frase);
    }
    _aplicar(opcion.efectos);
    elegidas[p.id] = opcion;
    return _acierto(opcion.frase);
  }

  /// En el repaso: las opciones del día entre las que se elige.
  List<OpcionDia> get opcionesRepaso => elegidas.values.toList();

  /// En el repaso: la que más subió el medidor por el que se pregunta.
  OpcionDia? get respuestaRepaso {
    final medidor = paso.medidor;
    if (medidor == null || elegidas.isEmpty) return null;
    return elegidas.values.reduce(
      (a, b) => (b.efectos[medidor] ?? 0) > (a.efectos[medidor] ?? 0) ? b : a,
    );
  }

  Resultado? responderRepaso(String opcionId) {
    final p = paso;
    if (_pasoHecho || p.tipo != 'repaso') return null;
    final buena = respuestaRepaso!;
    if (opcionId != buena.id) {
      return _fallo('${p.id}/$opcionId', p.mal);
    }
    return _acierto(p.bien);
  }

  // --- Tarde ---

  int get minutosTarde => [
    for (final id in tarde) paso.bloques.firstWhere((b) => b.id == id).minutos,
  ].fold(0, (a, b) => a + b);

  int minutosDe(String tipo) => [
    for (final id in tarde)
      if (paso.bloques.firstWhere((b) => b.id == id) case final b
          when b.tipo == tipo)
        b.minutos,
  ].fold(0, (a, b) => a + b);

  /// Cómo quedarían los medidores con la tarde puesta.
  Map<String, int> get efectosTarde {
    final suma = <String, int>{};
    for (final id in tarde) {
      final b = paso.bloques.firstWhere((b) => b.id == id);
      for (final MapEntry(:key, :value) in b.efectos.entries) {
        suma[key] = (suma[key] ?? 0) + value;
      }
    }
    return suma;
  }

  /// Añade un bloque si cabe. Devuelve si se ha podido.
  bool ponerBloque(String id) {
    if (_pasoHecho || paso.tipo != 'tarde') return false;
    final b = paso.bloques.firstWhere((b) => b.id == id);
    if (minutosTarde + b.minutos > paso.minutos) return false;
    tarde.add(id);
    resultado = null;
    return true;
  }

  void quitarBloque(int posicion) {
    if (_pasoHecho || paso.tipo != 'tarde') return;
    tarde.removeAt(posicion);
    resultado = null;
  }

  bool get tardeLlena => minutosTarde == paso.minutos;

  Resultado? vivirTarde() {
    final p = paso;
    if (_pasoHecho || p.tipo != 'tarde' || !tardeLlena) return null;
    for (final regla in p.reglas) {
      if (!regla.cumple(minutosDe(regla.tipo))) {
        vistaPrevia = efectosTarde;
        ultimoCambio = const {};
        return _fallo('${p.id}/${regla.tipo}', regla.frase);
      }
    }
    _aplicar(efectosTarde);
    return _acierto(p.bien);
  }

  // --- Dormir ---

  double get horasDormidas =>
      horasDeSueno(acostarse, horaDecimal(paso.despertar));

  void moverReloj(double hora) {
    final p = paso;
    if (_pasoHecho || p.tipo != 'dormir') return;
    final desde = horaDecimal(p.desde);
    final hasta = horaDecimal(p.hasta);
    acostarse = ((hora * 2).round() / 2).clamp(desde, hasta);
    resultado = null;
  }

  Resultado? irADormir() {
    final p = paso;
    if (_pasoHecho || p.tipo != 'dormir') return null;
    final horas = horasDormidas;
    if (horas < p.horasMin) {
      vistaPrevia = const {'descanso': -30, 'energia': -20};
      ultimoCambio = const {};
      return _fallo('${p.id}/poco', p.poco);
    }
    if (horas > p.horasMax) {
      vistaPrevia = const {'energia': -10};
      ultimoCambio = const {};
      return _fallo('${p.id}/mucho', p.mucho);
    }
    _aplicar(const {'descanso': 40, 'energia': 20});
    return _acierto(p.bien);
  }

  // --- Diario ---

  Resultado? tocarEntrada(String id) {
    final p = paso;
    if (_pasoHecho || p.tipo != 'diario') return null;
    final e = p.entradas.firstWhere((e) => e.id == id);
    if (!e.causa) return _fallo('${p.id}/$id', e.frase);
    if (!encontradas.add(id)) return null;
    final todas = p.entradas
        .where((e) => e.causa)
        .every((e) => encontradas.contains(e.id));
    if (todas) return _acierto('${e.frase} ${p.bien}');
    return resultado = Resultado(
      acierto: true,
      frase: e.frase,
      estado: 'bien',
      gesto: 'feliz',
    );
  }

  int get causasPorEncontrar =>
      paso.entradas.where((e) => e.causa && !encontradas.contains(e.id)).length;

  // --- Semana ---

  List<DiaSemana> get semana => simularSemana(
    acostarse: acostarseSemana,
    actividad: actividad,
    pantallas: pantallas,
  );

  void ajustarSemana({double? acostarse, int? actividad, double? pantallas}) {
    if (_pasoHecho || paso.tipo != 'semana') return;
    if (acostarse != null) acostarseSemana = acostarse;
    if (actividad != null) this.actividad = actividad;
    if (pantallas != null) this.pantallas = pantallas;
    resultado = null;
  }

  Resultado? probarSemana() {
    final p = paso;
    if (_pasoHecho || p.tipo != 'semana') return null;
    final dias = semana;
    final peor = dias.reduce((a, b) => b.energia < a.energia ? b : a);
    if (peor.energia >= p.meta) return _acierto(p.bien);
    final perdidas = {
      'sueno': peor.perdidaSueno,
      'actividad': peor.perdidaActividad,
      'pantallas': peor.perdidaPantallas,
    };
    final causa = perdidas.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key;
    return _fallo('${p.id}/$causa', p.fallos[causa]!);
  }

  /// Pasa al siguiente paso.
  void siguiente() {
    if (!_pasoHecho || completa) return;
    _indice++;
    _pasoHecho = false;
    resultado = null;
    vistaPrevia = const {};
    tarde.clear();
    encontradas.clear();
    if (paso.tipo == 'dormir') acostarse = horaDecimal(paso.hasta) - 1;
  }
}
