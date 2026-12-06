import 'dart:math';

import 'package:naturalmente/modelo/actividad.dart';

class BarajadorOpciones {
  static Random _azar = Random();
  static final Map<String, String> _ultimasFirmas = {};

  static void reiniciarMemoria() {
    _ultimasFirmas.clear();
  }

  /// Solo para pruebas: baraja siempre igual para que el resultado se repita.
  static void fijarSemilla(int semilla) {
    _azar = Random(semilla);
    reiniciarMemoria();
  }

  /// Si es falso, las preguntas salen en el orden del catálogo. Solo lo
  /// apagan las pruebas (`test/flutter_test_config.dart`), que juegan los
  /// niveles en ese orden.
  static bool barajarPreguntas = true;

  /// Las preguntas de un nivel en un orden distinto en cada partida, para que
  /// no se respondan de memoria («1, 2, 3, 1, 2, 3»). Las respuestas no se
  /// mueven: solo cambia qué pregunta sale antes. Solo para niveles de
  /// preguntas sueltas; los que cuentan una historia o siguen un camino
  /// mantienen su orden.
  static List<T> ordenPreguntas<T>({
    required String clave,
    required List<T> preguntas,
    int desde = 0,
    int? hasta,
  }) {
    // Con [desde] y [hasta] solo se barajan las de ese tramo: las de antes
    // presentan el nivel y las de después lo cierran o dependen de las
    // anteriores, así que mantienen su sitio.
    final fin = (hasta ?? preguntas.length).clamp(0, preguntas.length);
    final inicio = desde.clamp(0, fin);
    if (!barajarPreguntas || fin - inicio <= 1) {
      return List<T>.from(preguntas);
    }
    final orden = barajarIds(
      clave: 'preguntas-$clave',
      ids: [for (var i = inicio; i < fin; i++) '$i'],
    );
    return [
      ...preguntas.take(inicio),
      for (final i in orden) preguntas[int.parse(i)],
      ...preguntas.skip(fin),
    ];
  }

  /// Las respuestas de una pregunta en su orden de siempre: nunca cambian de
  /// sitio entre partidas, para no despistar. El orden no es el del catálogo
  /// (donde la correcta suele ir la primera) sino uno fijo que sale de los
  /// identificadores, así que la correcta cae en cualquier posición y unas
  /// mismas respuestas salen siempre en el mismo orden en todas las preguntas.
  static List<T> ordenRespuestas<T>({
    required List<T> opciones,
    required String Function(T) idDe,
  }) {
    final ordenadas = List<T>.from(opciones);
    ordenadas.sort((a, b) {
      final ha = _huella(idDe(a));
      final hb = _huella(idDe(b));
      return ha != hb ? ha.compareTo(hb) : idDe(a).compareTo(idDe(b));
    });
    return ordenadas;
  }

  /// FNV-1a de 32 bits: igual en todas las plataformas y ejecuciones.
  static int _huella(String texto) {
    var h = 0x811c9dc5;
    for (final c in texto.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return h;
  }

  static List<Opcion> barajarPasos({
    required String clave,
    required List<Opcion> pasos,
    required List<String> ordenCorrecto,
    Random? azar,
  }) {
    if (pasos.length <= 1) return List<Opcion>.from(pasos);
    final generador = azar ?? _azar;
    final firmaCorrecta = ordenCorrecto.join(',');
    final ultimaFirma = _ultimasFirmas[clave];
    List<Opcion> mejor = List<Opcion>.from(pasos)..shuffle(generador);

    for (var intento = 0; intento < 32; intento++) {
      final candidata = List<Opcion>.from(pasos)..shuffle(generador);
      final firma = candidata.map((p) => p.id).join(',');
      final noEstaResuelto = firma != firmaCorrecta;
      final cambiaFirma = ultimaFirma == null || firma != ultimaFirma;
      if (noEstaResuelto && cambiaFirma) {
        mejor = candidata;
        break;
      }
      if (noEstaResuelto) {
        mejor = candidata;
      }
    }

    _ultimasFirmas[clave] = mejor.map((p) => p.id).join(',');
    return mejor;
  }

  static List<String> barajarIds({
    required String clave,
    required List<String> ids,
    Random? azar,
  }) {
    if (ids.length <= 1) return List<String>.from(ids);
    final generador = azar ?? _azar;
    final firmaOriginal = ids.join(',');
    final ultimaFirma = _ultimasFirmas[clave];
    List<String> mejor = List<String>.from(ids)..shuffle(generador);

    for (var intento = 0; intento < 32; intento++) {
      final candidata = List<String>.from(ids)..shuffle(generador);
      final firma = candidata.join(',');
      final cambiaFirma = ultimaFirma == null || firma != ultimaFirma;
      if (cambiaFirma && firma != firmaOriginal) {
        mejor = candidata;
        break;
      }
      if (cambiaFirma) {
        mejor = candidata;
      }
    }

    _ultimasFirmas[clave] = mejor.join(',');
    return mejor;
  }
}

class Resultado {
  const Resultado({
    required this.acierto,
    required this.frase,
    required this.estado,
    this.gesto = 'pensando',
  });

