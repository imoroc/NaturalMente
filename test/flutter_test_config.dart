import 'dart:async';

import 'package:naturalmente/reglas/resolver.dart';

/// Se ejecuta antes de cada archivo de pruebas. Las pruebas juegan los
/// niveles en el orden del catálogo; el barajado de preguntas tiene su propia
/// prueba en `test/reglas/orden_preguntas_test.dart`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BarajadorOpciones.barajarPreguntas = false;
  await testMain();
}
