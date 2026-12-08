import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../model/business_model.dart';

class BusinessRepository {
  BusinessRepository(this._preferences);

  final SharedPreferences _preferences;

  Future<BusinessModel?> loadBusiness() async {
    final String? raw = _preferences.getString(AppConstants.businessStorageKey);

    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
      return BusinessModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBusiness(BusinessModel business) async {
    await _preferences.setString(
      AppConstants.businessStorageKey,
      jsonEncode(business.toJson()),
    );
  }

  Future<void> clearBusiness() async {
    await _preferences.remove(AppConstants.businessStorageKey);
  }
}
