// ignore_for_file: file_names

import 'package:pediaPOS/features/auth/domain/entities/user_entity.dart';

abstract class LoginRepository {
  Future<User> login(String username, String password);
}