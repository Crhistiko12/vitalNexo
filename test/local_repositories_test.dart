import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vitalnexo/features/business/data/business_repository.dart';
import 'package:vitalnexo/features/business/data/category_repository.dart';
import 'package:vitalnexo/features/business/data/logo_storage_service.dart';
import 'package:vitalnexo/features/business/model/business_category.dart';
import 'package:vitalnexo/features/business/model/business_model.dart';
import 'package:vitalnexo/features/business/viewmodel/business_viewmodel.dart';
import 'package:vitalnexo/features/services/data/service_repository.dart';
import 'package:vitalnexo/features/services/model/service_model.dart';
import 'package:vitalnexo/features/services/viewmodel/service_viewmodel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  group('BusinessRepository', () {
    test('guarda, carga y elimina el negocio', () async {
      final BusinessRepository repository = BusinessRepository(preferences);
      final DateTime now = DateTime(2026, 1, 1);
      final BusinessModel business = BusinessModel(
        id: 'business-1',
        name: 'Consultorio San Rafael',
        categoryId: 'consultorio',
        description: 'Atención médica familiar.',
        createdAt: now,
        updatedAt: now,
      );

      await repository.saveBusiness(business);
      final BusinessModel? loaded = await repository.loadBusiness();

      expect(loaded?.name, business.name);
      expect(loaded?.categoryId, business.categoryId);
      expect(loaded?.description, business.description);

      await repository.clearBusiness();
      expect(await repository.loadBusiness(), isNull);
    });
  });

  group('CategoryRepository', () {
    test('siembra las categorías base solo la primera vez', () async {
      final CategoryRepository repository = CategoryRepository(preferences);

      final List<BusinessCategory> categories = await repository
          .loadCategories();
      final List<BusinessCategory> reloaded = await CategoryRepository(
        preferences,
      ).loadCategories();

      expect(categories, hasLength(12));
      expect(categories.first.id, 'consultorio');
      expect(categories.every((item) => !item.isCustom), isTrue);
      expect(reloaded, hasLength(12));
    });

    test('crea una categoría personalizada y la persiste', () async {
      final CategoryRepository repository = CategoryRepository(preferences);

      final BusinessCategory created = await repository.addCategory(
        'Cardiología',
      );
      final List<BusinessCategory> loaded = await CategoryRepository(
        preferences,
      ).loadCategories();

      expect(created.isCustom, isTrue);
      expect(created.iconName, 'otro');
      expect(created.name, 'Cardiología');
      expect(loaded, hasLength(13));
      expect(
        loaded.any(
          (item) => item.id == created.id && item.name == 'Cardiología',
        ),
        isTrue,
      );
    });
  });

  group('ServiceRepository', () {
    ServiceModel buildService({
      required String id,
      String businessId = 'business-1',
      bool isActive = true,
    }) {
      return ServiceModel(
        id: id,
        businessId: businessId,
        name: 'Consulta',
        description: 'Consulta médica',
        price: 25,
        durationMinutes: 30,
        isActive: isActive,
        createdAt: DateTime(2026, 1, 1),
      );
    }

    test('guarda, actualiza, lista y elimina servicios', () async {
      final ServiceRepository repository = ServiceRepository(preferences);
      final ServiceModel first = buildService(id: 'service-1');
      final ServiceModel second = buildService(id: 'service-2');

      await repository.saveService(first);
      await repository.saveService(second);

      expect(await repository.listByBusiness('business-1'), hasLength(2));

      await repository.saveService(first.copyWith(isActive: false, price: 40));
      final List<ServiceModel> updated = await repository.listByBusiness(
        'business-1',
      );

      expect(updated, hasLength(2));
      expect(updated.first.isActive, isFalse);
      expect(updated.first.price, 40);

      await repository.deleteService('service-1');
      final List<ServiceModel> remaining = await repository.listByBusiness(
        'business-1',
      );

      expect(remaining, hasLength(1));
      expect(remaining.single.id, 'service-2');
    });
  });

  group('BusinessViewModel', () {
    test('crea el negocio y siembra 3 servicios inactivos', () async {
      final BusinessRepository businessRepository = BusinessRepository(
        preferences,
      );
      final ServiceRepository serviceRepository = ServiceRepository(
        preferences,
      );
      final BusinessViewModel viewModel = BusinessViewModel(
        businessRepository,
        CategoryRepository(preferences),
        serviceRepository,
        LogoStorageService(),
      );

      await viewModel.load();
      expect(viewModel.hasBusiness, isFalse);
      expect(viewModel.categories, hasLength(12));

      final bool saved = await viewModel.saveBusiness(
        name: 'Mi consultorio',
        categoryId: 'consultorio',
        description: 'Atención general.',
      );

      expect(saved, isTrue);
      expect(viewModel.business?.name, 'Mi consultorio');
      expect(viewModel.services, hasLength(3));
      expect(viewModel.services.every((item) => !item.isActive), isTrue);
      expect(viewModel.services.every((item) => item.price == 0), isTrue);
      expect(
        viewModel.services.every((item) => item.durationMinutes == 0),
        isTrue,
      );

      final ServiceViewModel serviceViewModel = ServiceViewModel(
        serviceRepository,
        viewModel,
      );
      await serviceViewModel.load();
      expect(serviceViewModel.services, hasLength(3));
    });
  });
}
