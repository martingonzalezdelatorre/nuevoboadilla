# Banquillo

App de gestión de partidos para entrenadores de fútbol base. Una sola base de
código Flutter para **Web, Windows, Linux, Android e iOS/iPad**, pensada para
usarse en la banda: botones grandes, tema claro u oscuro, pantalla siempre encendida
durante el partido y datos guardados en el dispositivo (funciona sin conexión).

## Qué hace

| Área | Funcionalidad |
|---|---|
| Equipos y plantilla | Varios equipos, jugadores con dorsal, posición, foto y estado activo/inactivo |
| Preparar partido | Rival, fecha, local/visitante, competición; 7 u 11 jugadores, partes, minutos, cambios ilimitados con reentrada; convocatoria, titulares/suplentes y dorsal distinto por partido (con aviso de repetidos) |
| Cronómetro | Iniciar, pausar, reanudar, terminar parte/partido; `mm:ss` y tiempo añadido (`35+2`). Se calcula con marcas de tiempo y se guarda en la BBDD, así sobrevive a segundo plano, bloqueo de pantalla o recarga |
| Cambios | Un toque en el campo + un toque en el banquillo (en cualquier orden), deshacer, editar minuto, reentradas |
| Goles y tarjetas | Gol con asistencia, gol rival, propia puerta; amarilla/roja; la 2.ª amarilla es roja; el expulsado sale y no vuelve |
| Minutos | Tramos por jugador (`Entra 0' – Sale 22' \| Entra 40' – Sale 58' → 40 min`), línea de tiempo, estadísticas de temporada |
| Resumen | Resultado, goleadores, tarjetas, línea de tiempo, tabla de minutos; exporta **PDF**, **imagen** y **CSV** |

## Requisitos

- Flutter estable (probado con **3.44.2**, Dart 3.12).
- Según la plataforma de destino (ver abajo). Comprueba tu entorno con `flutter doctor`.

```powershell
flutter pub get
flutter run -d windows     # o: chrome, linux, <id de dispositivo Android/iOS>
flutter test               # 70+ tests
```

## Estructura

```
lib/
├─ app/                 # MaterialApp, rutas (go_router), temas
├─ core/
│  ├─ database/         # Drift: tablas y AppDatabase (esquema v2)
│  └─ responsive/       # breakpoint móvil / ancho (700 px)
├─ l10n/                # app_es.arb (español por defecto; añade app_xx.arb para más idiomas)
└─ features/
   ├─ teams/            # equipos y plantilla
   ├─ match_setup/      # preparación y convocatoria
   ├─ match_live/       # cronómetro, cambios, goles, tarjetas
   ├─ summary/          # resumen y exportación (PDF, imagen, CSV)
   └─ stats/            # estadísticas de temporada
        └─ cada feature: domain/ (lógica pura) · data/ (Drift) · presentation/ (Riverpod + UI)
```

Cada feature accede a los datos mediante una interfaz de repositorio
(`domain/*_repository.dart`). Para leer de la API (`server/`) más adelante basta con
implementar esas interfaces y cambiar el provider que las crea.

### Diseño del tiempo de partido

Todo se guarda en **segundos de partido**: `índiceParte × minutosParte × 60 +
segundosJugadosEnLaParte`. La 2.ª parte empieza siempre en el minuto
configurado (p. ej. 35:00), aunque la 1.ª se alargara; el tiempo añadido solapa
en coordenadas con la parte siguiente pero **no se duplica**, porque los
minutos se calculan sumando duraciones de tramos y cada tramo pertenece a una
sola parte.

## Código generado

Después de cambiar tablas Drift o textos `.arb`:

```powershell
dart run build_runner build --delete-conflicting-outputs   # Drift (*.g.dart)
flutter gen-l10n                                           # textos
```

Si cambias el esquema de la BBDD, sube `schemaVersion` en
`lib/core/database/app_database.dart` y añade el paso en `onUpgrade`.

---

## Compilar cada plataforma

### Web

```powershell
flutter build web            # salida en build/web
```

