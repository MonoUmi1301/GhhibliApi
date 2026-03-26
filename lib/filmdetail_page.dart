import 'package:flutter/material.dart';
import 'ghibliapi.dart';

class FilmDetailPage extends StatefulWidget {
  final GhibliFilm film;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final List<GhibliFilm> allFilms;

  const FilmDetailPage({
    super.key,
    required this.film,
    required this.isFavorite,
    required this.onToggleFavorite,
    this.allFilms = const [],
  });

  @override
  State<FilmDetailPage> createState() => _FilmDetailPageState();
}

class _FilmDetailPageState extends State<FilmDetailPage> {
  late bool isFav;
  bool _imageExpanded = false;

  @override
  void initState() {
    super.initState();
    isFav = widget.isFavorite;
  }

  List<GhibliFilm> get _relatedFilms => widget.allFilms
      .where((f) => f.id != widget.film.id && f.director == widget.film.director)
      .toList();

  Color _scoreColor(String? score) {
    final s = double.tryParse(score ?? '') ?? 0;
    if (s >= 90) return Colors.green;
    if (s >= 70) return Colors.amber[700]!;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final film = widget.film;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final related = _relatedFilms;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar with hero image ──────────────────────
          SliverAppBar(
            expandedHeight: _imageExpanded ? 420 : 260,
            pinned: true,
            stretch: true,
            title: Text(
              film.title,
              style: const TextStyle(
                  shadows: [Shadow(blurRadius: 6, color: Colors.black54)]),
            ),
            actions: [
              IconButton(
                tooltip: _imageExpanded ? "ย่อรูป" : "ขยายรูปเต็ม",
                icon: Icon(_imageExpanded ? Icons.expand_less : Icons.expand_more),
                onPressed: () => setState(() => _imageExpanded = !_imageExpanded),
              ),
              IconButton(
                tooltip: isFav ? "นำออกจาก Favorites" : "เพิ่มใน Favorites",
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey(isFav),
                    color: isFav ? Colors.red : null,
                  ),
                ),
                onPressed: () {
                  setState(() => isFav = !isFav);
                  widget.onToggleFavorite();
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: film.banner.isNotEmpty
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          film.banner,
                          // contain = เห็นภาพทั้งหมด, fitWidth = desktop-friendly
                          fit: _imageExpanded ? BoxFit.contain : BoxFit.fitWidth,
                          alignment: Alignment.topCenter,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.broken_image, size: 80),
                          ),
                        ),
                        // bottom gradient
                        Positioned(
                          bottom: 0, left: 0, right: 0, height: 80,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  isDark ? Colors.grey[900]! : Colors.white,
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(color: Colors.grey[300]),
            ),
          ),

          // ── Body content ──────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + RT Score badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          film.title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _scoreColor(film.rtScore),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "🍅 ${film.rtScore ?? 'N/A'}%",
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Info chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _InfoChip(icon: Icons.person, label: film.director),
                      _InfoChip(icon: Icons.calendar_today, label: film.releaseDate),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 8),

                  // Synopsis
                  Text(
                    "📖 Synopsis",
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(film.description,
                      style: const TextStyle(height: 1.7, fontSize: 15)),

                  // ── Related films by same director ──────────────
                  if (related.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      "🎬 หนังอื่นจาก ${film.director}",
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 150,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: related.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, i) {
                          final r = related[i];
                          return GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FilmDetailPage(
                                    film: r,
                                    isFavorite: widget.isFavorite,
                                    onToggleFavorite: widget.onToggleFavorite,
                                    allFilms: widget.allFilms,
                                  ),
                                ),
                              );
                            },
                            child: SizedBox(
                              width: 110,
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: r.banner.isNotEmpty
                                        ? Image.network(r.banner,
                                            width: 110, height: 80,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                                  width: 110, height: 80,
                                                  color: Colors.grey[300],
                                                  child: const Icon(Icons.broken_image),
                                                ))
                                        : Container(
                                            width: 110, height: 80,
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.image_not_supported),
                                          ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(r.title,
                                      style: const TextStyle(
                                          fontSize: 12, fontWeight: FontWeight.w600),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis),
                                  Text(r.releaseDate,
                                      style: TextStyle(
                                          fontSize: 11, color: Colors.grey[500])),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom action bar ─────────────────────────────────────
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: FilledButton.icon(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            label: Text(isFav ? "บันทึกแล้ว ❤️" : "เพิ่มใน Favorites"),
            style: FilledButton.styleFrom(
              backgroundColor: isFav ? Colors.red[400] : null,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              setState(() => isFav = !isFav);
              widget.onToggleFavorite();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isFav
                      ? '❤️ เพิ่ม "${film.title}" ใน Favorites แล้ว'
                      : '💔 นำ "${film.title}" ออกจาก Favorites'),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 13)),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      visualDensity: VisualDensity.compact,
    );
  }
}