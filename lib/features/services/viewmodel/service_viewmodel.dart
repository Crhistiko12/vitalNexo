import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../business/viewmodel/business_viewmodel.dart';
import '../data/service_repository.dart';
import '../model/service_model.dart';

class ServiceViewModel extends ChangeNotifier {
  ServiceViewModel(this._serviceRepository, this._businessViewModel);

  final ServiceRepository _serviceRepository;
  final BusinessViewModel _businessViewModel;

  List<ServiceModel> _services = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  List<ServiceModel> get services => List.unmodifiable(_services);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    final String? businessId = _businessViewModel.business?.id;
    if (businessId == null) {
      _services = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _services = await _serviceRepository.listByBusiness(businessId);
    } catch (_) {
      _errorMessage = AppConstants.serviceLoadError;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ServiceModel? findById(String id) {
    for (final ServiceModel service in _services) {
      if (service.id == id) {
        return service;
      }
    }

    return null;
  }

  Future<bool> saveService({
    String? id,
    required String name,
    required String description,
    required double price,
    required int durationMinutes,
    required bool isActive,
  }) async {
    if (_isSaving) {
      return false;
    }

    final String? businessId = _businessViewModel.business?.id;
    if (businessId == null) {
      return false;
    }

    final ServiceModel? previous = id == null ? null : findById(id);
    if (id != null && previous == null) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ServiceModel saved = ServiceModel(
        id: previous?.id ?? const Uuid().v4(),
        businessId: businessId,
        name: name.trim(),
        description: description.trim(),
        price: price,
        durationMinutes: durationMinutes,
        isActive: isActive,
        createdAt: previous?.createdAt ?? DateTime.now(),
      );

      await _serviceRepository.saveService(saved);

      final int index = _services.indexWhere(
        (ServiceModel service) => service.id == saved.id,
      );

      if (index >= 0) {
        _services = [..._services]..[index] = saved;
      } else {
        _services = [..._services, saved];
      }

      _businessViewModel.replaceService(saved);
      return true;
    } catch (_) {
      _errorMessage = AppConstants.unexpectedError;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteService(String id) async {
    if (_isSaving) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _serviceRepository.deleteService(id);
      _services = _services
          .where((ServiceModel service) => service.id != id)
          .toList();
      _businessViewModel.removeService(id);
      return true;
    } catch (_) {
      _errorMessage = AppConstants.unexpectedError;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
