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
  String get resetPassowordAppBarTitle => 'Redefinir Senha';

  @override
  String get resetPassowordSuccessMessage => 'Senha alterada com sucesso.';

  @override
  String get resetPassowordNewPasswordInput => 'Nova senha';

  @override
  String get resetPassowordConfirmNewPasswordInput => 'Confirmar nova senha';

  @override
  String get resetPassowordButton => 'Alterar senha';

  @override
  String get resetPassowordErrorMessage => 'As senhas não coincidem';

  @override
  String get homeAppBarTitle => 'GestClub';

  @override
  String get homeDrawerClassificacoes => 'Classificações';

  @override
  String get homeDrawerAgendamentos => 'Agendamentos';

  @override
  String get homeDrawerEventos => 'Eventos';

  @override
  String get homeDrawerPagamentos => 'Pagamentos';

  @override
  String get homeDrawerSair => 'Sair';

  @override
  String get appointmentsAppBarTitle => 'Agendamentos';

  @override
  String get appointmentsTabAgendarHorario => 'Agendar Horário';

  @override
  String get appointmentsTabMeusAgendamentos => 'Meus agendamentos';

  @override
  String get appointmentsButtonReservar => 'Reservar';

  @override
  String get appointmentsCardData => 'Data: ';

  @override
  String get appointmentsBookAppBarTitle => 'Escolha data e horário';

  @override
  String get appointmentsBookChip => 'Agendando horário em: ';

  @override
  String get appointmentsBookData => 'Selecione uma data: ';

  @override
  String get appointmentsBookHorario => 'Selecione um horário: ';

  @override
  String get appointmentsBookAgendadoComSucesso =>
      'Agendamento realizado com sucesso para o dia: ';

  @override
  String get classificationsAppBarTitle => 'Classificações';

  @override
  String get classificationsTabBeachTennis => 'Beach Tenis';

  @override
  String get classificationsTabTenis => 'Tenis';

  @override
  String get classificationsLabelAno => 'Ano';

  @override
  String get classificationsLabelClasse => 'Classe';

  @override
  String get paymentsHistoricAppBarTitle => 'Histórico de Pagamentos';

  @override
  String get paymentsAppBarTitle => 'Pagamento';
}
