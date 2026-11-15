// estado_chip.dart
// -----------------------------------------------------------
// Widget reutilizable que muestra el estado de un reporte
// como un "chip" de color:
//   Pendiente   -> naranja
//   En revisión -> azul
//   Resuelto    -> verde
// -----------------------------------------------------------

import 'package:flutter/material.dart';

class EstadoChip extends StatelessWidget {
  final String estado;

  const EstadoChip({super.key, required this.estado});

  // Devuelve el color según el estado
  Color _color() {
    switch (estado) {
      case 'Pendiente':
        return Colors.orange;
      case 'En revisión':
        return Colors.blue;
      case 'Resuelto':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // Devuelve el ícono según el estado
  IconData _icono() {
    switch (estado) {
      case 'Pendiente':
        return Icons.schedule;
      case 'En revisión':
        return Icons.build;
      case 'Resuelto':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Chip(
      avatar: Icon(_icono(), color: Colors.white, size: 18),
      label: Text(
        estado,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: color,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

