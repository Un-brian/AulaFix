// main.dart
// -----------------------------------------------------------
// Punto de entrada de la app "Reporte de Fallas del Campus".
// Configura el tema (Material 3) y abre la pantalla de inicio.
// -----------------------------------------------------------

import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const ReporteFallasApp());
}

class ReporteFallasApp extends StatelessWidget {
  const ReporteFallasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reporte de Fallas del Campus',
      debugShowCheckedModeBanner: false,
      // Tema Material 3 con color principal índigo
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const HomeScreen(),
    );
  }
}
