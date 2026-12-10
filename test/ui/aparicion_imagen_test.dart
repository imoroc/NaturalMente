import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:naturalmente/ui/aparicion_imagen.dart';

const _icono = 'assets/inicio/natu.webp';

Widget _imagen({bool reducido = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reducido),
  child: Center(
    child: Image.asset(
      _icono,
      width: 100,
      height: 100,
      frameBuilder: aparicionSuave,
    ),
  ),
);

void main() {
  tearDown(() {
    imageCache.clear();
    imageCache.clearLiveImages();
  });

  testWidgets('una imagen sin decodificar aparece con fundido', (tester) async {
    await tester.pumpWidget(_imagen());
    final fundido = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity),
    );
    expect(fundido.opacity, 0);
    expect(fundido.duration, duracionAparicion);
  });

  testWidgets('con el movimiento reducido aparece sin animación', (
    tester,
  ) async {
    await tester.pumpWidget(_imagen(reducido: true));
    final fundido = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity),
    );
    expect(fundido.duration, Duration.zero);
  });

  testWidgets('las imágenes comunes precargadas se pintan sin fundido', (
    tester,
  ) async {
    await tester.runAsync(precargarImagenesComunes);
    await tester.pumpWidget(_imagen());
    expect(find.byType(AnimatedOpacity), findsNothing);
    expect(find.byType(RawImage), findsOneWidget);
  });
}
