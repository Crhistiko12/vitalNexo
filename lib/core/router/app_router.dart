import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/view/login_screen.dart';
import '../../features/auth/viewmodel/auth_viewmodel.dart';
import '../../features/business/view/business_profile_screen.dart';
import '../../features/business/view/business_setup_screen.dart';
import '../../features/business/viewmodel/business_viewmodel.dart';
import '../../features/services/view/service_form_screen.dart';
import '../../features/services/view/services_screen.dart';
import '../../features/splash/view/splash_screen.dart';
import '../constants/app_constants.dart';

class AppRouter {
  AppRouter(this._authViewModel, this._businessViewModel);

  final AuthViewModel _authViewModel;
  final BusinessViewModel _businessViewModel;

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: Listenable.merge([
      _authViewModel,
      _businessViewModel.businessPresence,
    ]),
    redirect: _redirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (BuildContext context, GoRouterState state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.business,
        builder: (BuildContext context, GoRouterState state) {
          return const BusinessProfileScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.businessSetup,
        builder: (BuildContext context, GoRouterState state) {
          final bool isEditing = state.uri.queryParameters['edit'] == 'true';

          return BusinessSetupScreen(isEditing: isEditing);
        },
      ),
      GoRoute(
        path: AppRoutes.businessServices,
        builder: (BuildContext context, GoRouterState state) {
          return const ServicesScreen();
        },
        routes: [
          GoRoute(
            path: 'add',
            builder: (BuildContext context, GoRouterState state) {
              return const ServiceFormScreen();
            },
          ),
          GoRoute(
            path: ':id',
            builder: (BuildContext context, GoRouterState state) {
              return ServiceFormScreen(serviceId: state.pathParameters['id']);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.home,
        redirect: (BuildContext context, GoRouterState state) {
          return AppRoutes.business;
        },
      ),
    ],
  );

  String? _redirect(BuildContext context, GoRouterState state) {
    final String location = state.matchedLocation;
    final bool isOnSplash = location == AppRoutes.splash;
    final bool isOnLogin = location == AppRoutes.login;
    final bool isOnSetup = location == AppRoutes.businessSetup;
    final bool isOnHome = location == AppRoutes.home;
    final bool isEditingSetup = state.uri.queryParameters['edit'] == 'true';
    final bool hasSession = _authViewModel.hasSession;
    final bool hasBusiness = _businessViewModel.hasBusiness;

    // La restauración del token ocurre en el splash. Hasta entonces cualquier
    // ruta (incluido un deep link) se redirige al splash.
    if (!_authViewModel.sessionRestored && !isOnSplash) {
      return AppRoutes.splash;
    }

    if (!hasSession) {
      return isOnSplash || isOnLogin ? null : AppRoutes.login;
    }

    if (isOnSplash || isOnLogin) {
      return hasBusiness ? AppRoutes.business : AppRoutes.businessSetup;
    }

    if (!hasBusiness) {
      return isOnSetup ? null : AppRoutes.businessSetup;
    }

    if (isOnHome) {
      return AppRoutes.business;
    }

    if (isOnSetup && !isEditingSetup) {
      return AppRoutes.business;
    }

    return null;
  }
}
