import 'package:gestclub_app/lib.dart';
import 'package:get_it/get_it.dart';

class GestClubAppDependencyInjection {
  static Future<void> initialize() async {
    final getIt = GetIt.instance;

    // Password Visibility
    getIt.registerLazySingleton<PasswordVisibilityCubit>(
      () => PasswordVisibilityCubit(),
    );

    // Confirm Password Visibility
    getIt.registerLazySingleton<ConfirmPasswordVisibilityCubit>(
      () => ConfirmPasswordVisibilityCubit(),
    );

    // Appointment Calendar
    getIt.registerLazySingleton<CalendarCubit>(() => CalendarCubit());

    // Beach Tennis Class
    getIt.registerLazySingleton<BeachTennisClassCubit>(
      () => BeachTennisClassCubit(),
    );

    // Tennis Class
    getIt.registerLazySingleton<TennisClassCubit>(() => TennisClassCubit());

    // Category User Cubit
    getIt.registerLazySingleton<CategoryCubit>(() => CategoryCubit());

    // Club Logo Cubit
    getIt.registerLazySingleton<ClubLogoCubit>(() => ClubLogoCubit());
  }
}
