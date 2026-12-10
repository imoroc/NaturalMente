import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/dibujos_nuevos_juegos.dart';
import 'package:naturalmente/ui/dibujos_vivo.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/lupa_respiracion.dart';

export 'package:naturalmente/ui/lupa_respiracion.dart' show LupaRespira;

/// Animales con dibujo detallado (con su ilustración si la hay).
const _detallados = {'delfin', 'pinguino', 'serpiente', 'rana'};

/// Un animal de «¿Cómo respira?». Usa los dibujos que ya hay en la app y,
/// para la ballena y la tortuga marina, sus ilustraciones de retos.
class DibujoAnimalRespira extends StatelessWidget {
  const DibujoAnimalRespira({required this.id, this.tamano = 120, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (_detallados.contains(id)) {
      return DibujoAnimalDetallado(
        id: id,
        ancho: tamano,
        alto: tamano,
        sinFondo: true,
      );
    }
    if (idsVivo.contains(id)) return DibujoVivo(id: id, tamano: tamano);
    if (id == 'ballena' || id == 'tortuga-marina') {
      return SizedBox.square(
        dimension: tamano,
        child: IlustracionEstatica(
          grupo: 'retos',
          id: id,
          respaldo: CustomPaint(painter: PintorAnimalMarino(id)),
        ),
      );
    }
    return DibujoNuevoJuego(id: id, tamano: tamano);
  }
}

/// El dibujo de cada caja: el órgano solo, como en un libro.
class IconoFormaRespira extends StatelessWidget {
  const IconoFormaRespira({required this.forma, this.tamano = 48, super.key});

  final String forma;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: IlustracionEstatica(
      grupo: 'retos',
      id: forma == 'pulmones' ? 'resp-pulmones' : 'forma-$forma',
      respaldo: CustomPaint(painter: PintorFormaRespira(forma)),
    ),
  );
}

/// Color de cada forma de respirar.
Color colorFormaRespira(String forma) => switch (forma) {
  'pulmones' => const Color(0xFFDB2777),
  'branquias' => const Color(0xFF0369A1),
  'traqueas' => const Color(0xFFB45309),
  'piel' => const Color(0xFF15803D),
  'piel-pulmones' => const Color(0xFF7C3AED),
  _ => const Color(0xFF0E7490),
};
