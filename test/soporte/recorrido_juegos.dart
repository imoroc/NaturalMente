/// Recorrido común de los 30 juegos: abre cada página y juega un nivel
/// pulsando las respuestas correctas. Lo usan las pruebas de cierre y la de
/// preguntas sin pistas.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/modelo/actividad.dart';
import 'package:naturalmente/modelo/dia_natu.dart';
import 'package:naturalmente/modelo/herbario.dart';
import 'package:naturalmente/modelo/oscuras.dart';
import 'package:naturalmente/modelo/plato.dart';
import 'package:naturalmente/reglas/digestion.dart';
import 'package:naturalmente/reglas/germinacion.dart';
import 'package:naturalmente/reglas/plato.dart';
import 'package:naturalmente/reglas/vida.dart';
import 'package:naturalmente/ui/adivinanza.dart';
import 'package:naturalmente/ui/carrera.dart';
import 'package:naturalmente/ui/circulacion.dart';
import 'package:naturalmente/ui/cuidados.dart';
import 'package:naturalmente/ui/dia_natu.dart';
import 'package:naturalmente/ui/dibujos_huerto.dart';
import 'package:naturalmente/ui/digestion.dart';
import 'package:naturalmente/ui/ecosistema.dart';
import 'package:naturalmente/ui/fin_juego.dart';
import 'package:naturalmente/ui/germinacion.dart';
import 'package:naturalmente/ui/herbario.dart';
import 'package:naturalmente/ui/ilustracion_estatica.dart';
import 'package:naturalmente/ui/juego.dart';
import 'package:naturalmente/ui/linterna.dart';
import 'package:naturalmente/ui/memoria.dart';
import 'package:naturalmente/ui/nacimiento.dart';
import 'package:naturalmente/ui/oscuras.dart';
import 'package:naturalmente/ui/pelicula.dart';
import 'package:naturalmente/ui/plato.dart';
import 'package:naturalmente/ui/rescate.dart';
import 'package:naturalmente/ui/respiracion.dart';
import 'package:naturalmente/ui/savia.dart';
import 'package:naturalmente/ui/sentidos.dart';
import 'package:naturalmente/ui/vida.dart';
import 'package:naturalmente/ui/vivo.dart';

/// Se llama justo antes de pulsar cada clave; la prueba de pistas lo usa para
/// mirar lo que hay en pantalla en ese momento.
void Function(WidgetTester tester, String clave)? antesDeTocar;

/// Se llama justo después de pulsar cada clave, antes de dejar que terminen
/// las animaciones; la prueba de parpadeos lo usa para mirar fotograma a
/// fotograma.
Future<void> Function(WidgetTester tester, String clave)? trasTocar;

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
  'vida' => VidaPage(actividad: actividad),
  'plato' => PlatoPage(actividad: actividad),
  _ => JuegoPage(actividad: actividad),
};

