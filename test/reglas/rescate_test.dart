import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/catalogo.dart';
import 'package:naturalmente/modelo/rescate.dart';
import 'package:naturalmente/reglas/rescate.dart';

void main() {
  late Rescate rescate;

  setUpAll(() {
    final catalogo = Catalogo.desdeTexto(
      File('content/catalog.json').readAsStringSync(),
    );
    rescate = catalogo.actividades
        .firstWhere((a) => a.id == 'cuida-reserva')
        .rescate!;
  });

  NivelRescate nivel(String id) =>
      rescate.niveles.firstWhere((n) => n.id == id);

  test('Fácil: se recoge la basura y los seres vivos se quedan', () {
    final partida = PartidaRescate(nivel: nivel('facil'));
    partida.tocar('rana');
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.recogido('rana'), isFalse);
    expect(partida.resultado!.frase.toLowerCase(), isNot(contains('error')));

    for (final objeto in partida.nivel.objetos.where((o) => o.basura)) {
      expect(partida.completa, isFalse);
      partida.tocar(objeto.id);
      expect(partida.resultado!.acierto, isTrue);
    }
    expect(partida.completa, isTrue);
    expect(partida.progreso, 1);
    expect(partida.resultado!.frase, contains(partida.nivel.despedida));
    expect(partida.nivel.objetos.where((o) => !o.basura), isNotEmpty);
  });

  test('Medio: cada residuo va a su contenedor y el brik va al amarillo', () {
    final partida = PartidaRescate(nivel: nivel('medio'));
    final brik = partida.nivel.residuos.firstWhere((r) => r.id == 'brik');
    expect(brik.contenedor, 'amarillo');

    final primero = partida.residuoActual!;
    final otro = partida.nivel.contenedores
        .firstWhere((c) => c.id != primero.contenedor)
        .id;
    partida.tirar(otro);
    expect(partida.resultado!.acierto, isFalse);
    expect(partida.residuoActual, primero);
    partida.tirar(otro);
    expect(partida.resultado!.gesto, 'pista');

    for (var i = 0; i < partida.nivel.residuos.length; i++) {
      partida.tirar(partida.residuoActual!.contenedor);
      partida.siguiente();
    }
    expect(partida.completa, isTrue);
    expect(partida.resultado!.frase, contains(partida.nivel.despedida));
  });

  test(
    'Difícil: primero se encuentran las amenazas y después se resuelven',
    () {
      final partida = PartidaRescate(nivel: nivel('dificil'));
      final lince = partida.especieActual!;
      final sano = lince.elementos.firstWhere((e) => !e.amenaza);
      final carretera = lince.elementos.firstWhere((e) => e.id == 'carretera');

      // Lo sano del hábitat no se marca como amenaza.
      partida.inspeccionar(sano.id);
      expect(partida.resultado!.acierto, isFalse);
      expect(partida.detectada(sano.id), isFalse);
      expect(
        () => partida.aplicar(carretera.medida, carretera.id),
        throwsStateError,
        reason: 'Antes hay que encontrar todas las amenazas',
      );

      for (final amenaza in lince.amenazas) {
        partida.inspeccionar(amenaza.id);
        expect(partida.resultado!.acierto, isTrue);
        partida.siguiente();
      }
      expect(partida.actuando, isTrue);
      expect(partida.resultado, isNull, reason: 'No adelanta ninguna medida');

      // Una medida que no corresponde explica para qué sirve.
      final otra = lince.medidas.firstWhere((m) => m.id != carretera.medida);
      partida.aplicar(otra.id, carretera.id);
      expect(partida.resultado!.acierto, isFalse);
      expect(partida.resultado!.frase, otra.mal);
      partida.aplicar(otra.id, carretera.id);
      expect(partida.resultado!.gesto, 'pista');

      partida.aplicar(carretera.medida, carretera.id);
      expect(partida.resultado!.acierto, isTrue);
      expect(partida.resuelta(carretera.id), isTrue);
      partida.siguiente();
      expect(
        partida.medidasDisponibles.map((m) => m.id),
        isNot(contains(carretera.medida)),
        reason: 'Una medida usada sale de la bandeja',
      );

      for (final amenaza in lince.amenazas.where(
        (a) => !partida.resuelta(a.id),
      )) {
        partida.aplicar(amenaza.medida, amenaza.id);
      }
      expect(partida.especieTerminada, isTrue);
      expect(partida.especiesAyudadas, 1);
      partida.siguiente();
      expect(partida.especieActual!.id, isNot(lince.id));
      expect(partida.actuando, isFalse);

      while (partida.especieActual != null && !partida.completa) {
        final especie = partida.especieActual!;
        for (final amenaza in especie.amenazas) {
          partida.inspeccionar(amenaza.id);
          partida.siguiente();
        }
        for (final amenaza in especie.amenazas) {
          partida.aplicar(amenaza.medida, amenaza.id);
          partida.siguiente();
        }
      }
      expect(partida.completa, isTrue);
      expect(partida.progreso, 1);
    },
  );

  test('Difícil: cada mapa tiene algo sano que conservar y una medida que no sirve', () {
    for (final especie in nivel('dificil').especies) {
      expect(especie.elementos.where((e) => !e.amenaza), isNotEmpty);
      final usadas = {for (final a in especie.amenazas) a.medida};
      expect(especie.medidas.where((m) => !usadas.contains(m.id)), isNotEmpty);
    }
  });

  test('sin los tres niveles no se carga', () {
    expect(() => Rescate(niveles: [nivel('facil')]), throwsArgumentError);
  });
}
