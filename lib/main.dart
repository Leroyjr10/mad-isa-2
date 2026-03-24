import 'package:flutter/material.dart';

import 'src/app/firebase_bootstrap.dart';
import 'src/presentation/app_shell.dart';

export 'src/presentation/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final FirebaseBootstrapState firebaseState =
      await FirebaseBootstrap.initialize();
  runApp(CampusEventsApp(firebaseState: firebaseState));
}
