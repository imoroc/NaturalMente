import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_habitats.dart';

/// Dibujos de las tarjetas de nivel de `JuegoPage`
/// (clave `actividad/nivel`). La muestra puede ser un identificador de
/// criatura u opción, o una ruta de WebP relativa a `assets/`.
const muestrasNivelLugar = <String, List<String>>{
  'hogar/facil': ['camello', 'desierto'],
  'hogar/medio': ['tucan', 'selva'],
  'hogar/dificil': ['pulpo', 'mar'],
  'dieta/facil': ['ciervo-bellota', 'dieta-herbivoro'],
  'dieta/medio': ['aguila-real', 'adaptacion-desgarrar'],
  'dieta/dificil': ['nutria-huella', 'huella-palmeada'],
  'grupos/facil': ['caballo-prado', 'grupo-vertebrado'],
  'grupos/medio': ['lagartija-sol', 'vert-reptil-anfibio'],
  'grupos/dificil': ['lagartija-sol', 'temp-sangre'],
  'polinizacion/facil': ['ilustraciones/retos/sepalo-verde'],
  'polinizacion/medio': ['ilustraciones/retos/viaje-viento'],
  'polinizacion/dificil': ['ilustraciones/retos/enebro-galbulo'],
  'estaciones/facil': ['ilustraciones/retos/haya-otono'],
  'estaciones/medio': ['ilustraciones/retos/roble-lobulada'],
  'estaciones/dificil': ['ilustraciones/retos/hayedo-niebla'],
  'huerta/facil': ['ilustraciones/retos/zanahoria-raiz'],
  'huerta/medio': ['ilustraciones/retos/tomate-fruto'],
  'huerta/dificil': ['ilustraciones/retos/trigo-harina'],
  'piezas/facil': ['cromos/partes-del-cuerpo'],
  'piezas/medio': ['cromos/aparato-respiratorio'],
  'piezas/dificil': ['cromos/aparato-circulatorio'],
  'plantas/facil': [
    'ilustraciones/plantas/arbol',
    'ilustraciones/plantas/hierba',
  ],
  'plantas/medio': ['ilustraciones/plantas/arbusto'],
  'plantas/dificil': ['ilustraciones/plantas/tomatera'],
  'plato/facil': ['ilustraciones/plato/plato-manzana'],
  'plato/medio': ['ilustraciones/plato/mitad-verdura'],
  'plato/dificil': ['ilustraciones/plato/plato-yogur-etiqueta'],
  'emociones/facil': ['ilustraciones/emociones/columpio'],
  'emociones/medio': ['ilustraciones/emociones/libros-suelo'],
  'emociones/dificil': ['ilustraciones/emociones/equipo-solo'],
  'vida/facil': ['cromos/una-vida'],
  'vida/medio': ['cromos/partes-de-la-celula'],
  'vida/dificil': ['cromos/etapas-vida'],
};

/// Un dibujo pequeño de [muestrasNivelLugar]: un hábitat, un icono de opción
/// o un animal.
class MuestraNivelLugar extends StatelessWidget {
  const MuestraNivelLugar({required this.id, this.tamano = 38, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (id.contains('/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Image.asset(
          'assets/$id.webp',
          width: tamano,
          height: tamano,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      );
    }
    if (idsHabitats.contains(id)) return EscenaHabitat(id: id, tamano: tamano);
    if (idsNuevosJuegos.contains(id) && !_animal(id)) {
      return DibujoNuevoJuego(id: id, tamano: tamano);
    }
    return SizedBox.square(
      dimension: tamano,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Criatura(id: id),
      ),
    );
  }

  /// Los animales de los juegos nuevos también están en [idsNuevosJuegos],
  /// pero se dibujan igual que en la partida, con [Criatura].
  static bool _animal(String id) => !const [
    'dieta-',
    'adaptacion-',
    'huella-',
    'grupo-',
    'vert-',
    'temp-',
  ].any(id.startsWith);
}

/// Los dibujos de un nivel junto a su resumen. Si la tarjeta es estrecha
/// (móvil pequeño o letra grande), los dibujos van encima del texto para
/// que este no quede en una columna muy fina.
class MuestrasYResumen extends StatelessWidget {
  const MuestrasYResumen({
    required this.muestras,
    required this.resumen,
    super.key,
  });

  final List<Widget> muestras;
  final Widget resumen;

  @override
  Widget build(BuildContext context) {
    if (muestras.isEmpty) return resumen;
    final fila = [
      for (final m in muestras) ...[m, const SizedBox(width: 4)],
    ];
    return LayoutBuilder(
      builder: (context, restricciones) {
        final letra = MediaQuery.textScalerOf(context).scale(10) / 10;
        if (restricciones.maxWidth / letra < 260) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: fila),
              const SizedBox(height: 6),
              resumen,
            ],
          );
        }
        return Row(
          children: [
            ...fila,
            const SizedBox(width: 6),
            Expanded(child: resumen),
          ],
        );
      },
    );
  }
}
