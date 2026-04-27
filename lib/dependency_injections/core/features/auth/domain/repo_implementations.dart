
import 'package:flutter_auth/dependency_injections/core/features/auth/data/entity.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/data_layer/auth_remote_data_source.dart';
import 'package:flutter_auth/dependency_injections/core/features/auth/reposotory/reposotory.dart';

class AuthRepositoryImpl implements AuthRepository {
  
  final AuthRemoteDataSource remote;
  AuthRepositoryImpl({ required this.remote });
 
  @override
  Future<Appuser> register(String email, String password) async {
    final user = await remote.register(email, password);
    return Appuser(id: user!.uid, email: email);
  }

  @override
  Future<Appuser> login(String email, String password) async {
    final user = await remote.login(email, password);
    return Appuser(id: user!.uid, email: email);
  }

  @override
  Future<void> logout() async {
    await remote.logout();
  }

  @override
  Stream<Appuser?> authState() {
    return remote.authState().map(
      (user) => user != null ? Appuser(id: user.uid, email: user.email!) : null,
    );
  }
}
