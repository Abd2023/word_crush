import 'package:flutter/material.dart';
import 'package:word_crush/presentation/theme/app_theme.dart';
import 'package:word_crush/presentation/screens/splash_screen.dart';
import 'package:word_crush/presentation/screens/username_screen.dart';
import 'package:word_crush/presentation/screens/home_screen.dart';
import 'package:word_crush/presentation/screens/new_game_screen.dart';
import 'package:word_crush/presentation/screens/score_table_screen.dart';
import 'package:word_crush/presentation/screens/market_screen.dart';
import 'package:word_crush/presentation/screens/game_screen.dart';

class WordCrushApp extends StatelessWidget {
  const WordCrushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kelime Ezme',
      theme: AppTheme.themeData,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/username': (context) => const UsernameScreen(),
        '/home': (context) => const HomeScreen(),
        '/new_game': (context) => const NewGameScreen(),
        '/score_table': (context) => const ScoreTableScreen(),
        '/market': (context) => const MarketScreen(),
        '/game': (context) => const GameScreen(),
      },
    );
  }
}
