import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_crush/presentation/providers/user_provider.dart';
import 'package:word_crush/presentation/providers/history_provider.dart';
import 'package:word_crush/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('tr_TR');
  await Hive.initFlutter();
  final historyBox = await Hive.openBox<Map>('history');
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        historyBoxProvider.overrideWithValue(historyBox),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const WordCrushApp(),
    ),
  );
}
