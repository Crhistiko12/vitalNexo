import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../model/business_category.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    required this.categories,
    required this.selectedId,
    required this.onChanged,
    required this.onCreateCategory,
    super.key,
  });

  static const String _newCategoryValue = '__new_category__';

  final List<BusinessCategory> categories;
  final String? selectedId;
  final ValueChanged<String> onChanged;
  final VoidCallback onCreateCategory;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool hasSelection = categories.any(
      (BusinessCategory category) => category.id == selectedId,
    );

    return DropdownButtonFormField<String>(
      key: ValueKey<String>(
        'category-${selectedId ?? 'none'}-${categories.length}',
      ),
      initialValue: hasSelection ? selectedId : null,
      isExpanded: true,
      style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.ink),
      decoration: const InputDecoration(
        labelText: AppConstants.categoryLabel,
        prefixIcon: Icon(Icons.category_outlined, size: 20),
      ),
      hint: Text(
        AppConstants.categoryHint,
        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.warmGray),
      ),
      icon: const Icon(Icons.expand_more_rounded),
      items: [
        ...categories.map(
          (BusinessCategory category) => DropdownMenuItem<String>(
            value: category.id,
            child: Text(category.name, overflow: TextOverflow.ellipsis),
          ),
        ),
        const DropdownMenuItem<String>(
          value: _newCategoryValue,
          child: Text(
            AppConstants.newCategoryOption,
            style: TextStyle(
              color: AppColors.goldDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
      onChanged: (String? value) {
        if (value == null) {
          return;
        }
        if (value == _newCategoryValue) {
          onCreateCategory();
          return;
        }
        onChanged(value);
      },
      validator: (String? value) {
        if (value == null || value.isEmpty) {
          return AppConstants.categoryRequired;
        }
        return null;
      },
    );
  }
}