- `web/sqlite3.wasm` y `web/drift_worker.js` son necesarios para la BBDD en el
  navegador. Son de la release de Drift **igual a la versión de `drift` en
  `pubspec.lock`** (ahora 2.35.4): si actualizas Drift, descárgalos de nuevo de
  `https://github.com/simolus3/drift/releases` (assets de esa versión).
- El servidor debe servir `.wasm` como `application/wasm` (casi todos lo hacen).
- Para mejor rendimiento de almacenamiento Drift usa OPFS si el servidor envía
  `Cross-Origin-Opener-Policy: same-origin` y `Cross-Origin-Embedder-Policy:
  require-corp`; sin ellos usa IndexedDB y funciona igual.
- Si lo publicas en una subcarpeta: `flutter build web --base-href /banquillo/`.
- Probar en local: `flutter run -d chrome`.
- Los datos viven en el navegador: **borrar datos del sitio los elimina**.

### Windows

Requisitos: Windows 10/11, **Visual Studio 2022 o superior con la carga de
trabajo "Desarrollo para el escritorio con C++"**, y el *Modo desarrollador*
activado (Configuración → Privacidad y seguridad → Para programadores) para
los enlaces simbólicos de los plugins.

```powershell
flutter build windows        # build/windows/x64/runner/Release/
```

Distribuye **toda** la carpeta `Release` (el `.exe` necesita las DLL y `data/`).
Los PDF/imagen/CSV se guardan en la carpeta Descargas y la app muestra la ruta.

### Linux

```bash
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev
flutter build linux          # build/linux/x64/release/bundle/
```

Distribuye toda la carpeta `bundle`.

### Android (móvil y tablet)

Requisitos: Android Studio con SDK, **Android SDK Command-line Tools** y
licencias aceptadas (`flutter doctor --android-licenses`).

```powershell
flutter build apk --release          # build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release    # para Google Play
```

Para publicar: crea un *keystore* y configúralo en `android/app/build.gradle`
(guía: https://docs.flutter.dev/deployment/android#sign-the-app). Sin firma de
release, la app se firma con la clave de depuración (solo para pruebas).
Exportar PDF/imagen/CSV abre la hoja de compartir del sistema.

### iPhone y iPad

Requiere **un Mac con Xcode** y una cuenta de desarrollador de Apple.

```bash
flutter build ios --release          # o: flutter build ipa
open ios/Runner.xcworkspace          # configura Signing & Capabilities (Team)
```

- Ya incluye el texto de permiso de fotos (`NSPhotoLibraryUsageDescription`)
  para la foto del jugador.
- Cambia el *Bundle Identifier* (`com.banquillo.banquillo`) por el tuyo.
- Exportar abre la hoja de compartir del sistema.

> Windows/Linux/Web se pueden compilar sin Mac; **iOS no** (limitación de Apple).

---

## Cómo probar a mano (recorrido rápido)

1. **Equipos:** crea un equipo y 10 jugadores (dorsales 1–10).
2. **Preparar:** *Partidos → Nuevo partido*, 7 jugadores en el campo, convoca a los 10, marca 7 titulares → *Guardar y empezar*.
3. **Partido:** *Empezar partido*; toca un jugador del campo y uno del banquillo (cambio al instante); pausa/reanuda; *Gol*, *Tarjeta*; prueba *Deshacer cambio* y editar minutos desde *Historial*.
4. **Robustez:** cierra la app (o recarga la web) a mitad de partido y vuelve a entrar: el reloj sigue donde debe.
5. **Final:** *Terminar parte*, *Empezar 2.ª parte*, *Terminar partido* → *Ver resumen*; exporta PDF, imagen y CSV.
6. **Estadísticas:** *Plantilla → Estadísticas* tras jugar varios partidos.

## Límites conocidos

- Los datos son locales a cada dispositivo/navegador (sin sincronización ni copia de seguridad todavía).
- El tema claro/oscuro no se recuerda entre sesiones (por defecto, claro).
- Sin icono de app personalizado: añade uno (p. ej. con `flutter_launcher_icons`).
- "Gol en propia puerta" es el de un jugador propio (suma al rival); no hay botón para un propia puerta del rival a nuestro favor.
- Los cambios hechos en el descanso se anotan al inicio de la parte siguiente y no se pueden editar de minuto.
