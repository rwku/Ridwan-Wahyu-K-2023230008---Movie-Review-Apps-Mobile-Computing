import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DetailFilm extends StatefulWidget {
  final Map film;
  const DetailFilm({Key? key, required this.film}) : super(key: key);

  @override
  State<DetailFilm> createState() => _DetailFilmState();
}

class _DetailFilmState extends State<DetailFilm> {

  String? currentUserId;

  List reviews = [];
  final Dio dio = Dio();
  bool loading = true;
  final TextEditingController _commentController = TextEditingController();
  String _selectedRating = "5";

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
    getReviews();
  }

  Future<void> _loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentUserId = prefs.getString('id');
    });
  }

  // READ
  Future<void> getReviews() async {
    try {
      final response = await dio.get(
        "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/review_read.php",
        queryParameters: {"film_id": widget.film['id'].toString()},
      );
      var result = response.data;
      if (result is String) result = jsonDecode(result);
      setState(() {
        reviews = result is List ? result : [];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  // CREATE
  Future<void> _addReview() async {
    try {
      // Mengambil ID User dari session (dummy: "1" jika belum ada login)
      final prefs = await SharedPreferences.getInstance();
      String userId = prefs.getString('id') ?? "1";

      await dio.post(
        "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/review_create.php",
        data: {
          "user_id": userId,
          "film_id": widget.film['id'].toString(),
          "rating": _selectedRating,
          "comment": _commentController.text,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      _commentController.clear();
      getReviews();
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Review berhasil dikirim")),
      );
    } catch (e) {
      debugPrint("Gagal tambah review: $e");
    }
  }

  // DELETE
  Future<void> _deleteReview(String id) async {
    await dio.post(
      "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/review_delete.php",
      data: {"id": id},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    getReviews();
  }

  //  DIALOG FORM (Untuk Create/Update)
  void _showReviewDialog({String? reviewId, String? oldComment, String? oldRating}) {
    if (reviewId != null) {
      _commentController.text = oldComment!;
      _selectedRating = oldRating!;
    } else {
      _commentController.clear();
      _selectedRating = "5";
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(reviewId == null ? "Tambah Review" : "Edit Review"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedRating,
              items: ["1", "2", "3", "4", "5"].map((r) =>
                  DropdownMenuItem(value: r, child: Text("Bintang $r"))
              ).toList(),
              onChanged: (val) => _selectedRating = val!,
              decoration: const InputDecoration(labelText: "Rating"),
            ),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(labelText: "Komentar"),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
              onPressed: reviewId == null ? _addReview : () async {
                // Fungsi Update singkat
                await dio.post(
                  "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/review_update.php",
                  data: {"id": reviewId, "rating": _selectedRating, "comment": _commentController.text},
                  options: Options(contentType: Headers.formUrlEncodedContentType),
                );
                getReviews();
                Navigator.pop(context);
              },
              child: const Text("Simpan")
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.film['title'] ?? 'Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.film['genre'] ?? '-', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text(widget.film['title'] ?? 'Tanpa Judul', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(widget.film['description'] ?? 'Tidak ada deskripsi.'),
            const SizedBox(height: 10),
            Text("⭐ Rating Film: ${widget.film['rating'] ?? '0'}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const Divider(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Review Film", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () => _showReviewDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text("Tulis"),
                )
              ],
            ),
            const SizedBox(height: 10),
            loading
                ? const Center(child: CircularProgressIndicator())
                : reviews.isEmpty
                ? const Text("Belum ada review.")
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                final item = reviews[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(item['name']?.toString() ?? 'Anonim'),
                    subtitle: Text("${item['comment']}\n⭐ ${item['rating']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                          onPressed: () => _showReviewDialog(
                              reviewId: item['id'].toString(),
                              oldComment: item['comment'],
                              oldRating: item['rating'].toString()
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () => _deleteReview(item['id'].toString()),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}