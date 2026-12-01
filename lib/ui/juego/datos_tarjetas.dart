part of '../juego.dart';

class Maceta extends StatelessWidget {
  const Maceta({
    required this.estado,
    this.agua,
    this.luz,
    this.suelo,
    this.temperatura,
    this.etapa = 4,
    super.key,
  });

  final String estado;
  final String? agua;
  final String? luz;
  final String? suelo;
  final String? temperatura;
  final int etapa;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: DibujoSemilla(
        estado: estado,
        agua: agua,
        luz: luz,
        suelo: suelo,
        temperatura: temperatura,
        etapaGerminacion: etapa,
        compacto: true,
      ),
    );
  }
}

String? _pistaReto(String id) => switch (id) {
  'corazon' => 'Músculo hueco del tamaño de tu puño',
  'pulmones' => 'Dos esponjas rosas y blanditas',
  'estomago' => 'Una bolsa con paredes de músculo',
  'cerebro' => 'Blando, arrugado y con dos mitades',
  'esqueleto' => 'Más de 200 piezas duras unidas entre sí',
  'intestinos' => 'Un tubo larguísimo y enrollado',
  'ojos' => 'Dos, protegidos por los párpados y las pestañas',
  'orejas' => 'Dos, a los lados de la cabeza',
  'nariz' => 'En el centro de la cara, con dos agujeros',
  'lengua' => 'Dentro de la boca, rosada y húmeda',
  'piel' => 'Cubre todo el cuerpo por fuera',
  'humo' => 'Un olor fuerte avisa en la cocina',
  'piscina' => 'Notamos de golpe su temperatura al entrar',
  'timbre' => 'Un sonido avisa a toda la clase',
  'limon' => 'Un sabor intenso al probar una gota',
  'semaforo' => 'Una luz de color nos indica esperar',
  'arena' => 'Notamos su temperatura bajo los pies',
  'cazuela' => 'El aroma viaja por el aire hasta nosotros',
  'nombre' => 'Una voz viaja en ondas por el aire',
  'verde' => 'Miramos la luz antes de cruzar',
  'leche' => 'Su olor y su sabor nos avisan a la vez',
  'incendio' => 'Olor a humo y sirenas nos ponen alerta',
  final otro when idsNuevosJuegos.contains(otro) => pistaRetoNuevoJuego(otro),
  _ => null,
};

/// Subtítulo bajo el nombre de una tarjeta de respuesta.
///
/// Solo se usa donde ayuda a entender la palabra sin dar la respuesta. En los
/// juegos de clasificar, la tarjeta lleva solo el nombre del grupo: si dijera
/// la regla («Muelas planas», «Varios tallos duros»), bastaría con buscar las
/// mismas palabras en la pregunta.
String? _subtituloSitio(String id) => switch (id) {
  'me-cuida' => 'Me hace sentir bien',
  'no-me-cuida' => 'Mejor cambiarlo',
  final otro when idsSitiosEmocion.contains(otro) => subtituloSitioEmocion(
    otro,
  ),
  _ => null,
};

String _explicacionPasoVida(String pasoId, String? nivelId) {
  return switch ((pasoId, nivelId)) {
    ('celulas', 'dificil') =>
      '2 células reproductoras se fusionan en 1 única célula inicial llamada cigoto (2 → 1).',
    ('celulas', _) =>
      'Dos células diminutas se unen en una sola para iniciar una nueva vida.',
    ('division', _) =>
      'No se separan: esa primera célula fabrica copias de sí misma (1 → 2 → 4 → 8 → 16 células).',
    ('tejidos', _) =>
      'Las células multiplicadas se reparten tareas y forman los primeros tejidos y órganos.',
    ('embrion', _) =>
      'En los primeros meses el embrión es diminuto, pero su corazón ya empieza a latir.',
    ('feto', _) =>
      'El feto ya tiene forma de bebé y se alimenta en el útero por el cordón umbilical.',
    ('utero', 'dificil') =>
      'El feto crece protegido en el útero recibiendo oxígeno y nutrientes por la placenta.',
    ('utero', _) =>
      'Durante unos nueve meses crece calentito y protegido dentro del útero materno.',
    ('nace', 'dificil') =>
      'Al nacer, sus pulmones se llenan de aire por primera vez y el cordón deja el ombligo.',
    ('nace', _) =>
      'Cuando ya está preparado, el bebé sale al exterior y respira aire por sí mismo.',
    ('organismo', _) =>
      'Tras nacer, crecemos pasando por la infancia, la adolescencia y la etapa adulta.',
    ('cuidados', _) =>
      'Necesita leche, cariño, descanso y cuidados diarios para crecer sano y fuerte.',
    ('embarazo', _) =>
      'Durante nueve meses el bebé se forma y crece protegido dentro del útero materno.',
    ('bebe', _) =>
      'Toma leche, le salen los primeros dientes de leche y aprende a gatear y caminar.',
    _ => '',
  };
}

