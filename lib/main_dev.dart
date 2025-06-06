import 'package:gestclub_core/gestclub_core.dart';
import 'main.dart' as main_common;

Future<void> main() async {
  AppFlavor.flavorType = FlavorTypes.dev;
  main_common.main();
}
