import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../model/business_category.dart';
import 'default_categories.dart';

class CategoryRepository {
  CategoryRepository(this._preferences);

  final SharedPreferences _preferences;

  Future<List<BusinessCategory>> loadCategories() async {
    final String? raw = _preferences.getString(
      AppConstants.categoriesStorageKey,
    );

    if (raw == null || raw.isEmpty) {
      return _seedDefaultCategories();
    }

    try {
      final List<dynamic> json = jsonDecode(raw) as List<dynamic>;
      final List<BusinessCategory> categories = json
          .map(
            (dynamic item) =>
                BusinessCategory.fromJson(item as Map<String, dynamic>),
          )
          .toList();

      return categories.isEmpty ? await _seedDefaultCategories() : categories;
    } catch (_) {
      return await _seedDefaultCategories();
    }
  }

  Future<BusinessCategory> addCategory(String name) async {
    final List<BusinessCategory> categories = await loadCategories();
    final BusinessCategory category = BusinessCategory(
      id: const Uuid().v4(),
      name: name.trim(),
      iconName: 'otro',
      isCustom: true,
    );

    categories.add(category);
    await _persist(categories);
    return category;
  }

  Future<List<BusinessCategory>> _seedDefaultCategories() async {
    final List<BusinessCategory> categories = List<BusinessCategory>.of(
      kDefaultCategories,
    );
    await _persist(categories);
    return categories;
  }

  Future<void> _persist(List<BusinessCategory> categories) async {
    await _preferences.setString(
      AppConstants.categoriesStorageKey,
      jsonEncode(
        categories
            .map((BusinessCategory category) => category.toJson())
            .toList(),
      ),
    );
  }
}
