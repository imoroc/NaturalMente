import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> omitirSobreSiAparece(WidgetTester tester) async {
  final omitir = find.byKey(const Key('omitir-sobre-cromos'));
  if (omitir.evaluate().isEmpty) return;
  await tester.tap(omitir);
  await tester.pumpAndSettle();
}
