import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final routes = GoRouter(
    initialLocation: GestClubConstants.pathSplash,
    redirect: (context, state) async {
      final authBloc = GetIt.instance.get<AuthBloc>();

      final authLocalDatabase = context.getIt.get<AuthLocalDatabase>();
      final userId = await authLocalDatabase.getUser();

      bool logged = false;

      if (userId != null) {
        logged = true;
        authBloc.add(CurrentUser());
      } else {
        logged = false;
      }

      final isSplash = state.fullPath == GestClubConstants.pathSplash;
      final isHome = state.fullPath == GestClubConstants.pathHome;

      if (logged && (isSplash || isHome)) {
        return GestClubConstants.pathHome;
      }

      if (!logged && isSplash) {
        return GestClubConstants.pathLogin;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: GestClubConstants.pathSplash,
        name: GestClubConstants.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: GestClubConstants.pathLogin,
        name: GestClubConstants.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: GestClubConstants.pathHome,
        name: GestClubConstants.home,
        builder: (context, state) => HomePage(),
        routes: [
          GoRoute(
            path: GestClubConstants.pathAppointments,
            name: GestClubConstants.appointments,
            builder: (context, state) =>
                AppointmentsPage(user: state.extra as UserEntity),
            routes: [
              GoRoute(
                path: GestClubConstants.pathAppointmentsCalendar,
                name: GestClubConstants.appointmentsCalendar,
                builder: (context, state) {
                  final map = state.extra as Map<String, dynamic>;

                  return AppointmentsCalendar(
                    space: map['space'] as SpaceEntity,
                    user: map['user'] as UserEntity,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
