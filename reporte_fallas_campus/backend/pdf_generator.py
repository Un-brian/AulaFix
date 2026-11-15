# pdf_generator.py
# -----------------------------------------------------------
# Genera el PDF de un reporte usando la librería reportlab.
# El PDF incluye: número de reporte, área, descripción, fecha,
# estado y la foto tomada por el usuario.
# El PDF se crea en memoria (BytesIO), no se guarda en disco.
# -----------------------------------------------------------

import os
from datetime import datetime
from io import BytesIO

from reportlab.lib import colors
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.lib.units import cm
from reportlab.lib.utils import ImageReader
from reportlab.platypus import Image, Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle


def _formatear_fecha(fecha_iso):
    """Convierte '2026-11-14T18:30:00' a '14/11/2026 18:30'."""
    try:
        return datetime.fromisoformat(fecha_iso).strftime("%d/%m/%Y %H:%M")
    except ValueError:
        return fecha_iso


def _escapar(texto):
    """Escapa los caracteres especiales para que Paragraph no falle."""
    return (
        str(texto)
        .replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace("\n", "<br/>")
    )


def generar_pdf_reporte(reporte, carpeta_uploads):
    """
    Recibe un reporte (diccionario con los datos de la BD) y la carpeta
    donde están las imágenes. Devuelve un objeto BytesIO con el PDF.
    """
    buffer = BytesIO()

    # Documento tamaño carta con márgenes de 2 cm
    documento = SimpleDocTemplate(
        buffer,
        pagesize=letter,
        leftMargin=2 * cm,
        rightMargin=2 * cm,
        topMargin=2 * cm,
        bottomMargin=2 * cm,
        title=f"Reporte {reporte['id']}",
    )

    estilos = getSampleStyleSheet()
    elementos = []  # Lista de "piezas" que se dibujan en orden

    # ---------- Título ----------
    elementos.append(Paragraph("Reporte de falla en el campus", estilos["Title"]))
    elementos.append(Paragraph(f"Folio #{reporte['id']}", estilos["Heading2"]))
    elementos.append(Spacer(1, 0.5 * cm))

    # ---------- Tabla con los datos ----------
    estilo_celda = estilos["BodyText"]
    datos = [
        ["Área", Paragraph(_escapar(reporte["area"]), estilo_celda)],
        ["Descripción", Paragraph(_escapar(reporte["descripcion"]), estilo_celda)],
        ["Fecha", _formatear_fecha(reporte["fecha_creacion"])],
        ["Estado", reporte["estado"]],
    ]
    tabla = Table(datos, colWidths=[4 * cm, 13 * cm])
    tabla.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (0, -1), colors.HexColor("#E3F2FD")),
                ("FONTNAME", (0, 0), (0, -1), "Helvetica-Bold"),
                ("GRID", (0, 0), (-1, -1), 0.5, colors.grey),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("PADDING", (0, 0), (-1, -1), 6),
            ]
        )
    )
    elementos.append(tabla)
    elementos.append(Spacer(1, 0.8 * cm))

    # ---------- Foto ----------
    elementos.append(Paragraph("Evidencia fotográfica", estilos["Heading3"]))
    ruta_imagen = os.path.join(carpeta_uploads, reporte["imagen"])

    if os.path.exists(ruta_imagen):
        # Calculamos el tamaño para que la foto quepa sin deformarse
        ancho_original, alto_original = ImageReader(ruta_imagen).getSize()
        ancho_max = 15 * cm
        alto_max = 12 * cm
        escala = min(ancho_max / ancho_original, alto_max / alto_original)
        foto = Image(
            ruta_imagen,
            width=ancho_original * escala,
            height=alto_original * escala,
        )
        elementos.append(foto)
    else:
        elementos.append(Paragraph("(No se encontró la imagen del reporte)", estilo_celda))

    # ---------- Pie ----------
    elementos.append(Spacer(1, 0.8 * cm))
    generado = datetime.now().strftime("%d/%m/%Y %H:%M")
    elementos.append(Paragraph(f"Documento generado el {generado}", estilos["Italic"]))

    # Construimos el PDF y regresamos el puntero al inicio del buffer
    documento.build(elementos)
    buffer.seek(0)
    return buffer

