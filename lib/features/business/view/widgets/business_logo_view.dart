import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class BusinessLogoView extends StatefulWidget {
  const BusinessLogoView({
    required this.filename,
    required this.resolver,
    required this.fallbackIcon,
    this.size = 96,
    this.onTap,
    this.isPicking = false,
    this.showEditBadge = false,
    super.key,
  });

  final String? filename;
  final Future<ImageProvider?> Function(String filename) resolver;
  final IconData fallbackIcon;
  final double size;
  final VoidCallback? onTap;
  final bool isPicking;
  final bool showEditBadge;

  @override
  State<BusinessLogoView> createState() => _BusinessLogoViewState();
}

class _BusinessLogoViewState extends State<BusinessLogoView> {
  late Future<ImageProvider?> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = _resolve();
  }

  @override
  void didUpdateWidget(BusinessLogoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filename != widget.filename) {
      _imageFuture = _resolve();
    }
  }

  Future<ImageProvider?> _resolve() {
    final String? filename = widget.filename;
    return filename == null
        ? Future<ImageProvider?>.value()
        : widget.resolver(filename);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.onTap != null,
      label: 'Logo del negocio',
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: AppColors.sage50,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.sage200, width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onTap,
                customBorder: const CircleBorder(),
                child: FutureBuilder<ImageProvider?>(
                  future: _imageFuture,
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<ImageProvider?> snapshot,
                      ) {
                        final ImageProvider? image = snapshot.data;

                        if (image == null) {
                          return Center(
                            child: Icon(
                              widget.fallbackIcon,
                              size: widget.size * 0.4,
                              color: AppColors.sage500,
                            ),
                          );
                        }

                        return Image(
                          image: image,
                          fit: BoxFit.cover,
                          width: widget.size,
                          height: widget.size,
                          errorBuilder:
                              (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) {
                                return Center(
                                  child: Icon(
                                    widget.fallbackIcon,
                                    size: widget.size * 0.4,
                                    color: AppColors.sage500,
                                  ),
                                );
                              },
                        );
                      },
                ),
              ),
            ),
            if (widget.isPicking)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.sage900.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.ivory,
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.showEditBadge)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ivory, width: 3),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.ink,
                    size: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
