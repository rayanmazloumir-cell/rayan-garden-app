import 'package:flutter/material.dart';
import 'app.dart';
import 'core/app_controller.dart';
import 'data/api.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(RayanApp(api: HttpApi(), store: SharedPrefsStore()));
}
