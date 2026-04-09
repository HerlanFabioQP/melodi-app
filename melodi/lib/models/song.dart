class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String path;
  final Duration duration;
  final String? artworkPath;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    required this.duration,
    this.artworkPath,
  });

  String get displayTitle =>
      title.isNotEmpty ? title : path.split('/').last.replaceAll('.mp3', '');

  String get displayArtist => artist.isNotEmpty ? artist : 'Artista desconocido';
  String get displayAlbum  => album.isNotEmpty  ? album  : 'Álbum desconocido';

  String get durationFormatted {
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Song copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? path,
    Duration? duration,
    String? artworkPath,
  }) {
    return Song(
      id         : id          ?? this.id,
      title      : title       ?? this.title,
      artist     : artist      ?? this.artist,
      album      : album       ?? this.album,
      path       : path        ?? this.path,
      duration   : duration    ?? this.duration,
      artworkPath: artworkPath ?? this.artworkPath,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Song && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Song(title: $title, artist: $artist)';
}
