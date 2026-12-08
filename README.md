# Comparador de Teléfonos

Aplicación móvil hecha con **Flutter (Dart)** que compara las especificaciones de dos
teléfonos lado a lado y dice en qué aspectos gana cada uno.

**Descargas (siempre la última versión):**

| Plataforma | Archivo |
| --- | --- |
| Android | [ComparadorTelefonos.apk](https://github.com/ALEXIS-17PROMAX/Comparar_Telefonos/releases/latest/download/ComparadorTelefonos.apk) |
| iPhone | [ComparadorTelefonos.ipa](https://github.com/ALEXIS-17PROMAX/Comparar_Telefonos/releases/latest/download/ComparadorTelefonos.ipa) (sin firmar, ver [instalación](#cómo-instalarla)) |

## Qué es

Una app donde inicias sesión, buscas dos teléfonos por nombre (por ejemplo "iPhone 15"
y "Galaxy S24") y ves una comparación por categorías: pantalla, memoria, batería,
cámara, procesador, etc.

- Resalta en verde el mayor valor de **RAM, frecuencia de pantalla, batería y cámara**.
- Indica qué teléfono gana en más aspectos.
- Al final, un botón permite comparar otros modelos.
- Funciona sin internet con una lista de teléfonos de ejemplo (valores aproximados).

## Por qué esta idea y no otra

- **Es un problema real y cotidiano.** Al comprar un teléfono, las hojas de
  especificaciones están llenas de datos y es difícil ver las diferencias. Una
  comparación directa lo resuelve.
- **Cubre varios temas de una app móvil en un proyecto acotado:** consumo de una API
  externa, manejo de estado, almacenamiento local, autenticación y varias pantallas.
- **Es posible terminarla bien.** Una idea más grande (un juego, una red social)
  habría quedado a medias. Aquí cada pieza está completa y probada en un dispositivo real.
- **Se puede ampliar sin rehacerla:** más campos que comparar, favoritos, historial.

## Prerrequisitos

**Para usar la app:** un teléfono Android o un iPhone.

**Para desarrollarla o compilarla:**

- [Flutter](https://docs.flutter.dev/get-started/install) (canal stable, Dart 3 o superior).
- Git.
- Para Android: Android Studio (o solo el SDK de Android) y Java 17.
- Para iPhone: una Mac con Xcode. Sin Mac, el IPA se compila con GitHub Actions
  (ver [cómo compilarla](#cómo-compilarla)).
- Opcional: una clave gratuita de [RapidAPI](https://rapidapi.com) para datos reales.

## Cómo instalarla

### Android

1. En el teléfono, abre el link del APK de la tabla de arriba.
2. Cuando termine de descargar, ábrelo. Si Android lo pide, permite
   **instalar apps de origen desconocido** para tu navegador.
3. Toca **Instalar**.

El APK está firmado con la clave de depuración, por eso Android puede mostrar una
advertencia de seguridad. Es normal en un proyecto escolar.

### iPhone

El IPA no está firmado por Apple, así que hay que instalarlo con una herramienta que lo
firme con tu Apple ID:

1. Descarga el IPA desde la tabla de arriba, en una computadora.
2. Instala [iloader](https://github.com/nab138/iloader) (también sirven AltStore o
   Sideloadly) y conecta el iPhone con el cable.
3. Inicia sesión con tu Apple ID en la herramienta y elige **Importar IPA**.
4. En el iPhone: Ajustes → General → VPN y administración de dispositivos → confía en
   tu Apple ID.

Con un Apple ID gratuito la app **caduca a los 7 días**. Para renovarla, vuelve a
instalar el mismo IPA.

### Usuarios de prueba

`luis` / `123456` y `admin` / `admin123`. También puedes crear tu propia cuenta desde
**¿No tienes cuenta? Regístrate**.

## Cómo funciona

1. **Login.** `auth_service.dart` guarda los usuarios en un archivo JSON
   (`users.json`) dentro de la carpeta de documentos de la app. Las contraseñas se
   guardan con **bcrypt**, nunca en texto plano. En la versión web, el JSON se guarda
   en el almacenamiento del navegador. Al iniciar por primera vez se usa
   `assets/users.json` como punto de partida.
2. **Búsqueda.** Al escribir el nombre de un teléfono, la pantalla espera 400 ms y
   entonces el ViewModel pide sugerencias al servicio de especificaciones (así no se
   satura la API con cada letra).
3. **Datos.** `phone_specs_service.dart` consulta la API *Mobile Phone Specs
   Database* de RapidAPI y guarda en caché lo ya consultado. Si no hay clave, no hay
   internet o la API falla, usa teléfonos de ejemplo incluidos en el código.
4. **Comparación.** `comparison_screen.dart` junta los campos de ambos teléfonos,
   los muestra por categoría y compara los valores numéricos de RAM, frecuencia,
   batería y cámara para marcar al ganador.

### Estructura

```
lib/
  main.dart                      punto de entrada y tema
  models/phone_specs.dart        modelo de un teléfono y sus secciones
  services/
    auth_service.dart            usuarios y sesión (JSON + bcrypt)
    phone_specs_service.dart     API, caché y datos sin conexión
  viewmodels/
    comparison_viewmodel.dart    estado de la búsqueda y la comparación
  views/
    login_screen.dart
    search_screen.dart
    comparison_screen.dart
assets/
  logo.png
  users.json                     usuarios iniciales
.github/workflows/release.yml    compilación y release automáticos
```

## Stack tecnológico

| Parte | Tecnología |
| --- | --- |
| Lenguaje y framework | Dart y Flutter (Material 3) |
| Arquitectura y estado | MVVM con `provider` |
| Peticiones HTTP | `http` |
| Almacenamiento | `shared_preferences`, `path_provider` y archivo JSON |
| Seguridad | `bcrypt` |
| Datos | API Mobile Phone Specs Database (RapidAPI) |
| Compilación y releases | GitHub Actions |

## Cómo desarrollar la app

```bash
git clone https://github.com/ALEXIS-17PROMAX/Comparar_Telefonos.git
cd Comparar_Telefonos
flutter pub get
flutter run -d edge      # o -d chrome, o un emulador / teléfono conectado
```

**Datos reales (opcional).** Crea una cuenta en RapidAPI, suscríbete al plan gratuito
de *Mobile Phone Specs Database* y pon tu clave en `apiKey`, dentro de
`lib/services/phone_specs_service.dart`. Sin clave, la app usa los datos de ejemplo.
No subas tu clave real a un repositorio público.

**Revisar el código:**

```bash
flutter analyze
```

## Cómo compilarla

### Automáticamente (recomendado)

Cada `git push` a la rama `main` ejecuta `.github/workflows/release.yml`, que:

1. Compila el **APK** de Android en un servidor Linux.
2. Compila el **IPA** sin firmar de iOS en un servidor macOS.
3. Publica un **release nuevo** con los dos archivos, siempre con el mismo nombre, por
   lo que los links `releases/latest/download/ComparadorTelefonos.apk` y
   `.../ComparadorTelefonos.ipa` siempre apuntan a la última versión.

### A mano

```bash
flutter build apk --release                      # Android
flutter build ios --release --no-codesign        # iOS (solo en Mac)
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`. Para el IPA, copia
`build/ios/iphoneos/Runner.app` dentro de una carpeta `Payload`, comprímela en zip y
cambia la extensión a `.ipa`.

## Créditos

Datos de especificaciones: Mobile Phone Specs Database (RapidAPI). Proyecto escolar
desarrollado con ayuda de Claude (IA).
