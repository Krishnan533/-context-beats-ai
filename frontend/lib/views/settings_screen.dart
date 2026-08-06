import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';
import '../services/geofence_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _homeLat;
  late TextEditingController _homeLon;
  late TextEditingController _collegeLat;
  late TextEditingController _collegeLon;
  late TextEditingController _gymLat;
  late TextEditingController _gymLon;

  @override
  void initState() {
    super.initState();
    final home = GeofenceService.userGeofences.firstWhere((g) => g.name == 'home');
    final college = GeofenceService.userGeofences.firstWhere((g) => g.name == 'college');
    final gym = GeofenceService.userGeofences.firstWhere((g) => g.name == 'gym');

    _homeLat = TextEditingController(text: home.lat.toString());
    _homeLon = TextEditingController(text: home.lon.toString());
    _collegeLat = TextEditingController(text: college.lat.toString());
    _collegeLon = TextEditingController(text: college.lon.toString());
    _gymLat = TextEditingController(text: gym.lat.toString());
    _gymLon = TextEditingController(text: gym.lon.toString());
  }

  @override
  void dispose() {
    _homeLat.dispose();
    _homeLon.dispose();
    _collegeLat.dispose();
    _collegeLon.dispose();
    _gymLat.dispose();
    _gymLon.dispose();
    super.dispose();
  }

  void _saveGeofences() {
    GeofenceService.userGeofences = [
      GeofenceTarget(name: 'home', lat: double.tryParse(_homeLat.text) ?? 12.9716, lon: double.tryParse(_homeLon.text) ?? 77.5946),
      GeofenceTarget(name: 'college', lat: double.tryParse(_collegeLat.text) ?? 12.9352, lon: double.tryParse(_collegeLon.text) ?? 77.6245),
      GeofenceTarget(name: 'gym', lat: double.tryParse(_gymLat.text) ?? 12.9780, lon: double.tryParse(_gymLon.text) ?? 77.6400),
    ];

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Geofence settings saved successfully!'), backgroundColor: Colors.purpleAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecommendationProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0C091A),
      appBar: AppBar(
        title: const Text('Context Geofence Settings'),
        backgroundColor: const Color(0xFF140F28),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Developer Debug Mode Toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1735),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.purpleAccent.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bug_report, color: Colors.amberAccent, size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Developer / Debug Simulator',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          provider.isDebugMode ? 'Manual simulator controls active' : 'Real device GPS & Accelerometer active',
                          style: TextStyle(color: provider.isDebugMode ? Colors.amberAccent : Colors.cyanAccent, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: provider.isDebugMode,
                    activeColor: Colors.amberAccent,
                    onChanged: (val) => provider.toggleDebugMode(val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'GEOFENCE LOCATIONS',
              style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.2),
            ),
            const SizedBox(height: 6),
            const Text(
              'Set lat/lon coordinates to automatically detect when you are at Home, College, or Gym.',
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 24),

            _buildGeofenceCard('🏡 Home Location', _homeLat, _homeLon),
            const SizedBox(height: 16),
            _buildGeofenceCard('🎓 College Location', _collegeLat, _collegeLon),
            const SizedBox(height: 16),
            _buildGeofenceCard('🏋️ Gym Location', _gymLat, _gymLon),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saveGeofences,
                icon: const Icon(Icons.save),
                label: const Text('Save Geofences', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeofenceCard(String title, TextEditingController latCtrl, TextEditingController lonCtrl) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF18132E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: latCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: const InputDecoration(labelText: 'Latitude', labelStyle: TextStyle(color: Colors.white54)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: lonCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: const InputDecoration(labelText: 'Longitude', labelStyle: TextStyle(color: Colors.white54)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
