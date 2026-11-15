// widget_test.dart
// -----------------------------------------------------------
// Prueba sencilla: verifica que el menú principal muestre
// las tres opciones (Nuevo reporte, Mi historial, Administrador).
// Ejecutar con: flutter test
// -----------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:reporte_fallas_campus/main.dart';
import 'package:reporte_fallas_campus/widgets/estado_chip.dart';

void main() {
  testWidgets('El menú principal muestra las tres opciones', (tester) async {
    await tester.pumpWidget(const ReporteFallasApp());

    expect(find.text('Nuevo reporte'), findsOneWidget);
    expect(find.text('Mi historial'), findsOneWidget);
    expect(find.text('Administrador'), findsOneWidget);
  });

  testWidgets('EstadoChip muestra el texto del estado', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: EstadoChip(estado: 'Resuelto')),
      ),
    );
    expect(find.text('Resuelto'), findsOneWidget);
  });
}
