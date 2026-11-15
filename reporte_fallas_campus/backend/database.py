# database.py
# -----------------------------------------------------------
# Este archivo se encarga de todo lo relacionado con SQLite:
#   - get_connection(): abre una conexión a la base de datos.
#   - init_db(): crea la tabla "reportes" si todavía no existe.
# Usamos el módulo sqlite3 que ya viene incluido en Python (sin ORM).
# -----------------------------------------------------------

import os
import sqlite3

# Ruta absoluta de la carpeta donde está este archivo (backend/)
CARPETA_BASE = os.path.dirname(os.path.abspath(__file__))

# El archivo de la base de datos se crea automáticamente en backend/datos.db
RUTA_DB = os.path.join(CARPETA_BASE, "datos.db")


def get_connection():
    """Abre y devuelve una conexión a la base de datos SQLite."""
    conexion = sqlite3.connect(RUTA_DB)
    # row_factory permite acceder a las columnas por nombre: fila["area"]
    conexion.row_factory = sqlite3.Row
    return conexion


def init_db():
    """Crea la tabla 'reportes' si no existe. Se llama al arrancar app.py."""
    conexion = get_connection()
    conexion.execute(
        """
        CREATE TABLE IF NOT EXISTS reportes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            area TEXT NOT NULL,
            descripcion TEXT NOT NULL,
            imagen TEXT NOT NULL,
            estado TEXT NOT NULL DEFAULT 'Pendiente',
            fecha_creacion TEXT NOT NULL
        )
        """
    )
    conexion.commit()
    conexion.close()

