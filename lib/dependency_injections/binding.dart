import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/data_layer/auth_remote_data_source.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/domain/repo_implementations.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/auth_controller/auth_controller.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/presentation/note_app/notes_controller.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/reposotory/reposotory.dart';
import 'package:get/get.dart';

class DependencyInjectionBinding extends Bindings {
  @override
  void dependencies() {
    //first layer for firebase auth
    Get.lazyPut(() => FirebaseAuth.instance);
    // second layer for remote data source
    Get.lazyPut(() => AuthRemoteDataSource(firebaseAuth: Get.find()));

    // third layer for repository
    Get.lazyPut<AuthRepository>(() => AuthRepositoryImpl(remote: Get.find()));

    // fourth layer for controller
    Get.lazyPut(() => AuthController(repository: Get.find()));

    // fifth layer for notes controller
    Get.lazyPut(() => NotesController());
  }
}
