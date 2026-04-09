import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();

  List<Song> _queue        = [];
  int        _currentIndex = -1;

  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration?>   get durationStream    => _player.durationStream;
  Stream<Duration>    get positionStream    => _player.positionStream;

  bool      get isPlaying   => _player.playing;
  Duration  get position    => _player.position;
  Duration  get duration    => _player.duration ?? Duration.zero;
  Song?     get currentSong => _currentIndex >= 0 && _currentIndex < _queue.length
                                  ? _queue[_currentIndex]
                                  : null;
  int       get currentIndex => _currentIndex;
  List<Song> get queue       => List.unmodifiable(_queue);

  Future<void> setQueue(List<Song> songs, {int startIndex = 0}) async {
    _queue        = List.from(songs);
    _currentIndex = startIndex.clamp(0, songs.length - 1);
    await _loadCurrent();
  }

  Future<void> _loadCurrent() async {
    if (_currentIndex < 0 || _currentIndex >= _queue.length) return;
    final song = _queue[_currentIndex];
    try {
      await _player.setFilePath(song.path);
    } catch (e) {
      debugPrint('AudioService: error cargando ${song.path} — $e');
    }
  }

  Future<void> play()       async => await _player.play();
  Future<void> pause()      async => await _player.pause();
  Future<void> stop()       async => await _player.stop();
  Future<void> seek(Duration pos) async => await _player.seek(pos);

  Future<void> togglePlay() async =>
      isPlaying ? await pause() : await play();

  Future<void> next() async {
    if (_queue.isEmpty) return;
    final next = _currentIndex + 1;
    if (next >= _queue.length) {
      await stop();
      return;
    }
    _currentIndex = next;
    await _loadCurrent();
    await play();
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    if (position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    final prev = (_currentIndex - 1).clamp(0, _queue.length - 1);
    _currentIndex = prev;
    await _loadCurrent();
    await play();
  }

  void listenForCompletion() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        next();
      }
    });
  }

  void dispose() => _player.dispose();
}
