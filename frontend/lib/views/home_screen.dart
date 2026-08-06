import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';
import '../widgets/context_header.dart';
import '../widgets/context_simulator.dart';
import '../widgets/special_mode_banner.dart';
import '../widgets/song_card.dart';
import '../widgets/player_bar.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecommendationProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0C091A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF140F28),
        elevation: 0,
        title: Row(
          children: const [
            Icon(Icons.graphic_eq, color: Colors.purpleAccent, size: 26),
            SizedBox(width: 10),
            Text(
              'Context Beats AI',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => provider.refreshRecommendations(),
            icon: const Icon(Icons.sync, color: Colors.purpleAccent),
            tooltip: 'Auto-Sensing Live Context & ML Ranks',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings, color: Colors.white70),
            tooltip: 'Geofence & Debug Settings',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () => provider.refreshRecommendations(),
            color: Colors.purpleAccent,
            backgroundColor: const Color(0xFF1E1735),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Network Error Banner with Retry
                  if (provider.hasError)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade900.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.amberAccent.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.wifi_off, color: Colors.amberAccent, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              provider.errorMessage ?? 'Network error. Showing cached results.',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ),
                          TextButton(
                            onPressed: () => provider.refreshRecommendations(),
                            child: const Text('RETRY', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),

                  // 2. Live Context Status Header Card
                  const ContextHeader(),

                  // 3. Special Mode Banner
                  const SpecialModeBanner(),

                  // 4. Sensor / Debug Simulator Controls
                  if (provider.isDebugMode) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                      child: Text(
                        '🛠️ DEVELOPER SIMULATOR MODE ACTIVE',
                        style: TextStyle(color: Colors.amberAccent, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const ContextSimulator(),
                  ] else ...[
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141026),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.sensors, color: Colors.cyanAccent, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Auto-Sensing Live GPS, Accelerometer & Weather Active',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ),
                          Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
                        ],
                      ),
                    ),
                  ],

                  // 5. Section Title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.auto_awesome, color: Colors.amberAccent, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'AI MATCHED TRACKS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        if (provider.isLoading)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.purpleAccent),
                          )
                        else
                          Text(
                            '${provider.recommendations.length} Tracks Ranked',
                            style: const TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                      ],
                    ),
                  ),

                  // 6. Ranked Song List or Skeleton Loading
                  if (provider.isLoading && provider.recommendations.isEmpty)
                    _buildSkeletonLoading()
                  else if (provider.recommendations.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40.0),
                      child: Center(
                        child: Text(
                          'No songs found matching current context criteria.',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.recommendations.length,
                      itemBuilder: (context, index) {
                        final song = provider.recommendations[index];
                        return SongCard(song: song, rank: index + 1);
                      },
                    ),
                ],
              ),
            ),
          ),

          // 7. Sticky Mini Audio Player Bar
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: PlayerBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoading() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (ctx, idx) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        height: 80,
        decoration: BoxDecoration(
          color: const Color(0xFF161226),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.purpleAccent, strokeWidth: 2),
        ),
      ),
    );
  }
}
