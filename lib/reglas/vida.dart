import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/reglas/resolver.dart';

/// Lo que dice Natu al colocar cada etapa en la línea de la vida. Se busca
/// primero por `nivel/etapa` (la misma etapa puede contarse distinto según el
/// curso) y después por la etapa sola. No nombra la etapa siguiente: eso es
/// lo que hay que descubrir.
const explicacionesVida = <String, String>{
  'celulas': 'Todo empieza con dos células diminutas que se unen en una sola, la primera célula de una persona nueva.',
  'facil/celulas': 'Todo empieza con dos células tan pequeñas que no se ven a simple vista. Se unen en una sola.',
  'division': 'Esa primera célula no se queda sola: se copia una y otra vez. 1, 2, 4, 8… cada vez hay más.',
  'tejidos': 'Las células se reparten el trabajo: unas forman el corazón, otras el cerebro, otras los huesos.',
  'embrion': 'Ya es un embrión, del tamaño de una habichuela. ¡Y su corazón diminuto empieza a latir!',
  'facil/utero':
      'El bebé crece protegido dentro de su madre durante unos nueve meses.',
  'utero': 'El feto madura dentro del útero. Por el cordón umbilical le llegan el alimento y el oxígeno desde la placenta.',
  'feto': 'El feto crece dentro del útero. Por el cordón umbilical le llegan el alimento y el oxígeno.',
  'nace':
      'Nace y llena de aire sus pulmones por primera vez: ¡su primer llanto!',
  'cuidados': 'Un bebé no puede valerse solo: necesita leche, abrigo, sueño y mucho cariño.',
  'bebe': 'Toma leche, le salen los primeros dientes y, hacia el año, da sus primeros pasos.',
  'organismo': 'Sigue creciendo: infancia, adolescencia y edad adulta.',
};

/// Cuándo pasa cada etapa. Solo se enseña cuando la etapa ya está en su
/// sitio: antes delataría el orden.
const cuandoVida = <String, String>{
  'celulas': 'Día 1',
  'division': 'Primeros días',
  'tejidos': 'Semanas 3-8',
  'embrion': 'Meses 1-2',
  'facil/utero': '9 meses',
  'utero': 'Meses 3-9',
  'feto': 'Meses 3-9',
  'nace': 'Mes 9',
  'cuidados': 'Después',
  'bebe': 'Años 0-2',
  'organismo': 'Años y años',
};

/// Nombre corto de cada etapa para su tarjeta: el dibujo cuenta el resto.
const titulosVida = <String, String>{
  'celulas': 'Se unen dos células',
  'division': 'Copias y más copias',
  'tejidos': 'Se forman los órganos',
  'embrion': 'Embrión con latido',
  'facil/utero': 'Crece en la barriga',
  'utero': 'Feto con placenta',
  'feto': 'Feto con cordón',
  'nace': 'Nace',
  'cuidados': 'Hay que cuidarlo',
  'bebe': 'Primeros pasos',
  'organismo': 'Crece hasta adulto',
};

String? _deVida(Map<String, String> mapa, String nivel, String etapa) =>
    mapa['$nivel/$etapa'] ?? mapa[etapa];

String explicacionVida(String nivel, String etapa) =>
    _deVida(explicacionesVida, nivel, etapa) ?? '';
String cuandoEtapaVida(String nivel, String etapa) =>
    _deVida(cuandoVida, nivel, etapa) ?? '';
String tituloEtapaVida(String nivel, String etapa) =>
    _deVida(titulosVida, nivel, etapa) ?? etapa;

/// Qué dibujo lleva cada etapa. En Fácil, «el bebé crece dentro» es la
/// barriga de la madre; en Difícil, el feto con su placenta.
String dibujoEtapaVida(String nivel, String etapa) => switch ((nivel, etapa)) {
  ('facil', 'utero') => 'barriga',
  (_, 'utero') => 'placenta',
  _ => etapa,
};

/// Estado de una partida de «Así empieza una vida», sin widgets.
///
/// Las etapas se colocan una a una en la línea de la vida, de la primera a la
/// última. Cada colocación se evalúa al momento: la buena se queda en su
/// hueco; una equivocada vuelve a las tarjetas y Natu da la pista de ese
/// hueco (`mal0`, `mal1`…). Con la línea completa llega, si la hay, la
/// pregunta final.
class PartidaVida {
  PartidaVida({
    required this.nivel,
    required this.pasos,
    required this.respuesta,
    required this.frases,
    this.preguntaFinal,
  }) {
    if (respuesta.isEmpty ||
        respuesta.length != pasos.length ||
        !respuesta.every((id) => pasos.any((p) => p.id == id))) {
      throw ArgumentError('El nivel $nivel de la vida está incompleto.');
    }
  }

  final String nivel;
  final List<Opcion> pasos;
  final List<String> respuesta;
  final Map<String, String> frases;
  final PreguntaExtra? preguntaFinal;

  final List<String> colocados = [];
  Resultado? resultado;

  /// La última tarjeta que no iba en el hueco que tocaba.
  String? fallo;

  /// La última respuesta de la pregunta final.
  String? eleccionFinal;
  bool _finalAcertada = false;

  bool get lineaCompleta => colocados.length == respuesta.length;
  bool get completa =>
      lineaCompleta && (preguntaFinal == null || _finalAcertada);

  /// El hueco que toca rellenar (0, 1, 2…), o null con la línea completa.
  int? get hueco => lineaCompleta ? null : colocados.length;

  /// Las tarjetas que quedan por colocar.
  List<Opcion> get pendientes => [
    for (final p in pasos)
      if (!colocados.contains(p.id)) p,
  ];

  double get progreso {
    final total = respuesta.length + (preguntaFinal == null ? 0 : 1);
    return (colocados.length + (_finalAcertada ? 1 : 0)) / total;
  }

  /// Pone [etapa] en el hueco que toca. Devuelve si era la buena.
  bool colocar(String etapa) {
    if (lineaCompleta || colocados.contains(etapa)) {
      throw StateError('La etapa $etapa no se puede colocar ahora.');
    }
    final i = colocados.length;
    if (etapa == respuesta[i]) {
      colocados.add(etapa);
      fallo = null;
      resultado = Resultado(
        acierto: true,
        estado: 'bien',
        gesto: 'feliz',
        frase: lineaCompleta && preguntaFinal == null
            ? '${explicacionVida(nivel, etapa)} ${frases['bien'] ?? ''}'.trim()
            : explicacionVida(nivel, etapa),
      );
      return true;
    }
    fallo = etapa;
    resultado = Resultado(
      acierto: false,
      estado: 'mal',
      gesto: 'pista',
      frase:
          frases['mal$i'] ??
          'Esa etapa todavía no toca. ¿Qué pasa justo después?',
    );
    return false;
  }

  /// Responde la pregunta final. Devuelve si era la buena.
  bool responderFinal(String opcion) {
    final pregunta = preguntaFinal;
    if (pregunta == null || !lineaCompleta || _finalAcertada) {
      throw StateError('Ahora no hay pregunta final.');
    }
    eleccionFinal = opcion;
    final acierto = opcion == pregunta.respuesta;
    if (acierto) _finalAcertada = true;
    resultado = Resultado(
      acierto: acierto,
      estado: acierto ? 'bien' : 'mal',
      gesto: acierto ? 'feliz' : 'pista',
      frase:
          pregunta.frases[opcion] ??
          (acierto ? (frases['bien'] ?? '') : 'Piénsalo otra vez.'),
    );
    return acierto;
  }
}
