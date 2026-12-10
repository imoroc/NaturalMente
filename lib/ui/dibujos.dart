import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/datos/alcance.dart';
import 'package:naturalmente/datos/perfiles.dart';
import 'package:naturalmente/ui/arte_webp.dart';
import 'package:naturalmente/ui/cromos_provisionales.dart';
import 'package:naturalmente/ui/cuerpo_atlas.dart';
import 'package:naturalmente/ui/dibujos_digestion.dart';
import 'package:naturalmente/ui/dibujos_emociones.dart';
import 'package:naturalmente/ui/dibujos_habitats.dart';
import 'package:naturalmente/ui/dibujos_linterna.dart';
import 'package:naturalmente/ui/dibujos_nacimiento.dart';
import 'package:naturalmente/ui/dibujos_natu.dart';
import 'package:naturalmente/ui/dibujos_nuevos_juegos.dart';
import 'package:naturalmente/ui/dibujos_oscuras.dart';
import 'package:naturalmente/ui/dibujos_pelicula.dart';
import 'package:naturalmente/ui/dibujos_plantas.dart';
import 'package:naturalmente/ui/dibujos_plato.dart';
import 'package:naturalmente/ui/dibujos_rescate.dart';
import 'package:naturalmente/ui/dibujos_sentidos.dart';
import 'package:naturalmente/ui/dibujos_vivo.dart';
import 'package:naturalmente/ui/escena_ecosistema.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/planta.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

export 'package:naturalmente/ui/cuerpo_atlas.dart'
    show IconoOrgano, CuerpoHerbario;
export 'package:naturalmente/ui/dibujos_natu.dart';
export 'package:naturalmente/ui/dibujos_nuevos_juegos.dart';
export 'package:naturalmente/ui/dibujos_plato.dart';
export 'package:naturalmente/ui/dibujos_vivo.dart';
export 'package:naturalmente/ui/opciones_sin_dibujo.dart';

part 'dibujos/semilla.dart';
part 'dibujos/animales.dart';
part 'dibujos/ciclo_vida.dart';

// Componentes visuales de la app: medallas circulares/redondeadas para que
// los stickers luzcan integrados sin bordes cuadrados, más paisajes vectoriales.

class DibujoMascota extends StatelessWidget {
  const DibujoMascota({
    this.gesto = 'hola',
    this.tamano = 56,
    this.traje,
    this.colorPanuelo,
    super.key,
  });

  final String gesto;
  final double tamano;
  final String? traje;

  /// Sin él, el color de la Natu del perfil que juega.
  final Color? colorPanuelo;

