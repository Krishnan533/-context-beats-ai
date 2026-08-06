import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song_model.dart';
import '../models/context_state.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static const Duration requestTimeout = Duration(seconds: 8);

  static Future<Map<String, dynamic>> fetchLiveWeather(double? lat, double? lon) async {
    try {
      final url = lat != null && lon != null 
          ? '$baseUrl/context/weather?lat=$lat&lon=$lon' 
          : '$baseUrl/context/weather';

      final response = await http.get(Uri.parse(url)).timeout(requestTimeout);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['weather_data'] ?? {};
      }
    } catch (e) {
      print("[ApiService] Weather fetch error: $e");
    }
    return {
      'weather': 'clear',
      'temperature': 24.0,
      'humidity': 55,
      'condition': 'clear',
      'mood_tags': ['chill', 'happy']
    };
  }

  static Future<bool> reportActivity({
    required String userId,
    required String activity,
    required double speedKmh,
    required double accelerometerStd,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/context/activity'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'activity': activity,
          'speed_kmh': speedKmh,
          'accelerometer_std': accelerometerStd,
        }),
      ).timeout(requestTimeout);

      return response.statusCode == 200;
    } catch (e) {
      print("[ApiService] Activity report error: $e");
      return false;
    }
  }

  static Future<Map<String, dynamic>> submitMoodText(String userId, String text) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/context/mood'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'text': text,
        }),
      ).timeout(requestTimeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print("[ApiService] Mood submission error: $e");
    }
    return {'classified_mood': 'neutral'};
  }

  static Future<bool> aggregateContextSnapshot(UserContext context) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/context/aggregate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(context.toJson()),
      ).timeout(requestTimeout);

      return response.statusCode == 200;
    } catch (e) {
      print("[ApiService] Context aggregate error: $e");
      return false;
    }
  }

  static Future<Map<String, dynamic>> fetchRecommendations(UserContext context) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/recommend'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(context.toJson()),
      ).timeout(requestTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> songList = data['recommendations'] ?? [];
        final List<Song> songs = songList.map((json) => Song.fromJson(json)).toList();
        
        return {
          'success': true,
          'songs': songs,
          'context_summary': data['context_summary'] ?? {},
          'active_mode': data['active_mode'] ?? {},
        };
      }
    } catch (e) {
      print("[ApiService] Recommendation fetch network error: $e");
    }

    return {
      'success': false,
      'songs': _getFallbackSongs(),
      'context_summary': {
        'weather': context.weather,
        'time_of_day': context.timeOfDay,
        'activity': context.activity,
        'mood': context.mood,
      },
      'active_mode': null,
    };
  }

  static Future<bool> sendFeedback(String userId, String songId, String action) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/feedback'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'song_id': songId,
          'action': action,
        }),
      ).timeout(requestTimeout);

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static List<Song> _getFallbackSongs() {
    return [
      Song(
        id: 'song_001',
        title: 'Midnight City Rain',
        artist: 'Lofi Chillers',
        album: 'Rainy Nights Vol. 1',
        genre: 'Lofi Hip-Hop',
        tempoBpm: 75,
        energy: 0.35,
        valence: 0.45,
        coverArt: 'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=300&q=80',
        previewUrl: 'https://cdn.pixabay.com/download/audio/2022/05/27/audio_1808fbf07a.mp3?filename=lofi-study-112191.mp3',
        matchScore: 96,
        contextReasons: ['Fits Rainy Weather', 'Ideal for Evening', 'Matches Calm Mood'],
        feedbackMultiplier: 1.0,
      ),
    ];
  }
}
