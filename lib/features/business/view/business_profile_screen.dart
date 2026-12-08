import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../services/model/service_model.dart';
import '../model/business_category.dart';
import '../model/business_model.dart';
import '../viewmodel/business_viewmodel.dart';
import 'widgets/business_logo_view.dart';
import 'widgets/category_icon.dart';

class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  Future<void> _confirmLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(AppConstants.logout),
          content: const Text(AppConstants.logoutConfirmMessage),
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
              child: const Text(AppConstants.logout),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await context.read<AuthViewModel>().logout();

    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  void _openSetup() {
    context.push('${AppRoutes.businessSetup}?edit=true');
  }

  void _openServices() {
    context.push(AppRoutes.businessServices);
  }

  void _addService() {
    context.push(AppRoutes.businessServiceAdd);
  }

  void _editService(ServiceModel service) {
    context.push(AppRoutes.businessServiceEdit(service.id));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BusinessViewModel viewModel = context.watch<BusinessViewModel>();
    final BusinessModel? business = viewModel.business;

    return Scaffold(
      appBar: AppBar(
        title: Text.rich(
          TextSpan(
            style: AppTypography.wordmark(fontSize: 22),
            children: const [
              TextSpan(text: AppConstants.appName),
              TextSpan(
                text: '.',
                style: TextStyle(color: AppColors.gold),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: AppConstants.logout,
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded, color: AppColors.sage600),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: business == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _BusinessHeader(
                          business: business,
                          category: _findCategory(
                            viewModel.categories,
                            business.categoryId,
                          ),
                          onEdit: _openSetup,
                          resolver: viewModel.resolveLogoImage,
                        ),
                        const SizedBox(height: 20),
                        const _StatsGrid(),
                        const SizedBox(height: 28),
                        _SectionHeader(
                          title: AppConstants.servicesSectionTitle,
                          action: viewModel.services.isEmpty
                              ? null
                              : TextButton(
                                  onPressed: _openServices,
                                  child: const Text(AppConstants.viewAll),
                                ),
                        ),
                        const SizedBox(height: 12),
                        _ServicesSection(
                          services: viewModel.services,
                          onAdd: _addService,
                          onManage: _openServices,
                          onEdit: _editService,
                        ),
                        const SizedBox(height: 28),
                        Text(
                          AppConstants.growTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: AppColors.sage700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const _GrowGrid(),
                        const SizedBox(height: 32),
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
    );
  }
}

BusinessCategory? _findCategory(List<BusinessCategory> categories, String id) {
  for (final BusinessCategory category in categories) {
    if (category.id == id) {
      return category;
    }
  }
  return null;
}

String _formatPrice(ServiceModel service) {
  if (service.price <= 0) {
    return AppConstants.free;
  }
  return '\$${service.price.toStringAsFixed(2)}';
}

String _formatDuration(ServiceModel service) {
  if (service.durationMinutes <= 0) {
    return AppConstants.noDuration;
  }
  return '${service.durationMinutes} ${AppConstants.minutesShort}';
}

class _BusinessHeader extends StatelessWidget {
  const _BusinessHeader({
    required this.business,
    required this.category,
    required this.onEdit,
    required this.resolver,
  });

  final BusinessModel business;
  final BusinessCategory? category;
  final VoidCallback onEdit;
  final Future<ImageProvider?> Function(String filename) resolver;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 560;
            final Widget info = _BusinessInfo(
              business: business,
              category: category,
              centered: !wide,
            );
            final Widget logo = BusinessLogoView(
              filename: business.logoFilename,
              resolver: resolver,
              fallbackIcon: iconForCategory(category?.iconName),
              size: wide ? 104 : 96,
            );

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  logo,
                  const SizedBox(width: 24),
                  Expanded(child: info),
                  IconButton(
                    tooltip: AppConstants.edit,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              );
            }

            return Column(
              children: [
                logo,
                const SizedBox(height: 16),
                info,
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text(AppConstants.edit),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BusinessInfo extends StatelessWidget {
  const _BusinessInfo({
    required this.business,
    required this.category,
    required this.centered,
  });

  final BusinessModel business;
  final BusinessCategory? category;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String description = business.description.trim();
    final CrossAxisAlignment alignment = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          business.name,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: AppColors.sage700,
          ),
        ),
        if (category != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.sage50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.sage100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  iconForCategory(category!.iconName),
                  size: 15,
                  color: AppColors.sage600,
                ),
                const SizedBox(width: 6),
                Text(
                  category!.name,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.sage600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          description.isEmpty ? AppConstants.aboutPlaceholder : description,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: description.isEmpty ? AppColors.warmGray : AppColors.inkSoft,
            fontStyle: description.isEmpty ? FontStyle.italic : null,
          ),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  static const List<_StatItem> _items = [
    _StatItem(
      label: AppConstants.appointments,
      icon: Icons.calendar_month_outlined,
      color: AppColors.sage600,
    ),
    _StatItem(
      label: AppConstants.patients,
      icon: Icons.groups_outlined,
      color: AppColors.info,
    ),
    _StatItem(
      label: AppConstants.orders,
      icon: Icons.inventory_2_outlined,
      color: AppColors.goldDark,
    ),
    _StatItem(
      label: AppConstants.debts,
      icon: Icons.receipt_long_outlined,
      color: AppColors.error,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 720 ? 4 : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: _items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: 84,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (BuildContext context, int index) {
            return _StatCard(item: _items[index]);
          },
        );
      },
    );
  }
}

class _StatItem {
  const _StatItem({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.item});

  final _StatItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Semantics(
      label: '${item.label}, 0',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, size: 20, color: item.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '0',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      item.label,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warmGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.sage700,
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}

class _ServicesSection extends StatelessWidget {
  const _ServicesSection({
    required this.services,
    required this.onAdd,
    required this.onManage,
    required this.onEdit,
  });

  final List<ServiceModel> services;
  final VoidCallback onAdd;
  final VoidCallback onManage;
  final ValueChanged<ServiceModel> onEdit;

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.medical_services_outlined,
                size: 36,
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
                onPressed: onAdd,
              ),
            ],
          ),
        ),
      );
    }

    final List<ServiceModel> preview = services.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Column(
            children: [
              for (int index = 0; index < preview.length; index++) ...[
                _ServicePreviewTile(
                  service: preview[index],
                  onTap: () => onEdit(preview[index]),
                ),
                if (index < preview.length - 1)
                  const Divider(indent: 16, endIndent: 16),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: AppConstants.manageServices,
          icon: Icons.tune_rounded,
          onPressed: onManage,
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(AppConstants.addService),
          ),
        ),
      ],
    );
  }
}

