import 'package:flutter/material.dart';
import 'apiservice.dart';
import 'ghibliapi.dart';
import 'filmdetail_page.dart';

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final List<String> favoriteIds;
  final Function(GhibliFilm) onToggleFavorite;
  final List<GhibliFilm> allFilms;
  final bool isLoading;
  final String? error;
 
  const HomePage({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.allFilms,
    required this.isLoading,
    this.error,
  });
 
  @override
  State<HomePage> createState() => _HomePageState();
}
 
class _HomePageState extends State<HomePage> {
  List<GhibliFilm> displayedFilms = [];
  final TextEditingController searchController = TextEditingController();
 
  @override
  void initState() {
    super.initState();
    displayedFilms = widget.allFilms;
  }
 
  @override
  void didUpdateWidget(HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.allFilms != widget.allFilms) {
      searchFilm(searchController.text);
    }
  }
 
  void searchFilm(String query) {
    final results = query.isEmpty
        ? widget.allFilms
        : widget.allFilms
            .where((film) =>
                film.title.toLowerCase().contains(query.toLowerCase()) ||
                film.director.toLowerCase().contains(query.toLowerCase()))
            .toList();
    setState(() {
      displayedFilms = results;
    });
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🎬 Ghibli Films"),
        centerTitle: true,
        actions: [
          Row(
            children: [
              const Icon(Icons.wb_sunny, size: 18),
              Switch(
                value: widget.isDarkMode,
                onChanged: widget.onThemeChanged,
              ),
              const Icon(Icons.nightlight_round, size: 18),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "ค้นหาชื่อหนังหรือผู้กำกับ...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              onChanged: searchFilm,
            ),
          ),
          if (widget.isLoading)
            const Expanded(
                child: Center(child: CircularProgressIndicator()))
          else if (widget.error != null)
            Expanded(
                child: Center(
                    child: Text(widget.error!,
                        style: const TextStyle(color: Colors.red))))
          else if (displayedFilms.isEmpty)
            const Expanded(
                child: Center(child: Text("ไม่พบหนังที่ค้นหา 🔍")))
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: displayedFilms.length,
                itemBuilder: (context, index) {
                  final film = displayedFilms[index];
                  final isFav = widget.favoriteIds.contains(film.id);
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: film.banner.isNotEmpty
                            ? Image.network(
                                film.banner,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.broken_image, size: 40),
                              )
                            : const Icon(Icons.image_not_supported, size: 40),
                      ),
                      title: Text(film.title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("🎬 ${film.director}"),
                          Text("📅 ${film.releaseDate}  ⭐ ${film.rtScore ?? 'N/A'}%"),
                        ],
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : null,
                        ),
                        onPressed: () => widget.onToggleFavorite(film),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FilmDetailPage(
                              film: film,
                              isFavorite: isFav,
                              onToggleFavorite: () =>
                                  widget.onToggleFavorite(film),
                              allFilms: widget.allFilms,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}