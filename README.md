# VitalNexo

**El nexo de tu salud y tu negocio médico.**

App móvil multiplataforma (Android/iOS/Web) para la gestión integral de
consultorios, farmacias, ópticas, pediatría y clínicas pequeñas.

La versión **0.2.0** incorpora el perfil del negocio, el onboarding con logo y
categorías, y la gestión de servicios con persistencia local.

## Cómo correr

```bash
flutter pub get
flutter run                # Android / iOS
flutter run -d chrome      # Referencia web
```

Verificación de calidad:

```bash
flutter analyze
flutter test
flutter build web
```

## Credenciales de prueba

| Campo      | Valor                 |
| ---------- | --------------------- |
| Correo     | `admin@vitalnexo.com` |
| Contraseña | `123456`              |

Cualquier otra combinación muestra `Credenciales inválidas`. También existe la
opción **Continuar como invitado** (sesión en memoria, no persiste al reiniciar).

## Flujo

1. `/splash` muestra la marca durante 1.5 s y revisa el token seguro.
2. Sin token → `/login`. Con token y sin negocio → `/business/setup`; con
   negocio → `/business`.
3. El onboarding permite subir logo, elegir categoría (o crear una nueva),
   escribir una descripción y guardar el negocio.
4. El perfil muestra logo, datos del negocio, estadísticas base, los primeros
   servicios y accesos a módulos futuros.
5. La gestión de servicios permite crear, editar, activar/desactivar y eliminar.
6. Logout en el AppBar → elimina el token y regresa a `/login`.

## Rutas principales

| Ruta                          | Pantalla                     |
| ----------------------------- | ---------------------------- |
| `/splash`                     | Restauración de sesión       |
| `/login`                      | Inicio de sesión             |
| `/business`                   | Perfil del negocio           |
| `/business/setup`             | Onboarding                   |
| `/business/setup?edit=true`   | Edición del negocio          |
| `/business/services`          | Lista de servicios           |
| `/business/services/add`      | Nuevo servicio               |
| `/business/services/:id`      | Editar servicio              |
| `/home`                       | Redirección a `/business`    |

## Persistencia

- Token de sesión: `flutter_secure_storage`.
- Negocio, categorías y servicios: `shared_preferences` como JSON local.
- Categorías base: consultorio, farmacia, óptica, pediatría, odontología,
  laboratorio, psicología, nutrición, fisioterapia, dermatología, ginecología
  y otro. Las ramas personalizadas usan un id único.
- Al crear el primer negocio se siembran 3 servicios sugeridos (inactivos) para
  consultorio, farmacia, óptica o pediatría.
- Logo móvil: `image_picker` + copia al directorio de documentos en `logos/`.
  El modelo guarda solo el nombre del archivo. En web se usa un fallback local
  con `shared_preferences` para mantener la referencia compilando.
- iOS requiere `NSPhotoLibraryUsageDescription` para elegir el logo.

## Stack

- Flutter / Dart 3 (null-safe)
- Material 3 (`material_ui` en Flutter 3.50+)
- MVVM: Model · View · ViewModel
- Provider + ChangeNotifier
- go_router con redirect protegido y `refreshListenable`
- dio (cliente listo; autenticación aún mock)
- flutter_secure_storage · shared_preferences · image_picker · uuid
- path_provider + path (almacenamiento local del logo)
- google_fonts (Fraunces + Manrope)

## Estructura

```text
lib/
├── main.dart                 # Inyección de dependencias con Provider
├── app.dart                  # MaterialApp.router
├── core/
│   ├── theme/                # Paleta, tipografía y tema Material 3
│   ├── router/               # Rutas y guardas de sesión/negocio
│   ├── storage/              # Almacenamiento seguro del token
│   ├── network/              # Cliente Dio
│   ├── constants/            # Textos, rutas y claves
│   └── widgets/              # Botones y campo de texto reutilizables
└── features/
    ├── auth/                 # Login mock, modelos y AuthViewModel
    ├── business/
    │   ├── data/             # Repositorios, categorías y almacenamiento de logo
    │   ├── model/            # BusinessModel y BusinessCategory
    │   ├── viewmodel/        # BusinessViewModel
    │   └── view/             # Perfil, onboarding y widgets
    ├── services/
    │   ├── data/             # ServiceRepository y sugerencias
    │   ├── model/            # ServiceModel
    │   ├── viewmodel/        # ServiceViewModel
    │   └── view/             # Lista y formulario de servicios
    └── splash/view/          # SplashScreen
```

## Próximas iteraciones

Conectar el backend real con Dio, sincronizar negocio/servicios y desarrollar
los módulos de citas, pacientes, pedidos, deudas, inventario, reportes y
recordatorios.
