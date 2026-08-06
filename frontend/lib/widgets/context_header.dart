import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';

class ContextHeader extends StatelessWidget {
  const ContextHeader({super.key});

  String _getWeatherEmoji(String weather) {
    switch (weather.toLowerCase()) {
      case 'rainy':
        return '🌧️ Rain';
      case 'sunny':
        return '☀️ Sunny';
      case 'cloudy':
        return '☁️ Clouds';
      case 'snowy':
        return '❄️ Snow';
      default:
        return '🌤️ Clear';
    }
  }

  String _getActivityLabel(String activity) {
    switch (activity.toLowerCase()) {
      case 'running':
        return '🏃 Running';
      case 'walking':
        return '🚶 Walking';
      case 'driving':
        return '🚗 Driving';
      case 'workout':
        return '🏋️ Workout';
      case 'studying':
        return '📚 Studying';
      default:
        return '🧘 Stationary';
    }
  }

  String _getMoodLabel(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return 'Feeling happy';
      case 'sad':
        return 'Feeling gloomy';
      case 'stressed':
        return 'Feeling stressed';
      case 'excited':
        return 'Feeling excited';
      default:
        return 'Feeling calm';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecommendationProvider>(context);
    final ctx = provider.context;

    final weatherStr = _getWeatherEmoji(ctx.weather);
    final timeStr = ctx.timeOfDay.toUpperCase();
    final activityStr = _getActivityLabel(ctx.activity);
    final moodStr = _getMoodLabel(ctx.mood);
    final locStr = '📍 ${ctx.locationType.toUpperCase()}';

    final liveSummary = '$weatherStr · $timeStr · $activityStr · $moodStr · $locStr';

    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.shade900.withOpacity(0.9),
            Colors.indigo.shade900.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22.0),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.purpleAccent.withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LIVE SENSING CONTEXT',
                    style: TextStyle(
                      color: Colors.purpleAccent.shade100,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${ctx.temperature.toStringAsFixed(1)}°C • ${ctx.humidity}% Humidity',
                  style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Live auto-updating context banner
          Text(
            liveSummary,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
