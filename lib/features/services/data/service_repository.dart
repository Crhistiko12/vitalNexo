import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../model/service_model.dart';

class ServiceRepository {
  ServiceRepository(this._preferences);

  final SharedPreferences _preferences;

  Future<List<ServiceModel>> listByBusiness(String businessId) async {
    return _readServices(_keyFor(businessId));
  }

  Future<void> saveService(ServiceModel service) async {
    final String key = _keyFor(service.businessId);
    final List<ServiceModel> services = await _readServices(key);
    final int index = services.indexWhere(
      (ServiceModel item) => item.id == service.id,
    );

    if (index >= 0) {
      services[index] = service;
    } else {
      services.add(service);
    }

    await _writeServices(key, services);
  }

  Future<void> deleteService(String id) async {
    final Iterable<String> keys = _preferences.getKeys().where(
      (String key) => key.startsWith(AppConstants.servicesStorageKeyPrefix),
    );

    for (final String key in keys) {
      final List<ServiceModel> services = await _readServices(key);
      final int index = services.indexWhere(
        (ServiceModel item) => item.id == id,
      );

      if (index >= 0) {
        services.removeAt(index);
        await _writeServices(key, services);
        return;
      }
    }
  }

  String _keyFor(String businessId) {
    return '${AppConstants.servicesStorageKeyPrefix}$businessId';
  }

  Future<List<ServiceModel>> _readServices(String key) async {
    final String? raw = _preferences.getString(key);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> json = jsonDecode(raw) as List<dynamic>;
      return json
          .map(
            (dynamic item) =>
                ServiceModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeServices(String key, List<ServiceModel> services) async {
    await _preferences.setString(
      key,
      jsonEncode(
        services.map((ServiceModel service) => service.toJson()).toList(),
      ),
    );
  }
}