  final bool acierto;
  final String frase;
  final String estado;
  final String gesto;
}

Resultado resolverLugar({
  required Reto reto,
  required String eleccion,
  required int intento,
}) {
  final frase = reto.frases[eleccion];
  if (frase == null) {
    throw ArgumentError('Esa opción no está en el reto ${reto.id}.');
  }
  final acierto = eleccion == reto.respuesta;
  if (!acierto && intento >= 2) {
    return Resultado(
      acierto: false,
      frase: '$frase ${reto.pista}',
      estado: eleccion,
      gesto: 'pista',
    );
  }
  return Resultado(
    acierto: acierto,
    frase: frase,
    estado: eleccion,
    gesto: acierto ? 'feliz' : 'pensando',
  );
}

Resultado resolverAdaptacion({
  required Reto reto,
  required String eleccion,
}) {
  final adaptacion = reto.adaptacion;
  if (adaptacion == null) {
    throw ArgumentError('El reto ${reto.id} no tiene pregunta de adaptación.');
  }
  return resolverPreguntaExtra(pregunta: adaptacion, eleccion: eleccion);
}

Resultado resolverPreguntaExtra({
  required PreguntaExtra pregunta,
  required String eleccion,
}) {
  final frase = pregunta.frases[eleccion];
  if (frase == null) {
    throw ArgumentError('Esa opción no existe en la pregunta extra.');
  }
  final acierto = eleccion == pregunta.respuesta;
  return Resultado(
    acierto: acierto,
    frase: frase,
    estado: eleccion,
    gesto: acierto ? 'feliz' : 'pista',
  );
}

Resultado resolverOrden({
  required Actividad actividad,
  required List<String> orden,
  NivelLugar? nivel,
}) {
  final respuesta = nivel?.respuesta.isNotEmpty == true
      ? nivel!.respuesta
      : actividad.respuesta;
  final frases = {
    ...actividad.frases,
    if (nivel != null) ...nivel.frases,
  };
  final mismoContenido = orden.length == respuesta.length &&
      orden.toSet().length == respuesta.length &&
      orden.toSet().containsAll(respuesta);
  if (!mismoContenido) {
    final frase = frases['incompleto'];
    if (frase == null) {
      throw ArgumentError('A ${actividad.id} le falta la frase incompleto.');
    }
    return Resultado(
      acierto: false,
      frase: frase,
      estado: 'incompleto',
      gesto: 'pensando',
    );
  }
  for (var i = 0; i < respuesta.length; i++) {
    if (orden[i] != respuesta[i]) {
      final frase = frases['mal$i'];
      if (frase == null) {
        throw ArgumentError('A ${actividad.id} le falta la frase mal$i.');
      }
      return Resultado(
        acierto: false,
        frase: frase,
        estado: 'mal',
        gesto: 'pista',
      );
    }
  }
  final fraseBien = frases['bien'];
  if (fraseBien == null) {
    throw ArgumentError('A ${actividad.id} le falta la frase bien.');
  }
  return Resultado(
    acierto: true,
    frase: fraseBien,
    estado: 'bien',
    gesto: 'feliz',
  );
}
