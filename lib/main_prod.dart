import 'package:flutter/material.dart';
import 'package:uniclub_core/uniclub_core.dart';

void main() {
  const flavor = FlavorTypes.prod;
  final featureFlags = FeatureFlags.fromFlavor(flavor);

  runApp(
    AppRoot(
      clientId: 'uniclub_app',
      clientName: 'UniClub - App - ${AppFlavor.flavorMessage}',
      featureFlags: featureFlags,
    ),
  );
}
