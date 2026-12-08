import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../model/business_category.dart';
import '../../viewmodel/business_viewmodel.dart';

Future<BusinessCategory?> showNewCategoryDialog(BuildContext context) {
  return showDialog<BusinessCategory>(
    context: context,
    builder: (BuildContext context) => const _NewCategoryDialog(),
  );
}

class _NewCategoryDialog extends StatefulWidget {
  const _NewCategoryDialog();

  @override
  State<_NewCategoryDialog> createState() => _NewCategoryDialogState();
}

class _NewCategoryDialogState extends State<_NewCategoryDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final BusinessViewModel viewModel = context.read<BusinessViewModel>();
    final BusinessCategory? category = await viewModel.createCategory(
      _controller.text,
    );

    if (!mounted) {
      return;
    }

    if (category == null) {
      setState(() {
        _isSaving = false;
        _error = viewModel.errorMessage ?? AppConstants.unexpectedError;
      });
      return;
    }

    Navigator.of(context).pop(category);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AlertDialog(
      title: const Text(AppConstants.newCategoryTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _controller,
              labelText: AppConstants.categoryNameLabel,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.category_outlined,
              enabled: !_isSaving,
              autofocus: true,
              onFieldSubmitted: (_) => _submit(),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return AppConstants.categoryNameRequired;
                }
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text(AppConstants.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.ivory,
                  ),
                )
              : const Text(AppConstants.create),
        ),
      ],
    );
  }
}
