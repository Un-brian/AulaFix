import os
from google import genai
from PIL import Image

API_KEY = os.environ.get("GEMINI_API_KEY", "")
client = genai.Client(api_key=API_KEY) if API_KEY else None

# Modelo recomendado directamente por la API en tu cuenta + respaldo automático
MODELOS_PREFERIDOS = [
    "gemini-3.5-flash-lite",
    "gemini-3.5-flash",
]


def _obtener_modelos_a_probar() -> list[str]:
    modelos = list(MODELOS_PREFERIDOS)
    try:
        for m in client.models.list():
            nombre = getattr(m, "name", "").replace("models/", "")
            metodos = getattr(m, "supported_generation_methods", []) or []
            if "gemini" in nombre and "generateContent" in metodos and nombre not in modelos:
                modelos.append(nombre)
    except Exception:
        pass
    return modelos


def mejorar_descripcion_reporte(area: str, descripcion_original: str, ruta_imagen: str = None) -> str:
    """
    Amplía la descripción breve del reporte usando el área y la fotografía
    para generar un diagnóstico técnico formal en el PDF.
    """
    if not client:
        print("[Aviso IA] No hay GEMINI_API_KEY configurada; se usará la descripción original.")
        return descripcion_original

    prompt = f"""
    Eres un asistente técnico de mantenimiento universitario para el sistema AulaFix.
    Redacta una descripción técnica clara, formal y detallada (máximo 2 párrafos cortos)
    para incluirla en un informe oficial en PDF dirigido al personal de mantenimiento.

    Datos del reporte:
    - Área afectada: {area}
    - Descripción del usuario: {descripcion_original}

    Instrucciones:
    1. Mantén los datos reportados por el usuario, pero redáctalos con lenguaje técnico y formal.
    2. Si se adjunta una imagen, describe brevemente lo que se observa en ella relacionado con la falla.
    3. Indica el posible impacto operativo en el área y qué revisión inicial requiere el técnico.
    4. Responde ÚNICAMENTE con el texto final en español, sin saludos, títulos ni símbolos Markdown (sin asteriscos ** ni #).
    """

    contenidos = [prompt]
    if ruta_imagen and os.path.exists(ruta_imagen):
        with Image.open(ruta_imagen) as img:
            contenidos.append(img.copy())

    for modelo in _obtener_modelos_a_probar():
        try:
            response = client.models.generate_content(
                model=modelo,
                contents=contenidos,
            )
            texto = response.text.strip()
            if texto:
                print(f"[IA OK] Descripción enriquecida con el modelo: {modelo}")
                return texto
        except Exception as e:
            print(f"[Aviso IA] Falló el modelo {modelo}: {e}")

    return descripcion_original