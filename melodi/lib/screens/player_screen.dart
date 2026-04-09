import 'dart:async';
import 'package:flutter/material.dart';
import '../models/song.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/album_art.dart';
import '../widgets/progress_bar.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final AudioService _audio = AudioService();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_audio.isPlaying) iniciarCronometro();
  }

  void iniciarCronometro() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void pausarCronometro() {
    _timer?.cancel();
    _timer = null;
  }

  void reiniciarCronometro() {
    pausarCronometro();
    iniciarCronometro();
  }

  @override
  void dispose() {
    pausarCronometro();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final Song? song = _audio.currentSong;
    if (song == null) return const Scaffold();

    final bool     playing = _audio.isPlaying;
    final Duration pos     = _audio.position;
    final Duration dur     = _audio.duration;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Reproduciendo'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Portada
              Expanded(
                flex: 5,
                child: Center(
                  child: AlbumArt(song: song, isPlaying: playing),
                ),
              ),

              const SizedBox(height: 32),

              // Título y artista
              _buildTitleSection(song),

              const SizedBox(height: 24),

              // Barra de progreso
              ProgressBar(
                position: pos,
                duration: dur,
                onSeek: (v) {
                  _audio.seek(v);
                  setState(() {});
                },
              ),

              // Tiempos
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_fmt(pos),
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textSecondary)),
                    Text(_fmt(dur),
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textSecondary)),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Controles
              _buildControls(playing),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleSection(Song song) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          song.displayTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          song.displayArtist,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              fontSize: 14, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildControls(bool playing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Anterior
        IconButton(
          iconSize: 40,
          icon: const Icon(Icons.skip_previous),
          onPressed: () async {
            await _audio.previous();
            reiniciarCronometro();
          },
        ),

        // Play / Pausa
        Container(
          width: 64,
          height: 64,
          color: AppTheme.accent,
          child: IconButton(
            iconSize: 36,
            icon: Icon(
              playing ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
            ),
            onPressed: () async {
              await _audio.togglePlay();
              if (_audio.isPlaying) {
                iniciarCronometro();
              } else {
                pausarCronometro();
              }
              setState(() {});
            },
          ),
        ),

        // Siguiente
        IconButton(
          iconSize: 40,
          icon: const Icon(Icons.skip_next),
          onPressed: () async {
            await _audio.next();
            reiniciarCronometro();
          },
        ),
      ],
    );
  }
}
