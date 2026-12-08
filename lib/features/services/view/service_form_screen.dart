import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../model/service_model.dart';
import '../viewmodel/service_viewmodel.dart';

class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({this.serviceId, super.key});

  final String? serviceId;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  late final ServiceViewModel _viewModel;

  bool _isReady = false;
  bool _isLoadingService = false;
  bool _notFound = false;
  bool _isActive = true;

  bool get _isEditing => widget.serviceId != null;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<ServiceViewModel>();

    if (!_isEditing) {
      _isReady = true;
      return;
    }

    final ServiceModel? existing = _viewModel.findById(widget.serviceId!);
    if (existing != null) {
      _fillFrom(existing);
      _isReady = true;
      return;
    }

    _isLoadingService = true;
    unawaited(_loadService(widget.serviceId!));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _loadService(String id) async {
    await _viewModel.load();

    if (!mounted) {
      return;
    }

    final ServiceModel? service = _viewModel.findById(id);

    if (service == null) {
      setState(() {
        _isLoadingService = false;
        _notFound = true;
      });
      return;
    }

    setState(() {
      _fillFrom(service);
      _isLoadingService = false;
      _isReady = true;
    });
  }

  void _fillFrom(ServiceModel service) {
    _nameController.text = service.name;
    _descriptionController.text = service.description;
    _priceController.text = service.price == 0
        ? ''
        : service.price.toStringAsFixed(2);
    _durationController.text = service.durationMinutes == 0
        ? ''
        : service.durationMinutes.toString();
    _isActive = service.isActive;
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.businessServices);
    }
  }

  void _leave() {
    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRoutes.businessServices);
    }
  }

  double _parsePrice() {
    final String normalized = _priceController.text.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0;
  }

  int _parseDuration() {
    return int.tryParse(_durationController.text.trim()) ?? 0;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final bool saved = await _viewModel.saveService(
      id: widget.serviceId,
      name: _nameController.text,
      description: _descriptionController.text,
      price: _parsePrice(),
      durationMinutes: _parseDuration(),
      isActive: _isActive,
    );

    if (!mounted) {
      return;
    }

    if (!saved) {
      _showMessage(_viewModel.errorMessage ?? AppConstants.unexpectedError);
      return;
    }

    _showMessage(
      _isEditing ? AppConstants.serviceUpdated : AppConstants.serviceSaved,
    );
    _leave();
  }

  Future<void> _confirmDelete() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(AppConstants.deleteServiceTitle),
          content: const Text(AppConstants.deleteServiceMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppConstants.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.ivory,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AppConstants.delete),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final bool deleted = await _viewModel.deleteService(widget.serviceId!);

    if (!mounted) {
      return;
    }

    if (!deleted) {
      _showMessage(_viewModel.errorMessage ?? AppConstants.unexpectedError);
      return;
    }

    _showMessage(AppConstants.serviceDeleted);
    _leave();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final ServiceViewModel viewModel = context.watch<ServiceViewModel>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Volver',
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          _isEditing
              ? AppConstants.editServiceTitle
              : AppConstants.newServiceTitle,
        ),
      ),
      body: SafeArea(child: _buildBody(viewModel)),
    );
  }

  Widget _buildBody(ServiceViewModel viewModel) {
    if (_isLoadingService) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_notFound) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppColors.warmGray,
              ),
              const SizedBox(height: 12),
              const Text(
                AppConstants.serviceLoadError,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: _goBack,
                child: const Text(AppConstants.cancel),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isReady) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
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
                    AppTextField(
                      controller: _nameController,
                      labelText: AppConstants.serviceNameLabel,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      prefixIcon: Icons.medical_services_outlined,
                      enabled: !viewModel.isSaving,
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppConstants.serviceNameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      controller: _descriptionController,
                      labelText: AppConstants.serviceDescriptionLabel,
                      hintText: AppConstants.serviceDescriptionHint,
                      maxLines: 3,
                      maxLength: 200,
                      textInputAction: TextInputAction.done,
                      textCapitalization: TextCapitalization.sentences,
                      prefixIcon: Icons.notes_rounded,
                      enabled: !viewModel.isSaving,
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            final Widget priceField = AppTextField(
                              controller: _priceController,
                              labelText: AppConstants.servicePriceLabel,
                              hintText: AppConstants.servicePriceHint,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textInputAction: TextInputAction.next,
                              prefixIcon: Icons.payments_outlined,
                              enabled: !viewModel.isSaving,
                              validator: _validatePrice,
                            );
                            final Widget durationField = AppTextField(
                              controller: _durationController,
                              labelText: AppConstants.serviceDurationLabel,
                              hintText: AppConstants.serviceDurationHint,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              prefixIcon: Icons.schedule_outlined,
                              suffixText: AppConstants.serviceDurationSuffix,
                              enabled: !viewModel.isSaving,
                              validator: _validateDuration,
                            );

                            if (constraints.maxWidth < 420) {
                              return Column(
                                children: [
                                  priceField,
                                  const SizedBox(height: 20),
                                  durationField,
                                ],
                              );
                            }

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: priceField),
                                const SizedBox(width: 16),
                                Expanded(child: durationField),
                              ],
                            );
                          },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sage50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.sage100),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppConstants.serviceActive,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(color: AppColors.sage700),
                            ),
                          ),
                          Switch.adaptive(
                            value: _isActive,
                            onChanged: viewModel.isSaving
                                ? null
                                : (bool value) {
                                    setState(() => _isActive = value);
                                  },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: AppConstants.save,
                      icon: Icons.check_rounded,
                      isLoading: viewModel.isSaving,
                      onPressed: _submit,
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                        onPressed: viewModel.isSaving ? null : _confirmDelete,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                        label: const Text(AppConstants.deleteServiceTitle),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validatePrice(String? value) {
    final String normalized = value?.trim().replaceAll(',', '.') ?? '';
    if (normalized.isEmpty) {
      return null;
    }

    final double? price = double.tryParse(normalized);
    if (price == null || price < 0) {
      return AppConstants.servicePriceInvalid;
    }
    return null;
  }

  String? _validateDuration(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }

    final int? duration = int.tryParse(trimmed);
    if (duration == null || duration < 0) {
      return AppConstants.serviceDurationInvalid;
    }
    return null;
  }
}
