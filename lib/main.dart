import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'firebase_options.dart'; 
import 'home.dart';
import 'fav_page.dart';
import 'stats_page.dart';
import 'gimmick.dart';
import 'apiservice.dart';
import 'ghibliapi.dart';
import 'login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform); 
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;
  int _currentIndex = 0;
  List<GhibliFilm> _allFilms = [];
  List<String> _favoriteIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFilms();
    // โหลดข้อมูลแบบไม่ขวางการทำงานหลัก
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) _loadUserFavorites(user.uid);
    });
  }

  void _loadUserFavorites(String uid) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (doc.exists && doc.data()?['favorites'] != null) {
      setState(() => _favoriteIds = List<String>.from(doc.data()!['favorites']));
    }
  }

  Future<void> _fetchFilms() async {
    try {
      final films = await GhibliApiService().fetchFilms();
      setState(() { _allFilms = films; _isLoading = false; });
    } catch (e) { setState(() => _isLoading = false); }
  }

  void _toggleFavorite(GhibliFilm film) {
    final user = FirebaseAuth.instance.currentUser;
    setState(() {
      _favoriteIds.contains(film.id) ? _favoriteIds.remove(film.id) : _favoriteIds.add(film.id);
    });
    if (user != null) {
      FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'favorites': _favoriteIds,
        'email': user.email,
      }, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true, 
      colorSchemeSeed: Colors.green,
      brightness: _isDarkMode ? Brightness.dark : Brightness.light, 
    ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoginPage();
          return Scaffold(
            appBar: AppBar(
              title: const Text("Ghibli Studio"),
              actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut())],
            ),
            body: IndexedStack(
              index: _currentIndex,
              children: [
                HomePage(isDarkMode: _isDarkMode, onThemeChanged: (v) => setState(() => _isDarkMode = v), favoriteIds: _favoriteIds, onToggleFavorite: _toggleFavorite, allFilms: _allFilms, isLoading: _isLoading),
                FavoritesPage(favorites: _allFilms.where((f) => _favoriteIds.contains(f.id)).toList(), onToggleFavorite: _toggleFavorite),
                StatsPage(films: _allFilms),
                GhibliGimmickPage(allFilms: _allFilms),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.movie_outlined), label: "หนัง"),
                NavigationDestination(icon: Icon(Icons.favorite_outline), label: "Favorites"),
                NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: "Stats"),
                NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: "Game"),
              ],
            ),
          );
        },
      ),
    );
  }
}