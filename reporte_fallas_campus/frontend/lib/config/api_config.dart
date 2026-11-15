// api_config.dart
// -----------------------------------------------------------
// Aquí se configura la dirección del servidor Flask.
// - En el EMULADOR de Android, 10.0.2.2 apunta a la computadora (localhost).
// - En un CELULAR FÍSICO usa la IP de tu computadora en la red Wi-Fi,
//   por ejemplo: http://192.168.1.50:5000 (ambos en la misma red).
// -----------------------------------------------------------

class ApiConfig {
  // URL base del backend
  static const String baseUrl = 'http://10.0.2.2:5000';

  // Tiempo máximo de espera para cada petición
  static const Duration timeout = Duration(seconds: 20);

  // Construye la URL completa de una imagen guardada en /uploads
  static String urlImagen(String nombreArchivo) {
    return '$baseUrl/uploads/$nombreArchivo';
  }
}

