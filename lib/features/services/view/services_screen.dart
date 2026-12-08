import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../model/service_model.dart';
import '../viewmodel/service_viewmodel.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  late final ServiceViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<ServiceViewModel>();
    unawaited(_viewModel.load());
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.business);
    }
  }

  void _openAdd() {
    context.push(AppRoutes.businessServiceAdd);
  }

  void _openEdit(ServiceModel service) {
    context.push(AppRoutes.businessServiceEdit(service.id));
  }

  Future<void> _toggle(ServiceModel service, bool isActive) async {
    final bool saved = await _viewModel.saveService(
      id: service.id,
      name: service.name,
      description: service.description,
      price: service.price,
      durationMinutes: service.durationMinutes,
      isActive: isActive,
    );

    if (!saved && mounted) {
      _showMessage(_viewModel.errorMessage ?? AppConstants.unexpectedError);
    }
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
        title: const Text(AppConstants.servicesTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppConstants.addService),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: _buildBody(viewModel),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ServiceViewModel viewModel) {
    if (viewModel.isLoading && viewModel.services.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.services.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.medical_services_outlined,
                  size: 40,
                  color: AppColors.sage400,
                ),
                const SizedBox(height: 12),
                Text(
                  AppConstants.noServicesTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  AppConstants.noServicesMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.warmGray),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: AppConstants.addService,
                  icon: Icons.add_rounded,
                  onPressed: _openAdd,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      itemCount: viewModel.services.length,
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(height: 12);
      },
      itemBuilder: (BuildContext context, int index) {
        final ServiceModel service = viewModel.services[index];

        return _ServiceCard(
          service: service,
          enabled: !viewModel.isSaving,
          onTap: () => _openEdit(service),
          onActiveChanged: (bool value) => _toggle(service, value),
        );
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.enabled,
    required this.onTap,
    required this.onActiveChanged,
  });

  final ServiceModel service;
  final bool enabled;
  final VoidCallback onTap;
  final ValueChanged<bool> onActiveChanged;

  String get _priceLabel {
    if (service.price <= 0) {
      return AppConstants.free;
    }
    return '\$${service.price.toStringAsFixed(2)}';
  }

  String get _durationLabel {
    if (service.durationMinutes <= 0) {
      return AppConstants.noDuration;
    }
    return '${service.durationMinutes} ${AppConstants.minutesShort}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.sage50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medical_services_outlined,
                  size: 21,
                  color: AppColors.sage600,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (service.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        service.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.warmGray,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '$_priceLabel · $_durationLabel',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch.adaptive(
                    value: service.isActive,
                    onChanged: enabled ? onActiveChanged : null,
                  ),
                  Text(
                    service.isActive
                        ? AppConstants.active
                        : AppConstants.inactive,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: service.isActive
                          ? AppColors.sage600
                          : AppColors.warmGray,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
