import 'dart:convert';
import 'dart:io';

import 'package:client/core/constants/server_constants.dart';
import 'package:client/core/failure/app_failure.dart';
import 'package:client/features/home/models/song_model.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_repository.g.dart';

@riverpod
HomeRepository homeRepository(HomeRepositoryRef ref) {
  return HomeRepository();
}

class HomeRepository {
  Future<Either<AppFailure, String>> uploadSong({
    required File selectedThumbnail,
    required File selectedAudio,
    required String artist,
    required String songName,
    required String hexCode,
    required String token,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ServerConstants.serverURL}/song/upload'),
      );
      request
        ..files.addAll([
          await http.MultipartFile.fromPath(
            'thumbnail',
            selectedThumbnail.path,
          ),
          await http.MultipartFile.fromPath('song', selectedAudio.path),
        ])
        ..fields.addAll({
          'artist': artist,
          'song_name': songName,
          'hex_code': hexCode,
        })
        ..headers.addAll({'x-auth-token': token});

      final response = await request.send();
      if (response.statusCode != 201) {
        return Left(AppFailure(message: await response.stream.bytesToString()));
      }
      return Right(await response.stream.bytesToString());
    } catch (error) {
      return Left(AppFailure(message: error.toString()));
    }
  }

  Future<Either<AppFailure, List<SongModel>>> getAllSongs({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${ServerConstants.serverURL}/song/list'),
        headers: {'Content-Type': 'application/json', 'x-auth-token': token},
      );

      var responseBody = jsonDecode(response.body);
      if (response.statusCode != 200) {
        responseBody = responseBody as Map<String, dynamic>;
        return Left(AppFailure(message: responseBody['detail']));
      }
      responseBody = responseBody as List;
      List<SongModel> songs = [];
      for (final map in responseBody) {
        songs.add(SongModel.fromMap(map));
      }
      return Right(songs);
    } catch (error) {
      return Left(AppFailure(message: error.toString()));
    }
  }

  Future<Either<AppFailure, bool>> favouriteSong({
    required String songID,
    required String token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ServerConstants.serverURL}/song/favourite'),
        headers: {'Content-Type': 'application/json', 'x-auth-token': token},
        body: jsonEncode({'id': songID}),
      );

      var responseBody = jsonDecode(response.body);
      if (response.statusCode != 200) {
        responseBody = responseBody as Map<String, dynamic>;
        return Left(AppFailure(message: responseBody['detail']));
      }
      return Right(responseBody['message']);
    } catch (error) {
      return Left(AppFailure(message: error.toString()));
    }
  }

  Future<Either<AppFailure, List<SongModel>>> getFavouriteSongs({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${ServerConstants.serverURL}/song/list/favourites'),
        headers: {'Content-Type': 'application/json', 'x-auth-token': token},
      );

      var responseBody = jsonDecode(response.body);
      if (response.statusCode != 200) {
        responseBody = responseBody as Map<String, dynamic>;
        return Left(AppFailure(message: responseBody['detail']));
      }
      responseBody = responseBody as List;
      List<SongModel> songs = [];
      for (final map in responseBody) {
        songs.add(SongModel.fromMap(map['song']));
      }
      return Right(songs);
    } catch (error) {
      return Left(AppFailure(message: error.toString()));
    }
  }
}
