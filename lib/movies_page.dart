import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'detail_film.dart';

class MoviesPage extends StatefulWidget {
  const MoviesPage({super.key});

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  List films = [];
  bool loading = true;
  final Dio dio = Dio();

  @override
  void initState() {
    super.initState();
    getFilms();
  }

  Future<void> getFilms() async {
    try {
      final response = await dio.get(
        "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/film_read.php",
      );
      var data = response.data;
      if (data is String) data = jsonDecode(data);

      setState(() {
        films = data is List ? data : [];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Film Terkini"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : films.isEmpty
          ? const Center(child: Text("Tidak ada film tersedia"))
          : ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: films.length,
        itemBuilder: (context, index) {
          final film = films[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailFilm(film: film),
                  ),
                );
              },
              child: Row(
                children: [
                  // Menampilkan Poster Film (Network Image)
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      bottomLeft: Radius.circular(15),
                    ),
                    child: film['poster'] != null && film['poster'] != ""
                        ? Image.network(
                      "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/uploads/posters/${film['poster']}",
                      height: 120,
                      width: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        height: 120, width: 100, color: Colors.grey,
                        child: const Icon(Icons.broken_image),
                      ),
                    )
                        : Container(
                      height: 120, width: 100, color: Colors.blueGrey,
                      child: const Icon(Icons.movie, color: Colors.white),
                    ),
                  ),
                  // Info Film (Syarat: Container & Text)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            film['title'] ?? 'Judul',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            film['genre'] ?? 'Genre tidak ada',
                            style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.orange, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                film['rating']?.toString() ?? '0',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  const SizedBox(width: 10),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}