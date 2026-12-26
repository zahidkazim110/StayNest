import 'package:flutter/material.dart';
import 'app.dart';
import 'models/session_storage.dart';
import 'models/user_role.dart';

export 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  UserRole? signedInRole;
  try {
    signedInRole = await SessionStorage.signedInRole();
  } catch (_) {
    signedInRole = null;
  }

  runApp(StayNestApp(signedInRole: signedInRole));
}
