class GestClubAppValidators {
  static String? nameValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Informe o nome do usuário';
    }

    return null;
  }

  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Informe o e-mail';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'E-mail inválido';
    }

    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Informe a senha';
    }

    return null;
  }

  static String? genericValidator(String? value, String message) {
    if (value == null || value.isEmpty) {
      return message;
    }

    return null;
  }
}
