import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';

class PlayerImageCubit extends Cubit<String?> {
  PlayerImageCubit() : super(null);

  void setImageUrl(String? url) => emit(url);

  void clearImage() => emit(null);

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
  Future<String?> uploadImage({
    required BuildContext context,
    String? playerId,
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

    if ((playerId != null)) {
      uploadedUrl = await storageService.updateFile(
        id: playerId,
        newFile: File(current),
        bucket: 'players-image',
        folder: 'players',
        table: 'players',
        column: 'image',
        failureBuilder: (error) => UserFailure(message: error),
      );
    } else {
      uploadedUrl = await storageService.uploadFile(
        file: File(current),
        bucket: 'players-image',
        folder: 'players',
        failureBuilder: (error) => UserFailure(message: error),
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
        setImageUrl(url);
        return url;
      },
    );
  }
}
