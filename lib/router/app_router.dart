import 'package:gestclub_app/core/extension/gestclub_app_extension.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final routes = GoRouter(
    initialLocation: GestClubConstants.pathLogin,
    redirect: (context, state) async {
      final authBloc = context.getIt.get<AuthBloc>();

      final authLocalDatabase = context.getIt.get<AuthLocalDatabase>();
      final userId = await authLocalDatabase.getUser();

      final currentUserUsecase = GetIt.instance.get<CurrentUserUsecase>();
      final result = await currentUserUsecase();

      bool logged = false;

      result.fold((_) {}, (user) {
        if (user != null && user.id == userId) {
          logged = true;
          authBloc.add(CurrentUser());
        } else {
          logged = false;
        }
      });

      if (logged) {
        return GestClubConstants.pathHome;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: GestClubConstants.pathLogin,
        name: GestClubConstants.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: GestClubConstants.pathHome,
        name: GestClubConstants.home,
        builder: (context, state) => HomePage(),
      ),
    ],
  );
}
