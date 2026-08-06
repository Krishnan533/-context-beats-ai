import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:just_audio/just_audio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/song_model.dart';
import '../models/context_state.dart';
import '../services/api_service.dart';
import '../services/sensor_service.dart';
import '../services/geofence_service.dart';
import '../services/location_service.dart';
import '../services/activity_service.dart';

class RecommendationProvider extends ChangeNotifier with WidgetsBindingObserver {
  final UserContext context = UserContext();
  final AudioPlayer _audioPlayer = AudioPlayer();
  late ActivityService _activityService;

  List<Song> _recommendations = [];
  Map<String, dynamic> _contextSummary = {};
  Map<String, dynamic>? _activeMode;
  bool _isLoading = false;
  bool _isBuffering = false;
  bool _hasError = false;
  String? _errorMessage;
  bool _isDebugMode = false;

  Song? _currentSong;
  bool _isPlaying = false;
  double _playbackProgress = 0.0;

  Timer? _fallbackTimer;
  Timer? _weatherAutoTimer;
  StreamSubscription<Position>? _positionSub;
  StreamSubscription? _playerStateSub;
  StreamSubscription? _positionAudioSub;

  // Getters
  List<Song> get recommendations => _recommendations;
  Map<String, dynamic> get contextSummary => _contextSummary;
  Map<String, dynamic>? get activeMode => _activeMode;
  bool get isLoading => _isLoading;
  bool get isBuffering => _isBuffering;
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;
  bool get isDebugMode => _isDebugMode;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  double get playbackProgress => _playbackProgress;

  RecommendationProvider() {
    WidgetsBinding.instance.addObserver(this);
    _initActivityService();
    _initAudioStreams();
    initContextIntelligence();
    _startWeatherTimer();
  }

  void _initActivityService() {
    _activityService = ActivityService(
      onActivityChanged: (newActivity, std) {
        if (!_isDebugMode && context.activity != newActivity) {
          context.activity = newActivity;
          context.accelerometerStd = std;
          refreshRecommendations();
        }
      },
    );
  }

  void toggleDebugMode(bool enabled) {
    _isDebugMode = enabled;
    if (!_isDebugMode) {
      _startLiveSensors();
    } else {
      _stopLiveSensors();
    }
    notifyListeners();
  }

