import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static Future<bool> handleLocationPermission(BuildContext? context) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled. Please enable GPS in device settings.')),
        );
      }
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      if (context != null && context.mounted) {
        final bool userAccepted = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: const Color(0xFF1E1735),
                title: const Text('Location Permission Required', style: TextStyle(color: Colors.white)),
                content: const Text(
                  'We use your location to detect weather and travel context to give you better music recommendations.',
                  style: TextStyle(color: Colors.white70),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent),
                    child: const Text('Grant Access'),
                  ),
                ],
              ),
            ) ??
            false;

        if (!userAccepted) return false;
      }

      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Location permission permanently denied. Open app settings to grant permission.'),
            action: SnackBarAction(
              label: 'Settings',
              onPressed: () => openAppSettings(),
            ),
          ),
        );
      }
      return false;
    }

    return true;
  }

  static Future<Position?> getCurrentPosition() async {
    try {
      final bool hasPermission = await handleLocationPermission(null);
      if (!hasPermission) return null;
      return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium);
    } catch (e) {
      print("[LocationService] getCurrentPosition error: $e");
      return null;
    }
  }

  static Stream<Position> getPositionStream() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.medium,
      distanceFilter: 100, // 100 meters distanceFilter to save battery
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  static double speedMpsToKmh(double mps) {
    if (mps < 0) return 0.0;
    return mps * 3.6;
  }
}
