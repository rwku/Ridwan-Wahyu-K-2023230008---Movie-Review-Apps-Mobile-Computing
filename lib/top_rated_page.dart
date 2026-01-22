import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'detail_film.dart';

class TopRatedPage extends StatefulWidget {
  const TopRatedPage({super.key});

  @override
  State<TopRatedPage> createState() => _TopRatedPageState();
}

class _TopRatedPageState extends State<TopRatedPage> {
  List topFilms = [];
  bool loading = true;
  final Dio dio = Dio();

  @override
  void initState() {
    super.initState();
    getTopFilms();
  }

  Future<void> getTopFilms() async {
    try {
      final response = await dio.get("https://pencarijawabankaisen.my.id/pencari2_ridwan_api/film_read.php");
      var data = response.data;
      if (data is String) data = jsonDecode(data);

      List allFilms = data is List ? data : [];
      // Logika Filter: Hanya tampilkan rating 4.5 ke atas
      setState(() {
        topFilms = allFilms.where((f) => double.parse(f['rating'].toString()) >= 4.5).toList();
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Film Rating Tertinggi")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: topFilms.length,
        itemBuilder: (context, index) {
          final film = topFilms[index];
          return ListTile(
            leading: const Icon(Icons.stars, color: Colors.orange),
            title: Text(film['title']),
            subtitle: Text("Rating: ${film['rating']}"),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailFilm(film: film))),
          );
        },
      ),
    );
  }
}