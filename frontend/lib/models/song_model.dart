class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String genre;
  final int tempoBpm;
  final double energy;
  final double valence;
  final String coverArt;
  final String? albumArtUrl;
  final String? previewUrl;
  final String? spotifyTrackId;
  final String? externalSpotifyUrl;
  final int matchScore;
  final List<String> contextReasons;
  final double feedbackMultiplier;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.genre,
    required this.tempoBpm,
    required this.energy,
    required this.valence,
    required this.coverArt,
    this.albumArtUrl,
    this.previewUrl,
    this.spotifyTrackId,
    this.externalSpotifyUrl,
    required this.matchScore,
    required this.contextReasons,
    required this.feedbackMultiplier,
  });

  bool get hasPreview => previewUrl != null && previewUrl!.trim().isNotEmpty;

  String get effectiveCoverArt {
    if (albumArtUrl != null && albumArtUrl!.trim().isNotEmpty) {
      return albumArtUrl!;
    }
    if (coverArt.trim().isNotEmpty) {
      return coverArt;
    }
    return 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=300&q=80';
  }

  String get effectiveSpotifyUrl {
    if (externalSpotifyUrl != null && externalSpotifyUrl!.trim().isNotEmpty) {
      return externalSpotifyUrl!;
    }
    final query = Uri.encodeComponent('$title $artist');
    return 'https://open.spotify.com/search/$query';
  }

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Unknown Track',
      artist: json['artist'] ?? 'Unknown Artist',
      album: json['album'] ?? '',
      genre: json['genre'] ?? 'Pop',
      tempoBpm: json['tempo_bpm'] ?? 100,
      energy: (json['energy'] as num?)?.toDouble() ?? 0.5,
      valence: (json['valence'] as num?)?.toDouble() ?? 0.5,
      coverArt: json['cover_art'] ?? json['album_art_url'] ?? '',
      albumArtUrl: json['album_art_url'],
      previewUrl: json['preview_url'],
      spotifyTrackId: json['spotify_track_id'],
      externalSpotifyUrl: json['external_spotify_url'],
      matchScore: json['match_score'] ?? 80,
      contextReasons: List<String>.from(json['context_reasons'] ?? []),
      feedbackMultiplier: (json['feedback_multiplier'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
