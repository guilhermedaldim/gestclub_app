import 'package:uniclub_app/main.dart' as prod;
import 'package:uniclub_app/main.dart' as dev;

void main() {
  const String flavor = String.fromEnvironment('FLAVOR');

  if (flavor == 'prod') {
    prod.main();
  } else {
    dev.main();
  }
}