  @override
  Widget build(BuildContext context) {
    final trajeEfectivo =
        traje ?? Alcance.maybeOf(context)?.progreso.trajeEquipado ?? 'ninguno';
    final colorBorde = switch (gesto) {
      'feliz' => const Color(0xFF2ECC71),
      'racha' => const Color(0xFFFF9F1C),
      'pista' => const Color(0xFFFF9F1C),
      'pensando' => const Color(0xFFFFB703),
      _ => const Color(0xFF2ECC71),
    };
    return Container(
      width: tamano,
      height: tamano,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
        shape: BoxShape.circle,
        border: Border.all(
          color: context.coloresNaturales.borde(colorBorde),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(
              colorBorde.withValues(alpha: 0.28),
            ),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: CustomPaint(
              painter: PintorMascotaNatu(
                gesto: gesto,
                sinCaparazon: esTrajeDisfraz(trajeEfectivo),
                disfraz: esTrajeDisfraz(trajeEfectivo)
                    ? idDeDisfraz(trajeEfectivo)
                    : null,
                colorPanuelo:
                    colorPanuelo ??
                    PerfilesScope.maybeOf(context)?.activo.colorPanuelo,
              ),
            ),
          ),
          if (trajeEfectivo != 'ninguno' || gesto == 'racha')
            IgnorePointer(
              child: CustomPaint(
                painter: _PintorAccesorioNatu(
                  gesto: gesto,
                  traje: trajeEfectivo,
                  enRacha: gesto == 'racha',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PintorAccesorioNatu extends CustomPainter {
  const _PintorAccesorioNatu({
    required this.traje,
    required this.enRacha,
    this.gesto = 'hola',
  });
  final String gesto;

  final String traje;
  final bool enRacha;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    PintorAccesorioNatu(
      traje: traje,
      enRacha: enRacha,
      gesto: gesto,
    ).paint(canvas, size);
    if (size.width >= 0) return;
    if (enRacha) {
      final destello = Paint()
        ..color = const Color(0xFFFFB703)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(w * 0.14, h * 0.18), w * 0.06, destello);
      canvas.drawCircle(Offset(w * 0.86, h * 0.22), w * 0.05, destello);
    }

    switch (traje) {
      case 'explorador':
        // Sombrero de explorador de campo en la parte superior
        final ala = Paint()..color = const Color(0xFFC8963E);
        final copa = Paint()..color = const Color(0xFFDAA84F);
        final cinta = Paint()..color = const Color(0xFF2B6E3F);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.14),
            width: w * 0.72,
            height: h * 0.16,
          ),
          ala,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(w * 0.5, h * 0.07),
              width: w * 0.44,
              height: h * 0.16,
            ),
            Radius.circular(w * 0.08),
          ),
          copa,
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.12),
            width: w * 0.44,
            height: h * 0.04,
          ),
          cinta,
        );
      case 'botanico':
        // Corona floral botánica y lupa lateral
        final tallo = Paint()
          ..color = const Color(0xFF27AE60)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.06
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.18),
            width: w * 0.64,
            height: h * 0.22,
          ),
          math.pi,
          math.pi,
          false,
          tallo,
        );
        final florRosa = Paint()..color = const Color(0xFFFF6B8B);
        final florAmarilla = Paint()..color = const Color(0xFFFFD166);
        canvas.drawCircle(Offset(w * 0.30, h * 0.12), w * 0.07, florRosa);
        canvas.drawCircle(Offset(w * 0.50, h * 0.08), w * 0.075, florAmarilla);
        canvas.drawCircle(Offset(w * 0.70, h * 0.12), w * 0.07, florRosa);
      case 'doctor':
        // Gafas de laboratorio y reflejo científico
        final montura = Paint()
          ..color = const Color(0xFF1E6091)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.055;
        final cristal = Paint()
          ..color = const Color(0x5590E0EF)
          ..style = PaintingStyle.fill;
        final izq = Rect.fromCenter(
          center: Offset(w * 0.35, h * 0.46),
          width: w * 0.24,
          height: h * 0.18,
        );
        final der = Rect.fromCenter(
          center: Offset(w * 0.65, h * 0.46),
          width: w * 0.24,
          height: h * 0.18,
        );
        canvas.drawOval(izq, cristal);
        canvas.drawOval(der, cristal);
        canvas.drawOval(izq, montura);
        canvas.drawOval(der, montura);
        canvas.drawLine(
          Offset(w * 0.47, h * 0.46),
          Offset(w * 0.53, h * 0.46),
          montura,
        );
      case 'marino':
        // Visor de buceo oceánico y tubo lateral
        final visorBorde = Paint()
          ..color = const Color(0xFF0077B6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.065;
        final visorCristal = Paint()
          ..color = const Color(0x6648CAE4)
          ..style = PaintingStyle.fill;
        final rectVisor = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.45),
            width: w * 0.62,
            height: h * 0.22,
          ),
          Radius.circular(w * 0.08),
        );
        canvas.drawRRect(rectVisor, visorCristal);
        canvas.drawRRect(rectVisor, visorBorde);
      case 'nocturno':
        // Banda y linterna frontal de expedición nocturna
        final banda = Paint()
          ..color = const Color(0xFF34495E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.07;
        canvas.drawLine(
          Offset(w * 0.20, h * 0.22),
          Offset(w * 0.80, h * 0.22),
          banda,
        );
        final focoHalo = Paint()..color = const Color(0x66FFE066);
        final focoLuz = Paint()..color = const Color(0xFFFFD166);
        final focoMarco = Paint()
          ..color = const Color(0xFFE67E22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.04;
        canvas.drawCircle(Offset(w * 0.5, h * 0.20), w * 0.15, focoHalo);
        canvas.drawCircle(Offset(w * 0.5, h * 0.20), w * 0.10, focoLuz);
        canvas.drawCircle(Offset(w * 0.5, h * 0.20), w * 0.10, focoMarco);
      case 'guardian':
        // Corona dorada de Guardián de la Naturaleza con esmeralda central
        final oro = Paint()..color = const Color(0xFFFFB703);
        final bordeOro = Paint()
          ..color = const Color(0xFFD48C00)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.035;
        final path = Path()
          ..moveTo(w * 0.24, h * 0.20)
          ..lineTo(w * 0.28, h * 0.05)
          ..lineTo(w * 0.40, h * 0.14)
          ..lineTo(w * 0.50, h * 0.02)
          ..lineTo(w * 0.60, h * 0.14)
          ..lineTo(w * 0.72, h * 0.05)
          ..lineTo(w * 0.76, h * 0.20)
          ..close();
        canvas.drawPath(path, oro);
        canvas.drawPath(path, bordeOro);
        final gema = Paint()..color = const Color(0xFF2ECC71);
        canvas.drawCircle(Offset(w * 0.50, h * 0.13), w * 0.045, gema);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorAccesorioNatu oldDelegate) =>
      oldDelegate.traje != traje ||
      oldDelegate.enRacha != enRacha ||
      oldDelegate.gesto != gesto;
}

