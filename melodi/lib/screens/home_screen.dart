import 'package:flutter/material.dart';
import '../models/song.dart';
import '../services/audio_service.dart';
import '../services/media_scanner_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioService        _audio   = AudioService();
  final MediaScannerService _scanner = MediaScannerService();

  List<Song> _songs   = [];
  bool       _loading = true;
  String?    _error;

  @override
  void initState() {
    super.initState();
    _audio.listenForCompletion();
    _scanMusic();
  }

  Future<void> _scanMusic() async {
    setState(() {
      _loading = true;
      _error   = null;
    });

    final songs = await _scanner.scanDevice();

    if (!mounted) return;

    if (songs.isEmpty) {
      setState(() {
        _loading = false;
        _error   = 'No se encontraron archivos MP3 en el dispositivo.';
      });
    } else {
      setState(() {
        _songs   = songs;
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${songs.length} canciones encontradas'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _playSong(int index) async {
    await _audio.setQueue(_songs, startIndex: index);
    await _audio.play();
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlayerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Melodi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reescanear',
            onPressed: _scanMusic,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildBody()),
          const Divider(),
          const MiniPlayer(),
        ],
      ),
      floatingActionButton: _songs.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: () => _playSong(0),
              tooltip: 'Reproducir todo',
              child: const Icon(Icons.play_arrow),
            ),
    );
  }

  Widget _buildBody() {
    if (_loading) return _buildLoading();
    if (_error != null) return _buildError();
    return _buildList();
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Buscando música…',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.music_off, size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _scanMusic,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            '${_songs.length} canciones',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: _songs.length,
            separatorBuilder: (_, __) => const Divider(indent: 56),
            itemBuilder: (ctx, i) => SongTile(
              song: _songs[i],
              index: i,
              onTap: () => _playSong(i),
            ),
          ),
        ),
      ],
    );
  }
}
