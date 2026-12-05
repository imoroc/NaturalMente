import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_habitats.dart';

/// Dibujos de la tarjeta de cada nivel en los juegos de tipo `lugar`
/// (clave `actividad/nivel`): un animal del nivel y lo que se hace con él
/// (su hábitat, su dieta, su huella o su grupo). Los niveles que no están
/// aquí enseñan solo el resumen.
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
};

/// Un dibujo pequeño de [muestrasNivelLugar]: un hábitat, un icono de opción
/// o un animal.
class MuestraNivelLugar extends StatelessWidget {
  const MuestraNivelLugar({required this.id, this.tamano = 38, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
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
