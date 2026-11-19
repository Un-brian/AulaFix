# app.py
# -----------------------------------------------------------
# Servidor Flask del proyecto "reporte_fallas_campus".
# Rutas disponibles:
#   POST   /reportes               -> crear un reporte (texto + foto)
#   GET    /reportes               -> listar todos los reportes
#   GET    /reportes/<id>          -> ver el detalle de un reporte
#   PATCH  /reportes/<id>/estado   -> cambiar el estado de un reporte
#   GET    /reportes/<id>/pdf      -> descargar el PDF del reporte
#   GET    /uploads/<nombre>       -> ver la imagen guardada
# -----------------------------------------------------------

import os
import uuid
from datetime import datetime

from flask import Flask, jsonify, request, send_file, send_from_directory
from werkzeug.utils import secure_filename

from database import get_connection, init_db
from ia_helper import mejorar_descripcion_reporte
from pdf_generator import generar_pdf_reporte

# ---------- Configuración ----------
CARPETA_BASE = os.path.dirname(os.path.abspath(__file__))
CARPETA_UPLOADS = os.path.join(CARPETA_BASE, "uploads")

# Listas de valores permitidos
AREAS_PERMITIDAS = [
    "Biblioteca",
    "Laboratorio",
    "Aulas",
    "Baños",
    "Estacionamiento",
    "Pasillos",
    "Otro",
]
ESTADOS_PERMITIDOS = ["Pendiente", "En revisión", "Resuelto"]
EXTENSIONES_PERMITIDAS = {"jpg", "jpeg", "png"}

app = Flask(__name__)
# Tamaño máximo de la petición: 10 MB (para que no suban fotos gigantes)
app.config["MAX_CONTENT_LENGTH"] = 10 * 1024 * 1024
# Para que jsonify muestre acentos (ñ, é) tal cual y no como \u00f1
app.json.ensure_ascii = False


# ---------- Funciones de ayuda ----------
def fila_a_diccionario(fila):
    """Convierte una fila de SQLite (sqlite3.Row) en un diccionario."""
    return {
        "id": fila["id"],
        "area": fila["area"],
        "descripcion": fila["descripcion"],
        "imagen": fila["imagen"],
        "estado": fila["estado"],
        "fecha_creacion": fila["fecha_creacion"],
    }


def buscar_reporte(reporte_id):
    """Busca un reporte por id. Devuelve un diccionario o None si no existe."""
    conexion = get_connection()
    fila = conexion.execute(
        "SELECT * FROM reportes WHERE id = ?", (reporte_id,)
    ).fetchone()
    conexion.close()
    return fila_a_diccionario(fila) if fila else None


def extension_valida(nombre_archivo):
    """Revisa que el archivo tenga una extensión de imagen permitida."""
    if "." not in nombre_archivo:
        return False
    extension = nombre_archivo.rsplit(".", 1)[1].lower()
    return extension in EXTENSIONES_PERMITIDAS


# ---------- Rutas ----------
@app.route("/", methods=["GET"])
def inicio():
    """Ruta simple para comprobar que el servidor está funcionando."""
    return jsonify({"mensaje": "API de reporte de fallas del campus funcionando"})


@app.route("/reportes", methods=["POST"])
def crear_reporte():
    """Recibe area, descripcion e imagen (multipart/form-data) y crea el reporte."""
    area = request.form.get("area", "").strip()
    descripcion = request.form.get("descripcion", "").strip()
    imagen = request.files.get("imagen")

    # 1) Validaciones
    if not area:
        return jsonify({"error": "El campo 'area' es obligatorio"}), 400
    if area not in AREAS_PERMITIDAS:
        return jsonify({"error": f"Área no válida. Usa una de: {AREAS_PERMITIDAS}"}), 400
    if not descripcion:
        return jsonify({"error": "El campo 'descripcion' es obligatorio"}), 400
    if len(descripcion) > 500:
        return jsonify({"error": "La descripción no puede pasar de 500 caracteres"}), 400
    if imagen is None or imagen.filename == "":
        return jsonify({"error": "El campo 'imagen' es obligatorio"}), 400
    if not extension_valida(imagen.filename):
        return jsonify({"error": "La imagen debe ser .jpg, .jpeg o .png"}), 400

    # 2) Guardar la imagen con un nombre único para que no se repita
    extension = secure_filename(imagen.filename).rsplit(".", 1)[1].lower()
    nombre_imagen = f"{uuid.uuid4().hex}.{extension}"
    ruta_imagen_completa = os.path.join(CARPETA_UPLOADS, nombre_imagen)
    imagen.save(ruta_imagen_completa)

    # 2.5) Enriquecer la descripción con IA antes de guardarla (se reflejará en el PDF y la app)
    descripcion_enriquecida = mejorar_descripcion_reporte(
        area=area,
        descripcion_original=descripcion,
        ruta_imagen=ruta_imagen_completa,
    )

    # 3) Guardar los datos en SQLite (consulta parametrizada con ?)
    fecha = datetime.now().isoformat(timespec="seconds")
    conexion = get_connection()
    cursor = conexion.execute(
        "INSERT INTO reportes (area, descripcion, imagen, estado, fecha_creacion) "
        "VALUES (?, ?, ?, ?, ?)",
        (area, descripcion_enriquecida, nombre_imagen, "Pendiente", fecha),
    )
    conexion.commit()
    nuevo_id = cursor.lastrowid
    conexion.close()

    # 4) Responder con el reporte creado
    return jsonify(buscar_reporte(nuevo_id)), 201


