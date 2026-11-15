// historial_local_service.dart
// -----------------------------------------------------------
// Como el MVP no tiene inicio de sesión, el "historial del usuario"
// se arma guardando en el teléfono los IDs de los reportes que
// este dispositivo envió (con shared_preferences).
// Luego la pantalla de historial pide todos los reportes al backend
// y muestra solo los que tengan esos IDs.
// -----------------------------------------------------------

import 'package:shared_preferences/shared_preferences.dart';

class HistorialLocalService {
  // Llave con la que se guarda la lista en el teléfono
  static const String _llave = 'mis_reportes_ids';

  // Guarda el ID de un reporte recién creado
  static Future<void> guardarId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_llave) ?? [];
    if (!ids.contains(id.toString())) {
      ids.add(id.toString());
      await prefs.setStringList(_llave, ids);
    }
  }

  // Devuelve la lista de IDs guardados en este teléfono
  static Future<Set<int>> obtenerIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_llave) ?? [];
    return ids.map(int.parse).toSet();
  }
}

