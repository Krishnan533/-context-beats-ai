import 'dart:async';
import 'dart:math';

enum ActivityState { stationary, walking, running, driving }

class SensorService {
  static String classifyActivity({
    required double accelerometerStd,
    required double speedKmh,
  }) {
    // 1. Driving cross-check via GPS speed
    if (speedKmh > 15.0) {
      return 'driving';
    }

    // 2. Threshold-based accelerometer classifier
    if (accelerometerStd < 0.2) {
      return 'stationary';
    } else if (accelerometerStd >= 0.2 && accelerometerStd <= 1.8) {
      return 'walking';
    } else {
      return 'running';
    }
  }

  static String getActivityEmoji(String activity) {
    switch (activity.toLowerCase()) {
      case 'running':
        return '🏃 Running';
      case 'walking':
        return '🚶 Walking';
      case 'driving':
        return '🚗 Driving';
      case 'stationary':
      default:
        return '🧘 Stationary';
    }
  }
}
