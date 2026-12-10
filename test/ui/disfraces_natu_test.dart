import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:naturalmente/datos/progreso.dart';
import 'package:naturalmente/modelo/objeto_natu.dart';
import 'package:naturalmente/reglas/sobre_natu.dart';
import 'package:naturalmente/ui/dibujos.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('disfraces de Natu', () {
    test('hay un dibujo para cada disfraz del catálogo', () {
      final ids = {
        for (final o in objetosNatu)
          if (o.tipo == TipoObjetoNatu.disfraz) o.id,
      };
      expect(idsDisfracesNatu.toSet(), ids);
    });

    test('los identificadores para equipar son válidos', () {
      final valido = RegExp(r'^[a-z0-9_]{1,40}$');
      for (final id in idsDisfracesNatu) {
        expect(valido.hasMatch(trajeIdDeDisfraz(id)), isTrue, reason: id);
        expect(esTrajeDisfraz(trajeIdDeDisfraz(id)), isTrue);
        expect(idDeDisfraz(trajeIdDeDisfraz(id)), id);
      }
    });

    test('cada disfraz se dibuja en todas las poses y sin Natu', () {
      const poses = [
        'hola',
        'feliz',
        'racha',
        'pensando',
        'estudio',
        'pista',
        'solo',
      ];
      for (final id in idsDisfracesNatu) {
        for (final pose in poses) {
          final grabador = ui.PictureRecorder();
          final lienzo = ui.Canvas(grabador);
          PintorDisfrazNatu(
            id: id,
            gesto: pose,
            enCapaNatu: pose == 'estudio',
          ).paint(lienzo, const ui.Size(200, 200));
          grabador.endRecording().dispose();
        }
      }
    });

    test(
      'un disfraz se equipa, no se combina y un accesorio lo quita',
      () async {
        SharedPreferences.setMockInitialValues({});
        final progreso = await Progreso.abrir();
        await progreso.sumarSemillas(100000);
        const config = ConfigSobre(
          precio: 1,
          pesoRareza: {RarezaNatu.epico: 1},
          pesoCantidad: {4: 1},
          devolucionRepetido: {},
        );
        var disfraz = '';
        for (var i = 0; i < 20 && disfraz.isEmpty; i++) {
          await progreso.abrirSobre(config: config);
          for (final clave in progreso.clavesObjetosNatu) {
            if (clave.startsWith('disfraz/')) {
              disfraz = clave.substring('disfraz/'.length);
              break;
            }
          }
        }
        expect(disfraz, isNotEmpty);

        final traje = trajeIdDeDisfraz(disfraz);
        expect(progreso.trajeDesbloqueado(traje), isTrue);
        expect(await progreso.equiparTraje(traje), isTrue);
        expect(progreso.trajeEstaEquipado(traje), isTrue);

        // Un accesorio comprado quita el disfraz.
        expect(await progreso.desbloquearTraje('explorador', 0), isTrue);
        expect(progreso.trajeEstaEquipado('explorador'), isTrue);
        expect(progreso.trajeEstaEquipado(traje), isFalse);

        // Y el disfraz quita los accesorios.
        expect(await progreso.equiparTraje(traje), isTrue);
        expect(progreso.trajesEquipados, {traje});
      },
    );

    test('un disfraz que no se tiene no se puede equipar', () async {
      SharedPreferences.setMockInitialValues({});
      final progreso = await Progreso.abrir();
      expect(progreso.trajeDesbloqueado('disfraz_delfin'), isFalse);
      expect(await progreso.equiparTraje('disfraz_delfin'), isFalse);
    });
  });
}
