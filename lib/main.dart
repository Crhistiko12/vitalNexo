import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/network/dio_client.dart';
import 'core/storage/secure_storage_service.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/auth_repository_mock.dart';
import 'features/auth/viewmodel/auth_viewmodel.dart';
import 'features/business/data/business_repository.dart';
import 'features/business/data/category_repository.dart';
import 'features/business/data/logo_storage_service.dart';
import 'features/business/viewmodel/business_viewmodel.dart';
import 'features/services/data/service_repository.dart';
import 'features/services/viewmodel/service_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final SecureStorageService secureStorage = SecureStorageService();
  final AuthRepository authRepository = AuthRepositoryMock();
  final AuthViewModel authViewModel = AuthViewModel(
    authRepository,
    secureStorage,
  );

  final BusinessRepository businessRepository = BusinessRepository(preferences);
  final CategoryRepository categoryRepository = CategoryRepository(preferences);
  final ServiceRepository serviceRepository = ServiceRepository(preferences);
  final LogoStorageService logoStorageService = LogoStorageService();

  final BusinessViewModel businessViewModel = BusinessViewModel(
    businessRepository,
    categoryRepository,
    serviceRepository,
    logoStorageService,
  );
  await businessViewModel.load();

  final ServiceViewModel serviceViewModel = ServiceViewModel(
    serviceRepository,
    businessViewModel,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<DioClient>.value(value: DioClient()),
        Provider<SecureStorageService>.value(value: secureStorage),
        Provider<AuthRepository>.value(value: authRepository),
        Provider<SharedPreferences>.value(value: preferences),
        Provider<BusinessRepository>.value(value: businessRepository),
        Provider<CategoryRepository>.value(value: categoryRepository),
        Provider<ServiceRepository>.value(value: serviceRepository),
        Provider<LogoStorageService>.value(value: logoStorageService),
        ChangeNotifierProvider<AuthViewModel>.value(value: authViewModel),
        ChangeNotifierProvider<BusinessViewModel>.value(
          value: businessViewModel,
        ),
        ChangeNotifierProvider<ServiceViewModel>.value(value: serviceViewModel),
      ],
      child: const VitalNexoApp(),
    ),
  );
}
