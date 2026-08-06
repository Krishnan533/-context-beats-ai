import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendation_provider.dart';

class SpecialModeBanner extends StatelessWidget {
  const SpecialModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecommendationProvider>(context);
    final activeMode = provider.activeMode;

    Widget childWidget;

    if (activeMode == null || activeMode['mode_key'] == null || activeMode['mode_key'] == 'normal') {
      childWidget = const SizedBox.shrink(key: ValueKey('normal_mode'));
    } else {
      final modeKey = activeMode['mode_key'] ?? '';
      final title = activeMode['title'] ?? 'Special Mode Active';
      final bannerText = activeMode['banner_text'] ?? '';
      final iconText = activeMode['icon'] ?? '⚡';

      LinearGradient gradient;
      if (modeKey == 'emergency_relax') {
        gradient = LinearGradient(colors: [Colors.purple.shade900, Colors.deepPurple.shade700]);
      } else if (modeKey == 'voice_shortcut') {
        gradient = LinearGradient(colors: [Colors.teal.shade900, Colors.cyan.shade800]);
      } else if (modeKey == 'travel') {
        gradient = LinearGradient(colors: [Colors.indigo.shade900, Colors.blue.shade800]);
      } else {
        gradient = LinearGradient(colors: [Colors.amber.shade900, Colors.deepOrange.shade800]);
      }

      childWidget = Container(
        key: ValueKey(modeKey),
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white24, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(iconText, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bannerText,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.35),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'PRIORITY MODE',
                style: TextStyle(color: Colors.amberAccent, fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return SizeTransition(
          sizeFactor: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: childWidget,
    );
  }
}
