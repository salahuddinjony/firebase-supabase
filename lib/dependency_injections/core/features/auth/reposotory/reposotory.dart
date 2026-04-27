import 'package:flutter_auth/dependency_injections/core/features/auth/data/entity.dart';

abstract class AuthRepository{
  Future<Appuser> register(String email, String password);
  Future<Appuser> login(String email, String password);
  Future<void> logout();
  Stream<Appuser?> authState();
}