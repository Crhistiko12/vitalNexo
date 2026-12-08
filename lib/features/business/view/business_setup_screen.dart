import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../model/business_category.dart';
import '../viewmodel/business_viewmodel.dart';
import 'widgets/business_logo_view.dart';
import 'widgets/category_icon.dart';
import 'widgets/category_selector.dart';
import 'widgets/new_category_dialog.dart';

class BusinessSetupScreen extends StatefulWidget {
  const BusinessSetupScreen({this.isEditing = false, super.key});

  final bool isEditing;

  @override
  State<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends State<BusinessSetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final BusinessViewModel _viewModel;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  String? _selectedCategoryId;
  String? _initialLogo;
  String? _pendingLogo;
  bool _isEditing = false;
  bool _logoCommitted = false;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<BusinessViewModel>();
    final business = _viewModel.business;
    _isEditing = widget.isEditing && business != null;
    _nameController = TextEditingController(text: business?.name ?? '');
    _descriptionController = TextEditingController(
      text: business?.description ?? '',
    );
    _initialLogo = business?.logoFilename;

    if (business != null &&
        _viewModel.categories.any(
          (BusinessCategory category) => category.id == business.categoryId,
        )) {
      _selectedCategoryId = business.categoryId;
    } else if (_isEditing && _viewModel.categories.isNotEmpty) {
      _selectedCategoryId = _viewModel.categories.first.id;
    }
  }

  @override
  void dispose() {
    if (!_logoCommitted &&
        _pendingLogo != null &&
        _pendingLogo != _initialLogo) {
      unawaited(_viewModel.discardLogo(_pendingLogo));
    }
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_viewModel.hasBusiness ? AppRoutes.business : AppRoutes.login);
    }
  }

  Future<void> _pickLogo() async {
    final String? previousPending = _pendingLogo;
    final String? filename = await _viewModel.pickLogo();

    if (!mounted) {
      return;
    }

    if (filename == null) {
      final String? error = _viewModel.errorMessage;
      if (error != null) {
        _viewModel.clearError();
        _showMessage(error);
      }
      return;
    }

    if (previousPending != null && previousPending != _initialLogo) {
      unawaited(_viewModel.discardLogo(previousPending));
    }

    setState(() => _pendingLogo = filename);
  }

  Future<void> _createCategory() async {
    final BusinessCategory? category = await showNewCategoryDialog(context);

    if (!mounted || category == null) {
      return;
    }

    setState(() => _selectedCategoryId = category.id);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final String? categoryId = _selectedCategoryId;
    if (categoryId == null) {
      return;
    }

    final String? previousLogo = _initialLogo;
    final String? logo = _pendingLogo ?? _initialLogo;

    final bool saved = await _viewModel.saveBusiness(
      name: _nameController.text,
      categoryId: categoryId,
      description: _descriptionController.text,
      logoFilename: logo,
    );

    if (!mounted) {
      return;
    }

    if (!saved) {
      _showMessage(_viewModel.errorMessage ?? AppConstants.unexpectedError);
      return;
    }

    _logoCommitted = true;
    _initialLogo = logo;

    if (previousLogo != null && previousLogo != logo) {
      unawaited(_viewModel.discardLogo(previousLogo));
    }

    _showMessage(
      _isEditing ? AppConstants.businessUpdated : AppConstants.businessWelcome,
    );
    context.go(AppRoutes.business);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BusinessViewModel viewModel = context.watch<BusinessViewModel>();
    BusinessCategory? selectedCategory;
    for (final BusinessCategory category in viewModel.categories) {
      if (category.id == _selectedCategoryId) {
        selectedCategory = category;
        break;
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Volver',
          onPressed: viewModel.isSaving ? null : _goBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          _isEditing ? AppConstants.editBusinessTitle : AppConstants.setupTitle,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: BusinessLogoView(
                            filename: _pendingLogo ?? _initialLogo,
                            resolver: viewModel.resolveLogoImage,
                            fallbackIcon: iconForCategory(
                              selectedCategory?.iconName,
                            ),
                            size: 104,
                            isPicking: viewModel.isPickingLogo,
                            showEditBadge: true,
                            onTap: viewModel.isPickingLogo ? null : _pickLogo,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton.icon(
                            onPressed: viewModel.isPickingLogo
                                ? null
                                : _pickLogo,
                            icon: const Icon(Icons.upload_rounded, size: 20),
                            label: Text(
                              _pendingLogo != null || _initialLogo != null
                                  ? AppConstants.logoChange
                                  : AppConstants.logoUpload,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _nameController,
                          labelText: AppConstants.businessNameLabel,
                          hintText: AppConstants.businessNameHint,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          prefixIcon: Icons.storefront_outlined,
                          enabled: !viewModel.isSaving,
                          validator: (String? value) {
                            if (value == null || value.trim().isEmpty) {
                              return AppConstants.businessNameRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        CategorySelector(
                          categories: viewModel.categories,
                          selectedId: _selectedCategoryId,
                          onChanged: (String id) {
                            setState(() => _selectedCategoryId = id);
                          },
                          onCreateCategory: _createCategory,
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          controller: _descriptionController,
                          labelText: AppConstants.descriptionLabel,
                          hintText: AppConstants.descriptionHint,
                          maxLines: 3,
                          maxLength: 200,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.sentences,
                          prefixIcon: Icons.notes_rounded,
                          enabled: !viewModel.isSaving,
                        ),
                        const SizedBox(height: 8),
                        PrimaryButton(
                          label: AppConstants.saveBusiness,
                          icon: Icons.check_rounded,
                          isLoading: viewModel.isSaving,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            AppConstants.profileFooter,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.warmGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
