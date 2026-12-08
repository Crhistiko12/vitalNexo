import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../services/data/service_repository.dart';
import '../../services/data/service_seed_data.dart';
import '../../services/model/service_model.dart';
import '../data/business_repository.dart';
import '../data/category_repository.dart';
import '../data/logo_storage_service.dart';
import '../model/business_category.dart';
import '../model/business_model.dart';

class BusinessViewModel extends ChangeNotifier {
  BusinessViewModel(
    this._businessRepository,
    this._categoryRepository,
    this._serviceRepository,
    this._logoStorageService,
  );

  final BusinessRepository _businessRepository;
  final CategoryRepository _categoryRepository;
  final ServiceRepository _serviceRepository;
  final LogoStorageService _logoStorageService;

  BusinessModel? _business;
  List<BusinessCategory> _categories = [];
  List<ServiceModel> _services = [];
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isPickingLogo = false;
  String? _errorMessage;

  /// Solo cambia cuando aparece o desaparece el negocio. El router escucha
  /// esto en lugar del ViewModel completo para no rehacer la navegación cada
  /// vez que se guarda un servicio.
  final ValueNotifier<bool> businessPresence = ValueNotifier<bool>(false);

  BusinessModel? get business => _business;
  List<BusinessCategory> get categories => List.unmodifiable(_categories);
  List<ServiceModel> get services => List.unmodifiable(_services);
  bool get hasBusiness => _business != null;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isPickingLogo => _isPickingLogo;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _business = await _businessRepository.loadBusiness();
      _categories = await _categoryRepository.loadCategories();
      _services = _business == null
          ? []
          : await _serviceRepository.listByBusiness(_business!.id);
      businessPresence.value = _business != null;
    } catch (_) {
      _errorMessage = AppConstants.unexpectedError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshServices() async {
    final BusinessModel? current = _business;
    if (current == null) {
      _services = [];
      notifyListeners();
      return;
    }

    try {
      _services = await _serviceRepository.listByBusiness(current.id);
    } catch (_) {
      _errorMessage = AppConstants.serviceLoadError;
    }
    notifyListeners();
  }

  void replaceService(ServiceModel service) {
    final int index = _services.indexWhere(
      (ServiceModel item) => item.id == service.id,
    );

    if (index >= 0) {
      _services = [..._services]..[index] = service;
    } else {
      _services = [..._services, service];
    }

    notifyListeners();
  }

  void removeService(String id) {
    _services = _services
        .where((ServiceModel service) => service.id != id)
        .toList();
    notifyListeners();
  }

  Future<BusinessCategory?> createCategory(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    try {
      final BusinessCategory category = await _categoryRepository.addCategory(
        trimmed,
      );
      _categories = [..._categories, category];
      _errorMessage = null;
      notifyListeners();
      return category;
    } catch (_) {
      _errorMessage = AppConstants.unexpectedError;
      notifyListeners();
      return null;
    }
  }

  Future<String?> pickLogo() async {
    if (_isPickingLogo) {
      return null;
    }

    _isPickingLogo = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _logoStorageService.pickAndSaveLogo();
    } catch (_) {
      _errorMessage = AppConstants.logoPickError;
      return null;
    } finally {
      _isPickingLogo = false;
      notifyListeners();
    }
  }

  Future<void> discardLogo(String? filename) async {
    if (filename == null || filename == _business?.logoFilename) {
      return;
    }

    try {
      await _logoStorageService.deleteLogo(filename);
    } catch (_) {
      // Un logo huérfano no debe bloquear el flujo del usuario.
    }
  }

  Future<ImageProvider?> resolveLogoImage(String? filename) async {
    if (filename == null) {
      return null;
    }

    try {
      return await _logoStorageService.resolveLogoImage(filename);
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveBusiness({
    required String name,
    required String categoryId,
    required String description,
    String? logoFilename,
  }) async {
    if (_isSaving) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    final BusinessModel? previous = _business;
    final DateTime now = DateTime.now();

    try {
      final BusinessModel saved = BusinessModel(
        id: previous?.id ?? const Uuid().v4(),
        name: name.trim(),
        categoryId: categoryId,
        logoFilename: logoFilename ?? previous?.logoFilename,
        description: description.trim(),
        createdAt: previous?.createdAt ?? now,
        updatedAt: now,
      );

      await _businessRepository.saveBusiness(saved);

      if (previous == null) {
        try {
          await _seedServices(saved);
        } catch (_) {
          // El negocio ya quedó creado; las sugerencias son opcionales.
        }
      }

      _business = saved;
      businessPresence.value = true;

      try {
        _services = await _serviceRepository.listByBusiness(saved.id);
      } catch (_) {
        _services = [];
      }

      return true;
    } catch (_) {
      _errorMessage = AppConstants.unexpectedError;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }

    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    businessPresence.dispose();
    super.dispose();
  }

  Future<void> _seedServices(BusinessModel business) async {
    final List<String> suggested =
        kSuggestedServicesByCategoryId[business.categoryId] ?? [];
    final DateTime now = DateTime.now();

    for (final String name in suggested) {
      await _serviceRepository.saveService(
        ServiceModel(
          id: const Uuid().v4(),
          businessId: business.id,
          name: name,
          description: '',
          price: 0,
          durationMinutes: 0,
          isActive: false,
          createdAt: now,
        ),
      );
    }
  }
}
