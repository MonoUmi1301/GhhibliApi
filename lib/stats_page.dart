import 'package:flutter/material.dart';
import 'ghibliapi.dart';

class StatsPage extends StatelessWidget {
  final List<GhibliFilm> films;

  const StatsPage({super.key, required this.films});

  @override
  Widget build(BuildContext context) {
    if (films.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // --- Computed stats ---
    final totalFilms = films.length;
    final scores = films
        .where((f) => f.rtScore != null)
        .map((f) => double.tryParse(f.rtScore!) ?? 0)
        .toList();
    final avgScore =
        scores.isEmpty ? 0.0 : scores.reduce((a, b) => a + b) / scores.length;
    final maxScore = scores.isEmpty ? 0.0 : scores.reduce((a, b) => a > b ? a : b);
    final minScore = scores.isEmpty ? 0.0 : scores.reduce((a, b) => a < b ? a : b);

    // Films by decade
    final Map<String, int> byDecade = {};
    for (final f in films) {
      final year = int.tryParse(f.releaseDate) ?? 0;
      final decade = "${(year ~/ 10) * 10}s";
      byDecade[decade] = (byDecade[decade] ?? 0) + 1;
    }
    final sortedDecades = byDecade.keys.toList()..sort();

    // Director count
    final Map<String, int> byDirector = {};
    for (final f in films) {
      byDirector[f.director] = (byDirector[f.director] ?? 0) + 1;
    }
    final sortedDirectors = byDirector.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Top 5 by RT score
    final top5 = [...films]
      ..sort((a, b) =>
          (double.tryParse(b.rtScore ?? '0') ?? 0)
              .compareTo(double.tryParse(a.rtScore ?? '0') ?? 0));
    final topFilms = top5.take(5).toList();

    final Color accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("📊 Stats Dashboard"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            Row(
              children: [
                _StatCard(label: "ทั้งหมด", value: "$totalFilms เรื่อง",
                    icon: Icons.movie, color: Colors.blue),
                const SizedBox(width: 12),
                _StatCard(label: "คะแนนเฉลี่ย", value: "${avgScore.toStringAsFixed(1)}%",
                    icon: Icons.star, color: Colors.amber),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatCard(label: "คะแนนสูงสุด", value: "${maxScore.toStringAsFixed(0)}%",
                    icon: Icons.emoji_events, color: Colors.green),
                const SizedBox(width: 12),
                _StatCard(label: "คะแนนต่ำสุด", value: "${minScore.toStringAsFixed(0)}%",
                    icon: Icons.trending_down, color: Colors.orange),
              ],
            ),

            const SizedBox(height: 24),

            // Films by decade bar chart (custom)
            _SectionTitle("🗓️ หนังแต่ละทศวรรษ"),
            const SizedBox(height: 8),
            ...sortedDecades.map((decade) {
              final count = byDecade[decade]!;
              final maxCount = byDecade.values
                  .reduce((a, b) => a > b ? a : b);
              return _BarRow(
                label: decade,
                value: count,
                maxValue: maxCount,
                color: accent,
              );
            }),

            const SizedBox(height: 24),

            // By director
            _SectionTitle("🎬 ผู้กำกับ"),
            const SizedBox(height: 8),
            ...sortedDirectors.map((entry) {
              final maxCount = sortedDirectors.first.value;
              return _BarRow(
                label: entry.key,
                value: entry.value,
                maxValue: maxCount,
                color: Colors.teal,
                suffix: "${entry.value} เรื่อง",
              );
            }),

            const SizedBox(height: 24),

            // Top 5 RT score
            _SectionTitle("🏆 Top 5 คะแนน Rotten Tomatoes"),
            const SizedBox(height: 8),
            ...topFilms.asMap().entries.map((entry) {
              final i = entry.key;
              final film = entry.value;
              final score = double.tryParse(film.rtScore ?? '0') ?? 0;
              final medals = ["🥇", "🥈", "🥉", "4️⃣", "5️⃣"];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  leading: Text(medals[i],
                      style: const TextStyle(fontSize: 28)),
                  title: Text(film.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${film.director} · ${film.releaseDate}"),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: score >= 90
                          ? Colors.green
                          : score >= 70
                              ? Colors.amber
                              : Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "${score.toStringAsFixed(0)}%",
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),

            // Score distribution
            _SectionTitle("📈 การกระจายคะแนน"),
            const SizedBox(height: 8),
            _ScoreDistribution(films: films),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold));
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 12)),
                    Text(value,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;
  final Color color;
  final String? suffix;

  const _BarRow({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = maxValue == 0 ? 0.0 : value / maxValue;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  Container(
                    height: 22,
                    width: constraints.maxWidth * ratio,
                    decoration: BoxDecoration(
                      color: color.withAlpha(217), // 0.85 * 255
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(width: 8),
          Text(suffix ?? "$value",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ScoreDistribution extends StatelessWidget {
  final List<GhibliFilm> films;
  const _ScoreDistribution({required this.films});

  @override
  Widget build(BuildContext context) {
    final ranges = [
      "90-100%",
      "80-89%",
      "70-79%",
      "< 70%",
    ];
    final counts = [0, 0, 0, 0];
    for (final f in films) {
      final s = double.tryParse(f.rtScore ?? '') ?? -1;
      if (s >= 90) {
        counts[0]++;
      } else if (s >= 80) {
        counts[1]++;
      } else if (s >= 70) {
        counts[2]++;
      } else if (s >= 0) {
        counts[3]++;
      }
    }
    final colors = [Colors.green, Colors.lightGreen, Colors.amber, Colors.orange];
    
    final maxCount = counts.reduce((a, b) => a > b ? a : b);

    return Column(
      children: List.generate(4, (i) {
        return _BarRow(
          label: ranges[i],
          value: counts[i],
          maxValue: maxCount == 0 ? 1 : maxCount,
          color: colors[i],
          suffix: "${counts[i]} เรื่อง",
        );
      }),
    );
  }
}