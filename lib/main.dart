import 'package:flutter/material.dart';
import 'package:thehammer_docs/app/app.dart';
import 'package:thehammer_docs/app/initializer/app_initializer.dart';

Future<void> main() async {
  await AppInitializer.initialize();
  runApp(const App());
}
