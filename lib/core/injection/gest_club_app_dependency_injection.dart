import 'package:gestclub_app/lib.dart';
import 'package:get_it/get_it.dart';

class GestClubAppDependencyInjection {
  static Future<void> initialize() async {
    final getIt = GetIt.instance;

    // Password Visibility
    getIt.registerLazySingleton<PasswordVisibilityCubit>(
      () => PasswordVisibilityCubit(),
    );

    // Appointment Calendar
    getIt.registerLazySingleton<CalendarCubit>(() => CalendarCubit());

    // Football Year
    getIt.registerLazySingleton<FootballYearCubit>(() => FootballYearCubit());

    // Tennis Class
    getIt.registerLazySingleton<TennisClassCubit>(() => TennisClassCubit());
  }
}
