import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// No description provided for @loginEmailInput.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get loginEmailInput;

  /// No description provided for @loginPasswordInput.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get loginPasswordInput;

  /// No description provided for @loginForgetPasswordText.
  ///
  /// In pt, this message translates to:
  /// **'Esqueceu sua senha?'**
  String get loginForgetPasswordText;

  /// No description provided for @loginEnterButton.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get loginEnterButton;

  /// No description provided for @loginEmailValidatorInformeEmail.
  ///
  /// In pt, this message translates to:
  /// **'Informe seu e-mail'**
  String get loginEmailValidatorInformeEmail;

  /// No description provided for @loginEmailValidatorEmailInvalido.
  ///
  /// In pt, this message translates to:
  /// **'E-mail inválido'**
  String get loginEmailValidatorEmailInvalido;

  /// No description provided for @loginPasswordValidatorInformeSenha.
  ///
  /// In pt, this message translates to:
  /// **'Informe sua senha'**
  String get loginPasswordValidatorInformeSenha;

  /// No description provided for @loginEmailForgetPasswordEmailSuccess.
  ///
  /// In pt, this message translates to:
  /// **'E-mail enviado com sucesso!'**
  String get loginEmailForgetPasswordEmailSuccess;

  /// No description provided for @loginNaoPossuiConta.
  ///
  /// In pt, this message translates to:
  /// **'Não possui conta? '**
  String get loginNaoPossuiConta;

  /// No description provided for @loginCliqueAqui.
  ///
  /// In pt, this message translates to:
  /// **'Clique aqui.'**
  String get loginCliqueAqui;

  /// No description provided for @resetPassowordAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Redefinir Senha'**
  String get resetPassowordAppBarTitle;

  /// No description provided for @resetPassowordSuccessMessage.
  ///
  /// In pt, this message translates to:
  /// **'Senha alterada com sucesso.'**
  String get resetPassowordSuccessMessage;

  /// No description provided for @resetPassowordNewPasswordInput.
  ///
  /// In pt, this message translates to:
  /// **'Nova senha'**
  String get resetPassowordNewPasswordInput;

  /// No description provided for @resetPassowordConfirmNewPasswordInput.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar nova senha'**
  String get resetPassowordConfirmNewPasswordInput;

  /// No description provided for @resetPassowordButton.
  ///
  /// In pt, this message translates to:
  /// **'Alterar senha'**
  String get resetPassowordButton;

  /// No description provided for @resetPassowordErrorMessage.
  ///
  /// In pt, this message translates to:
  /// **'As senhas não coincidem'**
  String get resetPassowordErrorMessage;

  /// No description provided for @homeAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'GestClub'**
  String get homeAppBarTitle;

  /// No description provided for @homeItemHome.
  ///
  /// In pt, this message translates to:
  /// **'Home'**
  String get homeItemHome;

  /// No description provided for @homeItemClassificacoes.
  ///
  /// In pt, this message translates to:
  /// **'Classificações'**
  String get homeItemClassificacoes;

  /// No description provided for @homeItemAgendamentos.
  ///
  /// In pt, this message translates to:
  /// **'Agendamentos'**
  String get homeItemAgendamentos;

  /// No description provided for @homeItemEventos.
  ///
  /// In pt, this message translates to:
  /// **'Eventos'**
  String get homeItemEventos;

  /// No description provided for @homeItemPagamentos.
  ///
  /// In pt, this message translates to:
  /// **'Pagamentos'**
  String get homeItemPagamentos;

  /// No description provided for @homeItemAdministracao.
  ///
  /// In pt, this message translates to:
  /// **'Administração'**
  String get homeItemAdministracao;

  /// No description provided for @homeOpenLinkEventError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o link do evento.'**
  String get homeOpenLinkEventError;

  /// No description provided for @appointmentsAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Agendamentos'**
  String get appointmentsAppBarTitle;

  /// No description provided for @appointmentsTabAgendarHorario.
  ///
  /// In pt, this message translates to:
  /// **'Agendar Horário'**
  String get appointmentsTabAgendarHorario;

  /// No description provided for @appointmentsTabMeusAgendamentos.
  ///
  /// In pt, this message translates to:
  /// **'Meus agendamentos'**
  String get appointmentsTabMeusAgendamentos;

  /// No description provided for @appointmentsButtonReservar.
  ///
  /// In pt, this message translates to:
  /// **'Reservar'**
  String get appointmentsButtonReservar;

  /// No description provided for @appointmentsCardData.
  ///
  /// In pt, this message translates to:
  /// **'Data: '**
  String get appointmentsCardData;

  /// No description provided for @appointmentsBookAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha data e horário'**
  String get appointmentsBookAppBarTitle;

  /// No description provided for @appointmentsBookChip.
  ///
  /// In pt, this message translates to:
  /// **'Agendando horário em: '**
  String get appointmentsBookChip;

  /// No description provided for @appointmentsBookData.
  ///
  /// In pt, this message translates to:
  /// **'Selecione uma data: '**
  String get appointmentsBookData;

  /// No description provided for @appointmentsBookHorario.
  ///
  /// In pt, this message translates to:
  /// **'Selecione um horário: '**
  String get appointmentsBookHorario;

  /// No description provided for @appointmentsBookAgendadoComSucesso.
  ///
  /// In pt, this message translates to:
  /// **'Agendamento realizado com sucesso para o dia: '**
  String get appointmentsBookAgendadoComSucesso;

  /// No description provided for @appointmentsProximosAgendamentos.
  ///
  /// In pt, this message translates to:
  /// **'Próximos agendamentos'**
  String get appointmentsProximosAgendamentos;

  /// No description provided for @appointmentsAgendamentosPassados.
  ///
  /// In pt, this message translates to:
  /// **'Agendamentos passados'**
  String get appointmentsAgendamentosPassados;

  /// No description provided for @appointmentsNenhumAgendamentoEncontrado.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum agendamento encontrado.'**
  String get appointmentsNenhumAgendamentoEncontrado;

  /// No description provided for @classificationsAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Classificações'**
  String get classificationsAppBarTitle;

  /// No description provided for @classificationsTabBeachTennis.
  ///
  /// In pt, this message translates to:
  /// **'Beach Tenis'**
  String get classificationsTabBeachTennis;

  /// No description provided for @classificationsTabTenis.
  ///
  /// In pt, this message translates to:
  /// **'Tenis'**
  String get classificationsTabTenis;

  /// No description provided for @classificationsLabelAno.
  ///
  /// In pt, this message translates to:
  /// **'Ano'**
  String get classificationsLabelAno;

  /// No description provided for @classificationsLabelClasse.
  ///
  /// In pt, this message translates to:
  /// **'Classe'**
  String get classificationsLabelClasse;

  /// No description provided for @classificationsEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogador encontrado.'**
  String get classificationsEmptyMessage;

  /// No description provided for @classificationsSportEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum esporte encontrado.'**
  String get classificationsSportEmptyMessage;

  /// No description provided for @paymentsHistoricAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Histórico de Pagamentos'**
  String get paymentsHistoricAppBarTitle;

  /// No description provided for @paymentsAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento'**
  String get paymentsAppBarTitle;

  /// No description provided for @adminAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Painel Administrativo'**
  String get adminAppBarTitle;

  /// No description provided for @adminGerenciarUsuarioTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar Usuário'**
  String get adminGerenciarUsuarioTitle;

  /// No description provided for @adminCadastrarUsuarioTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Usuário'**
  String get adminCadastrarUsuarioTitle;

  /// No description provided for @adminEditarUsuarioTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Usuário'**
  String get adminEditarUsuarioTitle;

  /// No description provided for @adminGerenciarClubeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar Clube'**
  String get adminGerenciarClubeTitle;

  /// No description provided for @adminCadastrarClubeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Clube'**
  String get adminCadastrarClubeTitle;

  /// No description provided for @adminCadastrarClubeUserWithClub.
  ///
  /// In pt, this message translates to:
  /// **'Você já pertence a um clube cadastrado.'**
  String get adminCadastrarClubeUserWithClub;

  /// No description provided for @adminCadastrarClubeClubAdded.
  ///
  /// In pt, this message translates to:
  /// **'Você já possui um clube cadastrado.'**
  String get adminCadastrarClubeClubAdded;

  /// No description provided for @adminEditarClubeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Clube'**
  String get adminEditarClubeTitle;

  /// No description provided for @adminEditarClubeUserWithoutClub.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não pertence a um clube.'**
  String get adminEditarClubeUserWithoutClub;

  /// No description provided for @adminGerenciarEventoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar Eventos'**
  String get adminGerenciarEventoTitle;

  /// No description provided for @adminCadastrarEventoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Evento'**
  String get adminCadastrarEventoTitle;

  /// No description provided for @adminEditarEventoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Evento'**
  String get adminEditarEventoTitle;

  /// No description provided for @adminGerenciarEspacoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar Espaços'**
  String get adminGerenciarEspacoTitle;

  /// No description provided for @adminCadastrarEspacoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Espaço'**
  String get adminCadastrarEspacoTitle;

  /// No description provided for @adminEditarEspacoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Espaço'**
  String get adminEditarEspacoTitle;

  /// No description provided for @adminGerenciarClassificacoesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar Esportes, Classes e Jogadores'**
  String get adminGerenciarClassificacoesTitle;

  /// No description provided for @adminCadastrarClassificacoesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Esportes, Classes e Jogadores'**
  String get adminCadastrarClassificacoesTitle;

  /// No description provided for @adminEditarClassificacoesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Esportes, Classes e Jogadores'**
  String get adminEditarClassificacoesTitle;

  /// No description provided for @adminGerenciarPagamentosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar Pagamentos'**
  String get adminGerenciarPagamentosTitle;

  /// No description provided for @adminCadastrarPagamentosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Pagamento'**
  String get adminCadastrarPagamentosTitle;

  /// No description provided for @adminEditarPagamentosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Pagamento'**
  String get adminEditarPagamentosTitle;

  /// No description provided for @adminCadastrarUsuarioAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Usuário'**
  String get adminCadastrarUsuarioAppBarTitle;

  /// No description provided for @adminCadastrarUsuarioInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get adminCadastrarUsuarioInputNome;

  /// No description provided for @adminCadastrarUsuarioInputEmail.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get adminCadastrarUsuarioInputEmail;

  /// No description provided for @adminCadastrarUsuarioInputSenha.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get adminCadastrarUsuarioInputSenha;

  /// No description provided for @adminCadastrarUsuarioSelectCategoria.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get adminCadastrarUsuarioSelectCategoria;

  /// No description provided for @adminCadastrarUsuarioButton.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Usuário'**
  String get adminCadastrarUsuarioButton;

  /// No description provided for @adminCadastrarUsuarioSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Usuário criado com sucesso!'**
  String get adminCadastrarUsuarioSuccess;

  /// No description provided for @adminCadastrarUsuarioTextNenhumaImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma imagem selecionada'**
  String get adminCadastrarUsuarioTextNenhumaImagemSelecionada;

  /// No description provided for @adminEditarUsuarioAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Usuário'**
  String get adminEditarUsuarioAppBarTitle;

  /// No description provided for @adminEditarUsuarioDeleteButtonTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Excluir usuário'**
  String get adminEditarUsuarioDeleteButtonTooltip;

  /// No description provided for @adminEditarUsuarioInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get adminEditarUsuarioInputNome;

  /// No description provided for @adminEditarUsuarioInputEmail.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get adminEditarUsuarioInputEmail;

  /// No description provided for @adminEditarUsuarioSelectCategoria.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get adminEditarUsuarioSelectCategoria;

  /// No description provided for @adminEditarUsuarioButton.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Alterações'**
  String get adminEditarUsuarioButton;

  /// No description provided for @adminEditarUsuarioUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Usuário atualizado com sucesso!'**
  String get adminEditarUsuarioUpdateSuccess;

  /// No description provided for @adminEditarUsuarioDeleteSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Usuário excluído com sucesso!'**
  String get adminEditarUsuarioDeleteSuccess;

  /// No description provided for @adminEditarUsuarioDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar exlusão?'**
  String get adminEditarUsuarioDeleteTitle;

  /// No description provided for @adminEditarUsuarioDeleteText.
  ///
  /// In pt, this message translates to:
  /// **'Deseja realmente excluir este usuário?'**
  String get adminEditarUsuarioDeleteText;

  /// No description provided for @adminEditarUsuarioDeleteCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get adminEditarUsuarioDeleteCancel;

  /// No description provided for @adminEditarUsuarioDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get adminEditarUsuarioDeleteConfirm;

  /// No description provided for @adminEditarUsuarioTextNenhumaImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma imagem selecionada'**
  String get adminEditarUsuarioTextNenhumaImagemSelecionada;

  /// No description provided for @adminListUsuarioAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar usuário'**
  String get adminListUsuarioAppBarTitle;

  /// No description provided for @adminCadastrarClubeAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Clube'**
  String get adminCadastrarClubeAppBarTitle;

  /// No description provided for @adminCadastrarClubeInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Clube'**
  String get adminCadastrarClubeInputNome;

  /// No description provided for @adminCadastrarClubeInputNomeValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do clube'**
  String get adminCadastrarClubeInputNomeValidator;

  /// No description provided for @adminCadastrarClubeInputCidade.
  ///
  /// In pt, this message translates to:
  /// **'Cidade'**
  String get adminCadastrarClubeInputCidade;

  /// No description provided for @adminCadastrarClubeInputCidadeValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe a cidade de sede do clube.'**
  String get adminCadastrarClubeInputCidadeValidator;

  /// No description provided for @adminCadastrarClubeInputChavePix.
  ///
  /// In pt, this message translates to:
  /// **'Chave Pix'**
  String get adminCadastrarClubeInputChavePix;

  /// No description provided for @adminCadastrarClubeInputChavePixValidatorEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Informe a chave PIX'**
  String get adminCadastrarClubeInputChavePixValidatorEmpty;

  /// No description provided for @adminCadastrarClubeInputChavePixValidatorInvalida.
  ///
  /// In pt, this message translates to:
  /// **'Chave PIX inválida'**
  String get adminCadastrarClubeInputChavePixValidatorInvalida;

  /// No description provided for @adminCadastrarClubeInpuNomePix.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Pix'**
  String get adminCadastrarClubeInpuNomePix;

  /// No description provided for @adminCadastrarClubeInputNomePixValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome da conta do Pix'**
  String get adminCadastrarClubeInputNomePixValidator;

  /// No description provided for @adminCadastrarClubeTextLogoSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Logo selecionada:'**
  String get adminCadastrarClubeTextLogoSelecionada;

  /// No description provided for @adminCadastrarClubeTextNenhumaLogoSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma logo selecionada'**
  String get adminCadastrarClubeTextNenhumaLogoSelecionada;

  /// No description provided for @adminCadastrarClubeAdicionarLogoTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Logo'**
  String get adminCadastrarClubeAdicionarLogoTooltip;

  /// No description provided for @adminCadastrarClubeButton.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Clube'**
  String get adminCadastrarClubeButton;

  /// No description provided for @adminCadastrarClubeSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Clube cadastrado com sucesso!'**
  String get adminCadastrarClubeSuccess;

  /// No description provided for @adminEditarClubeAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Clube'**
  String get adminEditarClubeAppBarTitle;

  /// No description provided for @adminEditarClubeInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Clube'**
  String get adminEditarClubeInputNome;

  /// No description provided for @adminEditarClubeInputCidade.
  ///
  /// In pt, this message translates to:
  /// **'Cidade'**
  String get adminEditarClubeInputCidade;

  /// No description provided for @adminEditarClubeInputPixKey.
  ///
  /// In pt, this message translates to:
  /// **'Chave Pix'**
  String get adminEditarClubeInputPixKey;

  /// No description provided for @adminEditarClubeInputPixName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Pix'**
  String get adminEditarClubeInputPixName;

  /// No description provided for @adminEditarClubeTextLogoSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Logo atual:'**
  String get adminEditarClubeTextLogoSelecionada;

  /// No description provided for @adminEditarClubeTextNenhumaLogoSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma logo selecionada'**
  String get adminEditarClubeTextNenhumaLogoSelecionada;

  /// No description provided for @adminEditarEventoTextWebNaoSuportado.
  ///
  /// In pt, this message translates to:
  /// **'\'Upload direto de arquivo não suportado no Web.'**
  String get adminEditarEventoTextWebNaoSuportado;

  /// No description provided for @adminEditarClubeButton.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Alterações'**
  String get adminEditarClubeButton;

  /// No description provided for @adminEditarClubeDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar exlusão?'**
  String get adminEditarClubeDeleteTitle;

  /// No description provided for @adminEditarClubeDeleteText.
  ///
  /// In pt, this message translates to:
  /// **'Deseja realmente excluir este clube?'**
  String get adminEditarClubeDeleteText;

  /// No description provided for @adminEditarClubeDeleteCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get adminEditarClubeDeleteCancel;

  /// No description provided for @adminEditarClubeDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get adminEditarClubeDeleteConfirm;

  /// No description provided for @adminEditarClubeDeleteButtonTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Excluir clube'**
  String get adminEditarClubeDeleteButtonTooltip;

  /// No description provided for @adminEditarClubeUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Clube atualizado com sucesso!'**
  String get adminEditarClubeUpdateSuccess;

  /// No description provided for @adminEditarClubeDeleteSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Clube excluído com sucesso!'**
  String get adminEditarClubeDeleteSuccess;

  /// No description provided for @adminCadastrarEventoAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Evento'**
  String get adminCadastrarEventoAppBarTitle;

  /// No description provided for @adminCadastrarEventoInputTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Título do Evento'**
  String get adminCadastrarEventoInputTitulo;

  /// No description provided for @adminCadastrarEventoInputTituloValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título do evento'**
  String get adminCadastrarEventoInputTituloValidator;

  /// No description provided for @adminCadastrarEventoInputDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Descrição do Evento'**
  String get adminCadastrarEventoInputDescricao;

  /// No description provided for @adminCadastrarEventoInputDescricaoValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe a descrição do evento'**
  String get adminCadastrarEventoInputDescricaoValidator;

  /// No description provided for @adminCadastrarEventoInputTipo.
  ///
  /// In pt, this message translates to:
  /// **'Tipo do Evento'**
  String get adminCadastrarEventoInputTipo;

  /// No description provided for @adminCadastrarEventoInputUrl.
  ///
  /// In pt, this message translates to:
  /// **'URL do Evento'**
  String get adminCadastrarEventoInputUrl;

  /// No description provided for @adminCadastrarEventoInputDataLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data do Evento'**
  String get adminCadastrarEventoInputDataLabel;

  /// No description provided for @adminCadastrarEventoTextImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Imagem selecionada:'**
  String get adminCadastrarEventoTextImagemSelecionada;

  /// No description provided for @adminCadastrarEventoTextNenhumaImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma imagem selecionada'**
  String get adminCadastrarEventoTextNenhumaImagemSelecionada;

  /// No description provided for @adminCadastrarEventoAdicionarImagemTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Imagem'**
  String get adminCadastrarEventoAdicionarImagemTooltip;

  /// No description provided for @adminCadastrarEventoButton.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Evento'**
  String get adminCadastrarEventoButton;

  /// No description provided for @adminCadastrarEventoSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Evento cadastrado com sucesso!'**
  String get adminCadastrarEventoSuccess;

  /// No description provided for @adminEditarEventoAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Evento'**
  String get adminEditarEventoAppBarTitle;

  /// No description provided for @adminEditarEventoInputTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Título do Evento'**
  String get adminEditarEventoInputTitulo;

  /// No description provided for @adminEditarEventoInputTituloValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título do evento'**
  String get adminEditarEventoInputTituloValidator;

  /// No description provided for @adminEditarEventoInputDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Descrição do Evento'**
  String get adminEditarEventoInputDescricao;

  /// No description provided for @adminEditarEventoInputDescricaoValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe a descrição do evento'**
  String get adminEditarEventoInputDescricaoValidator;

  /// No description provided for @adminEditarEventoInputTipo.
  ///
  /// In pt, this message translates to:
  /// **'Tipo do Evento'**
  String get adminEditarEventoInputTipo;

  /// No description provided for @adminEditarEventoInputUrl.
  ///
  /// In pt, this message translates to:
  /// **'URL do Evento'**
  String get adminEditarEventoInputUrl;

  /// No description provided for @adminEditarEventoInputDataLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data do Evento'**
  String get adminEditarEventoInputDataLabel;

  /// No description provided for @adminEditarEventoTextImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Imagem atual:'**
  String get adminEditarEventoTextImagemSelecionada;

  /// No description provided for @adminEditarEventoTextNenhumaImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma imagem selecionada'**
  String get adminEditarEventoTextNenhumaImagemSelecionada;

  /// No description provided for @adminEditarEventoAdicionarImagemTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Imagem'**
  String get adminEditarEventoAdicionarImagemTooltip;

  /// No description provided for @adminEditarEventoButton.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Alterações'**
  String get adminEditarEventoButton;

  /// No description provided for @adminEditarEventoDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar exclusão?'**
  String get adminEditarEventoDeleteTitle;

  /// No description provided for @adminEditarEventoDeleteText.
  ///
  /// In pt, this message translates to:
  /// **'Deseja realmente excluir este evento?'**
  String get adminEditarEventoDeleteText;

  /// No description provided for @adminEditarEventoDeleteCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get adminEditarEventoDeleteCancel;

  /// No description provided for @adminEditarEventoDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get adminEditarEventoDeleteConfirm;

  /// No description provided for @adminEditarEventoDeleteButtonTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Excluir evento'**
  String get adminEditarEventoDeleteButtonTooltip;

  /// No description provided for @adminEditarEventoUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Evento atualizado com sucesso!'**
  String get adminEditarEventoUpdateSuccess;

  /// No description provided for @adminEditarEventoDeleteSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Evento excluído com sucesso!'**
  String get adminEditarEventoDeleteSuccess;

  /// No description provided for @adminCadastrarEspacoAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Espaço'**
  String get adminCadastrarEspacoAppBarTitle;

  /// No description provided for @adminCadastrarEspacoInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Espaço'**
  String get adminCadastrarEspacoInputNome;

  /// No description provided for @adminCadastrarEspacoInputNomeValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do espaço'**
  String get adminCadastrarEspacoInputNomeValidator;

  /// No description provided for @adminCadastrarEspacoInputDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get adminCadastrarEspacoInputDescricao;

  /// No description provided for @adminCadastrarEspacoSelectTipo.
  ///
  /// In pt, this message translates to:
  /// **'Tipo do espaço'**
  String get adminCadastrarEspacoSelectTipo;

  /// No description provided for @adminCadastrarEspacoLabelHorario.
  ///
  /// In pt, this message translates to:
  /// **'Selecione o intervalo de horários que podem ser selecionados pelos usuários:'**
  String get adminCadastrarEspacoLabelHorario;

  /// No description provided for @adminCadastrarEspacoInputHorarioInicio.
  ///
  /// In pt, this message translates to:
  /// **'Início do horário'**
  String get adminCadastrarEspacoInputHorarioInicio;

  /// No description provided for @adminCadastrarEspacoInputHorarioFim.
  ///
  /// In pt, this message translates to:
  /// **'Fim do horário'**
  String get adminCadastrarEspacoInputHorarioFim;

  /// No description provided for @adminCadastrarEspacoLabelPeriodos.
  ///
  /// In pt, this message translates to:
  /// **'Selecione os períodos disponíveis:'**
  String get adminCadastrarEspacoLabelPeriodos;

  /// No description provided for @adminCadastrarEspacoLabelCategorias.
  ///
  /// In pt, this message translates to:
  /// **'Categoria de usuários que podem reservar esse espaço:'**
  String get adminCadastrarEspacoLabelCategorias;

  /// No description provided for @adminCadastrarEspacoLabelImagem.
  ///
  /// In pt, this message translates to:
  /// **'Imagem do espaço'**
  String get adminCadastrarEspacoLabelImagem;

  /// No description provided for @adminCadastrarEspacoTextNenhumaImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma imagem selecionada'**
  String get adminCadastrarEspacoTextNenhumaImagemSelecionada;

  /// No description provided for @adminCadastrarEspacoButton.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Espaço'**
  String get adminCadastrarEspacoButton;

  /// No description provided for @adminCadastrarEspacoSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Espaço cadastrado com sucesso!'**
  String get adminCadastrarEspacoSuccess;

  /// No description provided for @adminEditarEspacoAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Espaço'**
  String get adminEditarEspacoAppBarTitle;

  /// No description provided for @adminEditarEspacoButton.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar Espaço'**
  String get adminEditarEspacoButton;

  /// No description provided for @adminEditarEspacoDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir Espaço'**
  String get adminEditarEspacoDeleteTitle;

  /// No description provided for @adminEditarEspacoDeleteText.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir este espaço?'**
  String get adminEditarEspacoDeleteText;

  /// No description provided for @adminEditarEspacoDeleteCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get adminEditarEspacoDeleteCancel;

  /// No description provided for @adminEditarEspacoDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get adminEditarEspacoDeleteConfirm;

  /// No description provided for @adminEditarEspacoDeleteButtonTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Excluir espaço'**
  String get adminEditarEspacoDeleteButtonTooltip;

  /// No description provided for @adminEditarEspacoUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Espaço atualizado com sucesso!'**
  String get adminEditarEspacoUpdateSuccess;

  /// No description provided for @adminEditarEspacoDeleteSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Espaço excluído com sucesso!'**
  String get adminEditarEspacoDeleteSuccess;

  /// No description provided for @adminCadastrarClassificacaoAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Esportes, Classes e Jogadores'**
  String get adminCadastrarClassificacaoAppBarTitle;

  /// No description provided for @adminCadastrarEsporteInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Esporte'**
  String get adminCadastrarEsporteInputNome;

  /// No description provided for @adminCadastrarEsporteInputNomeValidator.
  ///
  /// In pt, this message translates to:
  /// **'Necessário selecionar um esporte'**
  String get adminCadastrarEsporteInputNomeValidator;

  /// No description provided for @adminCadastrarClasseInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Classe'**
  String get adminCadastrarClasseInputNome;

  /// No description provided for @adminCadastrarClasseInputNomeValidator.
  ///
  /// In pt, this message translates to:
  /// **'Selecione ou crie uma classe'**
  String get adminCadastrarClasseInputNomeValidator;

  /// No description provided for @adminCadastrarClasseModalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar classe'**
  String get adminCadastrarClasseModalTitle;

  /// No description provided for @adminCadastrarClasseModalInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome da Classe'**
  String get adminCadastrarClasseModalInputNome;

  /// No description provided for @adminCadastrarClasseModalInputNomeValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome da classe'**
  String get adminCadastrarClasseModalInputNomeValidator;

  /// No description provided for @adminCadastrarClasseButton.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar classe'**
  String get adminCadastrarClasseButton;

  /// No description provided for @adminCadastrarClasseSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Classe cadastrada com sucesso!'**
  String get adminCadastrarClasseSuccess;

  /// No description provided for @adminCadastrarJogadorInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome do jogador'**
  String get adminCadastrarJogadorInputNome;

  /// No description provided for @adminCadastrarJogadorInputNomeValidator.
  ///
  /// In pt, this message translates to:
  /// **'Nome do jogador é obrigatório.'**
  String get adminCadastrarJogadorInputNomeValidator;

  /// No description provided for @adminCadastrarJogadorInputPontos.
  ///
  /// In pt, this message translates to:
  /// **'Pontos do jogador'**
  String get adminCadastrarJogadorInputPontos;

  /// No description provided for @adminCadastrarJogadorInputRank.
  ///
  /// In pt, this message translates to:
  /// **'Ranking do jogador'**
  String get adminCadastrarJogadorInputRank;

  /// No description provided for @adminCadastrarJogadorButton.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Jogador'**
  String get adminCadastrarJogadorButton;

  /// No description provided for @adminCadastrarJogadorSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Jogador cadastrado com sucesso!'**
  String get adminCadastrarJogadorSuccess;

  /// No description provided for @adminCadastrarJogadorNenhumaImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma imagem selecionada'**
  String get adminCadastrarJogadorNenhumaImagemSelecionada;

  /// No description provided for @adminEditarClassificacoesAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Esportes, Classes e Jogadores'**
  String get adminEditarClassificacoesAppBarTitle;

  /// No description provided for @adminEditarClassificacoesSportsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Esportes'**
  String get adminEditarClassificacoesSportsTitle;

  /// No description provided for @adminEditarClassificacoesSportsUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Esporte atualizado com sucesso!'**
  String get adminEditarClassificacoesSportsUpdateSuccess;

  /// No description provided for @adminEditarClassificacoesSportsDeleteSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Esporte excluído com sucesso!'**
  String get adminEditarClassificacoesSportsDeleteSuccess;

  /// No description provided for @adminEditarClassificacoesSportsDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir esporte'**
  String get adminEditarClassificacoesSportsDeleteTitle;

  /// No description provided for @adminEditarClassificacoesSportsDeleteText.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir esse esporte?'**
  String get adminEditarClassificacoesSportsDeleteText;

  /// No description provided for @adminEditarClassificacoesSportsEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Esporte'**
  String get adminEditarClassificacoesSportsEditTitle;

  /// No description provided for @adminEditarClassificacoesSportsInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome do esporte'**
  String get adminEditarClassificacoesSportsInputNome;

  /// No description provided for @adminEditarClassificacoesClassesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Classes'**
  String get adminEditarClassificacoesClassesTitle;

  /// No description provided for @adminEditarClassificacoesClassesUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Classe atualizada com sucesso!'**
  String get adminEditarClassificacoesClassesUpdateSuccess;

  /// No description provided for @adminEditarClassificacoesClassesDeleteSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Classe excluída com sucesso!'**
  String get adminEditarClassificacoesClassesDeleteSuccess;

  /// No description provided for @adminEditarClassificacoesClassesDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir classe'**
  String get adminEditarClassificacoesClassesDeleteTitle;

  /// No description provided for @adminEditarClassificacoesClassesDeleteText.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir essa classe?'**
  String get adminEditarClassificacoesClassesDeleteText;

  /// No description provided for @adminEditarClassificacoesClassesEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Classe'**
  String get adminEditarClassificacoesClassesEditTitle;

  /// No description provided for @adminEditarClassificacoesClassesInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome da classe'**
  String get adminEditarClassificacoesClassesInputNome;

  /// No description provided for @adminEditarClassificacoesClassesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma classe cadastrada para este esporte'**
  String get adminEditarClassificacoesClassesEmpty;

  /// No description provided for @adminEditarClassificacoesPlayersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Jogadores'**
  String get adminEditarClassificacoesPlayersTitle;

  /// No description provided for @adminEditarClassificacoesPlayersUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Jogador atualizado com sucesso!'**
  String get adminEditarClassificacoesPlayersUpdateSuccess;

  /// No description provided for @adminEditarClassificacoesPlayersDeleteSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Jogador excluído com sucesso!'**
  String get adminEditarClassificacoesPlayersDeleteSuccess;

  /// No description provided for @adminEditarClassificacoesPlayersDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir jogador'**
  String get adminEditarClassificacoesPlayersDeleteTitle;

  /// No description provided for @adminEditarClassificacoesPlayersDeleteText.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir esse jogador?'**
  String get adminEditarClassificacoesPlayersDeleteText;

  /// No description provided for @adminEditarClassificacoesPlayersEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Jogador'**
  String get adminEditarClassificacoesPlayersEditTitle;

  /// No description provided for @adminEditarClassificacoesPlayersInputNome.
  ///
  /// In pt, this message translates to:
  /// **'Nome do jogador'**
  String get adminEditarClassificacoesPlayersInputNome;

  /// No description provided for @adminEditarClassificacoesPlayersInputPontos.
  ///
  /// In pt, this message translates to:
  /// **'Pontos'**
  String get adminEditarClassificacoesPlayersInputPontos;

  /// No description provided for @adminEditarClassificacoesPlayersInputRank.
  ///
  /// In pt, this message translates to:
  /// **'Rank'**
  String get adminEditarClassificacoesPlayersInputRank;

  /// No description provided for @adminEditarClassificacoesPlayersEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogador nesta classe'**
  String get adminEditarClassificacoesPlayersEmpty;

  /// No description provided for @adminEditarClassificacoesPlayersNenhumaImagemSelecionada.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma imagem selecionada'**
  String get adminEditarClassificacoesPlayersNenhumaImagemSelecionada;

  /// No description provided for @adminEditarClassificacoesButtonCancelar.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get adminEditarClassificacoesButtonCancelar;

  /// No description provided for @adminEditarClassificacoesButtonConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get adminEditarClassificacoesButtonConfirm;

  /// No description provided for @adminEditarClassificacoesButtonSalvar.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get adminEditarClassificacoesButtonSalvar;

  /// No description provided for @adminCadastrarPagamentoAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Pagamento'**
  String get adminCadastrarPagamentoAppBarTitle;

  /// No description provided for @adminCadastrarPagamentoSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento cadastrado com sucesso!'**
  String get adminCadastrarPagamentoSuccess;

  /// No description provided for @adminCadastrarPagamentoSelectUsuario.
  ///
  /// In pt, this message translates to:
  /// **'Selecione o usuário'**
  String get adminCadastrarPagamentoSelectUsuario;

  /// No description provided for @adminCadastrarPagamentoValidatorUsuario.
  ///
  /// In pt, this message translates to:
  /// **'Selecione um usuário'**
  String get adminCadastrarPagamentoValidatorUsuario;

  /// No description provided for @adminCadastrarPagamentoInputValor.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get adminCadastrarPagamentoInputValor;

  /// No description provided for @adminCadastrarPagamentoValidatorValor.
  ///
  /// In pt, this message translates to:
  /// **'Informe o valor'**
  String get adminCadastrarPagamentoValidatorValor;

  /// No description provided for @adminCadastrarPagamentoInputDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get adminCadastrarPagamentoInputDescricao;

  /// No description provided for @adminCadastrarPagamentoValidatorDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Informe a descrição'**
  String get adminCadastrarPagamentoValidatorDescricao;

  /// No description provided for @adminCadastrarPagamentoSelectStatus.
  ///
  /// In pt, this message translates to:
  /// **'Status'**
  String get adminCadastrarPagamentoSelectStatus;

  /// No description provided for @adminCadastrarPagamentoInputDataPagamento.
  ///
  /// In pt, this message translates to:
  /// **'Data do pagamento'**
  String get adminCadastrarPagamentoInputDataPagamento;

  /// No description provided for @adminCadastrarPagamentoButton.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar Pagamento'**
  String get adminCadastrarPagamentoButton;

  /// No description provided for @adminListarPagamentosAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pagamentos'**
  String get adminListarPagamentosAppBarTitle;

  /// No description provided for @adminListarPagamentosSelectUsuario.
  ///
  /// In pt, this message translates to:
  /// **'Selecione o usuário'**
  String get adminListarPagamentosSelectUsuario;

  /// No description provided for @adminListarPagamentosSelectUsuarioHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um usuário para ver os pagamentos.'**
  String get adminListarPagamentosSelectUsuarioHint;

  /// No description provided for @adminListarPagamentosError.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar pagamentos'**
  String get adminListarPagamentosError;

  /// No description provided for @adminListarPagamentosEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pagamento encontrado'**
  String get adminListarPagamentosEmpty;

  /// No description provided for @adminEditarPagamentoAppBarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar Pagamento'**
  String get adminEditarPagamentoAppBarTitle;

  /// No description provided for @adminEditarPagamentoInputValor.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get adminEditarPagamentoInputValor;

  /// No description provided for @adminEditarPagamentoInputValorValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe o valor'**
  String get adminEditarPagamentoInputValorValidator;

  /// No description provided for @adminEditarPagamentoInputDescricao.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get adminEditarPagamentoInputDescricao;

  /// No description provided for @adminEditarPagamentoInputDescricaoValidator.
  ///
  /// In pt, this message translates to:
  /// **'Informe a descrição'**
  String get adminEditarPagamentoInputDescricaoValidator;

  /// No description provided for @adminEditarPagamentoButton.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Alterações'**
  String get adminEditarPagamentoButton;

  /// No description provided for @adminEditarPagamentoDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir Pagamento'**
  String get adminEditarPagamentoDeleteTitle;

  /// No description provided for @adminEditarPagamentoDeleteText.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir este pagamento?'**
  String get adminEditarPagamentoDeleteText;

  /// No description provided for @adminEditarPagamentoDeleteCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get adminEditarPagamentoDeleteCancel;

  /// No description provided for @adminEditarPagamentoDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get adminEditarPagamentoDeleteConfirm;

  /// No description provided for @adminEditarPagamentoUpdateSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento atualizado com sucesso!'**
  String get adminEditarPagamentoUpdateSuccess;

  /// No description provided for @adminEditarPagamentoDeleteSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento excluído com sucesso!'**
  String get adminEditarPagamentoDeleteSuccess;

  /// No description provided for @adminEditarPagamentoSelectStatus.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar status'**
  String get adminEditarPagamentoSelectStatus;

  /// No description provided for @adminEditarPagamentoInputDataPagamento.
  ///
  /// In pt, this message translates to:
  /// **'Data do pagamento'**
  String get adminEditarPagamentoInputDataPagamento;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
