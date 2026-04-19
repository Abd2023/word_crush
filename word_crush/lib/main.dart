import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_crush/presentation/providers/user_provider.dart';
import 'package:word_crush/presentation/providers/history_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  final historyBox = await Hive.openBox<Map>('history');
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        historyBoxProvider.overrideWithValue(historyBox),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Word Crush'),
          ),
        ),
      ),
    ),
  );
}
