import 'package:flutter/material.dart';
import 'package:gestclub_app/lib.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GestClubAppDeepLinkService {
  void listenAuthChanges() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;

      if (event == AuthChangeEvent.passwordRecovery) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AppRouter.routes.go(GestClubConstants.pathResetPassword);
        });
      }
    });
  }
}
