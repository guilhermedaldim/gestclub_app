import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  const String flavor = String.fromEnvironment('FLAVOR');
  //FeatureFlags featureFlags = FeatureFlags.fromFlavor(AppFlavor.flavorType);

  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: dotenv.env[GestClubConstants.url]!,
    anonKey: dotenv.env[GestClubConstants.key]!,
  );

  await DependencyInjection.initialize();
  await GestClubAppDependencyInjection.initialize();
  GestClubAppDeepLinkService().listenAuthChanges();

  runApp(
    AppRoot(
      builder: (context) => MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => context.getIt.get<AuthBloc>(),
          ),
          BlocProvider<PasswordVisibilityCubit>(
            create: (context) => context.getIt.get<PasswordVisibilityCubit>(),
          ),
          BlocProvider<EventsBloc>(
            create: (context) => context.getIt.get<EventsBloc>(),
          ),
          BlocProvider<ClubsBloc>(
            create: (context) => context.getIt.get<ClubsBloc>(),
          ),
          BlocProvider<AppointmentsBloc>(
            create: (context) => context.getIt.get<AppointmentsBloc>(),
          ),
          BlocProvider<UserCategoryCubit>(
            create: (context) => context.getIt.get<UserCategoryCubit>(),
          ),
        ],
        child: MaterialApp.router(
          title: 'GestClub $flavor',
          theme: GestClubTheme.light,
          darkTheme: GestClubTheme.dark,
          routerConfig: AppRouter.routes,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    ),
  );
}
