import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/auth_controller/auth_controller.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_screen.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  final AuthController authController = Get.find<AuthController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: Text(
              'Welcome, Your Email is ${authController.user.value?.email ?? ''}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Your ID is ${authController.user.value?.id ?? ''}"),
              IconButton(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: authController.user.value?.id ?? ''),
                  );
                },
                icon: const Icon(Icons.copy),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () => Get.to(() => NotesScreen()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child:  Text('Go to Notes app'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => authController.logout(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Logout',style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
