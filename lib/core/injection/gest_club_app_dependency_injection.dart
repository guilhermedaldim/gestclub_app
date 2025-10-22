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

    // Home Navigation Cubit
    getIt.registerLazySingleton<HomeNavigationCubit>(
      () => HomeNavigationCubit(),
    );

    // Home Club Cubit
    getIt.registerLazySingleton<HomeClubCubit>(() => HomeClubCubit());

    // Appointment Calendar
    getIt.registerLazySingleton<CalendarCubit>(() => CalendarCubit());

    // Beach Tennis Class
    getIt.registerLazySingleton<BeachTennisClassCubit>(
      () => BeachTennisClassCubit(),
    );

    // Tennis Class
    getIt.registerLazySingleton<TennisClassCubit>(() => TennisClassCubit());

    // User Category Cubit
    getIt.registerLazySingleton<UserCategoryCubit>(() => UserCategoryCubit());

    // User Image Cubit
    getIt.registerLazySingleton<UserImageCubit>(() => UserImageCubit());

    // Club Logo Cubit
    getIt.registerLazySingleton<ClubLogoCubit>(() => ClubLogoCubit());

    // Event Date Cubit
    getIt.registerLazySingleton<EventDateCubit>(() => EventDateCubit());

    // Event Image Cubit
    getIt.registerLazySingleton<EventImageCubit>(() => EventImageCubit());

    // Event Type Cubit
    getIt.registerLazySingleton<EventTypeCubit>(() => EventTypeCubit());

    // Space Image Cubit
    getIt.registerLazySingleton<SpaceImageCubit>(() => SpaceImageCubit());

    // Space Type Cubit
    getIt.registerLazySingleton<SpaceTypeCubit>(() => SpaceTypeCubit());

    //Space Allowed Category Type Cubit
    getIt.registerLazySingleton<SpaceAllowedCategoryTypeCubit>(
      () => SpaceAllowedCategoryTypeCubit(),
    );

    //Space Period Cubit
    getIt.registerLazySingleton<SpacePeriodCubit>(() => SpacePeriodCubit());

    //Classifications Sports Cubit
    getIt.registerLazySingleton<SportsCubit>(() => SportsCubit());

    //Classifications Sport Cubit
    getIt.registerLazySingleton<SportCubit>(() => SportCubit());

    //Classifications Class Cubit
    getIt.registerLazySingleton<ClassCubit>(() => ClassCubit());

    // Classifications Player Image Cubit
    getIt.registerLazySingleton<PlayerImageCubit>(() => PlayerImageCubit());

    //Payments Status Cubit
    getIt.registerLazySingleton<PaymentStatusCubit>(() => PaymentStatusCubit());

    //Payments Date Cubit
    getIt.registerLazySingleton<PaymentDateCubit>(() => PaymentDateCubit());

    //Payments User Cubit
    getIt.registerLazySingleton<PaymentUserCubit>(() => PaymentUserCubit());
  }
}
