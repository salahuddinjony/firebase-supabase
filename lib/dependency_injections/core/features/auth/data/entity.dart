import 'dart:developer';

class Appuser{
  final String id;
  final String email;

  Appuser({required this.id, required this.email})
  {
    log('Appuser initialized with id: $id and email: $email');
  }
}