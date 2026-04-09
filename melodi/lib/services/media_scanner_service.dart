import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import '../models/song.dart';

class MediaScannerService {
  static final MediaScannerService _instance = MediaScannerService._internal();
  factory MediaScannerService() => _instance;
  MediaScannerService._internal();

  static const List<String> _searchRoots = [
    '/storage/emulated/0/Music',
    '/storage/emulated/0/Download',
    '/storage/emulated/0/Downloads',
    '/storage/emulated/0/DCIM',
    '/storage/emulated/0',
  ];

  Future<bool> requestPermission() async {
    PermissionStatus status = await Permission.audio.request();
    if (status.isGranted) return true;

    status = await Permission.storage.request();
    return status.isGranted;
  }

  Future<List<Song>> scanDevice() async {
    final bool allowed = await requestPermission();
    if (!allowed) return [];

    final List<Song> songs = [];
    final Set<String> visited = {};

    for (final root in _searchRoots) {
      final dir = Directory(root);
      if (!await dir.exists()) continue;

      await _scanDir(dir, songs, visited);
    }

    songs.sort((a, b) =>
        a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase()));

    return songs;
  }

  Future<void> _scanDir(
    Directory dir,
    List<Song> songs,
    Set<String> visited,
  ) async {
    if (visited.contains(dir.path)) return;
    visited.add(dir.path);

    try {
      await for (final entity in dir.list(recursive: false)) {
        if (entity is File && entity.path.toLowerCase().endsWith('.mp3')) {
          final song = await _buildSong(entity);
          if (song != null) songs.add(song);
        } else if (entity is Directory) {
          await _scanDir(entity, songs, visited);
        }
      }
    } catch (_) {}
  }

  Future<Song?> _buildSong(File file) async {
    try {
      final path = file.path;
      final name = path.split('/').last.replaceAll('.mp3', '');

      return Song(
        id      : path.hashCode.toString(),
        title   : _cleanName(name),
        artist  : 'Artista desconocido',
        album   : 'Álbum desconocido',
        path    : path,
        duration: Duration.zero,
      );
    } catch (_) {
      return null;
    }
  }

  String _cleanName(String raw) {
    return raw.replaceAll(RegExp(r'^\d+[\s.\-_]+'), '').trim();
  }
}
