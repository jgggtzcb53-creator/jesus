import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_11/main.dart';

void main() {
  testWidgets('muestra la pantalla inicial de login de farmacia', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Farmacia Central'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Crear cuenta'), findsOneWidget);
  });
}