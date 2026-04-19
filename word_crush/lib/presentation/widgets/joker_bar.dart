import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_crush/presentation/providers/gold_provider.dart';
import 'package:word_crush/presentation/providers/game_provider.dart';
import 'package:word_crush/core/constants/joker_catalog.dart';
import 'package:word_crush/core/strings/app_strings.dart';

class JokerBar extends ConsumerWidget {
  const JokerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goldRepo = ref.watch(goldRepositoryProvider);
    final owned = goldRepo.getOwnedJokers();

    final jokersToShow = jokerCatalog
        .where((j) => (owned[j.id.name] ?? 0) > 0 ||
            j.id == JokerType.balik ||
            j.id == JokerType.tekerlek)
        .toList();

    if (jokersToShow.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: jokersToShow.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final joker = jokersToShow[index];
          final count = owned[joker.id.name] ?? 0;

          return _JokerButton(
            joker: joker,
            count: count,
            onTap: () => ref.read(gameProvider.notifier).useJoker(joker.id),
          ).animate().fadeIn(delay: (index * 60).ms, duration: 250.ms).slideY(begin: 0.3, end: 0);
        },
      ),
    );
  }
}

class _JokerButton extends StatefulWidget {
  final JokerInfo joker;
  final int count;
  final VoidCallback onTap;

  const _JokerButton({required this.joker, required this.count, required this.onTap});

  @override
  State<_JokerButton> createState() => _JokerButtonState();
}

class _JokerButtonState extends State<_JokerButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _ctrl.forward();
    await _ctrl.reverse();
    widget.onTap();
  }

  IconData _iconFor(JokerType t) => switch (t) {
    JokerType.balik              => Icons.phishing,
    JokerType.tekerlek           => Icons.cyclone,
    JokerType.lolipop            => Icons.cookie,
    JokerType.serbestDegistirme  => Icons.swap_horiz,
    JokerType.harfKaristirma     => Icons.shuffle,
    JokerType.partiGuclendiricisi=> Icons.celebration,
  };

  String _labelFor(JokerType t) => switch (t) {
    JokerType.balik              => AppStrings.jokerBalik,
    JokerType.tekerlek           => AppStrings.jokerTekerlek,
    JokerType.lolipop            => AppStrings.jokerLolipop,
    JokerType.serbestDegistirme  => AppStrings.jokerSerbest,
    JokerType.harfKaristirma     => AppStrings.jokerKaristirma,
    JokerType.partiGuclendiricisi=> AppStrings.jokerParti,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final icon = _iconFor(widget.joker.id);
    final label = _labelFor(widget.joker.id);

    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTap: _handleTap,
        child: Container(
          width: 64,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: cs.shadow.withAlpha(20), blurRadius: 6, offset: const Offset(0, 3))],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: cs.primary, size: 28),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant, height: 1.1),
                  ),
                ],
              ),
              if (widget.count > 0)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(color: cs.error, shape: BoxShape.circle),
                    child: Text('${widget.count}',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
