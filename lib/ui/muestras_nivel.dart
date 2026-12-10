import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/dibujos_habitats.dart';
import 'package:naturalmente/ui/dibujos_huerto.dart';
import 'package:naturalmente/ui/dibujos_porte.dart';
import 'package:naturalmente/ui/tema.dart';

/// Dibujos de la tarjeta de cada nivel en los juegos de tipo `lugar` y
/// `orden` (clave `actividad/nivel`). Los pasos de la vida llevan `vida:`, las
/// plantas del porte `porte:` y las de la huerta `huerto:`.: un animal del nivel y lo que se hace con él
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
  'plantas/facil': ['porte:pino', 'porte:margarita'],
  'plantas/medio': ['porte:lavanda', 'porte:adelfa'],
  'plantas/dificil': ['porte:bonsai', 'porte:platanera'],
  'polinizacion/facil': ['petalo-color', 'saco-polinico'],
  'polinizacion/medio': ['diente-leon', 'coco-costa'],
  'polinizacion/dificil': ['pino-pina', 'helecho-soros'],
  'estaciones/facil': ['haya-otono', 'pino-verde'],
  'estaciones/medio': ['roble-lobulada', 'castano-aserrada'],
  'estaciones/dificil': ['hayedo-niebla', 'encinar-seco'],
  'huerta/facil': ['huerto:zanahoria', 'huerto:tomatera'],
  'huerta/medio': ['huerto:patata', 'huerto:alcachofa'],
  'huerta/dificil': ['huerto:trigo', 'huerto:algodonero'],
  'piezas/facil': ['corazon', 'pulmones'],
  'piezas/medio': ['esqueleto', 'cerebro'],
  'piezas/dificil': ['higado', 'rinones'],
  'emociones/facil': ['columpio', 'tormenta'],
  'emociones/medio': ['funcion-cole', 'dibujo-roto'],
  'emociones/dificil': ['examen', 'ruidos-noche'],
};

/// Un dibujo pequeño de [muestrasNivelLugar]: un hábitat, un icono de opción
/// o un animal.
class MuestraNivelLugar extends StatelessWidget {
  const MuestraNivelLugar({required this.id, this.tamano = 38, super.key});

  final String id;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    if (id.startsWith('vida:')) {
      return DibujoPasoVida(id: id.substring(5), tamano: tamano);
    }
    if (id.startsWith('porte:') || id.startsWith('huerto:')) {
      final porte = id.startsWith('porte:');
      final planta = id.substring(id.indexOf(':') + 1);
      return MiniaturaPintor(
        tamano: tamano,
        arte: porte ? ('porte', planta) : null,
        pintor: porte
            ? PintorPortePlanta(id: planta, retrato: true)
            : PintorAlimentoHuerto(planta),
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

/// Un dibujo de un juego en pequeño, dentro de una baldosa redondeada, para
/// las tarjetas del selector de nivel. [alto] es el alto del dibujo por cada
/// 100 de ancho, como lo pinta su pintor.
class MiniaturaPintor extends StatelessWidget {
  const MiniaturaPintor({
    required this.pintor,
    this.alto = 100,
    this.arte,
    this.tamano = 38,
    this.fondo = const Color(0xFFF0FDF4),
    this.borde = const Color(0xFFBBF7D0),
    super.key,
  });

  final CustomPainter pintor;
  final (String, String)? arte;
  final double alto;
  final double tamano;
  final Color fondo;
  final Color borde;

  @override
  Widget build(BuildContext context) {
    final colores = context.coloresNaturales;
    return Container(
      width: tamano,
      height: tamano,
      padding: EdgeInsets.all(tamano * .07),
      decoration: BoxDecoration(
        color: colores.superficie(fondo),
        borderRadius: BorderRadius.circular(tamano * .26),
        border: Border.all(color: colores.borde(borde)),
      ),
      child: FittedBox(
        child: SizedBox(
          width: 100,
          height: alto,
          child: switch (arte) {
            (final grupo, final id) => IlustracionEstatica.pintada(
              grupo: grupo,
              id: id,
              pintor: pintor,
            ),
            null => CustomPaint(painter: pintor),
          },
        ),
      ),
    );
  }
}
