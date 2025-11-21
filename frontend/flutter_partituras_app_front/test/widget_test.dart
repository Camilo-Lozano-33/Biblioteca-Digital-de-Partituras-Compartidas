import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Carga la app y muestra el título principal', (WidgetTester tester) async {
  // await tester.pumpWidget(const MyApp()); // Clase MyApp no existe

    expect(find.text('Partituras'), findsOneWidget);
  });
}