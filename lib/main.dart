import 'package:flutter/material.dart';
import 'package:snack_game_flutter/splash_screen.dart';
import 'snake_game.dart';

void main() {
  runApp(const SnakeApp());
}

class SnakeApp extends StatelessWidget {
  const SnakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snake',
      theme: ThemeData.dark(),
      home: const SplashScreen(),
    );
  }
}
