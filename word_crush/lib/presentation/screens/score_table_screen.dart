import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:word_crush/data/models/game_record.dart';
import 'package:word_crush/presentation/providers/history_provider.dart';

// ---------------------------------------------------------------------------
// Summary data computed from the game history list
// ---------------------------------------------------------------------------
class _ScoreSummary {
  final int totalGames;
  final int highScore;
  final int avgScore;
  final int totalWords;
  final String longestWord;
  final int totalSeconds;

  const _ScoreSummary({
    required this.totalGames,
    required this.highScore,
    required this.avgScore,
    required this.totalWords,
    required this.longestWord,
    required this.totalSeconds,
  });

  static _ScoreSummary from(List<GameRecord> records) {
    if (records.isEmpty) {
      return const _ScoreSummary(
          totalGames: 0, highScore: 0, avgScore: 0,
          totalWords: 0, longestWord: '', totalSeconds: 0);
    }
    final high = records.map((r) => r.finalScore).reduce((a, b) => a > b ? a : b);
    final avg  = (records.map((r) => r.finalScore).reduce((a, b) => a + b) / records.length).round();
    final words = records.map((r) => r.wordCount).reduce((a, b) => a + b);
    final longest = records
        .map((r) => r.longestWord)
        .reduce((a, b) => a.length >= b.length ? a : b);
    final secs = records.map((r) => r.durationSeconds).reduce((a, b) => a + b);
    return _ScoreSummary(
        totalGames: records.length,
        highScore: high,
        avgScore: avg,
        totalWords: words,
        longestWord: longest,
        totalSeconds: secs);
  }

  /// e.g. 3 saat 25 dakika   /   12 dakika
  String get formattedTime {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    if (h > 0) return '$h saat $m dakika';
    if (m > 0) return '$m dakika';
    return '$totalSeconds saniye';
  }
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------
class ScoreTableScreen extends ConsumerWidget {
  const ScoreTableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(gameHistoryRepositoryProvider).list();
    final s = _ScoreSummary.from(history);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final numFmt = NumberFormat('#,###');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skor Tablosu',
            style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.w900)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // ── Section header ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text('Performans Özeti',
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ),

          // ── Hero card ───────────────────────────────────────────────────
          _HeroStat(
            label: 'En Yüksek Puan',
            value: numFmt.format(s.highScore),
            icon: Icons.workspace_premium_rounded,
            color: cs.primaryContainer,
            onColor: cs.onPrimaryContainer,
          ),
          const SizedBox(height: 12),

          // ── 2-col secondary grid ────────────────────────────────────────
          Row(children: [
            Expanded(
              child: _StatTile(
                icon: Icons.sports_esports_rounded,
                label: 'Oyun Sayısı',
                value: '${s.totalGames}',
                bg: cs.surfaceContainerLow,
                fg: cs.onSurface,
                accent: cs.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.timer_rounded,
                label: 'Toplam Süre',
                value: s.formattedTime,
                bg: cs.secondaryContainer,
                fg: cs.onSecondaryContainer,
                accent: cs.secondary,
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: _StatTile(
                icon: Icons.bar_chart_rounded,
                label: 'Ort. Puan',
                value: numFmt.format(s.avgScore),
                bg: cs.surfaceContainerLow,
                fg: cs.onSurface,
                accent: cs.tertiary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.abc_rounded,
                label: 'Toplam Kelime',
                value: '${s.totalWords}',
                bg: cs.tertiaryContainer,
                fg: cs.onTertiaryContainer,
                accent: cs.tertiary,
              ),
            ),
          ]),
          const SizedBox(height: 12),

          // En Uzun Kelime — full-width pill
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  Icon(Icons.emoji_events_rounded, color: cs.primary, size: 20),
                  const SizedBox(width: 8),
                  Text('En Uzun Kelime',
                      style: tt.labelMedium?.copyWith(fontWeight: FontWeight.bold)),
                ]),
                Text(
                  s.longestWord.isEmpty ? '—' : s.longestWord,
                  style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: cs.primary),
                ),
              ],
            ),
          ),

          // ── History list header ──────────────────────────────────────────
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('Son Oyunlar',
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),

          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(children: [
                Icon(Icons.sports_esports_outlined, size: 64, color: cs.outlineVariant),
                const SizedBox(height: 12),
                Text('Henüz oyun yok.', style: tt.bodyLarge?.copyWith(color: cs.outline)),
              ]),
            )
          else
            ...history.asMap().entries.map((entry) {
              final idx = entry.key;
              final r = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _GameCard(record: r, gameNumber: history.length - idx),
              );
            }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero stat widget
// ---------------------------------------------------------------------------
class _HeroStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color onColor;

  const _HeroStat({
    required this.label, required this.value,
    required this.icon, required this.color, required this.onColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: color.withAlpha(80), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      padding: const EdgeInsets.all(28),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      color: onColor.withAlpha(200),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Text(value,
                  style: TextStyle(
                      color: onColor,
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      height: 1)),
            ],
          ),
          Positioned(
            right: -16,
            bottom: -16,
            child: Icon(icon, size: 96, color: onColor.withAlpha(25)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small stat tile
// ---------------------------------------------------------------------------
class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color bg;
  final Color fg;
  final Color accent;

  const _StatTile(
      {required this.icon, required this.label, required this.value,
       required this.bg, required this.fg, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: accent, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  style: TextStyle(
                      color: fg.withAlpha(180),
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: fg,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Per-game card
// ---------------------------------------------------------------------------
class _GameCard extends StatelessWidget {
  final GameRecord record;
  final int gameNumber;

  const _GameCard({required this.record, required this.gameNumber});

  String _formatDate(int millis) {
    final dt = DateTime.fromMillisecondsSinceEpoch(millis);
    return DateFormat('dd MMM yyyy • HH:mm', 'tr_TR').format(dt);
  }

  String _formatDuration(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // Adjustment #6: only 6x6, 8x8, 10x10 are valid
  String _gridLabel(int size) => '${size}x$size Grid';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final numFmt = NumberFormat('#,###');

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withAlpha(40), width: 1.5),
        boxShadow: [BoxShadow(color: cs.shadow.withAlpha(15), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: game# + date | grid pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Oyun #$gameNumber',
                    style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(_formatDate(record.dateMillis),
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Row(children: [
                  Icon(Icons.grid_4x4_rounded, size: 14, color: cs.primary),
                  const SizedBox(width: 4),
                  Text(_gridLabel(record.gridSize),
                      style: tt.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bottom row: score | duration
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('SKOR',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: cs.onSurfaceVariant)),
                Text(numFmt.format(record.finalScore),
                    style: tt.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w900, color: cs.primary, height: 1.1)),
              ]),
              Container(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(children: [
                  Icon(Icons.schedule_rounded, size: 16, color: cs.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(_formatDuration(record.durationSeconds),
                      style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Chips row: word count + longest word (Adjustment #7 & #8)
          Wrap(
            spacing: 8,
            children: [
              _Chip(
                icon: Icons.format_list_numbered_rounded,
                label: '${record.wordCount} kelime',
                color: cs.secondaryContainer,
                onColor: cs.onSecondaryContainer,
              ),
              if (record.longestWord.isNotEmpty)
                _Chip(
                  icon: Icons.emoji_events_rounded,
                  label: record.longestWord,
                  color: cs.tertiaryContainer,
                  onColor: cs.onTertiaryContainer,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small chip
// ---------------------------------------------------------------------------
class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color onColor;

  const _Chip({required this.icon, required this.label, required this.color, required this.onColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(32)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: onColor),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: onColor)),
      ]),
    );
  }
}
