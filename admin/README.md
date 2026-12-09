# Banquillo · Administración

Panel web para el administrador, los administradores de club y los coordinadores: ven qué equipos están jugando ahora y las
alineaciones de los próximos partidos. Flutter Web contra la
API de [`../server`](../server/README.md), que guarda los datos en SQL Server.

Módulos: **Login · Dashboard · Equipos · Partidos · Ajustes** y, solo para el
administrador, **Administración** (clubes, usuarios y equipos de cada
entrenador) con un selector de club, y las solicitudes de alta pendientes. El
administrador de club tiene **Mi club** (alta de equipos y usuarios, equipos de
cada entrenador y plantilla de cada equipo).

Los jugadores se dan de alta a mano o importando una lista pegada, un archivo
(txt, CSV, Excel, página guardada), capturas o fotos, o el enlace de un acta de
la federación. El panel reutiliza el código de importación de la app
(dependencia `banquillo` en `../`). Las imágenes se leen en el navegador con
Tesseract.js (`web/ocr.js`), que se descarga de jsDelivr la primera vez.

Un club se da de alta en `/#/registro` (enlazado desde el login y desde
[`../landing`](../landing/README.md)) y no entra hasta que se aprueba.

## Puesta en marcha

1. Crea la base de datos, arranca la API y da de alta los usuarios siguiendo
   [`../server/README.md`](../server/README.md).
2. Ejecuta el panel:

```bash
flutter run -d chrome --dart-define=API_URL=http://localhost:5080
```

3. En la app Banquillo, compilada con la misma `API_URL`, entra en
   **Ajustes → Panel de coordinadores** con una cuenta de entrenador. Los
   partidos en juego se envían solos. Al conectar se descargan los equipos que
   tengas asignados, con sus jugadores; «Sincronizar ahora» los vuelve a descargar y sube equipos
   y partidos pendientes con su convocatoria.

Compilar: `flutter build web --dart-define=API_URL=https://tu-api --dart-define=LANDING_URL=https://tu-web`
(salida en `build/web`). El origen donde publiques el panel debe estar en
`Cors:Origins` de la API.
