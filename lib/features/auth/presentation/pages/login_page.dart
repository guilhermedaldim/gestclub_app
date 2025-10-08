import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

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
    _authBloc = context.getIt.get<AuthBloc>();
    _passwordVisibilityCubit = context.getIt.get<PasswordVisibilityCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        handleAuthState(state);

        const String flavor = String.fromEnvironment('FLAVOR');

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
              validator: GestClubAppValidators.emailValidator,
            ),
            passwordInput: BlocBuilder<PasswordVisibilityCubit, bool>(
              builder: (context, isVisible) {
                return GestClubInput(
                  controller: passwordController,
                  label: AppLocalizations.of(context)!.loginPasswordInput,
                  obscure: isVisible,
                  validator: GestClubAppValidators.nameValidator,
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
            textLink: RichText(
              text: TextSpan(
                style: GestClubTypography.body.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? GestClubColors.textLighter
                      : GestClubColors.textDarker,
                ),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context)!.loginNaoPossuiConta,
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context)!.loginCliqueAqui,
                    style: GestClubTypography.body.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? GestClubColors.secondary
                          : GestClubColors.primary,
                      fontWeight: GestClubFontWeights.medium,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () => GestClubAppOpenlinkService.openLink(
                        context,
                        flavor == 'dev'
                            ? GestClubConstants.gestClubUrlDev
                            : GestClubConstants.gestClubUrl,
                      ),
                  ),
                ],
              ),
            ),
            button: GestClubElevatedButton(
              text: AppLocalizations.of(context)!.loginEnterButton,
              isLoading: isLoading,
              onPressed: signIn,
            ),
          ),
        );
      },
    );
  }

  void handleAuthState(AuthState state) {
    if (state is LoadingAuthState ||
        state is LoadingSendEmailResetPassowordState) {
      isLoading = true;
    }

    if (state is ErrorAuthState) {
      isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: state.error!,
          backgroundColor: GestClubColors.red,
        );
      });
    }

    if (state is SuccessAuthState) {
      isLoading = false;
      context.go(GestClubConstants.pathHome);
    }

    if (state is SuccessSendEmailResetPassowordState) {
      isLoading = false;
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

    if (state is ErrorSendEmailResetPassowordState) {
      isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: state.error!,
          backgroundColor: GestClubColors.red,
        );
      });
    }
  }

  void forgotPassword() {
    final error = GestClubAppValidators.emailValidator(emailController.text);

    if (error != null) {
      showGestClubSnackBar(
        context: context,
        message: error,
        backgroundColor: GestClubColors.red,
      );
      return;
    }

    primaryFocus?.unfocus();
    _authBloc.add(ForgotPasswordRequested(email: emailController.text));
  }

  void signIn() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    primaryFocus?.unfocus();
    _authBloc.add(
      SignIn(email: emailController.text, password: passwordController.text),
    );
  }
}
