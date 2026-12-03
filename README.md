# Comparador de Teléfonos

Aplicación móvil hecha con **Flutter (Dart)** que compara las especificaciones de dos
teléfonos lado a lado, para ayudar a decidir cuál conviene más.

## Qué hace

1. **Login y registro.** Los usuarios se guardan en un archivo JSON dentro de la app,
   con las contraseñas cifradas con bcrypt.
2. **Búsqueda.** Escribes el nombre de dos teléfonos (por ejemplo "iPhone 15" o
   "Galaxy S24") y eliges de las sugerencias.
3. **Comparación.** Muestra las especificaciones por categoría, resalta en verde el
   mayor valor de RAM, frecuencia de pantalla, batería y cámara, e indica cuál
   teléfono gana en más aspectos. Al final, un botón permite comparar otros modelos.

Usuarios de prueba: `luis` / `123456` y `admin` / `admin123`.

## Arquitectura

Patrón MVVM con Provider para el estado.

```
lib/
  main.dart
  models/phone_specs.dart
  services/
    auth_service.dart          usuarios y sesión (JSON + bcrypt)
    phone_specs_service.dart   API de especificaciones, caché y datos sin conexión
  viewmodels/comparison_viewmodel.dart
  views/
    login_screen.dart
    search_screen.dart
    comparison_screen.dart
assets/
  logo.png
  users.json                   usuarios iniciales
```

## Datos de los teléfonos

Las especificaciones vienen de la API *Mobile Phone Specs Database* (RapidAPI) y se
guardan en caché en el dispositivo. Para usarla, pon tu clave en `apiKey` de
`lib/services/phone_specs_service.dart`. No subas tu clave real a un repositorio público.

Si no hay clave o la API no responde, la app usa teléfonos de ejemplo sin conexión
(Apple, Samsung, Google, Xiaomi...). Esos valores son aproximados.

## Ejecutar

```
flutter pub get
flutter run -d edge
```

## App para iPhone

El flujo de GitHub Actions (`.github/workflows/ios.yml`) compila la app sin firmar y
sube `app.ipa` como artefacto `app-ipa`. Se instala en el iPhone con iloader.