/// Fondo y borde de las tarjetas de respiración, órganos y savia, que antes
/// usaban todas el mismo beige.
const _coloresSitioTrabajo = <String, (Color, Color)>{
  'respira-aire': (Color(0xFFE0F2FE), Color(0xFF38BDF8)),
  'respira-agua': (Color(0xFFDBEAFE), Color(0xFF3B82F6)),
  'respira-piel': (Color(0xFFDCFCE7), Color(0xFF22C55E)),
  'trabajo-sangre': (Color(0xFFFFE4E6), Color(0xFFFB7185)),
  'trabajo-aire': (Color(0xFFE0F2FE), Color(0xFF38BDF8)),
  'trabajo-comida': (Color(0xFFFEF3C7), Color(0xFFF59E0B)),
  'trabajo-ordenes': (Color(0xFFF3E8FF), Color(0xFFC084FC)),
  'parte-raiz': (Color(0xFFFFEDD5), Color(0xFFD97706)),
  'parte-tallo': (Color(0xFFDCFCE7), Color(0xFF22C55E)),
  'parte-hoja': (Color(0xFFECFCCB), Color(0xFF65A30D)),
  'tubo-xilema': (Color(0xFFE0F2FE), Color(0xFF0EA5E9)),
  'tubo-floema': (Color(0xFFFEF3C7), Color(0xFFF59E0B)),
  'poro-estomas': (Color(0xFFF1F5F9), Color(0xFF94A3B8)),
};

Color _colorSitio(String id) {
  if (_coloresSitioTrabajo[id] case (final fondo, _)) return fondo;
  switch (id) {
    case 'desierto':
      return const Color(0xFFFFF3C4);
    case 'mar':
      return const Color(0xFFE0F2FE);
    case 'polo':
      return const Color(0xFFF0F9FF);
    case 'bosque':
      return const Color(0xFFDCFCE7);
    case 'selva':
      return const Color(0xFFD1FAE5);
    case 'rio':
      return const Color(0xFFCFFAFE);
    case 'arbol':
      return const Color(0xFFDCFCE7);
    case 'arbusto':
      return const Color(0xFFECFCCB);
    case 'hierba':
      return const Color(0xFFF0FDF4);
    case 'cabeza':
      return const Color(0xFFF3E8FF);
    case 'pecho':
      return const Color(0xFFFFE4E6);
    case 'vista':
      return const Color(0xFFE0F2FE);
    case 'oido':
      return const Color(0xFFF3E8FF);
    case 'olfato':
      return const Color(0xFFDCFCE7);
    case 'gusto':
      return const Color(0xFFFFE4E6);
    case 'tacto':
      return const Color(0xFFFEF3C7);
    case 'barriga':
      return const Color(0xFFFEF3C7);
    case 'extremidades':
      return const Color(0xFFE0F2FE);
    case 'me-cuida':
      return const Color(0xFFDCFCE7);
    case 'no-me-cuida':
      return const Color(0xFFFFEDD5);
    default:
      if (idsSitiosVivo.contains(id)) return colorSitioVivo(id);
      if (idsSitiosPlato.contains(id)) return colorSitioPlato(id);
      if (idsSitiosEmocion.contains(id)) return colorSitioEmocion(id);
      return idsNuevosJuegos.contains(id)
          ? colorSitioNuevoJuego(id)
          : const Color(0xFFF6F1E6);
  }
}

Color _bordeSitio(String id) {
  if (_coloresSitioTrabajo[id] case (_, final borde)) return borde;
  switch (id) {
    case 'desierto':
      return const Color(0xFFF59E0B);
    case 'mar':
      return const Color(0xFF38BDF8);
    case 'polo':
      return const Color(0xFF7DD3FC);
    case 'bosque':
      return const Color(0xFF4ADE80);
    case 'selva':
      return const Color(0xFF10B981);
    case 'rio':
      return const Color(0xFF06B6D4);
    case 'arbol':
      return const Color(0xFF16A34A);
    case 'arbusto':
      return const Color(0xFF65A30D);
    case 'hierba':
      return const Color(0xFF4ADE80);
    case 'cabeza':
      return const Color(0xFFC084FC);
    case 'pecho':
      return const Color(0xFFFB7185);
    case 'vista':
      return const Color(0xFF0284C7);
    case 'oido':
      return const Color(0xFF9333EA);
    case 'olfato':
      return const Color(0xFF16A34A);
    case 'gusto':
      return const Color(0xFFE11D48);
    case 'tacto':
      return const Color(0xFFD97706);
    case 'barriga':
      return const Color(0xFFFBBF24);
    case 'extremidades':
      return const Color(0xFF38BDF8);
    case 'me-cuida':
      return const Color(0xFF4ADE80);
    case 'no-me-cuida':
      return const Color(0xFFFB923C);
    default:
      if (idsSitiosVivo.contains(id)) return bordeSitioVivo(id);
      if (idsSitiosPlato.contains(id)) return bordeSitioPlato(id);
      if (idsSitiosEmocion.contains(id)) return bordeSitioEmocion(id);
      return idsNuevosJuegos.contains(id)
          ? bordeSitioNuevoJuego(id)
          : const Color(0xFFD6CFC0);
  }
}
