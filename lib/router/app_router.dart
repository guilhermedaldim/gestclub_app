import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final routes = GoRouter(
    initialLocation: GestClubConstants.pathSplash,
    redirect: (context, state) async {
      final isSplash = state.fullPath == GestClubConstants.pathSplash;
      final isHome = state.fullPath == GestClubConstants.pathHome;

      final authLocalDatabase = context.getIt.get<AuthLocalDatabase>();
      final userId = await authLocalDatabase.getUser();

      if (userId == null) {
        return GestClubConstants.pathLogin;
      }

      if ((isSplash || isHome)) {
        return GestClubConstants.pathHome;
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
                path: GestClubConstants.pathAppointmentsBook,
                name: GestClubConstants.appointmentsBook,
                builder: (context, state) {
                  final map = state.extra as Map<String, dynamic>;
                  final space = map['space'] as SpaceEntity;
                  final user = map['user'] as UserEntity;

                  return AppointmentsBookPage(space: space, user: user);
                },
              ),
            ],
          ),
          GoRoute(
            path: GestClubConstants.pathClassifications,
            name: GestClubConstants.classifications,
            builder: (context, state) => const ClassificationsPage(),
          ),
          GoRoute(
            path: GestClubConstants.pathPaymentsHistory,
            name: GestClubConstants.paymentsHistory,
            builder: (context, state) =>
                PaymentsHistoryPage(user: state.extra as UserEntity),
          ),
          GoRoute(
            path: GestClubConstants.pathPayments,
            name: GestClubConstants.pathPayments,
            builder: (context, state) {
              return PaymentsPage(payment: state.extra as PaymentEntity);
            },
          ),
        ],
      ),
    ],
  );
}
