import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late final AuthBloc _authBloc;
  late final PasswordVisibilityCubit _passwordVisibilityCubit;
  late final ConfirmPasswordVisibilityCubit _confirmPasswordVisibilityCubit;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    _authBloc = context.getIt.get<AuthBloc>();
    _passwordVisibilityCubit = context.getIt.get<PasswordVisibilityCubit>();
    _confirmPasswordVisibilityCubit = context.getIt
        .get<ConfirmPasswordVisibilityCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      bloc: _authBloc,
      listener: (context, state) async {
        if (state is LoadingForgotPasswordState) {
          isLoading = true;
        }

        if (state is ErrorForgotPasswordState) {
          isLoading = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: state.error!,
              backgroundColor: GestClubColors.red,
            );
          });
        }

        if (state is SuccessForgotPasswordState) {
          isLoading = false;
          passwordController.clear();
          confirmPasswordController.clear();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: AppLocalizations.of(
                context,
              )!.resetPassowordSuccessMessage,
              backgroundColor: GestClubColors.green,
            );
          });
          context.go(GestClubConstants.pathLogin);
        }
      },
      child: Form(
        key: _formKey,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.resetPassowordAppBarTitle,
              style: GestClubTypography.body,
            ),
            centerTitle: true,
            leading: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () => context.go(GestClubConstants.pathLogin),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: GestClubSizes.twentyFour,
              horizontal: GestClubSizes.sixteen,
            ),
            child: Column(
              spacing: GestClubSizes.sixteen,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: GestClubSizes.sixteen,
                      children: [
                        BlocBuilder<PasswordVisibilityCubit, bool>(
                          bloc: _passwordVisibilityCubit,
                          builder: (context, isVisible) {
                            return GestClubInput(
                              controller: passwordController,
                              label: AppLocalizations.of(
                                context,
                              )!.resetPassowordNewPasswordInput,
                              obscure: isVisible,
                              validator:
                                  GestclubAppValidators.passwordValidator,
                              suffixIcon: Padding(
                                padding: EdgeInsets.only(
                                  right: GestClubSizes.eight,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    isVisible
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                  onPressed: () =>
                                      _passwordVisibilityCubit.toggle(),
                                ),
                              ),
                            );
                          },
                        ),
                        BlocBuilder<ConfirmPasswordVisibilityCubit, bool>(
                          bloc: _confirmPasswordVisibilityCubit,
                          builder: (context, isVisible) {
                            return GestClubInput(
                              controller: confirmPasswordController,
                              label: AppLocalizations.of(
                                context,
                              )!.resetPassowordConfirmNewPasswordInput,
                              obscure: isVisible,
                              validator:
                                  GestclubAppValidators.passwordValidator,
                              suffixIcon: Padding(
                                padding: EdgeInsets.only(
                                  right: GestClubSizes.eight,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    isVisible
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                  onPressed: () =>
                                      _confirmPasswordVisibilityCubit.toggle(),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GestClubSizes.sixteen,
              vertical: GestClubSizes.twentyFour,
            ),
            child: GestClubElevatedButton(
              text: AppLocalizations.of(context)!.resetPassowordButton,
              isLoading: isLoading,
              onPressed: () {
                final isValid = _formKey.currentState?.validate() ?? false;
                if (!isValid) return;
                if (passwordController.text != confirmPasswordController.text) {
                  showGestClubSnackBar(
                    context: context,
                    message: AppLocalizations.of(
                      context,
                    )!.resetPassowordErrorMessage,
                    backgroundColor: GestClubColors.red,
                  );
                  return;
                }
                primaryFocus?.unfocus();
                isLoading = true;
                _authBloc.add(
                  UpdatePassword(password: passwordController.text),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
