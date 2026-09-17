// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:urban_mobility/app.dart';

void main() {
  testWidgets('App carrega a tela inicial', (WidgetTester tester) async {
    // Monta o app e espera a navegação inicial estabilizar.
    await tester.pumpWidget(const UrbanMobilityApp());
    await tester.pumpAndSettle();

    // Valida se a barra de navegação principal foi renderizada.
    expect(find.text('Início'), findsOneWidget);
  });
}
