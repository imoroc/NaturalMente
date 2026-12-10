/// Recorrido común de los 30 juegos: abre cada página y juega un nivel
/// pulsando las respuestas correctas. Lo usan las pruebas de cierre y la de
/// preguntas sin pistas.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/dia_natu.dart';
import 'package:naturalmente/modelo/oscuras.dart';
import 'package:naturalmente/reglas/digestion.dart';
import 'package:naturalmente/ui/digestion.dart';
import 'package:naturalmente/ui/dibujos_huerto.dart';
import 'package:naturalmente/ui/ecosistema.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/herbario.dart';
import 'package:naturalmente/ui/juego.dart';
import 'package:naturalmente/ui/nacimiento.dart';
import 'package:naturalmente/ui/rescate.dart';
import 'package:naturalmente/ui/carrera.dart';
import 'package:naturalmente/ui/linterna.dart';
import 'package:naturalmente/ui/oscuras.dart';
import 'package:naturalmente/ui/germinacion.dart';
import 'package:naturalmente/reglas/germinacion.dart';
import 'package:naturalmente/ui/pelicula.dart';
import 'package:naturalmente/ui/adivinanza.dart';
import 'package:naturalmente/ui/cuidados.dart';
import 'package:naturalmente/ui/dia_natu.dart';
import 'package:naturalmente/ui/circulacion.dart';
import 'package:naturalmente/ui/savia.dart';
import 'package:naturalmente/ui/sentidos.dart';
import 'package:naturalmente/ui/respiracion.dart';
import 'package:naturalmente/ui/vivo.dart';
import 'package:naturalmente/ui/memoria.dart';

/// Se llama justo antes de pulsar cada clave; la prueba de pistas lo usa para
/// mirar lo que hay en pantalla en ese momento.
void Function(WidgetTester tester, String clave)? antesDeTocar;

Widget paginaJuego(Actividad actividad) => switch (actividad.tipo) {
  'herbario' => HerbarioPage(actividad: actividad),
  'nacimiento' => NacimientoPage(actividad: actividad),
  'viaje' => ViajePage(actividad: actividad),
  'ecosistema' => EcosistemaPage(actividad: actividad),
  'rescate' => RescatePage(actividad: actividad),
  'carrera' => CarreraPage(actividad: actividad),
  'linterna' => LinternaPage(actividad: actividad),
  'pelicula' => PeliculaPage(actividad: actividad),
  'oscuras' => OscurasPage(actividad: actividad),
  'germinacion' => GerminacionPage(actividad: actividad),
  'memoria' => MemoriaPage(actividad: actividad),
  'adivinanza' => AdivinanzaPage(actividad: actividad),
  'vivo' => VivoPage(actividad: actividad),
  'respiracion' => RespiracionPage(actividad: actividad),
  'cuidados' => CuidadosPage(actividad: actividad),
  'dia' => DiaNatuPage(actividad: actividad),
  'circulacion' => CirculacionPage(actividad: actividad),
  'savia' => SaviaPage(actividad: actividad),
  'sentidos' => SentidosPage(actividad: actividad),
  _ => JuegoPage(actividad: actividad),
};

Future<void> tocarClave(WidgetTester tester, String clave) async {
  final finder = find.byKey(Key(clave));
  if (finder.evaluate().isEmpty && clave.startsWith('paso-')) {
    await tester.scrollUntilVisible(
      finder,
      140,
      scrollable: find.byType(Scrollable).last,
    );
  }
  expect(finder, findsOneWidget, reason: 'Falta $clave');
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  antesDeTocar?.call(tester, clave);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _comprobarWebp(
  WidgetTester tester,
  String ruta, {
  Finder? dentroDe,
}) async {
  final contexto = tester.element(find.byType(Scaffold).first);
  final recurso = AssetImage(ruta);
  await tester.runAsync(() => precacheImage(recurso, contexto));
  await tester.pumpAndSettle();
  final imagen = find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == ruta,
  );
  expect(
    dentroDe == null ? imagen : find.descendant(of: dentroDe, matching: imagen),
    findsWidgets,
    reason: ruta,
  );
}

