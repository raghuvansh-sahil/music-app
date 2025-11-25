import 'dart:convert';

import 'package:client/core/constants/server_constants.dart';
import 'package:client/core/failure/app_failure.dart';
import 'package:client/core/model/user_model.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_remote_repository.g.dart';

@riverpod
AuthRemoteRepository authRemoteRepository(AuthRemoteRepositoryRef ref) {
  return AuthRemoteRepository();
}

class AuthRemoteRepository {
  Future<Either<AppFailure, UserModel>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ServerConstants.serverURL}/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 201) {
        return Left(AppFailure(message: responseBody['detail']));
      }
      return Right(UserModel.fromMap(responseBody));
    } catch (error) {
      return Left(AppFailure(message: error.toString()));
    }
  }

  Future<Either<AppFailure, UserModel>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ServerConstants.serverURL}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        return Left(AppFailure(message: responseBody['detail']));
      }
      return Right(
        UserModel.fromMap(
          responseBody['user'],
        ).copyWith(token: responseBody['token']),
      );
    } catch (error) {
      return Left(AppFailure(message: error.toString()));
    }
  }

  Future<Either<AppFailure, UserModel>> getCurrentUserData({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${ServerConstants.serverURL}/auth'),
        headers: {'Content-Type': 'application/json', 'x-auth-token': token},
      );

      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        return Left(AppFailure(message: responseBody['detail']));
      }
      return Right(UserModel.fromMap(responseBody).copyWith(token: token));
    } catch (error) {
      return Left(AppFailure(message: error.toString()));
    }
  }
}
