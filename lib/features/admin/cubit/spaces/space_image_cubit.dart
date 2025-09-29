import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';

class SpaceImageCubit extends Cubit<String?> {
  SpaceImageCubit() : super(null);

  void setImageUrl(String? url) => emit(url);

  /// Limpa imagem selecionada
  void clear() => emit(null);

  /// Abre galeria/câmera para escolher imagem
  Future<void> pickImage({ImageSource source = ImageSource.gallery}) async {
    if (kIsWeb) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      emit(pickedFile.path); // caminho local (Android/iOS)
    }
  }

  /// Upload ou update da imagem no Supabase
  Future<String?> uploadImage({
    required BuildContext context,
    String? spaceId, // <- opcional, usado no update
  }) async {
    final current = state;
    if (current == null || current.trim().isEmpty) return null;

    final isUrl =
        current.startsWith('http://') || current.startsWith('https://');
    if (isUrl) return current;

    if (kIsWeb) {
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
    final storageResponse;

    if ((spaceId != null)) {
      storageResponse = await storageService.updateFile(
        id: spaceId,
        newFile: File(current),
        bucket: 'spaces-image',
        folder: 'spaces',
        table: 'spaces',
        column: 'image',
        failureBuilder: (error) => SpacesFailure(message: error),
      );
    } else {
      storageResponse = await storageService.uploadFile(
        file: File(current),
        bucket: 'spaces-image',
        folder: 'spaces',
        failureBuilder: (error) => SpacesFailure(message: error),
      );
    }

    return storageResponse.fold(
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
