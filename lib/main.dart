import 'package:flutter/material.dart';
import 'package:uniclub_core/uniclub_core.dart';

void main() {
  const String flavor = String.fromEnvironment('FLAVOR');
  FeatureFlags featureFlags = FeatureFlags.fromFlavor(AppFlavor.flavorType);

  runApp(
    AppRoot(
      clientId: 'uniclub_app',
      clientName: 'Uniclub App $flavor',
      featureFlags: featureFlags,
    ),
  );
}
