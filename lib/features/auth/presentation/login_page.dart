import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    _authBloc = GetIt.instance.get<AuthBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _authBloc,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is ErrorState) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error!)));
          }
          if (state is SuccessState) {
            print('success');
            //TODO navegar para home
          }
        },
        child: Form(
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
              label: 'E-mail',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Informe seu e-mail';
                }

                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(value)) {
                  return 'E-mail inválido';
                }

                return null;
              },
            ),
            passwordInput: GestClubInput(
              controller: passwordController,
              label: 'Senha',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Informe sua senha';
                }

                return null;
              },
            ),
            forgetPassword: Text(
              'Esqueceu sua senha?',
              style: GestClubTypography.paragraph,
            ),
            button: GestClubButton(
              text: 'Entrar',
              isLoading: _authBloc.state is LoadingState,
              onPressed: () {
                final isValid = _formKey.currentState?.validate() ?? false;
                if (!isValid) return;

                _authBloc.add(
                  SignIn(
                    email: emailController.text,
                    password: passwordController.text,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
