/// Rutas nombradas de la aplicación.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String business = '/business';
  static const String businessSetup = '/business/setup';
  static const String businessServices = '/business/services';
  static const String businessServiceAdd = '/business/services/add';
  static const String home = '/home';

  static String businessServiceEdit(String id) => '/business/services/$id';
}

/// Textos, claves y valores compartidos. Centralizados aquí para facilitar
/// una futura internacionalización (i18n).
abstract final class AppConstants {
  static const String appName = 'VitalNexo';
  static const String tagline = 'El nexo de tu salud y tu negocio médico.';
  static const String appVersion = '0.2.0';
  static const String apiBaseUrl = 'https://api.vitalnexo.com/v1';
  static const String tokenStorageKey = 'vitalnexo.auth.token';
  static const String businessStorageKey = 'vitalnexo.business';
  static const String categoriesStorageKey = 'vitalnexo.categories';
  static const String servicesStorageKeyPrefix = 'vitalnexo.services.';
  static const String webLogoStorageKeyPrefix = 'vitalnexo.logo.';

  static const Duration splashDuration = Duration(milliseconds: 1500);
  static const Duration mockLoginLatency = Duration(milliseconds: 1200);
  static const Duration mockSessionLatency = Duration(milliseconds: 300);
  static const Duration mockLogoutLatency = Duration(milliseconds: 200);

  // Credenciales de demostración
  static const String demoEmail = 'admin@vitalnexo.com';
  static const String demoPassword = '123456';
  static const String demoToken = 'vitalnexo.mock.token.admin';

  // Autenticación
  static const String welcomeBack = 'Bienvenido de nuevo';
  static const String loginSubtitle = 'Ingresa a tu espacio VitalNexo';
  static const String emailLabel = 'Correo electrónico';
  static const String emailHint = 'tu@correo.com';
  static const String passwordLabel = 'Contraseña';
  static const String passwordHint = 'Mínimo 6 caracteres';
  static const String loginButton = 'Iniciar sesión';
  static const String forgotPassword = '¿Olvidaste tu contraseña?';
  static const String orDivider = 'o';
  static const String continueAsGuest = 'Continuar como invitado';
  static const String footer = '© 2025 VitalNexo';
  static const String showPassword = 'Mostrar contraseña';
  static const String hidePassword = 'Ocultar contraseña';
  static const String comingSoon = 'Próximamente';
  static const String emailRequired = 'Ingresa tu correo electrónico';
  static const String emailInvalid = 'Ingresa un correo válido';
  static const String passwordRequired = 'Ingresa tu contraseña';
  static const String passwordTooShort =
      'La contraseña debe tener al menos 6 caracteres';
  static const String invalidCredentials = 'Credenciales inválidas';
  static const String unexpectedError =
      'Ocurrió un error inesperado. Intenta de nuevo.';

  // Sesión
  static const String guestName = 'Invitado';
  static const String guestRole = 'guest';
  static const String logout = 'Cerrar sesión';
  static const String logoutConfirmMessage =
      '¿Seguro que deseas cerrar sesión?';
  static const String retry = 'Reintentar';

  // Acciones comunes
  static const String cancel = 'Cancelar';
  static const String save = 'Guardar';
  static const String create = 'Crear';
  static const String edit = 'Editar';
  static const String delete = 'Eliminar';
  static const String activate = 'Activar';
  static const String deactivate = 'Desactivar';
  static const String active = 'Activo';
  static const String inactive = 'Inactivo';
  static const String free = 'Gratis';
  static const String noDuration = 'Sin duración';
  static const String minutesShort = 'min';

  // Home / estadísticas
  static const String appointments = 'Citas';
  static const String patients = 'Pacientes';
  static const String orders = 'Pedidos';
  static const String debts = 'Deudas';

  // Perfil de negocio
  static const String aboutTitle = 'Acerca de';
  static const String aboutPlaceholder =
      'Añade una descripción para tus pacientes.';
  static const String servicesSectionTitle = 'Mis servicios';
  static const String viewAll = 'Ver todos';
  static const String noServicesTitle = 'Aún no tienes servicios';
  static const String noServicesMessage =
      'Agrega los servicios que ofreces para que tus pacientes los conozcan.';
  static const String addService = 'Añadir servicio';
  static const String manageServices = 'Gestionar servicios';
  static const String growTitle = 'Amplía tu negocio';
  static const String inventory = 'Inventario';
  static const String reports = 'Reportes';
  static const String subscriptions = 'Suscripciones';
  static const String reminders = 'Recordatorios';

  static String get profileFooter => '$appName · v$appVersion';

  // Configuración del negocio
  static const String setupTitle = 'Cuéntanos de tu negocio';
  static const String editBusinessTitle = 'Editar negocio';
  static const String logoUpload = 'Subir logo';
  static const String logoChange = 'Cambiar logo';
  static const String businessNameLabel = 'Nombre del negocio';
  static const String businessNameHint = 'Ej. Consultorio San Rafael';
  static const String businessNameRequired = 'Ingresa el nombre de tu negocio';
  static const String categoryLabel = 'Categoría (rama)';
  static const String categoryHint = 'Selecciona una categoría';
  static const String categoryRequired = 'Selecciona una categoría';
  static const String descriptionLabel = 'Descripción';
  static const String descriptionHint =
      'Describe tu negocio en pocas palabras...';
  static const String saveBusiness = 'Guardar negocio';
  static const String newCategoryOption = '+ Crear nueva rama';
  static const String businessUpdated = 'Negocio actualizado';
  static const String businessWelcome = '¡Bienvenido a VitalNexo!';
  static const String logoPickError =
      'No se pudo actualizar el logo. Intenta de nuevo.';

  // Nueva categoría
  static const String newCategoryTitle = 'Nueva rama médica';
  static const String categoryNameLabel = 'Nombre de la rama';
  static const String categoryNameRequired = 'Ingresa un nombre para la rama';

  // Servicios
  static const String servicesTitle = 'Mis servicios';
  static const String newServiceTitle = 'Nuevo servicio';
  static const String editServiceTitle = 'Editar servicio';
  static const String serviceNameLabel = 'Nombre del servicio';
  static const String serviceNameRequired = 'Ingresa el nombre del servicio';
  static const String serviceDescriptionLabel = 'Descripción';
  static const String serviceDescriptionHint = 'Detalles del servicio...';
  static const String servicePriceLabel = 'Precio';
  static const String servicePriceHint = '0.00';
  static const String servicePriceInvalid = 'Ingresa un precio válido';
  static const String serviceDurationLabel = 'Duración';
  static const String serviceDurationHint = '0';
  static const String serviceDurationSuffix = 'min';
  static const String serviceDurationInvalid = 'Ingresa una duración válida';
  static const String serviceActive = 'Servicio activo';
  static const String deleteServiceTitle = 'Eliminar servicio';
  static const String deleteServiceMessage =
      '¿Seguro que deseas eliminar este servicio? Esta acción no se puede '
      'deshacer.';
  static const String serviceSaved = 'Servicio guardado';
  static const String serviceUpdated = 'Servicio actualizado';
  static const String serviceDeleted = 'Servicio eliminado';
  static const String serviceLoadError = 'No se pudieron cargar los servicios.';
}
