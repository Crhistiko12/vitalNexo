import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/viewmodel/auth_viewmodel.dart';
import 'features/business/viewmodel/business_viewmodel.dart';

class VitalNexoApp extends StatefulWidget {
  const VitalNexoApp({super.key});

  @override
  State<VitalNexoApp> createState() => _VitalNexoAppState();
}

class _VitalNexoAppState extends State<VitalNexoApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter(
      context.read<AuthViewModel>(),
      context.read<BusinessViewModel>(),
    ).router;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      routerConfig: _router,
    );
  }
}
