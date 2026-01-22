import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';

class EditFilm extends StatefulWidget {
  final String id;
  const EditFilm({Key? key, required this.id}) : super(key: key);

  @override
  State<EditFilm> createState() => _EditFilmState();
}

class _EditFilmState extends State<EditFilm> {
  final _formKey = GlobalKey<FormState>();
  final Dio _dio = Dio();

  // Controller
  final titleC = TextEditingController();
  final genreC = TextEditingController();
  final ratingC = TextEditingController();
  final descC = TextEditingController();

  // File & Image Picker
  File? _localFile;
  String? _oldPosterUrl; // Untuk menampilkan gambar lama jika belum diganti
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _getData();
  }

  // --- AMBIL DATA AWAL ---
  Future<void> _getData() async {
    try {
      final response = await _dio.get(
        "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/film_read.php",
        queryParameters: {"id": widget.id},
      );

      final data = response.data is String ? jsonDecode(response.data) : response.data;

      // Ambil data film yang spesifik
      var filmData;
      if (data is List) {
        filmData = data.firstWhere((e) => e['id'].toString() == widget.id);
      } else {
        filmData = data;
      }

      setState(() {
        titleC.text = filmData['title']?.toString() ?? '';
        genreC.text = filmData['genre']?.toString() ?? '';
        ratingC.text = filmData['rating']?.toString() ?? '';
        descC.text = filmData['description']?.toString() ?? '';
        _oldPosterUrl = filmData['poster']; // Simpan nama file poster lama
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => _isLoading = false);
    }
  }

  // --- PILIH GAMBAR BARU ---
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _localFile = File(pickedFile.path);
      });
    }
  }

  // --- UPDATE DATA (POST MULTIPART) ---
  Future<void> _updateFilm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUploading = true);
    try {
      Map<String, dynamic> dataMap = {
        "id": widget.id,
        "title": titleC.text,
        "genre": genreC.text,
        "rating": ratingC.text,
        "description": descC.text,
      };

      // Jika ada file baru dipilih, masukkan ke FormData
      if (_localFile != null) {
        dataMap["poster"] = await MultipartFile.fromFile(
          _localFile!.path,
          filename: _localFile!.path.split('/').last,
        );
      }

      FormData formData = FormData.fromMap(dataMap);

      await _dio.post(
        "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/film_update.php",
        data: formData,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Film berhasil diperbarui")));
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint("Error Update: $e");
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal mengupdate data")));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Film")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Preview & Pick Image (Kombinasi Gambar Lama & Baru)
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200, width: double.infinity,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.grey.shade100
                  ),
                  child: _localFile != null
                      ? Image.file(_localFile!, fit: BoxFit.cover) // Tampilkan gambar baru
                      : (_oldPosterUrl != null && _oldPosterUrl != ""
                      ? Image.network( // Tampilkan gambar lama dari server
                    "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/uploads/posters/$_oldPosterUrl",
                    fit: BoxFit.cover,
                    errorBuilder: (context, e, s) => const Center(child: Icon(Icons.broken_image)),
                  )
                      : const Center(child: Icon(Icons.add_a_photo, size: 50, color: Colors.blue))),
                ),
              ),
              const SizedBox(height: 10),
              const Text("Ketuk gambar untuk mengganti poster", style: TextStyle(fontSize: 12, color: Colors.grey)),

              const Divider(height: 40),

              TextFormField(
                controller: titleC,
                decoration: const InputDecoration(labelText: "Judul Film", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: genreC,
                decoration: const InputDecoration(labelText: "Genre", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: ratingC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Rating", prefixIcon: Icon(Icons.star, color: Colors.orange), border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: descC,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Deskripsi", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 30),

              _isUploading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                    onPressed: _updateFilm,
                    child: const Text("SIMPAN PERUBAHAN", style: TextStyle(fontWeight: FontWeight.bold))
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}