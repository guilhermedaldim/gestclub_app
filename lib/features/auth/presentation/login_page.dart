import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:get_it/get_it.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final AuthBloc _authBloc;
  late final PasswordVisibilityCubit _passwordVisibilityCubit;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    _authBloc = GetIt.instance.get<AuthBloc>();
    _passwordVisibilityCubit = PasswordVisibilityCubit();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => _authBloc),
        BlocProvider(create: (context) => _passwordVisibilityCubit),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          handleAuthState(state);

          return Form(
            key: _formKey,
            child: AuthBasePage(
              image: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.cover,
                width: 300.0,
                height: 300.0,
              ),
              emailInput: GestClubInput(
                controller: emailController,
                label: AppLocalizations.of(context)!.loginEmailInput,
                validator: emailValidator,
              ),
              passwordInput: BlocBuilder<PasswordVisibilityCubit, bool>(
                builder: (context, isVisible) {
                  return GestClubInput(
                    controller: passwordController,
                    label: AppLocalizations.of(context)!.loginPasswordInput,
                    obscure: isVisible,
                    validator: passwordValidator,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: GestClubSizes.eight),
                      child: IconButton(
                        icon: Icon(
                          isVisible ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () => _passwordVisibilityCubit.toggle(),
                      ),
                    ),
                  );
                },
              ),
              forgetPasswordButton: GestClubTextButton(
                text: AppLocalizations.of(context)!.loginForgetPasswordText,
                onPressed: forgotPassword,
              ),
              button: GestClubElevatedButton(
                text: AppLocalizations.of(context)!.loginEnterButton,
                isLoading: isLoading,
                onPressed: signIn,
              ),
            ),
          );
        },
      ),
    );
  }

  void handleAuthState(AuthState state) {
    if (state is LoadingState) {
      isLoading = true;
    }

    if (state is ErrorState) {
      isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: state.error!,
          backgroundColor: GestClubColors.red,
        );
      });
    }

    if (state is SuccessState) {
      isLoading = false;
      print('${state.user}');
      //TODO navegar para home
    }

    if (state is ForgotPasswordSuccessState) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: AppLocalizations.of(
            context,
          )!.loginEmailForgetPasswordEmailSuccess,
          backgroundColor: GestClubColors.green,
        );
      });
    }
  }

  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.loginEmailValidatorInformeEmail;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return AppLocalizations.of(context)!.loginEmailValidatorEmailInvalido;
    }

    return null;
  }

  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.loginPasswordValidatorInformeSenha;
    }

    return null;
  }

  void forgotPassword() {
    final error = emailValidator(emailController.text);

    if (error != null) {
      showGestClubSnackBar(
        context: context,
        message: error,
        backgroundColor: GestClubColors.red,
      );
      return;
    }

    _authBloc.add(ForgotPasswordRequested(email: emailController.text));
  }

  void signIn() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    _authBloc.add(
      SignIn(email: emailController.text, password: passwordController.text),
    );
  }
}
