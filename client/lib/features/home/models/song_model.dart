import 'dart:convert';

class SongModel {
  final String id;
  final String thumbnailUrl;
  final String songUrl;
  final String artist;
  final String songName;
  final String hexCode;

  SongModel({
    required this.id,
    required this.thumbnailUrl,
    required this.songUrl,
    required this.artist,
    required this.songName,
    required this.hexCode,
  });

  SongModel copyWith({
    String? id,
    String? thumbnailUrl,
    String? songUrl,
    String? artist,
    String? songName,
    String? hexCode,
  }) {
    return SongModel(
      id: id ?? this.id,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      songUrl: songUrl ?? this.songUrl,
      artist: artist ?? this.artist,
      songName: songName ?? this.songName,
      hexCode: hexCode ?? this.hexCode,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'thumbnail_url': thumbnailUrl,
      'song_url': songUrl,
      'artist': artist,
      'song_name': songName,
      'hex_code': hexCode,
    };
  }

  factory SongModel.fromMap(Map<String, dynamic> map) {
    return SongModel(
      id: map['id'] ?? '',
      thumbnailUrl: map['thumbnail_url'] ?? '',
      songUrl: map['song_url'] ?? '',
      artist: map['artist'] ?? '',
      songName: map['song_name'] ?? '',
      hexCode: map['hex_code'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory SongModel.fromJson(String source) =>
      SongModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'SongModel(id: $id, thumbnailUrl: $thumbnailUrl, songUrl: $songUrl, artist: $artist, songName: $songName, hexCode: $hexCode)';
  }

  @override
  bool operator ==(covariant SongModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.thumbnailUrl == thumbnailUrl &&
        other.songUrl == songUrl &&
        other.artist == artist &&
        other.songName == songName &&
        other.hexCode == hexCode;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        thumbnailUrl.hashCode ^
        songUrl.hashCode ^
        artist.hashCode ^
        songName.hashCode ^
        hexCode.hashCode;
  }
}
