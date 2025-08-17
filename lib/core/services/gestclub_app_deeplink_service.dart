import 'package:gestclub_app/lib.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GestClubAppDeepLinkService {
  void listenAuthChanges() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;

      if (event == AuthChangeEvent.passwordRecovery) {
        AppRouter.routes.go(GestClubConstants.pathResetPassword);
      }
    });
  }
}