class Criatura extends StatelessWidget {
  const Criatura({required this.id, super.key});

  final String id;

  static const _organosCuerpo = {
    'corazon',
    'pulmones',
    'estomago',
    'cerebro',
    'esqueleto',
    'intestinos',
    'higado',
    'rinones',
  };

  // Costumbres de «¿Me cuida o no?»: un icono grande y casi nada de texto.
  static const _costumbres = {
    'lavar-manos': (Icons.clean_hands_rounded, Color(0xFF0284C7)),
    'cepillar-dientes': (Icons.brush_rounded, Color(0xFF0D9488)),
    'solo-chuches': (Icons.cookie_rounded, Color(0xFFB45309)),
    'jugar-parque': (Icons.sports_soccer_rounded, Color(0xFF16A34A)),
    'dormir-diez-horas': (Icons.bedtime_rounded, Color(0xFF6366F1)),
    'pantalla-cama': (Icons.tablet_android_rounded, Color(0xFF475569)),
    'moverse-cada-dia': (Icons.directions_run_rounded, Color(0xFF16A34A)),
    'respirar-hondo': (Icons.self_improvement_rounded, Color(0xFF0D9488)),
    'cena-enorme': (Icons.dinner_dining_rounded, Color(0xFFEA580C)),
    'musica-alta': (Icons.headphones_rounded, Color(0xFFDB2777)),
    'pantalla-cerca': (Icons.tv_rounded, Color(0xFF475569)),
    'espalda-recta': (Icons.chair_alt_rounded, Color(0xFF8B5CF6)),
    'dormir-examen': (Icons.nights_stay_rounded, Color(0xFF6366F1)),
    'beber-agua': (Icons.local_drink_rounded, Color(0xFF0284C7)),
    'no-desayunar': (Icons.no_meals_rounded, Color(0xFFEA580C)),
    'fruta-verdura': (Icons.eco_rounded, Color(0xFF16A34A)),
    'compartir-emociones': (Icons.favorite_rounded, Color(0xFFEC4899)),
    'calentar-deporte': (Icons.accessibility_new_rounded, Color(0xFF16A34A)),
    'fruta-agua': (Icons.local_drink_rounded, Color(0xFF0284C7)),
    'desayuno-completo': (Icons.free_breakfast_rounded, Color(0xFF16A34A)),
    'ducha-diaria': (Icons.shower_rounded, Color(0xFF0284C7)),
    'calentar-estirar': (Icons.accessibility_new_rounded, Color(0xFF16A34A)),
    'refresco-azucar': (Icons.no_drinks_rounded, Color(0xFFEF4444)),
    'saltarse-desayuno': (Icons.no_meals_rounded, Color(0xFFEA580C)),
    'mochila-pesada': (Icons.backpack_rounded, Color(0xFFB45309)),
    'gritar-enfado': (Icons.record_voice_over_rounded, Color(0xFFE11D48)),
    'no-lavarse': (Icons.clean_hands_rounded, Color(0xFF64748B)),
  };

