import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'add_film.dart';
import 'detail_film.dart';
import 'edit_film.dart';
import 'login.dart';
import 'movies_page.dart';
import 'top_rated_page.dart';
import 'profile_page.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // Variabel State
  List films = [];
  final Dio dio = Dio();
  int _currentMenuIndex = 0;
  String _userName = "User"; // Variabel nama user yang login

  // Container Decoration
  final lightColors = [
    Colors.amber.shade100,
    Colors.lightGreen.shade100,
    Colors.lightBlue.shade100,
    Colors.orange.shade100,
    Colors.pink.shade100,
    Colors.teal.shade100,
  ];

  @override
  void initState() {
    super.initState();
    getFilms();
    _loadProfile(); // Memuat sesi nama user saat aplikasi dibuka
  }

  //MENGAMBIL DATA SESI LOGIN
  Future<void> _loadProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('name') ?? "User";
    });
  }

  // --- NAVIGASI 5 MENU ---
  void _onStepMenu(int index) {
    setState(() {
      _currentMenuIndex = index;
    });

    switch (index) {
      case 1:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const MoviesPage()));
        break;
      case 2:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AddFilm())).then((v) => getFilms());
        break;
      case 3:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const TopRatedPage()));
        break;
      case 4:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
        break;
    }
  }

  //LOGOUT
  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Logout"),
        content: const Text("Apakah anda yakin ingin keluar dari aplikasi?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear(); // Hapus SharedPreferences (Poin j)
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                      (route) => false,
                );
              }
            },
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- READ DATA FILM (Poin f) ---
  Future<void> getFilms() async {
    try {
      final response = await dio.get("https://pencarijawabankaisen.my.id/pencari2_ridwan_api/film_read.php");
      var data = response.data;
      if (data is String) data = jsonDecode(data);
      setState(() {
        films = data is List ? data : [];
      });
    } catch (e) {
      debugPrint("Error Load Films: $e");
    }
  }

  // DELETE DATA FILM
  Future<void> deleteFilm(String id) async {
    try {
      await dio.post(
        "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/film_delete.php",
        data: {"id": id},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      getFilms();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Film berhasil dihapus"), behavior: SnackBarBehavior.floating),
      );
    } catch (e) {
      debugPrint("Error Delete: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Movie Review App"),
        elevation: 2,
        actions: [
          IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              onPressed: _logout
          )
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Drawer Header Dinamis
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 40, color: Colors.blue)
                  ),
                  const SizedBox(height: 10),
                  Text(
                      "Halo, $_userName!",
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Beranda"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.movie),
              title: const Text("Daftar Film"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MoviesPage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Profil Saya"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Keluar"),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: getFilms,
        child: films.isEmpty
            ? const Center(child: Text("Data Film Tidak Ditemukan"))
            : MasonryGridView.count(
          crossAxisCount: 2,
          itemCount: films.length,
          padding: const EdgeInsets.all(10),
          itemBuilder: (context, index) {
            final film = films[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              color: lightColors[index % lightColors.length],
              child: Column(
                children: [
                  // Gambar Film
                  if (film['poster'] != null && film['poster'] != "")
                    Image.network(
                      "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/uploads/posters/${film['poster']}",
                      fit: BoxFit.cover,
                      errorBuilder: (context, e, s) => Container(
                          height: 100,
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image)),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Text(film['title'] ?? '',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => EditFilm(id: film['id'].toString())))
                                  .then((v) => getFilms()),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () => deleteFilm(film['id'].toString()),
                            ),
                          ],
                        ),
                        // Tombol Detail (Poin h: Button)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => DetailFilm(film: film))),
                            child: const Text("Detail"),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      // BOTTOM NAVIGATION 5
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentMenuIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: _onStepMenu,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.movie), label: "Movies"),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: "Add"),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: "Top Rated"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}