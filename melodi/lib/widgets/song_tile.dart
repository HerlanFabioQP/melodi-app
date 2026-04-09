import 'package:flutter/material.dart';
import '../models/song.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';

class SongTile extends StatelessWidget {
  final Song         song;
  final int          index;
  final VoidCallback onTap;

  const SongTile({
    super.key,
    required this.song,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCurrent = AudioService().currentSong?.id == song.id;

    return ListTile(
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 40,
          height: 40,
          color: isCurrent ? AppTheme.accent : AppTheme.card,
          child: Icon(
            isCurrent ? Icons.equalizer : Icons.music_note,
            size: 20,
            color: isCurrent ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
      title: Text(
        song.displayTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
          color: isCurrent ? AppTheme.accent : AppTheme.textPrimary,
        ),
      ),
      subtitle: Text(
        song.displayArtist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
      trailing: Text(
        song.durationFormatted == '00:00' ? '' : song.durationFormatted,
        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
    );
  }
}