  @override
  Widget build(BuildContext context) {
    final costumbre = _costumbres[id];
    if (costumbre != null) {
      return Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: 0.01,
                child: Icon(
                  costumbre.$1,
                  size: 18,
                  color: context.coloresNaturales.contenido(costumbre.$2),
                ),
              ),
              SizedBox.square(
                dimension: 68,
                child: IlustracionEstatica(
                  grupo: 'habitos',
                  id: id,
                  respaldo: CustomPaint(
                    painter: PintorHabitoCartoon(id: id, color: costumbre.$2),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final situacion = situacionesEmocion[id];
    if (situacion != null) {
      return Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(Colors.white),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        // Con la ilustración en assets/ilustraciones/emociones/<id>.webp se
        // usa sola; mientras tanto, el icono.
        child: Center(
          child: SizedBox.square(
            dimension: 70,
            child: IlustracionEstatica(
              grupo: 'emociones',
              id: id,
              respaldo: Center(
                child: Icon(
                  situacion.$1,
                  size: 58,
                  color: context.coloresNaturales.contenido(situacion.$2),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (_organosCuerpo.contains(id)) {
      return Container(
        width: 88,
        height: 88,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(child: IconoOrgano(id: id, size: 68)),
      );
    }

    if (plantasEntorno.contains(id)) {
      return Container(
        width: 88,
        height: 88,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFF7FBF2)),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(child: DibujoPlanta(id: id, tamano: 72)),
      );
    }

    if (idsSentidos.contains(id)) {
      return Container(
        width: 88,
        height: 88,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(child: DibujoSentido(id: id, tamano: 68)),
      );
    }

    if (idsNuevosJuegos.contains(id)) {
      return Container(
        width: 88,
        height: 88,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(child: DibujoNuevoJuego(id: id, tamano: 68)),
      );
    }

    if (idsVivo.contains(id)) {
      return Container(
        width: 88,
        height: 88,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(child: DibujoVivo(id: id, tamano: 68)),
      );
    }

    if (idsPlato.contains(id)) {
      return Container(
        width: 88,
        height: 88,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(child: DibujoPlato(id: id, tamano: 68)),
      );
    }

    final respaldo = switch (id) {
      'delfin' => const DibujoAnimalDetallado(id: 'delfin'),
      'pinguino' => const DibujoAnimalDetallado(id: 'pinguino'),
      'oso' => const DibujoAnimalDetallado(id: 'oso'),
      'rana' => const DibujoAnimalDetallado(id: 'rana'),
      'tucan' => const DibujoAnimalDetallado(id: 'tucan'),
      'pulpo' => const DibujoAnimalDetallado(id: 'pulpo'),
      _ =>
        id.isEmpty
            ? const Row(
                children: [
                  _Camello(),
                  _Delfin(),
                  _Pinguino(),
                  _Oso(),
                  _Rana(),
                  _Tucan(),
                  _Pulpo(),
                ],
              )
            : DibujoAnimalDetallado(id: id),
    };
    return Container(
      width: 88,
      height: 88,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(const Color(0xFFFDF6E2)),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.coloresNaturales.borde(const Color(0xFFE2DEC9)),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: context.coloresNaturales.sombra(const Color(0xFFD0C9B8)),
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Center(child: respaldo),
      ),
    );
  }
}

/// En «Los cinco sentidos», cada sentido se dibuja con lo que percibe y no
/// con su órgano: en Fácil se pregunta justo a qué sentido ayuda cada órgano.
const _estimuloSentido = {
  'vista': (Icons.palette_rounded, Color(0xFF0284C7)),
  'oido': (Icons.music_note_rounded, Color(0xFF7C3AED)),
  'olfato': (Icons.local_florist_rounded, Color(0xFF16A34A)),
  'gusto': (Icons.icecream_rounded, Color(0xFFDB2777)),
  'tacto': (Icons.thermostat_rounded, Color(0xFFD97706)),
};

class IconoSitio extends StatelessWidget {
  const IconoSitio({required this.id, super.key});

  final String id;

  static const _zonasCuerpo = {'cabeza', 'pecho', 'barriga', 'extremidades'};

  @override
  Widget build(BuildContext context) {
    if (idsHabitats.contains(id)) return EscenaHabitat(id: id);
    if (_estimuloSentido[id] case (final icono, final color)) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            Colors.white.withValues(alpha: 0.9),
          ),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icono,
          size: 30,
          color: context.coloresNaturales.contenido(color),
        ),
      );
    }
    if (idsSitiosEmocion.contains(id)) return DibujoEmocion(id: id, tamano: 60);
    if (_zonasCuerpo.contains(id)) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            Colors.white.withValues(alpha: 0.9),
          ),
          shape: BoxShape.circle,
          border: Border.all(
            color: context.coloresNaturales.borde(
              _colorDestaqueZona(id).withValues(alpha: 0.35),
            ),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.all(4),
        child: CustomPaint(painter: _PintorZonaCuerpo(zona: id)),
      );
    }

    if (plantasEntorno.contains(id)) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            Colors.white.withValues(alpha: 0.9),
          ),
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(4),
        child: DibujoPlanta(id: id, tamano: 40),
      );
    }

    if (idsSentidos.contains(id)) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            Colors.white.withValues(alpha: 0.9),
          ),
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(5),
        child: DibujoSentido(id: id, tamano: 38),
      );
    }

    if (idsNuevosJuegos.contains(id)) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            Colors.white.withValues(alpha: 0.9),
          ),
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(5),
        child: DibujoNuevoJuego(id: id, tamano: 38),
      );
    }

    if (idsSitiosVivo.contains(id)) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(
            Colors.white.withValues(alpha: 0.9),
          ),
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(5),
        child: DibujoVivo(id: id, tamano: 38),
      );
    }

    final datos = switch (id) {
      'desierto' => (Icons.wb_sunny_rounded, const Color(0xFFD97706)),
      'mar' => (Icons.waves_rounded, const Color(0xFF0284C7)),
      'polo' => (Icons.ac_unit_rounded, const Color(0xFF0369A1)),
      'bosque' => (Icons.park_rounded, const Color(0xFF15803D)),
      'selva' => (Icons.forest_rounded, const Color(0xFF059669)),
      'rio' => (Icons.water_rounded, const Color(0xFF0891B2)),
      'respira-aire' => (Icons.air_rounded, const Color(0xFF0284C7)),
      'respira-agua' => (Icons.water_drop_rounded, const Color(0xFF0369A1)),
      'respira-piel' => (Icons.grain_rounded, const Color(0xFF15803D)),
      'trabajo-sangre' => (Icons.water_drop_rounded, const Color(0xFFE11D48)),
      'trabajo-aire' => (Icons.air_rounded, const Color(0xFF0284C7)),
      'trabajo-comida' => (Icons.restaurant_rounded, const Color(0xFFD97706)),
      'trabajo-ordenes' => (Icons.bolt_rounded, const Color(0xFF8B5CF6)),
      'parte-raiz' => (Icons.water_drop_rounded, const Color(0xFF92400E)),
      'parte-tallo' => (Icons.grass_rounded, const Color(0xFF16A34A)),
      'parte-hoja' => (Icons.eco_rounded, const Color(0xFF22C55E)),
      'tubo-xilema' => (Icons.arrow_upward_rounded, const Color(0xFF0284C7)),
      'tubo-floema' => (Icons.arrow_downward_rounded, const Color(0xFFD97706)),
      'poro-estomas' => (Icons.air_rounded, const Color(0xFF64748B)),
      'me-cuida' => (
        Icons.sentiment_very_satisfied_rounded,
        const Color(0xFF16A34A),
      ),
      'no-me-cuida' => (
        Icons.sentiment_dissatisfied_rounded,
        const Color(0xFFEA580C),
      ),
      _ => (Icons.explore_rounded, const Color(0xFF15803D)),
    };
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(
          Colors.white.withValues(alpha: 0.78),
        ),
        shape: BoxShape.circle,
      ),
      child: Icon(
        datos.$1,
        color: context.coloresNaturales.contenido(datos.$2),
        size: 24,
      ),
    );
  }

  static Color _colorDestaqueZona(String id) => switch (id) {
    'cabeza' => const Color(0xFF8B5CF6),
    'pecho' => const Color(0xFFE11D48),
    'barriga' => const Color(0xFFD97706),
    'extremidades' => const Color(0xFF0284C7),
    _ => const Color(0xFF15803D),
  };
}

