import 'package:flutter/material.dart';
import '../models/song.dart';
import '../theme/app_theme.dart';

class AlbumArt extends StatelessWidget {
  final Song song;
  final bool isPlaying;

  const AlbumArt({super.key, required this.song, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Transform.scale(
        scale: isPlaying ? 1.0 : 0.9,
        child: Container(
          color: AppTheme.card,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.music_note,
                size: 96,
                color: isPlaying ? AppTheme.accent : AppTheme.textSecondary,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  song.displayTitle,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
