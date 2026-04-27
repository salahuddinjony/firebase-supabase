import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/data/entity.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/reposotory/reposotory.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class AuthController extends GetxController {
  final AuthRepository repository;
  AuthController({required this.repository});

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isLoading = false.obs;
  final authInitialized = false.obs;
  final errorMessage = RxnString();

  final user = Rxn<Appuser>();

  @override
  void onInit() {
    super.onInit();
    _listenToAuthState();
  }

  void _listenToAuthState() {
    repository.authState().listen((authUser) {
      user.value = authUser;
      authInitialized.value = true;
    });
  }

  //login
  Future<void> login() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final loggedInUser = await repository.login(
        emailController.text,
        passwordController.text,
      );
      user.value = loggedInUser;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.code;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  //register
  Future<void> register() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final registeredUser = await repository.register(
        emailController.text,
        passwordController.text,
      );
      user.value = registeredUser;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.code;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  //logout
  Future<void> logout() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      await repository.logout();
      user.value = null;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onReady() {
    super.onReady();
    _listenToAuthState();   
  }
}