class _PintorZonaCuerpo extends CustomPainter {
  const _PintorZonaCuerpo({required this.zona});

  final String zona;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final pBase = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.fill;
    final pBorde = Paint()
      ..color = const Color(0xFF64748B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final colorZona = IconoSitio._colorDestaqueZona(zona);
    final pActivo = Paint()
      ..color = colorZona
      ..style = PaintingStyle.fill;
    final pHalo = Paint()
      ..color = colorZona.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final esCabeza = zona == 'cabeza';
    final esPecho = zona == 'pecho';
    final esBarriga = zona == 'barriga';
    final esExtremidades = zona == 'extremidades';

    // Brazos y piernas (extremidades)
    final brazoIzq = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - w * 0.34, h * 0.28, w * 0.12, h * 0.34),
      const Radius.circular(6),
    );
    final brazoDer = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx + w * 0.22, h * 0.28, w * 0.12, h * 0.34),
      const Radius.circular(6),
    );
    final piernaIzq = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - w * 0.18, h * 0.62, w * 0.14, h * 0.33),
      const Radius.circular(6),
    );
    final piernaDer = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx + w * 0.04, h * 0.62, w * 0.14, h * 0.33),
      const Radius.circular(6),
    );

    if (esExtremidades) {
      for (final r in [brazoIzq, brazoDer, piernaIzq, piernaDer]) {
        canvas.drawRRect(r.inflate(2.2), pHalo);
      }
    }
    for (final r in [brazoIzq, brazoDer, piernaIzq, piernaDer]) {
      canvas.drawRRect(r, esExtremidades ? pActivo : pBase);
      canvas.drawRRect(r, pBorde);
    }

    // Tronco completo (pecho + barriga)
    final tronco = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - w * 0.20, h * 0.27, w * 0.40, h * 0.37),
      const Radius.circular(8),
    );
    canvas.drawRRect(tronco, pBase);

    // Zona Pecho (mitad superior del tronco)
    final rectPecho = RRect.fromRectAndCorners(
      Rect.fromLTWH(cx - w * 0.20, h * 0.27, w * 0.40, h * 0.19),
      topLeft: const Radius.circular(8),
      topRight: const Radius.circular(8),
    );
    if (esPecho) {
      canvas.drawRRect(rectPecho.inflate(2.5), pHalo);
      canvas.drawRRect(rectPecho, pActivo);
      // Costillas sutiles
      final pCostilla = Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx - 3.5, h * 0.36),
          width: 6,
          height: 7,
        ),
        0.5,
        2.2,
        false,
        pCostilla,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx + 3.5, h * 0.36),
          width: 6,
          height: 7,
        ),
        0.4,
        2.2,
        false,
        pCostilla,
      );
    }

    // Zona Barriga (mitad inferior del tronco)
    final rectBarriga = RRect.fromRectAndCorners(
      Rect.fromLTWH(cx - w * 0.20, h * 0.45, w * 0.40, h * 0.19),
      bottomLeft: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    );
    if (esBarriga) {
      canvas.drawRRect(rectBarriga.inflate(2.5), pHalo);
      canvas.drawRRect(rectBarriga, pActivo);
      canvas.drawCircle(
        Offset(cx, h * 0.55),
        1.6,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }

    canvas.drawRRect(tronco, pBorde);

    // Cabeza
    final centroCabeza = Offset(cx, h * 0.15);
    final radioCabeza = w * 0.14;
    if (esCabeza) {
      canvas.drawCircle(centroCabeza, radioCabeza + 3, pHalo);
    }
    canvas.drawCircle(centroCabeza, radioCabeza, esCabeza ? pActivo : pBase);
    canvas.drawCircle(centroCabeza, radioCabeza, pBorde);
  }

  @override
  bool shouldRepaint(covariant _PintorZonaCuerpo oldDelegate) =>
      oldDelegate.zona != zona;
}

