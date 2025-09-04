import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';

class ClubLogoCubit extends Cubit<String?> {
  ClubLogoCubit() : super(null);

  void setLogoUrl(String? url) => emit(url);

  void clearLogo() => emit(null);

  /// Abre a galeria e permite escolher uma nova logo
  Future<void> pickLogo() async {
    if (kIsWeb) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      emit(picked.path); // emite o path temporário do arquivo
    }
  }

  /// Faz upload da logo selecionada para o storage e atualiza o estado com a URL final
  Future<String?> uploadLogo({
    required BuildContext context,
    String? clubId,
  }) async {
    final current = state;
    if (current == null || current.trim().isEmpty) return null;

    final isUrl =
        current.startsWith('http://') || current.startsWith('https://');
    if (isUrl) {
      return current;
    }

    if (kIsWeb) {
      // No web não temos File path; se chegar aqui é um caso inesperado.
      showGestClubSnackBar(
        context: context,
        message: AppLocalizations.of(
          context,
        )!.adminEditarEventoTextWebNaoSuportado,
        backgroundColor: GestClubColors.red,
      );
      return null;
    }

    final storageService = context.getIt.get<StorageServices>();

    // ignore: prefer_typing_uninitialized_variables
    final uploadedUrl;

    if ((clubId != null)) {
      uploadedUrl = await storageService.updateFile(
        id: clubId,
        newFile: File(current),
        bucket: 'club-logos',
        folder: 'clubs',
        table: 'clubs',
        column: 'logo_url',
        failureBuilder: (error) => ClubsFailure(message: error),
      );
    } else {
      uploadedUrl = await storageService.uploadFile(
        file: File(current),
        bucket: 'club-logos',
        folder: 'clubs',
        failureBuilder: (error) => ClubsFailure(message: error),
      );
    }

    return uploadedUrl.fold(
      (error) {
        showGestClubSnackBar(
          context: context,
          message: error.toString(),
          backgroundColor: GestClubColors.red,
        );
        return null;
      },
      (url) {
        setLogoUrl(url);
        return url;
      },
    );
  }
}
