// api_service.dart
// -----------------------------------------------------------
// Todas las llamadas HTTP al backend Flask están en este archivo.
// Las pantallas solo llaman a estos métodos y no se preocupan por
// URLs, JSON ni códigos de estado.
// -----------------------------------------------------------

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/reporte.dart';

class ApiService {
  // ---------- Crear reporte (POST /reportes) ----------
  // Envía texto + foto usando multipart/form-data
  static Future<Reporte> crearReporte({
    required String area,
    required String descripcion,
    required File foto,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/reportes');
    final peticion = http.MultipartRequest('POST', url);

    // Campos de texto
    peticion.fields['area'] = area;
    peticion.fields['descripcion'] = descripcion;

    // Archivo de imagen (el backend espera el campo "imagen")
    peticion.files.add(
      await http.MultipartFile.fromPath(
        'imagen',
        foto.path,
        filename: _nombreArchivo(foto.path),
      ),
    );

    final respuesta = await _ejecutar(() async {
      final streamed = await peticion.send().timeout(ApiConfig.timeout);
      return http.Response.fromStream(streamed);
    });

    if (respuesta.statusCode == 201) {
      return Reporte.fromJson(_decodificar(respuesta));
    }
    throw Exception(_mensajeError(respuesta));
  }

  // ---------- Listar reportes (GET /reportes) ----------
  static Future<List<Reporte>> obtenerReportes() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/reportes');
    final respuesta =
        await _ejecutar(() => http.get(url).timeout(ApiConfig.timeout));

    if (respuesta.statusCode == 200) {
      final List<dynamic> lista = _decodificar(respuesta);
      return lista
          .map((item) => Reporte.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception(_mensajeError(respuesta));
  }

  // ---------- Detalle de un reporte (GET /reportes/<id>) ----------
  static Future<Reporte> obtenerReporte(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/reportes/$id');
    final respuesta =
        await _ejecutar(() => http.get(url).timeout(ApiConfig.timeout));

    if (respuesta.statusCode == 200) {
      return Reporte.fromJson(_decodificar(respuesta));
    }
    throw Exception(_mensajeError(respuesta));
  }

  // ---------- Cambiar estado (PATCH /reportes/<id>/estado) ----------
  static Future<Reporte> cambiarEstado(int id, String nuevoEstado) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/reportes/$id/estado');
    final respuesta = await _ejecutar(
      () => http
          .patch(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'estado': nuevoEstado}),
          )
          .timeout(ApiConfig.timeout),
    );

    if (respuesta.statusCode == 200) {
      return Reporte.fromJson(_decodificar(respuesta));
    }
    throw Exception(_mensajeError(respuesta));
  }

  // ---------- Descargar PDF (GET /reportes/<id>/pdf) ----------
  // Devuelve los bytes del PDF para mostrarlo o imprimirlo con "printing"
  static Future<Uint8List> descargarPdf(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/reportes/$id/pdf');
    final respuesta =
        await _ejecutar(() => http.get(url).timeout(ApiConfig.timeout));

    if (respuesta.statusCode == 200) {
      return respuesta.bodyBytes;
    }
    throw Exception(_mensajeError(respuesta));
  }

  // =========================================================
  // Funciones privadas de ayuda
  // =========================================================

  // Ejecuta la petición y traduce los errores de red a mensajes claros
  static Future<http.Response> _ejecutar(
    Future<http.Response> Function() peticion,
  ) async {
    try {
      return await peticion();
    } on SocketException {
      throw Exception(
        'No se pudo conectar con el servidor. ¿Está corriendo Flask?',
      );
    } on TimeoutException {
      throw Exception('El servidor tardó demasiado en responder.');
    } on http.ClientException {
      throw Exception('Error de conexión con el servidor.');
    }
  }

  // Decodifica el JSON usando UTF-8 (para que se vean bien los acentos)
  static dynamic _decodificar(http.Response respuesta) {
    return jsonDecode(utf8.decode(respuesta.bodyBytes));
  }

  // Obtiene el mensaje de error que manda Flask en {"error": "..."}
  static String _mensajeError(http.Response respuesta) {
    try {
      final datos = _decodificar(respuesta);
      if (datos is Map && datos['error'] != null) {
        return datos['error'].toString();
      }
    } catch (_) {
      // Si la respuesta no es JSON, usamos un mensaje genérico
    }
    return 'Error del servidor (código ${respuesta.statusCode})';
  }

  // Obtiene el nombre del archivo a partir de su ruta.
  // Si no tiene extensión válida, lo nombramos "foto.jpg".
  static String _nombreArchivo(String ruta) {
    final nombre = ruta.split(Platform.pathSeparator).last;
    final minusculas = nombre.toLowerCase();
    if (minusculas.endsWith('.jpg') ||
        minusculas.endsWith('.jpeg') ||
        minusculas.endsWith('.png')) {
      return nombre;
    }
    return 'foto.jpg';
  }
}

