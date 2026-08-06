import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';

class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecommendationProvider>(context);
    final currentSong = provider.currentSong;

    if (currentSong == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1735),
        border: Border(top: BorderSide(color: Colors.purpleAccent.withOpacity(0.3), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Audio preview progress line
          LinearProgressIndicator(
            value: provider.playbackProgress,
            backgroundColor: Colors.white10,
            color: Colors.purpleAccent,
            minHeight: 3,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: Row(
              children: [
                // Cover Art (Album thumbnail)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    currentSong.effectiveCoverArt,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                      width: 44,
                      height: 44,
                      color: Colors.purple.shade800,
                      child: const Icon(Icons.music_note, color: Colors.white, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Song Info & Match tag
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentSong.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        children: [
                          Text(
                            currentSong.artist,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: currentSong.hasPreview ? Colors.green.withOpacity(0.2) : Colors.amber.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: currentSong.hasPreview ? Colors.greenAccent : Colors.amberAccent,
                                width: 0.6,
                              ),
                            ),
                            child: Text(
                              currentSong.hasPreview ? 'Spotify 30s Clip' : 'No Preview',
                              style: TextStyle(
                                color: currentSong.hasPreview ? Colors.greenAccent : Colors.amberAccent,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Spotify Open Link if preview not available
                if (!currentSong.hasPreview)
                  IconButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      provider.openExternalSpotify(currentSong.effectiveSpotifyUrl);
                    },
                    icon: const Icon(Icons.open_in_new, color: Colors.greenAccent, size: 20),
                    tooltip: 'Open full track on Spotify',
                  ),

                // Feedback Controls: Like ❤️, Play/Pause ⏯️, Skip ⏭️
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    provider.feedbackAction('like');
                  },
                  icon: const Icon(Icons.favorite_border, color: Colors.pinkAccent, size: 22),
                  tooltip: 'Like song (Boost recommendation weight)',
                ),
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    provider.togglePlayPause();
                  },
                  icon: provider.isBuffering
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.purpleAccent),
                        )
                      : Icon(
                          provider.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                          color: Colors.purpleAccent,
                          size: 36,
                        ),
                ),
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    provider.feedbackAction('skip');
                  },
                  icon: const Icon(Icons.skip_next, color: Colors.white70, size: 26),
                  tooltip: 'Skip (Demote in context matrix)',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
