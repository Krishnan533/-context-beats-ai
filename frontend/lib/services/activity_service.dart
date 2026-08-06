import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class ActivityService {
  StreamSubscription<UserAccelerometerEvent>? _accelSub;
  final List<double> _magnitudeBuffer = [];
  Timer? _debounceTimer;
  Timer? _windowTimer;

  String _currentRawDetected = 'stationary';
  String _debouncedActivity = 'stationary';
  double _lastStd = 0.0;

  final Function(String activity, double std) onActivityChanged;

  ActivityService({required this.onActivityChanged});

  void startListening() {
    stopListening();

    try {
      _accelSub = userAccelerometerEventStream().listen(
        (UserAccelerometerEvent event) {
          double mag = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
          _magnitudeBuffer.add(mag);
          if (_magnitudeBuffer.length > 50) {
            _magnitudeBuffer.removeAt(0);
          }
        },
        onError: (err) {
          print("[ActivityService] Accelerometer stream error: $err. Falling back to stationary.");
          _updateCandidate('stationary');
        },
        cancelOnError: false,
      );
    } catch (e) {
      print("[ActivityService] Accelerometer hardware not available: $e");
      _updateCandidate('stationary');
    }

    // Sample every 1.5 seconds for battery efficiency
    _windowTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      _evaluateBuffer();
    });
  }

  void _evaluateBuffer() {
    if (_magnitudeBuffer.isEmpty) return;

    double mean = _magnitudeBuffer.reduce((a, b) => a + b) / _magnitudeBuffer.length;
    double variance = _magnitudeBuffer.map((x) => pow(x - mean, 2)).reduce((a, b) => a + b) / _magnitudeBuffer.length;
    _lastStd = sqrt(variance);

    String candidate = 'stationary';
    if (_lastStd < 0.2) {
      candidate = 'stationary';
    } else if (_lastStd >= 0.2 && _lastStd <= 1.8) {
      candidate = 'walking';
    } else {
      candidate = 'running';
    }

    _updateCandidate(candidate);
  }

  void updateGpsSpeed(double speedKmh) {
    if (speedKmh > 15.0) {
      _updateCandidate('driving');
    }
  }

  void _updateCandidate(String candidate) {
    if (candidate == _currentRawDetected) return;

    _currentRawDetected = candidate;
    _debounceTimer?.cancel();

    // 30-second debounce window to prevent rapid flickering
    _debounceTimer = Timer(const Duration(seconds: 30), () {
      if (_debouncedActivity != _currentRawDetected) {
        _debouncedActivity = _currentRawDetected;
        onActivityChanged(_debouncedActivity, _lastStd);
      }
    });
  }

  void stopListening() {
    _accelSub?.cancel();
    _windowTimer?.cancel();
    _debounceTimer?.cancel();
    _accelSub = null;
  }
}
