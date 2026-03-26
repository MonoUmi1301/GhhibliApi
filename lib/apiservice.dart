import 'dart:convert';
import 'package:http/http.dart' as http;
import 'ghibliapi.dart';

class GhibliApiService {
  final String apiUrl = "https://ghibliapi.vercel.app/films";

  Future<List<GhibliFilm>> fetchFilms() async {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => GhibliFilm.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load films");
    }
  }
}