import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/recommendation_provider.dart';
import 'views/home_screen.dart';
import 'views/login_screen.dart';

void main() {
  runApp(const ContextMusicApp());
}

class ContextMusicApp extends StatefulWidget {
  const ContextMusicApp({super.key});

  @override
  State<ContextMusicApp> createState() => _ContextMusicAppState();
}

class _ContextMusicAppState extends State<ContextMusicApp> {
  bool _isLoggedIn = true; // Default logged in for immediate demo experience

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecommendationProvider(),
      child: MaterialApp(
        title: 'Context Beats AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF0C091A),
          primaryColor: Colors.purpleAccent,
          colorScheme: const ColorScheme.dark(
            primary: Colors.purpleAccent,
            secondary: Colors.cyanAccent,
            surface: Color(0xFF161226),
          ),
        ),
        home: _isLoggedIn
            ? const HomeScreen()
            : LoginScreen(
                onLoginSuccess: () {
                  setState(() {
                    _isLoggedIn = true;
                  });
                },
              ),
      ),
    );
  }
}