@app.route("/reportes", methods=["GET"])
def listar_reportes():
    """Devuelve todos los reportes, del más reciente al más antiguo."""
    conexion = get_connection()
    filas = conexion.execute(
        "SELECT * FROM reportes ORDER BY fecha_creacion DESC, id DESC"
    ).fetchall()
    conexion.close()
    return jsonify([fila_a_diccionario(fila) for fila in filas])


@app.route("/reportes/<int:reporte_id>", methods=["GET"])
def detalle_reporte(reporte_id):
    """Devuelve un solo reporte o 404 si no existe."""
    reporte = buscar_reporte(reporte_id)
    if reporte is None:
        return jsonify({"error": "Reporte no encontrado"}), 404
    return jsonify(reporte)


@app.route("/reportes/<int:reporte_id>/estado", methods=["PATCH"])
def cambiar_estado(reporte_id):
    """Recibe JSON {"estado": "..."} y actualiza el estado del reporte."""
    if buscar_reporte(reporte_id) is None:
        return jsonify({"error": "Reporte no encontrado"}), 404

    datos = request.get_json(silent=True)  # silent=True: no truena si no es JSON
    if not datos or "estado" not in datos:
        return jsonify({"error": "Envía un JSON con el campo 'estado'"}), 400

    nuevo_estado = str(datos["estado"]).strip()
    if nuevo_estado not in ESTADOS_PERMITIDOS:
        return jsonify({"error": f"Estado no válido. Usa uno de: {ESTADOS_PERMITIDOS}"}), 400

    conexion = get_connection()
    conexion.execute(
        "UPDATE reportes SET estado = ? WHERE id = ?", (nuevo_estado, reporte_id)
    )
    conexion.commit()
    conexion.close()

    return jsonify(buscar_reporte(reporte_id))


@app.route("/reportes/<int:reporte_id>/pdf", methods=["GET"])
def pdf_reporte(reporte_id):
    """Genera y devuelve el PDF del reporte."""
    reporte = buscar_reporte(reporte_id)
    if reporte is None:
        return jsonify({"error": "Reporte no encontrado"}), 404

    pdf = generar_pdf_reporte(reporte, CARPETA_UPLOADS)
    return send_file(
        pdf,
        mimetype="application/pdf",
        as_attachment=False,  # False: se muestra en el navegador en vez de descargarse
        download_name=f"reporte_{reporte_id}.pdf",
    )


@app.route("/uploads/<path:nombre>", methods=["GET"])
def ver_imagen(nombre):
    """Sirve una imagen de la carpeta uploads (send_from_directory evita rutas peligrosas)."""
    return send_from_directory(CARPETA_UPLOADS, nombre)


# ---------- Manejo de errores en formato JSON ----------
@app.errorhandler(404)
def no_encontrado(error):
    return jsonify({"error": "Recurso no encontrado"}), 404


@app.errorhandler(405)
def metodo_no_permitido(error):
    return jsonify({"error": "Método HTTP no permitido en esta ruta"}), 405


@app.errorhandler(413)
def archivo_muy_grande(error):
    return jsonify({"error": "El archivo es demasiado grande (máximo 10 MB)"}), 413


@app.errorhandler(500)
def error_interno(error):
    return jsonify({"error": "Error interno del servidor"}), 500


# ---------- Arranque ----------
# Creamos la carpeta de imágenes y la tabla al iniciar
os.makedirs(CARPETA_UPLOADS, exist_ok=True)
init_db()

if __name__ == "__main__":
    # host="0.0.0.0" permite que el emulador o un celular en la misma red se conecten
    app.run(host="0.0.0.0", port=5000, debug=True)