import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/ecosistema.dart';
import 'package:naturalmente/reglas/ecosistema.dart';

void main() {
  late Ecosistema ecosistema;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    ecosistema = catalogo.actividades
        .firstWhere((a) => a.id == 'ecosistemas')
        .ecosistema!;
  });

  NivelEcosistema nivel(String id) =>
      ecosistema.niveles.firstWhere((n) => n.id == id);

  group('Fácil: lo que necesita cada ser vivo', () {
    test('lo que no le sirve explica por qué y no avanza', () {
      final p = PartidaNecesidades(ecosistema, nivel('facil'));
      final hierba = p.visitaActual!;
      expect(hierba.ser, 'hierba');

      p.dar('piedra');
      expect(p.resultado!.acierto, isFalse);
      expect(p.resultado!.frase, contains('piedra'));

      // Lo que necesita otro ser vivo no le sirve a la hierba.
      p.dar('charca');
      expect(p.resultado!.acierto, isFalse);
      expect(p.resultado!.frase, hierba.pista);
      p.dar('charca');
      expect(p.resultado!.gesto, 'pista');
      expect(p.visitaActual, hierba);
    });

    test('cada visita espera todas sus necesidades', () {
      final p = PartidaNecesidades(ecosistema, nivel('facil'));
      final primera = p.visitaActual!;
      p.dar(primera.necesidades.first.recurso);
      expect(p.resultado!.acierto, isTrue);
      p.siguiente();
      expect(p.visitaActual, primera, reason: 'Aún le falta algo');
      expect(p.resultado, isNotNull, reason: 'La explicación se queda');

      p.dar(primera.necesidades.last.recurso);
      p.siguiente();
      expect(p.visitaActual!.ser, isNot(primera.ser));
      expect(p.presentes, [primera.ser, p.visitaActual!.ser]);
      expect(p.enElClaro, containsAll(['sol', 'lluvia']));

      while (!p.completa) {
        final visita = p.visitaActual!;
        for (final n in visita.necesidades) {
          p.dar(n.recurso);
          p.siguiente();
        }
      }
      expect(p.progreso, 1);
      expect(p.resultado!.frase, contains(p.nivel.despedida));
    });
  });

  group('Medio: la red de quién se come a quién', () {
    test('las flechas van del alimento a quien se lo come', () {
      final p = PartidaRed(ecosistema, nivel('medio'));
      p.unir('conejo', 'hierba');
      expect(p.resultado!.acierto, isFalse);
      expect(p.resultado!.frase, contains('del alimento a quien se lo come'));

      p.unir('hierba', 'buho');
      expect(p.resultado!.acierto, isFalse);
      expect(p.resultado!.frase, ecosistema.ser('buho').come);

      p.unir('hierba', 'conejo');
      expect(p.resultado!.acierto, isTrue);
      p.siguiente();
      p.unir('hierba', 'conejo');
      expect(p.dibujadas, hasLength(1), reason: 'Una flecha no se repite');

      // Una relación cierta pero no necesaria se acepta y no termina.
      final opcional = p.nivel.relaciones.firstWhere((r) => !r.necesaria);
      p.unir(opcional.de, opcional.a);
      expect(p.resultado!.acierto, isTrue);
      p.siguiente();
      expect(p.necesariasDibujadas, 1);

      for (final r in p.necesarias) {
        p.unir(r.de, r.a);
        p.siguiente();
      }
      expect(p.completa, isTrue);
      expect(p.progreso, 1);
    });

    test('la red es rigurosa', () {
      final medio = nivel('medio');
      final papel = {for (final s in ecosistema.seres) s.id: s.papel};
      // Los descomponedores son hongos (y bacterias), no la lombriz.
      expect(papel['setas'], 'descomponedor');
      expect(
        medio.relaciones.any((r) => r.de == 'hojas' && r.a == 'setas'),
        isTrue,
      );
      // Cada flecha necesaria sube un eslabón: de productor a consumidor
      // primario, de primario a secundario, o de restos a descomponedor.
      const sube = {
        ('productor', 'primario'),
        ('primario', 'secundario'),
        ('restos', 'descomponedor'),
      };
      for (final r in medio.relaciones.where((r) => r.necesaria)) {
        expect(
          sube,
          contains((papel[r.de], papel[r.a])),
          reason: '${r.de}→${r.a}',
        );
      }
      // Todo ser vivo acaba descompuesto: sus flechas a los hongos se aceptan.
      for (final n in medio.nodos.where(
        (n) => papel[n.ser] != 'restos' && n.ser != 'setas',
      )) {
        expect(
          medio.relaciones.any((r) => r.de == n.ser && r.a == 'setas'),
          isTrue,
          reason: n.ser,
        );
      }
    });
  });

  group('Difícil: el equilibrio del claro', () {
    test('sin sucesos el claro se queda en equilibrio', () {
      const nada = SucesoClaro(
        id: 'nada',
        nombre: 'nada',
        descripcion: 'nada',
        conclusion: 'nada',
        predicciones: [],
      );
      final serie = SimulacionClaro.simular(nada);
      for (final ser in const ['hierba', 'conejo', 'zorro']) {
        expect(
          serie.last.de(ser),
          closeTo(SimulacionClaro.equilibrio.de(ser), .5),
        );
      }
    });

    test('la simulación da lo que dice cada predicción', () {
      for (final suceso in nivel('dificil').sucesos) {
        for (final p in suceso.predicciones) {
          expect(
            SimulacionClaro.tendencia(suceso, p.ser),
            p.respuesta,
            reason: '${suceso.id}: ${p.ser}',
          );
        }
      }
    });

    test('la sequía dura un año y, al volver la lluvia, la hierba se '
        'recupera antes que los conejos', () {
      final suceso = nivel('dificil').sucesos.firstWhere((s) => s.lluvia < 1);
      expect(suceso.duracion, 4);
      expect(suceso.sequiaEn(3), isTrue);
      expect(suceso.sequiaEn(4), isFalse);
      final serie = SimulacionClaro.simular(suceso);
      expect(serie[4].hierba, lessThan(serie[0].hierba));
      expect(serie[8].hierba, greaterThan(serie[4].hierba));
      // La hierba vuelve antes: al final del año 2 está más cerca de como
      // estaba que los conejos.
      double relativo(String ser) =>
          serie.last.de(ser) / SimulacionClaro.base(suceso, ser);
      expect(relativo('hierba'), greaterThan(relativo('conejo')));
    });

    test('una especie invasora sin enemigos crece y deja sin comida a los '
        'zorros', () {
      final suceso = nivel('dificil').sucesos.firstWhere((s) => s.conInvasora);
      expect(suceso.afecta, 'vison');
      expect(ecosistema.ser('vison').nombre, isNotEmpty);
      final serie = SimulacionClaro.simular(suceso);
      expect(serie.first.visones, suceso.invasores);
      expect(serie.last.visones, greaterThan(suceso.invasores));
      expect(SimulacionClaro.tendencia(suceso, 'vison'), 'sube');
      // Nadie caza a los zorros, pero bajan: les quitan la comida.
      expect(SimulacionClaro.tendencia(suceso, 'zorro'), 'baja');
      expect(SimulacionClaro.tendencia(suceso, 'conejo'), 'baja');
      // Sin visones, los demás sucesos no cambian.
      for (final otro in nivel(
        'dificil',
      ).sucesos.where((s) => !s.conInvasora)) {
        expect(
          SimulacionClaro.simular(otro).every((p) => p.visones == 0),
          isTrue,
        );
      }
    });

    test('se predice, se ve la simulación y después se sigue', () {
      final p = PartidaEquilibrio(ecosistema, nivel('dificil'));
      final suceso = p.sucesoActual!;
      final primera = p.prediccionActual!;
      final otra = primera.respuesta == 'sube' ? 'baja' : 'sube';
      p.predecir(otra);
      expect(p.resultado!.acierto, isFalse);
      expect(p.resultado!.frase, primera.mal);

      for (final prediccion in suceso.predicciones) {
        expect(p.viendo, isFalse);
        p.predecir(prediccion.respuesta);
        expect(p.resultado!.acierto, isTrue);
        p.siguiente();
      }
      expect(p.viendo, isTrue);
      expect(p.resultado!.frase, suceso.conclusion);
      expect(p.prediccionActual, isNull);

      p.otroSuceso();
      expect(p.sucesoActual, isNot(suceso));
      expect(p.viendo, isFalse);

      while (!p.completa) {
        for (final prediccion in p.sucesoActual!.predicciones) {
          p.predecir(prediccion.respuesta);
          p.siguiente();
        }
        if (!p.completa) p.otroSuceso();
      }
      expect(p.viendo, isTrue, reason: 'El cierre llega tras ver el último');
      expect(p.progreso, 1);
      expect(p.resultado!.frase, contains(p.nivel.despedida));
    });
  });

  test('sin un recurso que no sirva no se carga', () {
    final mapa =
        (jsonDecode(File('content/catalog.json').readAsStringSync())
                as Map<String, dynamic>)['actividades']
            as List;
    final datos =
        (mapa.firstWhere((a) => a['id'] == 'ecosistemas')
                as Map<String, dynamic>)['ecosistema']
            as Map<String, dynamic>;
    final facil = (datos['niveles'] as List).first as Map<String, dynamic>;
    (facil['recursos'] as List).removeWhere(
      (r) => const {'piedra', 'patatas'}.contains((r as Map)['id']),
    );
    expect(() => Ecosistema.desdeMapa(datos), throwsArgumentError);
  });
}
