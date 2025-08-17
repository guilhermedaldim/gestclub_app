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

  /// No description provided for @homeDrawerClassificacoes.
  ///
  /// In pt, this message translates to:
  /// **'Classificações'**
  String get homeDrawerClassificacoes;

  /// No description provided for @homeDrawerAgendamentos.
  ///
  /// In pt, this message translates to:
  /// **'Agendamentos'**
  String get homeDrawerAgendamentos;

  /// No description provided for @homeDrawerEventos.
  ///
  /// In pt, this message translates to:
  /// **'Eventos'**
  String get homeDrawerEventos;

  /// No description provided for @homeDrawerPagamentos.
  ///
  /// In pt, this message translates to:
  /// **'Pagamentos'**
  String get homeDrawerPagamentos;

  /// No description provided for @homeDrawerSair.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get homeDrawerSair;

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
