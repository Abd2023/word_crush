import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/user_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = ref.watch(userRepositoryProvider).getUsername() ?? 'Oyuncu';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.topLeft,
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/username'),
                  child: Chip(label: Text(username)),
                ),
              ),
            ),
            const Spacer(),
            Text('Kelime Ezme', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 48),
            _HomeButton(title: 'Yeni Oyun', route: '/new_game'),
            const SizedBox(height: 16),
            _HomeButton(title: 'Skor Tablosu', route: '/score_table'),
            const SizedBox(height: 16),
            _HomeButton(title: 'Market', route: '/market'),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  final String title;
  final String route;
  
  const _HomeButton({required this.title, required this.route});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => Navigator.pushNamed(context, route),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(200, 56),
      ),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
