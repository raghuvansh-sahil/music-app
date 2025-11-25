import 'dart:convert';

class FavouriteSongModel {
  final String id;
  final String songID;
  final String userID;

  FavouriteSongModel({
    required this.id,
    required this.songID,
    required this.userID,
  });

  FavouriteSongModel copyWith({String? id, String? songID, String? userID}) {
    return FavouriteSongModel(
      id: id ?? this.id,
      songID: songID ?? this.songID,
      userID: userID ?? this.userID,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, 'song_id': songID, 'user_id': userID};
  }

  factory FavouriteSongModel.fromMap(Map<String, dynamic> map) {
    return FavouriteSongModel(
      id: map['id'] as String,
      songID: map['song_id'] as String,
      userID: map['user_id'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory FavouriteSongModel.fromJson(String source) =>
      FavouriteSongModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'FavouriteSongModel(id: $id, songID: $songID, userID: $userID)';

  @override
  bool operator ==(covariant FavouriteSongModel other) {
    if (identical(this, other)) return true;

    return other.id == id && other.songID == songID && other.userID == userID;
  }

  @override
  int get hashCode => id.hashCode ^ songID.hashCode ^ userID.hashCode;
}
