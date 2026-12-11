import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/idiomas/idioma.dart';
import 'package:naturalmente/modelo/zona.dart';
import 'package:naturalmente/ui/cuerpo_atlas.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:naturalmente/ui/explorar/mapa_explorar.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/tema.dart';
import 'package:naturalmente/ui/texto.dart';

part 'laboratorio/cuerpo.dart';
part 'laboratorio/invernadero.dart';
part 'laboratorio/reserva.dart';

class LaboratorioZonaPage extends StatelessWidget {
  const LaboratorioZonaPage({required this.zona, super.key});

  final Zona zona;

  @override
  Widget build(BuildContext context) {
    final (titulo, colorFondo, colorAcento) = switch (zona.id) {
      'reserva' => (
        'Expedición Día y Noche',
        const Color(0xFF0F172A),
        const Color(0xFF34D399),
      ),
      'invernadero' => (
        'Simulador de fotosíntesis',
        const Color(0xFFF0FDF4),
        const Color(0xFF16A34A),
      ),
      _ => (
        'Escáner de Rayos X en Vivo',
        const Color(0xFFF8FAFC),
        const Color(0xFF0284C7),
      ),
    };

    final esReserva = zona.id == 'reserva';

    return Scaffold(
      backgroundColor: context.coloresNaturales.superficie(colorFondo),
      appBar: AppBar(
        backgroundColor: context.coloresNaturales.superficie(
          esReserva ? const Color(0xFF1E293B) : Colors.white,
        ),
        foregroundColor: context.coloresNaturales.contenido(
          esReserva ? Colors.white : const Color(0xFF0F172A),
        ),
        iconTheme: IconThemeData(
          color: context.coloresNaturales.contenido(
            esReserva ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        elevation: 0,
        title: Row(
          children: [
            Icon(switch (zona.id) {
              'reserva' => Icons.flashlight_on_rounded,
              'invernadero' => Icons.biotech_rounded,
              _ => Icons.monitor_heart_rounded,
            }, color: context.coloresNaturales.contenido(colorAcento)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.tr(titulo),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    esReserva ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: switch (zona.id) {
              'reserva' => const _SimuladorLinternaReserva(),
              'invernadero' => const _SimuladorFotosintesis(),
              _ => const _LaboratorioRayosX(),
            },
          ),
        ),
      ),
    );
  }
}

class _BotonControlLaboratorio extends StatelessWidget {
  const _BotonControlLaboratorio({
    required this.icono,
    required this.etiqueta,
    required this.activo,
    required this.colorActivo,
    required this.alPulsar,
    super.key,
  });

  final IconData icono;
  final String etiqueta;
  final bool activo;
  final Color colorActivo;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.coloresNaturales.superficie(
        activo ? colorActivo : const Color(0xFFF1F5F9),
      ),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: alPulsar,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icono,
                size: 20,
                color: context.coloresNaturales.contenido(
                  activo ? Colors.white : const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                etiqueta,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: context.coloresNaturales.contenido(
                    activo ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TarjetaAccesoLaboratorio extends StatelessWidget {
  const TarjetaAccesoLaboratorio({required this.zona, super.key});

  final Zona zona;

  @override
  Widget build(BuildContext context) {
    final (
      titulo,
      subtitulo,
      icono,
      colorFondo,
      colorBorde,
      colorTexto,
    ) = switch (zona.id) {
      'reserva' => (
        'Expedición Nocturna con Linterna',
        'Explora el bosque, el río dulce, las dunas y el océano con tu linterna científica.',
        Icons.flashlight_on_rounded,
        const Color(0xFF0F172A),
        const Color(0xFF10B981),
        Colors.white,
      ),
      'invernadero' => (
        'Simulador de Fotosíntesis en Vivo',
        'Controla el sol, el riego y el CO₂ para fabricar savia elaborada y oxígeno.',
        Icons.wb_sunny_rounded,
        const Color(0xFFECFDF5),
        const Color(0xFF16A34A),
        const Color(0xFF064E3B),
      ),
      _ => (
        'Escáner Anatómico de Rayos X',
        'Desliza la lente de rayos X por los 8 órganos y sistemas del cuerpo en vivo.',
        Icons.biotech_rounded,
        const Color(0xFFF0F9FF),
        const Color(0xFF0284C7),
        const Color(0xFF0C4A6E),
      ),
    };

    return Material(
      color: context.coloresNaturales.superficie(colorFondo),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: Key('laboratorio-${zona.id}'),
        onTap: () {
          context.sonidoSeleccion();
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LaboratorioZonaPage(zona: zona),
            ),
          );
        },
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: context.coloresNaturales.borde(colorBorde),
              width: 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: context.coloresNaturales.sombra(
                  colorBorde.withValues(alpha: 0.22),
                ),
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: context.coloresNaturales.superficie(
                    colorBorde.withValues(alpha: 0.2),
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: context.coloresNaturales.borde(colorBorde),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  icono,
                  color: context.coloresNaturales.contenido(colorBorde),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.coloresNaturales.superficie(
                              colorBorde,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Texto(
                            'LABORATORIO',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: context.coloresNaturales.contenido(
                                Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Texto(
                      titulo,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: context.coloresNaturales.contenido(colorTexto),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Texto(
                      subtitulo,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.coloresNaturales.contenido(
                          colorTexto.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18,
                color: context.coloresNaturales.contenido(colorBorde),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
