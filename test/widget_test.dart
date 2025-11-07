import 'package:flutter_test/flutter_test.dart';
import 'package:gallery_app/main.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('La app renderiza la barra de Álbumes en modo test',
      (WidgetTester tester) async {
    // Monta la app en modo test (sin permisos nativos ni PhotoManager):
    await tester.pumpWidget(const ModernGalleryApp(testMode: true));

    // Debería aparecer el título de la AppBar:
    expect(find.text('Álbumes'), findsOneWidget);
    expect(find.text('Vista de prueba'), findsOneWidget);

    // Y no debería existir el viejo contador:
    expect(find.text('0'), findsNothing);
    expect(find.byIcon(Icons.add), findsNothing);
  });
}
