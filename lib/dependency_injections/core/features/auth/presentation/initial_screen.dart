import 'package:flutter/material.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/auth_controller/auth_controller.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/home_screen.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/login_screen.dart';
import 'package:get/get.dart';

class InitialScreen extends StatelessWidget {
  InitialScreen({super.key});
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: authController.repository.authState(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasData) {
          return HomeScreen();
        } else if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        } else {
          return LoginScreen();
        }
      },
    );
  }
}
