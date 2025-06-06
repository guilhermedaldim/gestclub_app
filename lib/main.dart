import 'package:flutter/material.dart';
import 'package:gestclub_core/gestclub_core.dart';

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
