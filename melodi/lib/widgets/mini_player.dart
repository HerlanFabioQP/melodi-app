import 'dart:async';
import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../screens/player_screen.dart';

class MiniPlayer extends StatefulWidget {
  const MiniPlayer({super.key});

  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  final AudioService _audio = AudioService();
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _sub = _audio.playerStateStream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final song = _audio.currentSong;
    if (song == null) return const SizedBox.shrink();

    final bool playing = _audio.isPlaying;

    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PlayerScreen()),
      ),
      leading: Container(
        width: 40,
        height: 40,
        color: AppTheme.accent,
        child: const Icon(Icons.music_note, color: Colors.white, size: 22),
      ),
      title: Text(
        song.displayTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        song.displayArtist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.skip_previous),
            onPressed: () async {
              await _audio.previous();
              setState(() {});
            },
          ),
          IconButton(
            icon: Icon(
              playing ? Icons.pause : Icons.play_arrow,
              color: AppTheme.accent,
            ),
            onPressed: () async {
              await _audio.togglePlay();
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.skip_next),
            onPressed: () async {
              await _audio.next();
              setState(() {});
            },
          ),
        ],
      ),
      isThreeLine: false,
    );
  }
}
