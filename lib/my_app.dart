import 'package:flutter/material.dart';
import 'package:flutter_auth/dependency_injections/binding.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/initial_screen.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/login_screen.dart';
import 'package:get/get.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: DependencyInjectionBinding(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.black,
        colorScheme: const ColorScheme.dark(surface: Colors.black),
      ),
      home: InitialScreen(),
    );
  }
}