/// Escena de cada cromo de «Explora el cuerpo».
const cromosLinterna = {
  'manos-y-pies': 'mano',
  'huesos-articulaciones': 'esqueleto',
  'partes-de-la-celula': 'celula-animal',
};

/// Dibujo de cada cromo de «Carrera de relevos».
const cromosCarrera = {
  'vuela-nada-anda': 'gorrion-rama',
  'formas-de-moverse': 'saltamontes-prado',
  'cuerpo-movimiento': 'murcielago-noche',
};

class IlustracionFicha extends StatelessWidget {
  const IlustracionFicha({super.key, required this.id, this.alto = 68});

  final String id;
  final double alto;

  static const _criaturasConPng = {
    'camello',
    'delfin',
    'pinguino',
    'oso',
    'rana',
    'tucan',
    'pulpo',
    'corazon',
    'pulmones',
    'estomago',
    'cerebro',
    'esqueleto',
    'intestinos',
  };

  @override
  Widget build(BuildContext context) {
    // Si el cromo ya tiene su ilustración, se enseña la misma que en el álbum.
    if (hayCromoWebp(id)) return arteWebp(id, ancho: alto, alto: alto);
    final provisional = cromoProvisional(id, alto);
    if (provisional != null) return provisional;
    // Cromos de «Memoria de las plantas» y «¿Quién soy?».
    switch (id) {
      case 'cada-parte-su-trabajo':
        return IconoParte(id: 'raiz', size: alto);
      case 'pelo-plumas-escamas':
        return DibujoNuevoJuego(id: 'conejo-prado', tamano: alto);
      case 'como-viven-animales':
        return DibujoNuevoJuego(id: 'ardilla-pinar', tamano: alto);
      case 'vertebrados-invertebrados':
        return DibujoNuevoJuego(id: 'arana-tela', tamano: alto);
      // Cromos de «Carrera de relevos».
      case 'vuela-nada-anda':
        return DibujoNuevoJuego(id: 'gorrion-rama', tamano: alto);
      case 'formas-de-moverse':
        return DibujoNuevoJuego(id: 'saltamontes-prado', tamano: alto);
      case 'cuerpo-movimiento':
        return DibujoNuevoJuego(id: 'murcielago-noche', tamano: alto);
      // Cromos de «Explora el cuerpo».
      case 'manos-y-pies' || 'huesos-articulaciones' || 'partes-de-la-celula':
        return MiniaturaLinterna(dibujo: cromosLinterna[id]!, alto: alto);
      // Cromos de «La película de la planta» y «La planta a oscuras».
      case 'semilla-brote-planta' ||
          'ciclo-de-la-planta' ||
          'de-semilla-a-semilla':
        return MiniaturaPelicula(cromo: id, alto: alto);
      case 'planta-y-luz' || 'crece-hacia-la-luz' || 'hoja-fabrica':
        return MiniaturaOscuras(cromo: id, alto: alto);
    }
    // Cromos de «¿Cómo me siento?».
    final emocion = switch (id) {
      'emociones' => 'alegria',
      'nombrar-emociones' => 'nervios',
      'empatia' => 'verguenza',
      _ => null,
    };
    if (emocion != null) return DibujoEmocion(id: emocion, tamano: alto);
    // Cromos de «Cuida la reserva».
    if (id == 'menos-plasticos') {
      return DibujoResiduo(id: 'botella', tamano: alto);
    }
    if (id == 'separar-residuos') {
      return DibujoContenedor(id: 'amarillo', tamano: alto);
    }
    if (id == 'especies-amenazadas') {
      return DibujoNuevoJuego(id: 'lince-cazador', tamano: alto);
    }
    if (id == 'claro-bosque') {
      return SizedBox(
        width: alto * 1.3,
        height: alto,
        child: const DibujoEcosistema(),
      );
    }
    if (_criaturasConPng.contains(id)) {
      return SizedBox(
        width: alto,
        height: alto,
        child: FittedBox(child: Criatura(id: id)),
      );
    }
    // Cromos de los aparatos: el órgano que los representa.
    if (id == 'aparato-circulatorio') {
      return IconoOrgano(id: 'corazon', size: alto);
    }
    if (id == 'aparato-respiratorio') {
      return IconoOrgano(id: 'pulmones', size: alto);
    }
    if (id == 'sistema-nervioso') {
      return IconoOrgano(id: 'cerebro', size: alto);
    }
    if (id == 'semilla') {
      return SizedBox(
        width: alto,
        height: alto,
        child: const FittedBox(
          child: DibujoSemilla(estado: 'brote', compacto: true),
        ),
      );
    }
    if (const {'raiz', 'tallo', 'hoja', 'flor', 'fruto'}.contains(id)) {
      return IconoParte(id: id, size: alto);
    }
    if (id == 'celula' || id == 'una-vida' || id == 'etapas-vida') {
      final pasoId = switch (id) {
        'celula' => 'celulas',
        'una-vida' => 'utero',
        _ => 'bebe',
      };
      return DibujoPasoVida(id: pasoId, tamano: alto);
    }
    if (id == 'huevo' || id == 'renacuajo' || id == 'mariposa') {
      return DibujoNacimiento(id: id, tamano: alto);
    }
    if (plantasEntorno.contains(id)) return DibujoPlanta(id: id, tamano: alto);
    if (id == 'sentidos') {
      return DibujoSentido(id: 'ojos', tamano: alto);
    }
    if (id == 'avisos') return DibujoSentido(id: 'timbre', tamano: alto);
    if (id == 'reflejo') return DibujoSentido(id: 'cazuela', tamano: alto);
    if (idsNuevosJuegos.contains(id)) {
      return DibujoNuevoJuego(id: id, tamano: alto);
    }
    if (cromosVivo.containsKey(id)) return DibujoVivo(id: id, tamano: alto);
    if (cromosPlato.containsKey(id)) return DibujoPlato(id: id, tamano: alto);
    if (id == 'dientes') return IconoParada(id: 'boca', tamano: alto);
    if (id == 'aparato-digestivo') {
      return IconoParada(id: 'aparato', tamano: alto);
    }
    if (id == 'nutrientes') {
      return Container(
        width: alto,
        height: alto,
        decoration: BoxDecoration(
          color: context.coloresNaturales.superficie(const Color(0xFFFFF7F0)),
          borderRadius: BorderRadius.circular(alto * .28),
          border: Border.all(
            color: context.coloresNaturales.borde(const Color(0xFFF5C59A)),
            width: 2,
          ),
        ),
        child: DibujoBocado(estado: 'nutrientes', tamano: alto),
      );
    }
    final (icono, color, fondo) = switch (id) {
      'huerto' => (
        Icons.grass_rounded,
        const Color(0xFF8B5A2B),
        const Color(0xFFF3E8D2),
      ),
      'fotosintesis' => (
        Icons.wb_sunny_rounded,
        const Color(0xFFD97706),
        const Color(0xFFFEF3C7),
      ),
      'higiene' => (
        Icons.clean_hands_rounded,
        const Color(0xFF0284C7),
        const Color(0xFFE0F2FE),
      ),
      'descanso' => (
        Icons.bedtime_rounded,
        const Color(0xFF6366F1),
        const Color(0xFFEEF2FF),
      ),
      'cuidar-sentidos' => (
        Icons.hearing_rounded,
        const Color(0xFFDB2777),
        const Color(0xFFFCE7F3),
      ),
      _ => (
        Icons.auto_awesome_rounded,
        const Color(0xFF2F6B4F),
        const Color(0xFFE5F2EB),
      ),
    };
    return Container(
      width: alto,
      height: alto,
      decoration: BoxDecoration(
        color: context.coloresNaturales.superficie(fondo),
        shape: BoxShape.circle,
        border: Border.all(
          color: context.coloresNaturales.borde(color.withValues(alpha: 0.35)),
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: id.isEmpty
          ? Icon(
              icono,
              size: alto * 0.54,
              color: context.coloresNaturales.contenido(color),
            )
          : CustomPaint(
              size: Size.square(alto * 0.68),
              painter: PintorFichaEspecial(id: id, color: color),
            ),
    );
  }
}
