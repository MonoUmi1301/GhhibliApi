import 'package:flutter/material.dart';
import 'ghibliapi.dart';
import 'filmdetail_page.dart';

class FavoritesPage extends StatelessWidget {
  final List<GhibliFilm> favorites;
  final Function(GhibliFilm) onToggleFavorite;

  const FavoritesPage({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("❤️ หนังโปรดของฉัน"),
        centerTitle: true,
      ),
      body: favorites.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("🌿", style: TextStyle(fontSize: 64)),
                  SizedBox(height: 16),
                  Text(
                    "ยังไม่มีหนังโปรดเลย\nกดหัวใจที่หนังที่ชอบเพื่อบันทึก!",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final film = favorites[index];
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
                    subtitle: Text(
                        "🎬 ${film.director}\n📅 ${film.releaseDate}  ⭐ ${film.rtScore ?? 'N/A'}%"),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () => onToggleFavorite(film),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FilmDetailPage(
                            film: film,
                            isFavorite: true,
                            onToggleFavorite: () => onToggleFavorite(film),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}