Future<void> tocarClave(WidgetTester tester, String clave) async {
  if ((clave == 'fin-repetir' || clave == 'fin-nivel') &&
      find.byKey(Key(clave)).evaluate().isEmpty) {
    await tocarClave(tester, 'fin-opciones');
  }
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
  await trasTocar?.call(tester, clave);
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
  final rutaJuego = ModalRoute.of(tester.element(find.byType(Scaffold).first));
  switch (actividad.tipo) {
    case 'lugar':
      final nivel = actividad.nivelesLugar.firstWhere((n) => n.id == nivelId);
      if (actividad.id == 'piezas') {
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/cuerpo/atlas-silueta.webp',
        );
      }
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
        if (nivel.preguntaAdaptacion) {
          // Una o varias preguntas después de colocar el reto.
          final preguntas = reto.preguntasTras;
          for (var i = 0; i < preguntas.length; i++) {
            expect(find.byType(FinJuego), findsNothing);
            final prefijo = i == 0 ? 'adaptacion' : 'adaptacion${i + 1}';
            await tocarClave(
              tester,
              '$prefijo-${reto.id}-${preguntas[i].respuesta}',
            );
          }
        }
      }
    case 'vida':
      final nivel = actividad.vida!.niveles.firstWhere((n) => n.id == nivelId);
      for (final reto in nivel.retos) {
        // Cada reto se juega con las respuestas buenas, en su orden.
        switch (reto.tipo) {
          case 'linea':
            _comprobarIlustracion('vida');
            for (final etapa in reto.etapas) {
              await tocarClave(tester, 'paso-${etapa.id}');
            }
          case 'meses':
            for (final pregunta in reto.preguntas) {
              await tocarClave(tester, 'mes-${pregunta.respuesta}');
              await tocarClave(tester, 'mes-responder');
            }
          case 'elegir':
            for (final opcion in reto.opciones.where((o) => o.correcta)) {
              await tocarClave(tester, 'elegir-${opcion.id}');
            }
          case 'clasificar':
            for (final elemento in reto.elementos) {
              await tocarClave(tester, 'grupo-${elemento.grupo}');
            }
          case 'dividir':
            // Se predice la primera división, se miran las de en medio y se
            // predice la última.
            await tocarClave(tester, 'dividir-${celulasTras(1)}');
            for (var i = 2; i < reto.pasos.length; i++) {
              await tocarClave(tester, 'dividir-dia');
            }
            await tocarClave(
              tester,
              'dividir-${celulasTras(reto.pasos.length)}',
            );
            if (reto.preguntaFinal.isNotEmpty) {
              await tocarClave(tester, 'pregunta-${reto.id}-${reto.respuesta}');
            }
          case 'pregunta':
            await tocarClave(tester, 'pregunta-${reto.id}-${reto.respuesta}');
        }
        if (reto != nivel.retos.last) {
          expect(find.byType(FinJuego), findsNothing);
        }
      }
    case 'herbario':
      final nivel = actividad.herbario!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (var i = 0; i < nivel.retos.length; i++) {
        // Los retos salen barajados: se mira cuál está a la vista.
        final reto = nivel.retos.firstWhere(
          (r) => find.byKey(Key('reto-${r.id}')).evaluate().isNotEmpty,
        );
        switch (reto) {
          case RetoPrueba(:final eleccion):
            _comprobarIlustracion('herbario', eleccion.respuesta);
            await tocarClave(tester, 'pieza-${eleccion.respuesta}');
            await tocarClave(tester, 'probar');
          case RetoDiseno(:final elecciones):
            for (final e in elecciones) {
              await tocarClave(tester, 'pieza-${e.respuesta}');
            }
            await tocarClave(tester, 'probar');
          case RetoMisterio(:final truco):
            await tocarClave(tester, 'habitat-${reto.habitat}');
            await tocarClave(tester, 'parte-${truco.respuesta}');
        }
      }
      expect(find.byType(FinJuego), findsNothing);
      await tocarClave(tester, 'final-herbario-${nivel.pregunta.respuesta}');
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
      final primerPaso = nivel.pasos.first;
      if (primerPaso.tipo == 'momento' || primerPaso.tipo == 'tarde') {
        await _comprobarWebp(
          tester,
          'assets/ilustraciones/habitos/emblema-${primerPaso.momento}.webp',
        );
      }
      for (final paso in nivel.pasos) {
        switch (paso.tipo) {
          case 'momento':
            for (final opcion in paso.opciones) {
              await _comprobarWebp(
                tester,
                'assets/ilustraciones/habitos/${opcion.dibujo ?? opcion.id}.webp',
              );
            }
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
            for (final o in buenos) {
              await tocarClave(tester, 'objeto-${o.id}');
            }
          case 'cazar':
            for (final o in buenos) {
              await tocarClave(tester, 'celula-${o.id}');
            }
          case 'taponar':
            for (var i = 0; i < reto.huecos; i++) {
              await tocarClave(tester, 'pieza-${buenos.first.id}');
            }
          case 'lavar':
            final jabon = reto.opciones.firstWhere((o) => o.quita >= 1);
            await tocarClave(tester, 'herramienta-${jabon.id}');
            for (var i = 0; i < reto.frotes; i++) {
              await tocarClave(tester, 'frotar');
            }
          case 'elegir' || 'predecir':
            final buena = reto.opciones.firstWhere((o) => o.correcta);
            await tocarClave(tester, 'opcion-${buena.id}');
          case 'medidas':
            for (final m
                in reto.medidas.where((m) => m.sirve).take(reto.maxMedidas)) {
              await tocarClave(tester, 'medida-${m.id}');
            }
            await tocarClave(tester, 'contagio-empezar');
          case 'vacunas':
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
      // Los animales salen barajados: se responde al que está en la mesa.
      for (var i = 0; i < nivel.animales.length; i++) {
        final animal = nivel.animales.firstWhere(
          (a) => find.byKey(ValueKey('mesa-${a.id}')).evaluate().isNotEmpty,
        );
        await tocarClave(tester, 'forma-${animal.forma}');
      }
    case 'rescate':
      final nivel = actividad.rescate!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final objeto in nivel.objetos.where((o) => o.basura)) {
        await tocarClave(tester, 'objeto-${objeto.id}');
      }
      for (final residuo in nivel.residuos) {
        await tocarClave(tester, 'contenedor-${residuo.contenedor}');
      }
      for (final especie in nivel.especies) {
        for (final amenaza in especie.amenazas) {
          await tocarClave(tester, 'mapa-${amenaza.id}');
        }
        expect(find.byType(FinJuego), findsNothing);
        for (final amenaza in especie.amenazas) {
          // Se elige la medida y se toca su amenaza: avanza sin «Continuar».
          await tocarClave(tester, 'medida-${amenaza.medida}');
          await tocarClave(tester, 'mapa-${amenaza.id}');
        }
      }
    case 'linterna':
      final nivel = actividad.linterna!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
      for (final escena in nivel.escenas) {
        switch (escena.dibujo) {
          case 'brazo':
            _comprobarIlustracion('cuerpo', 'linterna-brazo-fondo');
          case 'esqueleto':
            _comprobarIlustracion('cuerpo', 'linterna-consulta');
            _comprobarIlustracion('cuerpo', 'linterna-rayos');
          default:
            _comprobarIlustracion('cuerpo', 'linterna-${escena.dibujo}');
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
          await tocarClave(tester, 'trozo-${rollo.respuesta}');
        }
        // Los fotogramas que vienen ya puestos no se llenan.
        for (final fotograma in rollo.porLlenar) {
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
            _comprobarIlustracion('luz', 'cuarto');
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
            }
            await tocarClave(tester, 'luz-seguir');
          case 'camino':
            _comprobarIlustracion('luz', 'caja-laberinto');
            for (final MapEntry(:key, :value) in huecosDelTallo(
              reto.caja!,
            ).entries) {
              await tocarClave(tester, 'hueco-$key-$value');
            }
            await tocarClave(tester, 'luz-probar');
          case 'elodea':
            _comprobarIlustracion('luz', 'elodea');
            for (final d in reto.medibles) {
              await tocarClave(tester, 'lampara-$d');
            }
            await tocarClave(tester, 'opcion-${reto.respuesta}');
          case 'fotosintesis':
            for (final ranura in reto.ranuras) {
              await tocarClave(tester, 'ficha-${ranura.respuesta}');
              await tocarClave(tester, 'ranura-${ranura.id}');
            }
          default:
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
            await tocarClave(tester, 'sitio-${reto.respuesta}');
          case 'pelar':
            for (var i = 0; i < 3; i++) {
              await tocarClave(tester, 'semilla-pelar');
            }
          case 'abrir':
            for (var i = 0; i < 3; i++) {
              await tocarClave(tester, 'semilla-abrir');
            }
          case 'buscar':
            await tocarClave(tester, 'parte-${reto.respuesta}');
          case 'detective':
            await tocarClave(tester, 'herramienta-${reto.respuesta}');
          case 'girar':
            await tocarClave(tester, 'raiz-${PartidaSemilla.raizCreceHacia}');
          case 'cotiledones':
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
            await tocarClave(tester, 'sentido-${paso.respuesta}');
          case 'camino':
            for (final nodo in paso.orden) {
              await tocarClave(tester, 'nodo-$nodo');
            }
          case 'experimento':
            // Hacer la prueba no se evalúa: solo deja contestar.
            switch (paso.prueba) {
              case 'nariz-tapada':
                _comprobarIlustracion('sentidos', 'trozo');
                await tocarClave(tester, 'trozo-1');
                await tocarClave(tester, 'pinza');
                await tocarClave(tester, 'trozo-2');
              case 'dos-puntos':
                await tocarClave(tester, 'zona-yema');
                await tocarClave(tester, 'zona-espalda');
              case 'regla':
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
        final prefijo = switch (paso.tipo) {
          'buscar' => 'zona',
          'ritmo' => 'latido',
          'ruta' => 'ruta',
          'diafragma' => 'diafragma',
          'aparato' => 'aparato',
          _ => 'opcion',
        };
        if (paso.tipo == 'parada') {
          _comprobarIlustracion('sangre', 'intercambio-${paso.lugar}');
          for (final sustancia in [...paso.salen, ...paso.entran]) {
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
            for (final parte in paso.orden) {
              await tocarClave(tester, 'parte-$parte');
            }
          case 'gases':
            for (final gas in paso.orden) {
              await tocarClave(tester, 'gas-$gas');
            }
          case 'corte':
            await tocarClave(tester, 'esperar');
            await tocarClave(tester, 'cortar');
            await tocarClave(tester, 'opcion-${paso.respuesta}');
          default:
            final prefijo = switch (paso.tipo) {
              'regar' => 'riego',
              'prediccion' => 'prediccion',
              'bolsas' => 'bolsa',
              'vasos' => 'vaso',
              'tejido' => 'tejido',
              _ => 'opcion',
            };
            await tocarClave(tester, '$prefijo-${paso.respuesta}');
        }
      }
    case 'carrera':
      final nivel = actividad.carrera!.niveles.firstWhere(
        (n) => n.id == nivelId,
      );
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
    case 'plato':
      final nivel = actividad.plato!.niveles.firstWhere((n) => n.id == nivelId);
      // Los pasos salen barajados: se juega el que está en pantalla.
      for (var i = 0; i < nivel.pasos.length; i++) {
        expect(find.byType(FinJuego), findsNothing);
        final paso = nivel.pasos.firstWhere(
          (p) =>
              find.byKey(ValueKey('plato-paso-${p.id}')).evaluate().isNotEmpty,
        );
        await jugarPasoPlato(tester, actividad, paso);
      }
    case 'memoria':
      _comprobarIlustracion('memoria');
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
  final resultado = find.byType(FinJuego, skipOffstage: false);
  expect(resultado, findsOneWidget);
  expect(ModalRoute.of(tester.element(resultado)), same(rutaJuego));
}

/// Juega bien [paso] de «Un plato que cuida», que está en pantalla.
Future<void> jugarPasoPlato(
  WidgetTester tester,
  Actividad actividad,
  PasoPlato paso,
) async {
  switch (paso.tipo) {
    case 'merienda' || 'plato':
      await tocarClave(tester, 'destino-${paso.respuesta}');
    case 'comparar':
      await tocarClave(tester, 'producto-${paso.respuesta}');
    case 'semaforo':
      final rojas = filasEnRojo(actividad.plato!.producto(paso.producto));
      if (rojas.isEmpty) {
        await tocarClave(tester, 'semaforo-ninguna');
      }
      for (final fila in rojas) {
        await tocarClave(tester, 'fila-$fila');
      }
    case 'ingredientes':
      final producto = actividad.plato!.producto(paso.producto);
      for (final id
          in paso.orden.isNotEmpty
              ? paso.orden
              : [producto.ingredientes.first.id]) {
        await tocarClave(tester, 'ingrediente-$id');
      }
    case 'terrones':
      for (var t = 0; t < terronesDe(paso); t++) {
        await tocarClave(tester, 'terrones-mas');
      }
      await tocarClave(tester, 'terrones-comprobar');
    default:
      await tocarClave(tester, 'opcion-${paso.respuesta}');
  }
}

void _comprobarIlustracion(String grupo, [String? id]) {
  expect(
    find.byWidgetPredicate(
      (widget) =>
          widget is IlustracionEstatica &&
          widget.grupo == grupo &&
          (id == null || widget.id == id),
    ),
    findsWidgets,
  );
}
