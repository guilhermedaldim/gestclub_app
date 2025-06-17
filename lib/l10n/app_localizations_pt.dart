// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get loginEmailInput => 'E-mail';

  @override
  String get loginPasswordInput => 'Senha';

  @override
  String get loginForgetPasswordText => 'Esqueceu sua senha?';

  @override
  String get loginEnterButton => 'Entrar';

  @override
  String get loginEmailValidatorInformeEmail => 'Informe seu e-mail';

  @override
  String get loginEmailValidatorEmailInvalido => 'E-mail inválido';

  @override
  String get loginPasswordValidatorInformeSenha => 'Informe sua senha';

  @override
  String get loginEmailForgetPasswordEmailSuccess =>
      'E-mail enviado com sucesso!';

  @override
  String get homeAppBarTitle => 'GestClub';

  @override
  String get homeDrawerRanking => 'Ranking';

  @override
  String get homeDrawerAgendamentos => 'Agendamentos';

  @override
  String get homeDrawerEventos => 'Eventos';

  @override
  String get homeDrawerPagamentos => 'Pagamentos';

  @override
  String get homeDrawerSair => 'Sair';
}
