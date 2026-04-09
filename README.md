# Nombre: HERLAN FABIO QUISPE PARI
# Paraleo: 3ro "B"

# Melodi

Reproductor de música local para Android desarrollado con Flutter. La aplicación escanea los archivos MP3 almacenados en el dispositivo y permite reproducirlos con una interfaz minimalista de tema oscuro.

## Características

- Escaneo automático de archivos MP3 desde el almacenamiento del dispositivo
- Reproducción de audio con controles básicos (play, pausa, siguiente, anterior)
- Mini reproductor persistente en la pantalla principal
- Barra de progreso con soporte para adelantar o retroceder en la canción
- Cola de reproducción basada en la lista de canciones escaneadas
- Interfaz en Material Design 3 con tema oscuro
- Compatibilidad con Android 10 en adelante (permisos diferenciados para Android 13+)

## Pantallas

**Splash:** Pantalla de carga inicial con animación de progreso. Navega automáticamente a la biblioteca tras 2 segundos.

**Biblioteca (Home):** Lista todas las canciones encontradas en el dispositivo. Incluye botón de reescaneo, acceso directo para reproducir todo desde el inicio y un mini reproductor al pie de la pantalla.

**Reproductor (Player):** Vista completa de la canción en reproducción. Muestra título, artista, barra de progreso con tiempos y los controles de navegación entre pistas.

## Estructura del proyecto

```
lib/
├── main.dart                           # Punto de entrada de la aplicación
├── models/
│   └── song.dart                       # Modelo de datos para una canción
├── screens/
│   ├── splash_screen.dart              # Pantalla de carga
│   ├── home_screen.dart                # Biblioteca de canciones
│   └── player_screen.dart              # Reproductor completo
├── services/
│   ├── audio_service.dart              # Gestión de reproducción de audio
│   └── media_scanner_service.dart      # Escaneo de archivos en el dispositivo
├── theme/
│   └── app_theme.dart                  # Tema visual de la aplicación
└── widgets/
    ├── album_art.dart                  # Placeholder de portada de álbum
    ├── mini_player.dart                # Reproductor compacto
    ├── progress_bar.dart               # Barra de progreso / seek
    └── song_tile.dart                  # Ítem de canción en la lista
```

## Dependencias principales

| Paquete | Versión | Uso |
|---|---|---|
| just_audio | ^0.9.46 | Motor de reproducción de audio |
| permission_handler | ^11.3.1 | Solicitud de permisos en tiempo de ejecución |
| cupertino_icons | ^1.0.8 | Iconos adicionales |

## Permisos de Android

La aplicación requiere los siguientes permisos declarados en `AndroidManifest.xml`:

- `READ_EXTERNAL_STORAGE` — Acceso al almacenamiento en Android 12 y anteriores
- `READ_MEDIA_AUDIO` — Acceso a archivos de audio en Android 13 en adelante
- `FOREGROUND_SERVICE` — Necesario para reproducción en segundo plano
- `WAKE_LOCK` — Evita que el dispositivo suspenda la reproducción

## Directorios de búsqueda

El escáner busca archivos `.mp3` de forma recursiva en las siguientes rutas:

- `/storage/emulated/0/Music`
- `/storage/emulated/0/Download`
- `/storage/emulated/0/Downloads`
- `/storage/emulated/0/DCIM`
- `/storage/emulated/0/` (como alternativa)

## Arquitectura y estado

La aplicación no usa ningún framework de gestión de estado. El estado global se maneja mediante dos singletons:

- **AudioService:** Controla la cola de reproducción, el estado del reproductor y expone streams reactivos para que los widgets se actualicen.
- **MediaScannerService:** Encapsula el acceso a permisos y el recorrido del sistema de archivos.

El estado local de las pantallas se gestiona con `StatefulWidget` y `setState`. Los widgets que necesitan actualizaciones en tiempo real (como `MiniPlayer`) escuchan directamente los streams de `AudioService`.

No hay base de datos ni caché persistente. Las canciones se escanean en cada inicio o cuando el usuario solicita un reescaneo manual.

## Requisitos para compilar

- Flutter SDK 3.x con Dart ^3.11.4
- Android Studio o VS Code con extensiones de Flutter y Dart
- Android SDK con compileSdkVersion compatible con Flutter (definido en `local.properties`)
- Gradle 8.x / AGP 8.11.1 / Kotlin 2.2.20

## Cómo ejecutar

1. Descarga el repositorio.
2. Ejecuta `flutter pub get` para instalar las dependencias.
3. Conecta un dispositivo Android o inicia un emulador.
4. Ejecuta `flutter run` para compilar e instalar en modo debug.

Para generar un APK de release:

```bash
flutter build apk --release
```

El APK resultante se genera en `build/app/outputs/flutter-apk/app-release.apk`.

## Limitaciones conocidas

- No extrae metadatos ID3 de los archivos. El título se obtiene del nombre del archivo y la duración se carga en tiempo de reproducción.
- No hay soporte para listas de reproducción ni canciones favoritas.
- No hay notificación de reproducción en la barra de estado ni control desde la pantalla de bloqueo.
- Solo soporta el formato MP3. Otros formatos de audio no son detectados por el escáner.
- La duración de las canciones aparece como 00:00 en la lista hasta que la canción es reproducida al menos una vez.

## Información de la aplicación

- **Nombre de paquete:** `com.example.melodi`
- **Versión:** 1.0.0+1
- **Plataforma objetivo:** Android
- **Tema:** Material Design 3, modo oscuro
