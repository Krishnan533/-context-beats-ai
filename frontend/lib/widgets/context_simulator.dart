import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';

class ContextSimulator extends StatefulWidget {
  const ContextSimulator({super.key});

  @override
  State<ContextSimulator> createState() => _ContextSimulatorState();
}

class _ContextSimulatorState extends State<ContextSimulator> {
  final TextEditingController _moodTextController = TextEditingController();

  @override
  void dispose() {
    _moodTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecommendationProvider>(context);
    final userCtx = provider.context;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1A34),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.tune, color: Colors.purpleAccent, size: 20),
              SizedBox(width: 8),
              Text(
                'LIVE CONTEXT SIMULATOR',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Weather selector
          _buildSelectorRow(
            title: 'Weather',
            options: ['clear', 'rainy', 'sunny', 'cloudy', 'snowy'],
            selected: userCtx.weather,
            onSelect: (val) => provider.setWeather(val),
          ),
          const SizedBox(height: 10),

          // Activity selector
          _buildSelectorRow(
            title: 'Activity',
            options: ['stationary', 'running', 'walking', 'driving', 'workout', 'studying'],
            selected: userCtx.activity,
            onSelect: (val) => provider.setActivity(val),
          ),
          const SizedBox(height: 10),

          // Mood selector
          _buildSelectorRow(
            title: 'Mood Tag',
            options: ['chill', 'energetic', 'focused', 'happy', 'sad', 'romantic'],
            selected: userCtx.mood,
            onSelect: (val) => provider.setMood(val),
          ),
          const SizedBox(height: 14),

          // Voice Command Shortcuts bar
          const Text(
            '🎙️ Voice Command Shortcuts',
            style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildVoiceChip(provider, "I'm sleepy"),
                _buildVoiceChip(provider, "I'm studying"),
                _buildVoiceChip(provider, "I'm driving"),
                _buildVoiceChip(provider, "Clear Shortcut", isClear: true),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // NLP Mood Text Input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _moodTextController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'e.g. "feeling tired after long workout session"...',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.06),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  if (_moodTextController.text.isNotEmpty) {
                    provider.submitMoodText(_moodTextController.text);
                  }
                },
                icon: const Icon(Icons.psychology, size: 16),
                label: const Text('NLP Mood'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceChip(RecommendationProvider provider, String phrase, {bool isClear = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: ActionChip(
        avatar: Icon(isClear ? Icons.clear : Icons.mic, size: 14, color: isClear ? Colors.redAccent : Colors.cyanAccent),
        label: Text(phrase),
        backgroundColor: isClear ? Colors.redAccent.withOpacity(0.15) : Colors.cyan.withOpacity(0.15),
        labelStyle: TextStyle(
          color: isClear ? Colors.redAccent : Colors.cyanAccent,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
        onPressed: () {
          provider.setVoiceCommand(isClear ? null : phrase);
        },
      ),
    );
  }

  Widget _buildSelectorRow({
    required String title,
    required List<String> options,
    required String selected,
    required Function(String) onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.map((opt) {
              final isSelected = opt == selected;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: ChoiceChip(
                  label: Text(opt),
                  selected: isSelected,
                  selectedColor: Colors.purpleAccent,
                  backgroundColor: Colors.white.withOpacity(0.08),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (val) {
                    if (val) onSelect(opt);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
