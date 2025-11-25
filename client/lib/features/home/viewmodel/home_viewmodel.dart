import 'dart:io';

import 'package:client/core/providers/current_user_notifier.dart';
import 'package:client/core/utils.dart';
import 'package:client/features/home/models/favourite_song_model.dart';
import 'package:client/features/home/models/song_model.dart';
import 'package:client/features/home/repositories/home_local_repository.dart';
import 'package:client/features/home/repositories/home_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_viewmodel.g.dart';

@riverpod
Future<List<SongModel>> getAllSongs(GetAllSongsRef ref) async {
  final token = ref.watch(
    currentUserNotifierProvider.select((user) => user!.token),
  );

  final response = await ref
      .watch(homeRepositoryProvider)
      .getAllSongs(token: token);

  return switch (response) {
    Left(value: final left) => throw left.message,
    Right(value: final right) => right,
  };
}

@riverpod
Future<List<SongModel>> getFavouriteSongs(GetFavouriteSongsRef ref) async {
  final token = ref.watch(
    currentUserNotifierProvider.select((user) => user!.token),
  );

  final response = await ref
      .watch(homeRepositoryProvider)
      .getFavouriteSongs(token: token);

  return switch (response) {
    Left(value: final left) => throw left.message,
    Right(value: final right) => right,
  };
}

@riverpod
class HomeViewModel extends _$HomeViewModel {
  late HomeRepository _homeRepository;
  late HomeLocalRepository _homeLocalRepository;

  @override
  AsyncValue? build() {
    _homeRepository = ref.watch(homeRepositoryProvider);
    _homeLocalRepository = ref.watch(homeLocalRepositoryProvider);
    return null;
  }

  Future<void> uploadSong({
    required File selectedThumbnail,
    required File selectedAudio,
    required String artist,
    required String songName,
    required Color selectedColor,
  }) async {
    state = const AsyncValue.loading();

    final response = await _homeRepository.uploadSong(
      selectedThumbnail: selectedThumbnail,
      selectedAudio: selectedAudio,
      artist: artist,
      songName: songName,
      hexCode: rgbToHex(selectedColor),
      token: ref.read(currentUserNotifierProvider)!.token,
    );

    final value = switch (response) {
      Left(value: final left) => state = AsyncValue.error(
        left.message,
        StackTrace.current,
      ),
      Right(value: final right) => state = AsyncValue.data(right),
    };

    print(value);
  }

  List<SongModel> getRecentlyPlayedSongs() {
    return _homeLocalRepository.loadSongs();
  }

  Future<void> favouriteSong({required String songID}) async {
    state = const AsyncValue.loading();

    final response = await _homeRepository.favouriteSong(
      songID: songID,
      token: ref.read(currentUserNotifierProvider)!.token,
    );

    final value = switch (response) {
      Left(value: final left) => state = AsyncValue.error(
        left.message,
        StackTrace.current,
      ),
      Right(value: final right) => _favouriteSongSuccess(right, songID),
    };

    print(value);
  }

  AsyncValue _favouriteSongSuccess(bool right, String songID) {
    final userNotifier = ref.read(currentUserNotifierProvider.notifier);
    if (right) {
      userNotifier.addUser(
        ref
            .read(currentUserNotifierProvider)!
            .copyWith(
              favourites: [
                ...ref.read(currentUserNotifierProvider)!.favourites,
                FavouriteSongModel(id: '', songID: songID, userID: ''),
              ],
            ),
      );
    } else {
      userNotifier.addUser(
        ref
            .read(currentUserNotifierProvider)!
            .copyWith(
              favourites: ref
                  .read(currentUserNotifierProvider)!
                  .favourites
                  .where((favourite) => favourite.songID != songID)
                  .toList(),
            ),
      );
    }
    ref.invalidate(getFavouriteSongsProvider);
    return state = AsyncValue.data(right);
  }
}
