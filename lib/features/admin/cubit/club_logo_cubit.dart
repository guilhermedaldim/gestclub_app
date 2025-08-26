import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart'; // para showGestClubSnackBar
import 'package:gestclub_app/lib.dart'; // para context.getIt e StorageServices

class ClubLogoCubit extends Cubit<String?> {
  ClubLogoCubit() : super(null);

  void setLogoUrl(String? url) => emit(url);

  void clearLogo() => emit(null);

  /// Abre a galeria e permite escolher uma nova logo
  Future<void> pickLogo() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      emit(picked.path); // emite o path temporário do arquivo
    }
  }

  /// Faz upload da logo selecionada para o storage e atualiza o estado com a URL final
  Future<String?> uploadLogo({
    required BuildContext context,
    required String clubName,
  }) async {
    if (state == null) return null;

    final file = File(state!);
    final storageService = context.getIt.get<StorageServices>();

    final uploadedUrl = await storageService.uploadClubLogo(
      file: file,
      clubName: clubName,
    );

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