  void _initAudioStreams() {
    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isBuffering = state.processingState == ProcessingState.buffering || state.processingState == ProcessingState.loading;

      if (state.processingState == ProcessingState.completed) {
        _isPlaying = false;
        _playbackProgress = 1.0;
        playNextSong();
      }
      notifyListeners();
    });

    _positionAudioSub = _audioPlayer.positionStream.listen((position) {
      final duration = _audioPlayer.duration;
      if (duration != null && duration.inMilliseconds > 0) {
        _playbackProgress = position.inMilliseconds / duration.inMilliseconds;
        notifyListeners();
      }
    });
  }

  Future<void> initContextIntelligence() async {
    await updateLiveWeather();
    updateGeofenceLocation();
    await refreshRecommendations();
    if (!_isDebugMode) {
      _startLiveSensors();
    }
  }

  void _startLiveSensors() async {
    _activityService.startListening();

    bool hasPerm = await LocationService.handleLocationPermission(null);
    if (hasPerm) {
      final initialPos = await LocationService.getCurrentPosition();
      if (initialPos != null) {
        _handleNewPosition(initialPos);
      }

      _positionSub?.cancel();
      _positionSub = LocationService.getPositionStream().listen((Position pos) {
        _handleNewPosition(pos);
      });
    }
  }

  void _handleNewPosition(Position pos) {
    if (_isDebugMode) return;

    context.latitude = pos.latitude;
    context.longitude = pos.longitude;
    double speedKmh = LocationService.speedMpsToKmh(pos.speed);
    context.speedKmh = speedKmh;

    _activityService.updateGpsSpeed(speedKmh);
    updateGeofenceLocation();
    updateLiveWeather();
    refreshRecommendations();
  }

  void _stopLiveSensors() {
    _activityService.stopListening();
    _positionSub?.cancel();
    _positionSub = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _stopLiveSensors();
      pauseSong();
    } else if (state == AppLifecycleState.resumed) {
      if (!_isDebugMode) {
        _startLiveSensors();
      }
    }
  }

  Future<void> updateLiveWeather() async {
    final weatherData = await ApiService.fetchLiveWeather(context.latitude, context.longitude);
    if (weatherData.isNotEmpty) {
      context.weather = weatherData['weather'] ?? context.weather;
      context.temperature = (weatherData['temperature'] as num?)?.toDouble() ?? context.temperature;
      context.humidity = (weatherData['humidity'] as num?)?.toInt() ?? context.humidity;
    }
  }

  void updateGeofenceLocation() {
    if (context.latitude != null && context.longitude != null) {
      context.locationType = GeofenceService.determineLocationType(context.latitude!, context.longitude!);
    }
  }

  Future<void> refreshRecommendations() async {
    _isLoading = true;
    _hasError = false;
    _errorMessage = null;
    notifyListeners();

    await ApiService.aggregateContextSnapshot(context);

    final result = await ApiService.fetchRecommendations(context);
    bool isSuccess = result['success'] ?? false;

    if (isSuccess && (result['songs'] as List).isNotEmpty) {
      _recommendations = result['songs'];
      _contextSummary = result['context_summary'] ?? {};
      _activeMode = result['active_mode'] ?? {};
      _hasError = false;

      if (_currentSong == null && _recommendations.isNotEmpty) {
        _currentSong = _recommendations.first;
      }
    } else {
      _hasError = true;
      _errorMessage = "Unable to connect to backend recommendation service.";
      // Retain previous recommendations list locally if available
      if (_recommendations.isEmpty) {
        _recommendations = result['songs'] ?? [];
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  void setWeather(String newWeather) {
    if (context.weather != newWeather) {
      context.weather = newWeather;
      refreshRecommendations();
    }
  }

  void setTimeOfDay(String newTime) {
    if (context.timeOfDay != newTime) {
      context.timeOfDay = newTime;
      refreshRecommendations();
    }
  }

  void setActivity(String newActivity, {double speedKmh = 0.0, double std = 0.5}) {
    if (context.activity != newActivity) {
      context.activity = newActivity;
      context.accelerometerStd = std;

      ApiService.reportActivity(
        userId: context.userId,
        activity: newActivity,
        speedKmh: speedKmh,
        accelerometerStd: std,
      );

      refreshRecommendations();
    }
  }

  void setMood(String newMood) {
    if (context.mood != newMood) {
      context.mood = newMood;
      refreshRecommendations();
    }
  }

  void setVoiceCommand(String? command) {
    context.voiceCommand = command;
    refreshRecommendations();
  }

  Future<void> submitMoodText(String text) async {
    context.moodText = text;
    final res = await ApiService.submitMoodText(context.userId, text);
    if (res.containsKey('classified_mood')) {
      context.mood = res['classified_mood'];
    }
    await refreshRecommendations();
  }

  Future<void> playSong(Song song) async {
    if (_currentSong?.id == song.id && _isPlaying) {
      await pauseSong();
      return;
    }

    _currentSong = song;
    _playbackProgress = 0.0;

    if (song.hasPreview) {
      try {
        await _audioPlayer.setUrl(song.previewUrl!);
        await _audioPlayer.play();
        _isPlaying = true;
      } catch (e) {
        print("[AudioPlayer] Error playing preview URL: $e");
        _startFallbackTimer();
      }
    } else {
      openExternalSpotify(song.effectiveSpotifyUrl);
      _startFallbackTimer();
    }

    notifyListeners();
  }

  Future<void> pauseSong() async {
    _isPlaying = false;
    _fallbackTimer?.cancel();
    try {
      await _audioPlayer.pause();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (_currentSong == null && _recommendations.isNotEmpty) {
      await playSong(_recommendations.first);
      return;
    }
    if (_isPlaying) {
      await pauseSong();
    } else if (_currentSong != null) {
      if (_currentSong!.hasPreview) {
        try {
          await _audioPlayer.play();
          _isPlaying = true;
        } catch (_) {
          _startFallbackTimer();
        }
      } else {
        _startFallbackTimer();
      }
      notifyListeners();
    }
  }

  void playNextSong() {
    if (_recommendations.isEmpty) return;
    int currentIndex = _recommendations.indexWhere((s) => s.id == _currentSong?.id);
    int nextIndex = (currentIndex + 1) % _recommendations.length;
    playSong(_recommendations[nextIndex]);
  }

  Future<void> openExternalSpotify(String url) async {
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      print("[SpotifyLink] Error launching URL: $e");
    }
  }

  Future<void> feedbackAction(String action) async {
    if (_currentSong == null) return;
    
    final targetSongId = _currentSong!.id;
    await ApiService.sendFeedback(context.userId, targetSongId, action);

    if (action == 'skip') {
      playNextSong();
      await refreshRecommendations();
    } else if (action == 'like') {
      await refreshRecommendations();
    }
  }

  void _startWeatherTimer() {
    _weatherAutoTimer?.cancel();
    _weatherAutoTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      updateLiveWeather();
      refreshRecommendations();
    });
  }

  void _startFallbackTimer() {
    _fallbackTimer?.cancel();
    _isPlaying = true;
    _fallbackTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (!_isPlaying) {
        timer.cancel();
        return;
      }
      _playbackProgress += 0.01;
      if (_playbackProgress >= 1.0) {
        _playbackProgress = 0.0;
        playNextSong();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopLiveSensors();
    _playerStateSub?.cancel();
    _positionAudioSub?.cancel();
    _fallbackTimer?.cancel();
    _weatherAutoTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
