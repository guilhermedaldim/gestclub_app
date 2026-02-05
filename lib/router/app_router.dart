import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final routes = GoRouter(
    initialLocation: GestClubConstants.pathSplash,
    redirect: (context, state) async {
      final isSplash = state.fullPath == GestClubConstants.pathSplash;
      final isHome = state.fullPath == GestClubConstants.pathHome;
      final isResetPassword =
          state.fullPath == GestClubConstants.pathResetPassword;

      if (isResetPassword) {
        return GestClubConstants.pathResetPassword;
      }

      final authLocalDatabase = context.getIt.get<AuthLocalDatabase>();
      final userId = await authLocalDatabase.getUser();

      if (userId == null) {
        return GestClubConstants.pathLogin;
      }

      if (isSplash || isHome) {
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
        path: GestClubConstants.pathResetPassword,
        name: GestClubConstants.resetPassword,
        builder: (context, state) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: GestClubConstants.pathHome,
        name: GestClubConstants.home,
        builder: (context, state) => HomePage(),
        routes: [
          GoRoute(
            path: GestClubConstants.pathAppointments,
            name: GestClubConstants.appointments,
            builder: (context, state) {
              final map = state.extra as Map<String, dynamic>;
              final user = map['user'] as UserEntity;
              final club = map['club'] as ClubEntity;

              return AppointmentsPage(user: user, club: club);
            },
            routes: [
              GoRoute(
                path: GestClubConstants.pathAppointmentsBook,
                name: GestClubConstants.appointmentsBook,
                builder: (context, state) {
                  final map = state.extra as Map<String, dynamic>;
                  final space = map['space'] as SpaceEntity;
                  final user = map['user'] as UserEntity;
                  final club = map['club'] as ClubEntity;

                  return AppointmentsBookPage(
                    space: space,
                    user: user,
                    club: club,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: GestClubConstants.pathClassifications,
            name: GestClubConstants.classifications,
            builder: (context, state) =>
                ClassificationsPage(user: state.extra as UserEntity),
          ),
          GoRoute(
            path: GestClubConstants.pathPaymentsHistory,
            name: GestClubConstants.paymentsHistory,
            builder: (context, state) {
              final map = state.extra as Map<String, dynamic>;
              final user = map['user'] as UserEntity;
              final club = map['club'] is ClubEntity
                  ? map['club'] as ClubEntity
                  : null;

              return PaymentsHistoryPage(user: user, club: club);
            },
          ),
          GoRoute(
            path: GestClubConstants.pathPayments,
            name: GestClubConstants.payments,
            builder: (context, state) {
              final map = state.extra as Map<String, dynamic>;
              final payment = map['payment'] as PaymentEntity;
              final club = map['club'] as ClubEntity;

              return PaymentsPage(payment: payment, club: club);
            },
          ),
          GoRoute(
            path: GestClubConstants.pathAdmin,
            name: GestClubConstants.admin,
            builder: (context, state) {
              final map = state.extra as Map<String, dynamic>;
              final user = map['user'] as UserEntity;
              final club = map['club'] is ClubEntity
                  ? map['club'] as ClubEntity
                  : null;

              return AdminPage(user: user, club: club);
            },
            routes: [
              GoRoute(
                path: GestClubConstants.pathAdminCreateUser,
                name: GestClubConstants.adminCreateUser,
                builder: (context, state) {
                  return CreateUserPage(user: state.extra as UserEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminListUsers,
                name: GestClubConstants.adminListUsers,
                builder: (context, state) {
                  return UsersListPage(user: state.extra as UserEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminEditUser,
                name: GestClubConstants.adminEditUser,
                builder: (context, state) {
                  return EditUserPage(user: state.extra as UserEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminCreateClub,
                name: GestClubConstants.adminCreateClub,
                builder: (context, state) {
                  return CreateClubPage(user: state.extra as UserEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminEditClub,
                name: GestClubConstants.adminEditClub,
                builder: (context, state) {
                  return EditClubPage(club: state.extra as ClubEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminCreateEvent,
                name: GestClubConstants.adminCreateEvent,
                builder: (context, state) {
                  return CreateEventPage(club: state.extra as ClubEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminListEvents,
                name: GestClubConstants.adminListEvents,
                builder: (context, state) {
                  return EventsListPage(club: state.extra as ClubEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminEditEvent,
                name: GestClubConstants.adminEditEvent,
                builder: (context, state) {
                  final map = state.extra as Map<String, dynamic>;
                  final event = map['event'] as EventsEntity;
                  final club = map['club'] as ClubEntity;

                  return EditEventPage(event: event, club: club);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminCreateSpace,
                name: GestClubConstants.adminCreateSpace,
                builder: (context, state) {
                  return CreateSpacePage(user: state.extra as UserEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminListSpaces,
                name: GestClubConstants.adminListSpaces,
                builder: (context, state) {
                  return SpacesListPage(user: state.extra as UserEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminEditSpace,
                name: GestClubConstants.adminEditSpace,
                builder: (context, state) {
                  final map = state.extra as Map<String, dynamic>;
                  final user = map['user'] as UserEntity;
                  final space = map['space'] as SpaceEntity;
                  final clubId = map['clubId'] as String;

                  return EditSpacePage(
                    user: user,
                    space: space,
                    clubId: clubId,
                  );
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminCreateClassification,
                name: GestClubConstants.adminCreateClassification,
                builder: (context, state) {
                  return CreateClassificationPage(
                    user: state.extra as UserEntity,
                  );
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminEditClassification,
                name: GestClubConstants.adminEditClassification,
                builder: (context, state) {
                  return EditClassificationPage(
                    user: state.extra as UserEntity,
                  );
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminCreatePayment,
                name: GestClubConstants.adminCreatePayment,
                builder: (context, state) {
                  return CreatePaymentPage(user: state.extra as UserEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminEditPayment,
                name: GestClubConstants.adminEditPayment,
                builder: (context, state) {
                  return EditPaymentPage(payment: state.extra as PaymentEntity);
                },
              ),
              GoRoute(
                path: GestClubConstants.pathAdminListPayments,
                name: GestClubConstants.adminListPayments,
                builder: (context, state) {
                  return PaymentsListPage(user: state.extra as UserEntity);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
