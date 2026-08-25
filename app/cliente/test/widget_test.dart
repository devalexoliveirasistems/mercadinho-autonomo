import 'package:flutter_test/flutter_test.dart';

import 'package:cliente/main.dart';

void main() {
  testWidgets('Tela inicial do Mercadinho Autônomo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MercadoAutonomoApp());

    expect(find.text('Mercadinho Autônomo'), findsOneWidget);
    expect(find.text('ENTRAR'), findsOneWidget);
    expect(find.text('CRIAR CONTA'), findsOneWidget);
  });
}
