import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'application.dart';
import 'donnees/donnees.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(Application(donnees: Donnees.charger(rootBundle)));
}
