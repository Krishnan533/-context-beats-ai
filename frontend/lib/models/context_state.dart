class UserContext {
  String weather;
  double temperature;
  int humidity;
  String timeOfDay;
  String activity;
  double accelerometerStd;
  double speedKmh;
  String mood;
  String moodText;
  String? voiceCommand;
  String locationType;
  String userId;
  double? latitude;
  double? longitude;

  UserContext({
    this.weather = 'clear',
    this.temperature = 24.0,
    this.humidity = 55,
    this.timeOfDay = 'evening',
    this.activity = 'stationary',
    this.accelerometerStd = 0.1,
    this.speedKmh = 0.0,
    this.mood = 'neutral',
    this.moodText = '',
    this.voiceCommand,
    this.locationType = 'home',
    this.userId = 'demo_user_2026',
    this.latitude = 12.9716,
    this.longitude = 77.5946,
  });

  Map<String, dynamic> toJson() {
    return {
      'weather': weather,
      'temperature': temperature,
      'humidity': humidity,
      'time_of_day': timeOfDay,
      'activity': activity,
      'accelerometer_std': accelerometerStd,
      'speed_kmh': speedKmh,
      'mood': mood,
      'mood_text': moodText,
      'voice_command': voiceCommand,
      'location_type': locationType,
      'user_id': userId,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
