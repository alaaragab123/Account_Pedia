// ignore_for_file: file_names

import 'package:pediaPOS/features/auth/domain/Repositories/LoginRepository.dart';
import 'package:pediaPOS/features/auth/domain/entities/user_entity.dart';

class LoginUseCase {
  final LoginRepository repository;

  LoginUseCase(this.repository);

  Future<User> execute(String username, String password) {
    return repository.login(username, password);
  }
}