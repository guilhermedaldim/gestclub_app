import 'package:flutter/material.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:url_launcher/url_launcher.dart';

class GestClubAppOpenlinkService {
  static Future<void> openLink(BuildContext context, String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.parse(url);

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: AppLocalizations.of(context)!.homeOpenLinkEventError,
          backgroundColor: GestClubColors.red,
        );
      });
    }
  }
}
