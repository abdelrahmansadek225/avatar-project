import 'package:culture_egypt/app/app.dart';
import 'package:culture_egypt/core/di/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();

  runApp(const ProviderScope(child: CultureEgyptApp()));
}
