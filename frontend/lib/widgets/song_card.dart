import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/song_model.dart';
import '../providers/recommendation_provider.dart';

class SongCard extends StatelessWidget {
  final Song song;
  final int rank;

  const SongCard({
    super.key,
    required this.song,
    required this.rank,
  });

  Future<void> _openSpotify(BuildContext context, String url) async {
    HapticFeedback.lightImpact();
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open Spotify URL: $url')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error opening Spotify link: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecommendationProvider>(context);
    final isCurrent = provider.currentSong?.id == song.id;
    final isPlaying = isCurrent && provider.isPlaying;
    final isBuffering = isCurrent && provider.isBuffering;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: isCurrent ? const Color(0xFF2D224C) : const Color(0xFF161226),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCurrent ? Colors.purpleAccent : Colors.white.withOpacity(0.08),
          width: isCurrent ? 1.8 : 1.0,
        ),
        boxShadow: [
          if (isCurrent)
            BoxShadow(
              color: Colors.purpleAccent.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Rank Number
            SizedBox(
              width: 24,
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: isCurrent ? Colors.purpleAccent : Colors.white38,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Album Cover Art (from Spotify or fallback)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                song.effectiveCoverArt,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  width: 60,
                  height: 60,
                  color: Colors.purple.shade900,
                  child: const Icon(Icons.music_note, color: Colors.white, size: 28),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Track info & match breakdown
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          song.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Match score badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: song.matchScore >= 90
                                ? [Colors.greenAccent.shade700, Colors.teal.shade800]
                                : [Colors.indigo.shade600, Colors.purple.shade700],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${song.matchScore}% Match',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${song.artist} • ${song.genre} • ${song.tempoBpm} BPM',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  // Context tags
                  if (song.contextReasons.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: song.contextReasons.take(2).map((reason) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            reason,
                            style: const TextStyle(color: Colors.cyanAccent, fontSize: 10),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Play / Spotify Action Controls
            if (song.hasPreview)
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  provider.playSong(song);
                },
                icon: isBuffering
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.purpleAccent),
                      )
                    : Icon(
                        isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                        color: isCurrent ? Colors.purpleAccent : Colors.greenAccent,
                        size: 42,
                      ),
                tooltip: 'Play 30s Spotify Preview Clip',
              )
            else
              IconButton(
                onPressed: () => _openSpotify(context, song.effectiveSpotifyUrl),
                icon: const Icon(
                  Icons.open_in_new,
                  color: Colors.greenAccent,
                  size: 30,
                ),
                tooltip: 'Preview unavailable — Open in Spotify',
              ),
          ],
        ),
      ),
    );
  }
}
