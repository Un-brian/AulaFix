# reporte_fallas_campus

MVP escolar para reportar fallas en el campus.

- **Frontend:** Flutter (Android, Material 3)
- **Backend:** Python + Flask
- **Base de datos:** SQLite (`sqlite3`, sin ORM)
- **PDF:** reportlab (backend) + `printing` (Flutter, para ver/imprimir)

## Estructura

```
reporte_fallas_campus/
├── backend/
│   ├── app.py              # Rutas Flask
│   ├── database.py         # Conexión SQLite + init_db()
│   ├── pdf_generator.py    # PDF con reportlab
│   ├── requirements.txt
│   ├── uploads/            # Fotos subidas
│   └── datos.db            # Se crea automáticamente
└── frontend/
    ├── pubspec.yaml
    ├── android/app/src/main/AndroidManifest.xml   # INTERNET + http permitido
    └── lib/
        ├── main.dart
        ├── config/api_config.dart
        ├── models/reporte.dart
        ├── services/api_service.dart
        ├── services/historial_local_service.dart
        ├── screens/
        │   ├── home_screen.dart
        │   ├── nuevo_reporte_screen.dart
        │   ├── historial_screen.dart
        │   ├── admin_screen.dart
        │   ├── detalle_reporte_screen.dart
        │   └── pdf_screen.dart
        └── widgets/estado_chip.dart
```

## 1. Ejecutar el backend (Windows / PowerShell)

```powershell
cd backend
python -m venv venv
.\venv\Scripts\Activate.ps1        # En macOS/Linux: source venv/bin/activate
pip install -r requirements.txt
python app.py
```

> Si PowerShell bloquea `Activate.ps1`, ejecuta una vez:
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

El servidor queda en `http://localhost:5000` (abre esa URL en el navegador: debe responder un JSON).
Al arrancar se crean automáticamente `datos.db` y la carpeta `uploads/`.

## 2. Ejecutar el frontend

1. Abre un emulador Android (Android Studio → Device Manager).
2. En otra terminal:

```powershell
cd frontend
flutter pub get
flutter run
```

- En el **emulador** la app usa `http://10.0.2.2:5000` (ya configurado).
- En un **celular físico**, cambia `baseUrl` en `lib/config/api_config.dart` por la IP de tu PC
  (por ejemplo `http://192.168.1.50:5000`; la ves con `ipconfig`). PC y celular deben estar en la misma red Wi-Fi
  y el Firewall de Windows debe permitir Python en el puerto 5000.

## 3. Pruebas manuales

| # | Prueba | Resultado esperado |
|---|--------|--------------------|
| 1 | Nuevo reporte → presionar **Enviar** sin llenar nada | Mensajes de error en área y descripción + SnackBar rojo |
| 2 | Llenar área y descripción pero sin foto → Enviar | SnackBar "Debes tomar una foto de la falla" |
| 3 | Llenar todo, tomar foto → Enviar | SnackBar verde "Reporte #N enviado", regresa al menú; aparece una imagen en `backend/uploads/` |
| 4 | Abrir **Mi historial** | Aparece el reporte con chip naranja **Pendiente** |
| 5 | **Administrador** → botón **Estado** → "En revisión" | El chip cambia a azul y sale SnackBar de confirmación |
| 6 | Volver a **Mi historial** (o deslizar hacia abajo) | El reporte ahora dice **En revisión** |
| 7 | Administrador → **Ver PDF** | Se ve el PDF con área, descripción, fecha, estado y foto |
| 8 | Administrador → ícono de **impresora** (o botón imprimir dentro del PDF) | Se abre el diálogo de impresión de Android (se puede "Guardar como PDF") |
| 9 | Detener Flask y abrir Historial | SnackBar rojo "No se pudo conectar con el servidor..." |
| 10 | Navegador: `http://localhost:5000/reportes/9999` | JSON `{"error": "Reporte no encontrado"}` con código 404 |