class _ServicePreviewTile extends StatelessWidget {
  const _ServicePreviewTile({required this.service, required this.onTap});

  final ServiceModel service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Semantics(
      button: true,
      label: '${service.name}, ${_formatPrice(service)}',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.sage50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medical_services_outlined,
                  size: 20,
                  color: AppColors.sage600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatPrice(service)} · ${_formatDuration(service)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warmGray,
                      ),
                    ),
                  ],
                ),
              ),
              if (!service.isActive) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sage50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.sage100),
                  ),
                  child: Text(
                    AppConstants.inactive,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.sage600,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.warmGray,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrowGrid extends StatelessWidget {
  const _GrowGrid();

  static const List<_GrowItem> _items = [
    _GrowItem(label: AppConstants.inventory, icon: Icons.inventory_2_outlined),
    _GrowItem(label: AppConstants.reports, icon: Icons.bar_chart_rounded),
    _GrowItem(
      label: AppConstants.subscriptions,
      icon: Icons.workspace_premium_outlined,
    ),
    _GrowItem(
      label: AppConstants.reminders,
      icon: Icons.notifications_active_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns;
        if (constraints.maxWidth >= 900) {
          columns = 4;
        } else if (constraints.maxWidth >= 460) {
          columns = 2;
        } else {
          columns = 1;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: _items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: 88,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (BuildContext context, int index) {
            return _GrowCard(item: _items[index]);
          },
        );
      },
    );
  }
}

class _GrowItem {
  const _GrowItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class _GrowCard extends StatelessWidget {
  const _GrowCard({required this.item});

  final _GrowItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Semantics(
      enabled: false,
      label: '${item.label}, ${AppConstants.comingSoon}',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.sage50,
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, size: 19, color: AppColors.sage400),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.inkSoft,
                      ),
                    ),
                    Text(
                      AppConstants.comingSoon,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warmGray,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: AppColors.warmGray,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
