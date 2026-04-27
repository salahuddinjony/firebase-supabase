import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_auth/dependency_injections/binding.dart';
import 'package:flutter_auth/firebase_options.dart';
import 'package:flutter_auth/my_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  DependencyInjectionBinding().dependencies();
  runApp(const MyApp());
}