Future<void> jugarNivel(
  WidgetTester tester,
  Actividad actividad,
  String nivelId,
) async {
  switch (actividad.tipo) {
    case 'lugar':
      final nivel = actividad.nivelesLugar.firstWhere((n) => n.id == nivelId);
      for (final reto in nivel.retos) {
        final especie = reto.id;
        final dieta = reto.respuesta.replaceFirst('dieta-', '');
        final vistas = switch ((actividad.id, nivelId)) {
          ('dieta', 'facil') => [
            'dieta-$especie-radiografia',
            'dieta-$dieta-menu',
            'dieta-$dieta-mandibula',
          ],
          ('dieta', 'medio') => [
            'dieta-$especie-pico',
            'dieta-$especie-pata',
            'dieta-$especie-comida',
          ],
          ('dieta', 'dificil') => [
            'dieta-$especie-huella',
            'dieta-$especie-pata',
            'dieta-$especie-rastro',
          ],
          ('grupos', 'facil' || 'medio') => [
            'grupos-$especie-rayos-x',
            'grupos-piel-${switch (especie) {
              'caballo-prado' || 'murcielago-cueva' => 'pelo',
              'gorrion-rama' || 'ciguena-nido' => 'plumas',
              'lagartija-sol' => 'escamas',
              'triton-charca' || 'salamandra-musgo' => 'humeda',
              'atun-oceano' => 'escamas-pez',
              'caballito-mar' => 'placas',
              'escarabajo-corteza' => 'coraza',
              'cangrejo-rio' => 'caparazon',
              _ => 'blanda',
            }}',
            'grupos-$especie-contar',
          ],
          ('polinizacion', 'facil') => [
            especie == 'ovario-flor'
                ? 'polinizacion-manzano-flor-detalle'
                : 'polinizacion-$especie-posicion',
            'polinizacion-$especie-funcion',
            'polinizacion-${especie == 'saco-polinico' ? 'antena-polen' : especie}-fruto',
          ],
          ('polinizacion', 'medio') => [
            'polinizacion-medio-viento',
            'polinizacion-medio-agua',
            especie == 'cereza-pajaro' || especie == 'bellota-ardilla'
                ? 'polinizacion-$especie-animal'
                : 'polinizacion-medio-animal',
          ],
          ('polinizacion', 'dificil') => [
            'polinizacion-$especie-corte',
            'polinizacion-$especie-detalle',
            'polinizacion-$especie-habitat',
          ],
          ('estaciones', 'facil') => [
            'estaciones-$especie-primavera',
            'estaciones-$especie-otono',
            'estaciones-$especie-invierno',
          ],
          ('estaciones', 'medio') => [
            'estaciones-$especie-hoja',
            'estaciones-$especie-calor',
            'estaciones-$especie-frio',
          ],
          ('estaciones', 'dificil') => [
            null,
            'estaciones-$especie-corteza',
            switch (especie) {
              'hayedo-niebla' => 'estaciones-haya-otono-invierno',
              'robledal-humedo' => 'estaciones-roble-bosque-invierno',
              _ => 'estaciones-$especie-estacion-critica',
            },
          ],
          _ => const <String>[],
        };
        for (final (modo, archivo) in vistas.indexed) {
          final lupa = 'lupa-$especie-$modo';
          if (archivo != null) {
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/lupa/$archivo.webp',
              dentroDe: find.byKey(Key(lupa)),
            );
          }
          await tocarClave(tester, lupa);
        }
        if (actividad.id == 'huerta' && nivelId == 'medio') {
          await tocarClave(tester, 'abrir-alimento');
          await _comprobarWebp(
            tester,
            especie == 'patata'
                ? 'assets/ilustraciones/vivero/patata-pieza-trozo-ojo.webp'
                : 'assets/ilustraciones/plantas/huerto-$especie-dentro.webp',
          );
        }
        // En el Difícil, antes de la parte, se busca la planta.
        if (actividad.id == 'huerta' && nivelId == 'dificil') {
          await tocarClave(tester, 'planta-${reto.id}');
        }
        if (actividad.id == 'huerta') {
          final tablero = find.byKey(Key('planta-huerto-$especie'));
          await _comprobarWebp(
            tester,
            'assets/ilustraciones/huerto/suelo.webp',
            dentroDe: tablero,
          );
          for (final parte in capasPlantaHuerto(especie)) {
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/huerto/$especie-${parte?.name ?? 'base'}.webp',
              dentroDe: tablero,
            );
          }
        }
        await tocarClave(tester, 'sitio-${reto.respuesta}');
        if (nivel.preguntaAdaptacion && reto.adaptacion != null) {
          expect(find.byType(FinJuego), findsNothing);
          await tocarClave(
            tester,
            'adaptacion-${reto.id}-${reto.adaptacion!.respuesta}',
          );
        }
      }
    case 'orden':
      final nivel = actividad.nivelesLugar.firstWhere((n) => n.id == nivelId);
      for (final paso
          in nivel.respuesta.isNotEmpty
              ? nivel.respuesta
              : actividad.respuesta) {
        await tocarClave(tester, 'paso-$paso');
      }
      await tocarClave(tester, 'comprobar');
      if (nivel.preguntaFinal != null) {
        expect(find.byType(FinJuego), findsNothing);
        await tocarClave(
          tester,
          'final-${actividad.id}-${nivel.preguntaFinal!.respuesta}',
        );
      }
    case 'herbario':
      final herbario = actividad.herbario!;
      final nivel = herbario.niveles.firstWhere((n) => n.id == nivelId);
      for (final parte in nivel.partes) {
        await tocarClave(tester, 'pieza-$parte');
        await tocarClave(tester, 'destino-$parte');
      }
      if (nivel.preguntaFunciones) {
        expect(find.byType(FinJuego), findsNothing);
        for (final parte in nivel.partes) {
          await tocarClave(
            tester,
            'funcion-$parte-${herbario.parte(parte).pregunta.respuesta}',
          );
        }
      }
    case 'nacimiento':
      final nacimiento = actividad.nacimiento!;
      final nivel = nacimiento.niveles.firstWhere((n) => n.id == nivelId);
      if (nivel.animales.isNotEmpty) {
        for (final animal in nivel.animales) {
          await tocarClave(tester, 'animal-$animal');
          await tocarClave(
            tester,
            'nido-${nacimiento.animal(animal).respuesta}',
          );
        }
      }
      // Medio: cada cría con su adulto y, después, el ciclo.
      for (final pareja in nivel.parejas) {
        await tocarClave(tester, 'cria-${pareja.id}');
        await tocarClave(tester, 'adulto-${pareja.adulto.id}');
        expect(find.byType(FinJuego), findsNothing);
      }
      for (final ciclo in nivel.ciclos) {
        for (final paso in ciclo.respuesta) {
          await tocarClave(tester, 'paso-$paso');
        }
        await tocarClave(tester, 'comprobar-ciclo');
        expect(find.byType(FinJuego), findsNothing);
        await tocarClave(
          tester,
          'respuesta-${ciclo.id}-${ciclo.pregunta.respuesta}',
        );
      }
      // Difícil: el desarrollo de cada animal y, después, cómo nace.
      for (final desarrollo in nivel.desarrollos) {
        if (desarrollo.id == 'saltamontes') {
          await _comprobarWebp(
            tester,
            'assets/ilustraciones/retos/saltamontes-prado.webp',
          );
        }
        await tocarClave(tester, 'tipo-${desarrollo.id}-${desarrollo.tipo}');
        expect(find.byType(FinJuego), findsNothing);
      }
      for (final ser in nivel.seres) {
        await tocarClave(tester, 'animal-${ser.id}');
        await tocarClave(tester, 'nido-${ser.respuesta}');
      }
    case 'viaje':
      final nivel = actividad.viaje!.niveles.firstWhere((n) => n.id == nivelId);
      for (final parada in nivel.paradas) {
        await tocarClave(tester, 'destino-${parada.id}');
        if (parada.id == 'boca' && nivel.masticar) {
          for (var i = 0; i < mordiscosNecesarios; i++) {
            await tocarClave(tester, 'masticar');
          }
        }
        if (parada.pregunta != null) {
          await tocarClave(
            tester,
            'respuesta-${parada.id}-${parada.pregunta!.respuesta}',
          );
        }
      }
      if (nivel.preguntaFinal != null) {
        expect(find.byType(FinJuego), findsNothing);
        await tocarClave(
          tester,
          'respuesta-final-${nivel.preguntaFinal!.respuesta}',
        );
      }
    case 'ecosistema':
      final nivel = actividad.ecosistema!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      final fondo = switch (nivelId) {
        'facil' => 'fondo',
        'medio' => 'red',
        _ => 'equilibrio',
      };
      if (nivelId != 'dificil') {
        await _comprobarWebp(tester, 'assets/ilustraciones/claro/$fondo.webp');
      }
      for (final visita in nivel.visitas) {
        for (final necesidad in visita.necesidades) {
          await tocarClave(tester, 'recurso-${necesidad.recurso}');
        }
      }
      for (final relacion in nivel.relaciones.where((r) => r.necesaria)) {
        // Tocar el alimento solo lo elige; la flecha se evalúa al tocar
        // a quien se lo come.
        await tocarClave(tester, 'nodo-${relacion.de}');
        await tocarClave(tester, 'nodo-${relacion.a}');
      }
      for (final suceso in nivel.sucesos) {
        if (suceso.id == 'sequia') {
          await _comprobarWebp(
            tester,
            'assets/ilustraciones/claro/suceso-sequia.webp',
          );
        }
        for (final prediccion in suceso.predicciones) {
          await tocarClave(tester, 'tendencia-${prediccion.respuesta}');
        }
        await tocarClave(tester, 'eco-siguiente-suceso');
      }
    case 'vivo':
      final nivel = actividad.vivo!.niveles.firstWhere((n) => n.id == nivelId);
      if (nivelId == 'facil') {
        final parque = find.byKey(const Key('vivo-parque'));
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/vivo/parque.webp',
          dentroDe: parque,
        );
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/vivo/parque-charco.webp',
          dentroDe: parque,
        );
        final tiempo = find.byKey(const Key('vivo-tiempo'));
        await tester.ensureVisible(tiempo);
        final control = tester.getRect(tiempo);
        await tester.tapAt(control.centerRight.translate(-20, 0));
        await tester.pumpAndSettle();
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/vivo/parque-huevos.webp',
          dentroDe: parque,
        );
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/germinacion/plantula.webp',
          dentroDe: parque,
        );
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/retos/cerezo-flor.webp',
          dentroDe: parque,
        );
      }
      for (final e in nivel.elementos.where((e) => e.vivo)) {
        await tocarClave(tester, 'parque-${e.id}');
      }
      // Los casos de Medio salen barajados: se responde al que está en la mesa.
      for (var i = 0; i < nivel.casos.length; i++) {
        final caso = nivel.casos.firstWhere(
          (c) => find.byKey(ValueKey('mesa-${c.id}')).evaluate().isNotEmpty,
        );
        await tocarClave(
          tester,
          caso.vivo ? 'veredicto-vivo' : 'veredicto-no-vivo',
        );
      }
      for (final muestra in nivel.muestras) {
        final visor = find.byKey(const Key('vivo-microscopio'));
        final ruta = 'assets/ilustraciones/vivo/microscopio-${muestra.id}';
        await _comprobarWebp(tester, '$ruta-10.webp', dentroDe: visor);
        final ampliar = find.descendant(
          of: find.byKey(const Key('vivo-aumento')),
          matching: find.text('×100'),
        );
        await tester.ensureVisible(ampliar);
        await tester.tap(ampliar);
        await tester.pumpAndSettle();
        await _comprobarWebp(tester, '$ruta-100.webp', dentroDe: visor);
        await tocarClave(tester, 'observar-alimento');
        final icono = switch (muestra.alimento) {
          'come' => 'reino-animales',
          '' => 'alimento-ninguno',
          final tipo => 'alimento-$tipo',
        };
        await _comprobarWebp(tester, 'assets/ilustraciones/vivo/$icono.webp');
        await tocarClave(tester, 'reino-${muestra.reino}');
      }
    case 'dia':
      final nivel = actividad.dia!.niveles.firstWhere((n) => n.id == nivelId);
      final elegidas = <OpcionDia>[];
      for (final paso in nivel.pasos) {
        switch (paso.tipo) {
          case 'momento':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/habitos/escena-${paso.momento}.webp',
            );
            final mejor = paso.opciones.firstWhere((o) => o.mejor);
            elegidas.add(mejor);
            await tocarClave(tester, 'opcion-${mejor.id}');
          case 'repaso':
            final buena = elegidas.reduce(
              (a, b) =>
                  (b.efectos[paso.medidor] ?? 0) >
                      (a.efectos[paso.medidor] ?? 0)
                  ? b
                  : a,
            );
            await tocarClave(tester, 'repaso-${buena.id}');
          case 'tarde':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/habitos/escena-cole.webp',
            );
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/habitos/jugar-parque.webp',
            );
            // Lo mínimo de cada regla y el resto con bloques libres.
            var quedan = paso.minutos;
            for (final regla in paso.reglas.where((r) => r.min != null)) {
              final b = paso.bloques.firstWhere((b) => b.tipo == regla.tipo);
              for (var m = 0; m < regla.min!; m += b.minutos) {
                await tocarClave(tester, 'bloque-${b.id}');
                quedan -= b.minutos;
              }
            }
            final libre = paso.bloques.firstWhere((b) => b.tipo == 'otro');
            for (; quedan > 0; quedan -= libre.minutos) {
              await tocarClave(tester, 'bloque-${libre.id}');
            }
            await tocarClave(tester, 'vivir-tarde');
          case 'dormir':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/habitos/reloj-dormir.webp',
            );
            final despertar = horaDecimal(paso.despertar);
            var acostarse = horaDecimal(paso.hasta) - 1;
            while (24 - acostarse + despertar < paso.horasMin) {
              await tocarClave(tester, 'dormir-antes');
              acostarse -= .5;
            }
            await tocarClave(tester, 'a-dormir');
          case 'diario':
            for (final e in paso.entradas.where((e) => e.causa)) {
              await tocarClave(tester, 'entrada-${e.id}');
            }
          case 'semana':
            for (var i = 0; i < 3; i++) {
              await tocarClave(tester, 'acostarse-menos');
              await tocarClave(tester, 'actividad-mas');
            }
            for (var i = 0; i < 4; i++) {
              await tocarClave(tester, 'pantallas-menos');
            }
            await tocarClave(tester, 'probar-semana');
        }
      }
    case 'cuidados':
      final nivel = actividad.cuidados!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final reto in nivel.retos) {
        final buenos = reto.objetos.where((o) => o.correcto);
        switch (reto.tipo) {
          case 'buscar':
            for (final id in const [
              'manos',
              'pomo',
              'panuelo',
              'balon',
              'toalla',
            ]) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/defensas/$id.webp',
              );
            }
            for (final o in buenos) {
              await tocarClave(tester, 'objeto-${o.id}');
            }
          case 'cazar':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/defensas/microbio.webp',
            );
            for (final o in buenos) {
              await tocarClave(tester, 'celula-${o.id}');
            }
          case 'taponar':
            for (final id in const ['corte-piel', 'plaqueta']) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/defensas/$id.webp',
              );
            }
            for (var i = 0; i < reto.huecos; i++) {
              await tocarClave(tester, 'pieza-${buenos.first.id}');
            }
          case 'lavar':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/defensas/lavabo.webp',
            );
            final jabon = reto.opciones.firstWhere((o) => o.quita >= 1);
            await tocarClave(tester, 'herramienta-${jabon.id}');
            for (var i = 0; i < reto.frotes; i++) {
              await tocarClave(tester, 'frotar');
            }
          case 'elegir' || 'predecir':
            if (const [
              'estornudo',
              'panuelo',
              'herida',
              'costra',
              'vacuna',
            ].contains(reto.escena)) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/defensas/${reto.escena}.webp',
              );
            }
            final buena = reto.opciones.firstWhere((o) => o.correcta);
            await tocarClave(tester, 'opcion-${buena.id}');
          case 'medidas':
            for (final m
                in reto.medidas.where((m) => m.sirve).take(reto.maxMedidas)) {
              await tocarClave(tester, 'medida-${m.id}');
            }
            await tocarClave(tester, 'contagio-empezar');
          case 'vacunas':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/defensas/alumno-sano.webp',
            );
            // Se vacuna a quienes rodean la mesa por donde llega el virus.
            final clase = nivel.clase!;
            final f0 = clase.cero ~/ clase.columnas;
            final c0 = clase.cero % clase.columnas;
            for (var i = 0; i < clase.total; i++) {
              final df = (i ~/ clase.columnas - f0).abs();
              final dc = (i % clase.columnas - c0).abs();
              if (i != clase.cero && df <= 1 && dc <= 1) {
                await tocarClave(tester, 'alumno-$i');
              }
            }
            await tocarClave(tester, 'contagio-empezar');
          case 'emergencia':
            // Proteger, avisar y socorrer en orden; marcar el número (no se
            // evalúa), llamar y decir lo que hace falta.
            for (final paso in reto.pasos) {
              await tocarClave(tester, 'pas-${paso.id}');
            }
            for (final cifra in reto.numero.split('')) {
              await tocarClave(tester, 'tecla-$cifra');
            }
            await tocarClave(tester, 'tecla-llamar');
            final buena = reto.opciones.firstWhere((o) => o.correcta);
            await tocarClave(tester, 'opcion-${buena.id}');
        }
      }
    case 'respiracion':
      final nivel = actividad.respiracion!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      await _comprobarWebp(
        tester,
        'assets/ilustraciones/retos/resp-pulmones.webp',
      );
      if (nivelId == 'dificil') {
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/retos/forma-piel-pulmones.webp',
        );
      }
      // Los animales salen barajados: se responde al que está en la mesa.
      for (var i = 0; i < nivel.animales.length; i++) {
        final animal = nivel.animales.firstWhere(
          (a) => find.byKey(ValueKey('mesa-${a.id}')).evaluate().isNotEmpty,
        );
        if (animal.id == 'ballena' || animal.id == 'tortuga-marina') {
          await _comprobarWebp(
            tester,
            'assets/ilustraciones/retos/${animal.id}.webp',
          );
        }
        await _comprobarWebp(
          tester,
          animal.id == 'trucha-arroyo'
              ? 'assets/ilustraciones/retos/resp-branquias.webp'
              : 'assets/ilustraciones/lupa/respira-${animal.id}.webp',
        );
        await tocarClave(tester, 'forma-${animal.forma}');
      }
    case 'rescate':
      final nivel = actividad.rescate!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      if (nivel.objetos.isNotEmpty) {
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/reserva/bosque-rio.webp',
        );
      }
      for (final objeto in nivel.objetos.where((o) => o.basura)) {
        await tocarClave(tester, 'objeto-${objeto.id}');
      }
      for (final residuo in nivel.residuos) {
        await tocarClave(tester, 'contenedor-${residuo.contenedor}');
      }
      for (final especie in nivel.especies) {
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/reserva/mapa-${especie.habitat}.webp',
        );
        for (final amenaza in especie.amenazas) {
          await _comprobarWebp(
            tester,
            'assets/ilustraciones/reserva/guarda-${amenaza.id}.webp',
          );
          await tocarClave(tester, 'mapa-${amenaza.id}');
        }
        expect(find.byType(FinJuego), findsNothing);
        for (final medida in especie.medidas) {
          await _comprobarWebp(
            tester,
            medida.id == 'conejos'
                ? 'assets/ilustraciones/animales-sin-fondo/conejo.webp'
                : 'assets/ilustraciones/reserva/guarda-${medida.id}.webp',
            dentroDe: find.byKey(Key('medida-${medida.id}')),
          );
        }
        for (final amenaza in especie.amenazas) {
          // Se elige la medida y se toca su amenaza: avanza sin «Continuar».
          await tocarClave(tester, 'medida-${amenaza.medida}');
          await tocarClave(tester, 'mapa-${amenaza.id}');
          if (amenaza == especie.amenazas.first && amenaza.id == 'presa') {
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/reserva/guarda-presa-escala.webp',
              dentroDe: find.byKey(const Key('mapa-presa')),
            );
          }
        }
      }
    case 'linterna':
      final nivel = actividad.linterna!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final escena in nivel.escenas) {
        final arte = escena.brazo
            ? const ['brazo-superior', 'brazo-antebrazo', 'biceps', 'triceps']
            : [escena.dibujo];
        for (final id in arte) {
          await _comprobarWebp(tester, 'assets/ilustraciones/cuerpo/$id.webp');
        }
        for (final objetivo in escena.objetivos) {
          expect(find.byType(FinJuego), findsNothing);
          // En el brazo, algunas partes se buscan con el brazo doblado o
          // estirado: moverlo no se evalúa.
          final postura = objetivo.postura;
          if (postura.isNotEmpty &&
              tester
                      .widget<FilledButton>(find.byKey(Key('brazo-$postura')))
                      .onPressed !=
                  null) {
            await tocarClave(tester, 'brazo-$postura');
          }
          await tocarClave(tester, 'zona-${objetivo.id}-0');
        }
        final pregunta = escena.pregunta;
        if (pregunta != null) {
          await tocarClave(tester, 'opcion-${pregunta.respuesta}');
        }
        // Al terminar una escena se pasa sola a la siguiente.
      }
    case 'pelicula':
      final nivel = actividad.pelicula!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      // Al acabar cada rollo se proyecta la película y se pasa solo al
      // siguiente.
      for (final rollo in nivel.rollos) {
        if (rollo.vivero) {
          expect(find.byType(FinJuego), findsNothing);
          await _comprobarWebp(
            tester,
            'assets/ilustraciones/vivero/${rollo.planta}-madre.webp',
          );
          await _comprobarWebp(
            tester,
            'assets/ilustraciones/vivero/${rollo.planta}-pieza-${rollo.respuesta}.webp',
          );
          await tocarClave(tester, 'trozo-${rollo.respuesta}');
        }
        for (final fotograma in rollo.fotogramas) {
          final carta = rollo.carta(fotograma.id);
          if (!rollo.vivero && carta != null) {
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/pelicula/${rollo.planta}-${carta.fase}.webp',
            );
          }
          expect(find.byType(FinJuego), findsNothing);
          await tocarClave(tester, 'carta-${fotograma.id}');
        }
      }
      final pregunta = nivel.preguntaFinal;
      if (pregunta != null) {
        expect(find.byType(FinJuego), findsNothing);
        await tocarClave(tester, 'opcion-${pregunta.respuesta}');
      }
    case 'oscuras':
      final nivel = actividad.oscuras!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final reto in nivel.retos) {
        expect(find.byType(FinJuego), findsNothing);
        switch (reto.tipo) {
          case 'colocar':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/luz/cuarto.webp',
            );
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/luz/regadera.webp',
            );
            for (final (maceta, sitio) in const [
              ('a', 'ventana'),
              ('b', 'armario'),
            ]) {
              await tocarClave(tester, 'maceta-$maceta');
              await tocarClave(tester, 'sitio-$sitio');
            }
            for (final maceta in const ['a', 'b']) {
              await tocarClave(tester, 'regadera');
              await tocarClave(tester, 'maceta-$maceta');
            }
            await tocarClave(tester, 'luz-empezar');
          case 'crecer':
            for (var d = 0; d < reto.dias; d++) {
              await tocarClave(tester, 'dia-mas');
              final dia = d + 1;
              if (const [2, 5, 8, 10].contains(dia)) {
                for (final luz in const ['luz', 'oscuras']) {
                  await _comprobarWebp(
                    tester,
                    'assets/ilustraciones/luz/judia-$luz-$dia.webp',
                  );
                }
              }
            }
            await tocarClave(tester, 'luz-seguir');
          case 'camino':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/luz/caja-laberinto.webp',
            );
            for (final MapEntry(:key, :value) in huecosDelTallo(
              reto.caja!,
            ).entries) {
              await tocarClave(tester, 'hueco-$key-$value');
            }
            await tocarClave(tester, 'luz-probar');
          case 'elodea':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/luz/elodea.webp',
            );
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/luz/lampara.webp',
            );
            for (final d in reto.medibles) {
              await tocarClave(tester, 'lampara-$d');
            }
            await tocarClave(tester, 'opcion-${reto.respuesta}');
          case 'fotosintesis':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/luz/fabrica-hoja.webp',
            );
            for (final ranura in reto.ranuras) {
              await tocarClave(tester, 'ficha-${ranura.respuesta}');
              await tocarClave(tester, 'ranura-${ranura.id}');
            }
          default:
            if (reto.escena == 'lago') {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/luz/lago.webp',
              );
            }
            if (const ['girar', 'recuperar'].contains(reto.escena)) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/luz/judia-luz-10.webp',
              );
            }
            await tocarClave(tester, 'opcion-${reto.respuesta}');
        }
      }
    case 'germinacion':
      final nivel = actividad.germinacion!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final reto in nivel.retos) {
        expect(find.byType(FinJuego), findsNothing);
        switch (reto.tipo) {
          case 'remojar':
            for (final id in const [
              'judia-seca',
              'sitio-agua',
              'sitio-sol',
              'sitio-nevera',
            ]) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/germinacion/$id.webp',
              );
            }
            await tocarClave(tester, 'sitio-${reto.respuesta}');
          case 'pelar':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/germinacion/judia-hinchada.webp',
            );
            for (var i = 0; i < 3; i++) {
              await tocarClave(tester, 'semilla-pelar');
              if (i == 0) {
                await _comprobarWebp(
                  tester,
                  'assets/ilustraciones/germinacion/judia-pelada.webp',
                );
              }
            }
          case 'abrir':
            for (var i = 0; i < 3; i++) {
              await tocarClave(tester, 'semilla-abrir');
            }
          case 'buscar':
            for (final lado in const ['izquierdo', 'derecho']) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/germinacion/cotiledon-$lado.webp',
              );
            }
            await tocarClave(tester, 'parte-${reto.respuesta}');
          case 'detective':
            final maceta = reto.problema == 'honda' ? 'bien' : reto.problema;
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/germinacion/maceta-$maceta.webp',
            );
            await tocarClave(tester, 'lupa');
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/germinacion/lupa-${reto.problema}.webp',
            );
            await tocarClave(tester, 'lupa');
            final herramienta = switch (reto.respuesta) {
              'regar' => 'luz/regadera',
              'luz' => 'luz/lampara',
              _ => 'germinacion/herramienta-${reto.respuesta}',
            };
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/$herramienta.webp',
            );
            await tocarClave(tester, 'herramienta-${reto.respuesta}');
          case 'girar':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/germinacion/germinador.webp',
            );
            await tocarClave(tester, 'raiz-${PartidaSemilla.raizCreceHacia}');
          case 'cotiledones':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/germinacion/plantula.webp',
            );
            for (final (veces, plantula) in [
              (3, 'dos'),
              (2, 'uno'),
              (1, 'cero'),
            ]) {
              for (var i = 0; i < veces; i++) {
                await tocarClave(tester, 'altura-$plantula-mas');
              }
            }
            await tocarClave(tester, 'germinador-dias');
          default:
            if (const ['desierto', 'surco'].contains(reto.escena)) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/germinacion/${reto.escena}.webp',
              );
            }
            if (reto.escena == 'bajo-tierra') {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/germinacion/lupa-bien.webp',
              );
            }
            final ficha = switch (reto.escena) {
              'mitad' => const ['mitad-sembrada'],
              'hojas' => const ['corte-tierra'],
              'tamanos' => const ['semilla-calabaza', 'semilla-zanahoria'],
              _ => const <String>[],
            };
            for (final id in ficha) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/germinacion/$id.webp',
              );
            }
            await tocarClave(tester, 'opcion-${reto.respuesta}');
        }
      }
    case 'sentidos':
      final nivel = actividad.sentidos!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final paso in nivel.pasos) {
        expect(find.byType(FinJuego), findsNothing);
        switch (paso.tipo) {
          case 'organo':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/sentidos/cabeza.webp',
            );
            await tocarClave(tester, 'sentido-${paso.respuesta}');
          case 'camino':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/sentidos/nervios.webp',
            );
            for (final nodo in paso.orden) {
              await tocarClave(tester, 'nodo-$nodo');
            }
          case 'experimento':
            // Hacer la prueba no se evalúa: solo deja contestar.
            switch (paso.prueba) {
              case 'nariz-tapada':
                for (final id in const ['antifaz', 'pinza', 'trozo']) {
                  await _comprobarWebp(
                    tester,
                    'assets/ilustraciones/sentidos/$id.webp',
                  );
                }
                await tocarClave(tester, 'trozo-1');
                await _comprobarWebp(
                  tester,
                  'assets/ilustraciones/sentidos/trozo-mordido.webp',
                );
                await tocarClave(tester, 'pinza');
                await tocarClave(tester, 'trozo-2');
              case 'dos-puntos':
                for (final id in const ['espalda', 'compas-pata']) {
                  await _comprobarWebp(
                    tester,
                    'assets/ilustraciones/sentidos/$id.webp',
                  );
                }
                await tocarClave(tester, 'zona-yema');
                await tocarClave(tester, 'zona-espalda');
              case 'regla':
                for (final id in const [
                  'regla',
                  'mano-sujeta',
                  'mano-espera',
                ]) {
                  await _comprobarWebp(
                    tester,
                    'assets/ilustraciones/sentidos/$id.webp',
                  );
                }
                // Sin atraparla, la regla cae entera: también es un intento.
                await tocarClave(tester, 'regla-soltar');
              default:
                await tocarClave(tester, 'punto-ciego-hecho');
            }
            await tocarClave(tester, 'opcion-${paso.respuesta}');
          default:
            await tocarClave(tester, 'opcion-${paso.respuesta}');
        }
      }
    case 'circulacion':
      final nivel = actividad.circulacion!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final paso in nivel.pasos) {
        expect(find.byType(FinJuego), findsNothing);
        final arte = switch (paso.tipo) {
          'buscar' => const ['nino'],
          'ritmo' => ['corazon', paso.actividad],
          'ruta' => const ['globulo-rojo', 'pulmones', 'musculo'],
          'diafragma' => const ['tronco-respiracion', 'pulmones'],
          'parada' => ['capilar', 'intercambio-${paso.lugar}'],
          'aparato' => [paso.lugar],
          _ => const <String>[],
        };
        for (final id in arte) {
          await _comprobarWebp(tester, 'assets/ilustraciones/sangre/$id.webp');
        }
        final prefijo = switch (paso.tipo) {
          'buscar' => 'zona',
          'ritmo' => 'latido',
          'ruta' => 'ruta',
          'diafragma' => 'diafragma',
          'aparato' => 'aparato',
          _ => 'opcion',
        };
        if (paso.tipo == 'parada') {
          for (final sustancia in [...paso.salen, ...paso.entran]) {
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/sangre/$sustancia.webp',
            );
            await tocarClave(tester, 'carga-$sustancia');
          }
        } else {
          await tocarClave(tester, '$prefijo-${paso.respuesta}');
        }
      }
    case 'savia':
      final nivel = actividad.savia!.niveles.firstWhere((n) => n.id == nivelId);
      for (final paso in nivel.pasos) {
        expect(find.byType(FinJuego), findsNothing);
        switch (paso.tipo) {
          case 'camino':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/savia/maceta-sana.webp',
            );
            for (final parte in paso.orden) {
              await tocarClave(tester, 'parte-$parte');
            }
          case 'gases':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/savia/hoja-${paso.momento}.webp',
            );
            for (final gas in paso.orden) {
              await tocarClave(tester, 'gas-$gas');
            }
          case 'corte':
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/savia/apio-vaso.webp',
            );
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/savia/cuchillo.webp',
            );
            await tocarClave(tester, 'cortar');
            await _comprobarWebp(
              tester,
              'assets/ilustraciones/savia/apio-corte.webp',
            );
            await tocarClave(tester, 'opcion-${paso.respuesta}');
          default:
            final id = switch (paso.tipo) {
              'regar' => 'savia/maceta-mustia',
              'bolsas' => 'savia/bolsa-${paso.respuesta}',
              'vasos' => 'savia/vasos',
              'prediccion' =>
                paso.escena == 'anillado'
                    ? 'savia/anillado-${paso.respuesta}'
                    : 'savia/clavel-corola',
              _ => null,
            };
            if (id != null) {
              await _comprobarWebp(tester, 'assets/ilustraciones/$id.webp');
            }
            final prefijo = switch (paso.tipo) {
              'regar' => 'riego',
              'prediccion' => 'prediccion',
              'bolsas' => 'bolsa',
              'vasos' => 'vaso',
              _ => 'opcion',
            };
            await tocarClave(tester, '$prefijo-${paso.respuesta}');
        }
      }
    case 'carrera':
      final nivel = actividad.carrera!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final tramo in nivel.tramos) {
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/carrera/tramo-${tramo.id}.webp',
        );
      }
      await _comprobarWebp(
        tester,
        'assets/ilustraciones/carrera/calle-rival.webp',
      );
      await _comprobarWebp(tester, 'assets/ilustraciones/carrera/meta.webp');
      for (final ronda in nivel.rondas) {
        for (final corredor in ronda.corredores) {
          await tocarClave(tester, 'corredor-${corredor.id}');
          await tocarClave(tester, 'tramo-${corredor.tramo}');
        }
        expect(find.byType(FinJuego), findsNothing);
        await tocarClave(tester, 'carrera-ya');
        if (ronda != nivel.rondas.last) {
          expect(find.byType(FinJuego), findsNothing);
          if (nivel.lupa) await tocarClave(tester, 'continuar-paso');
        }
      }
    case 'memoria':
      final nivel = actividad.memoria!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final pareja in nivel.parejas) {
        await tocarClave(tester, 'carta-${pareja.id}-a');
        await tocarClave(tester, 'carta-${pareja.id}-b');
      }
    case 'adivinanza':
      final nivel = actividad.adivinanza!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final ronda in nivel.rondas) {
        if (nivel.conClave) {
          // En la clave se elige la frase buena de cada pareja; al llegar al
          // grupo se pasa sola al animal siguiente.
          for (final (_, lado) in nivel.camino(ronda.grupo)!) {
            await tocarClave(tester, 'rama-$lado');
          }
          continue;
        }
        // Al acertar se pasa solo al animal siguiente.
        await tocarClave(tester, 'adivina-${ronda.respuesta}');
      }
    default:
      fail('Tipo de juego sin recorrido de cierre: ${actividad.tipo}');
  }
}
