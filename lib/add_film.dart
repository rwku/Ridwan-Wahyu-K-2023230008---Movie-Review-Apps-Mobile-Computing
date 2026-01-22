import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AddFilm extends StatefulWidget {
  const AddFilm({super.key});

  @override
  State<AddFilm> createState() => _AddFilmState();
}

class _AddFilmState extends State<AddFilm> {
  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final genreController = TextEditingController();
  final ratingController = TextEditingController();
  final descController = TextEditingController();
  final urlController = TextEditingController();

  File? _localFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _localFile = File(pickedFile.path);
        urlController.clear(); // Jika pilih file, hapus input URL
      });
    }
  }

  Future<void> _submitFilm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_localFile != null && !await _localFile!.exists()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File gambar tidak ditemukan, silakan pilih ulang")),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      dynamic posterData;
      if (_localFile != null) {
        // Menggunakan MultipartFile dari path yang valid
        posterData = await MultipartFile.fromFile(
          _localFile!.path,
          filename: _localFile!.path.split('/').last,
        );
      } else {
        posterData = urlController.text;
      }

      FormData formData = FormData.fromMap({
        "title": titleController.text,
        "genre": genreController.text,
        "rating": ratingController.text,
        "description": descController.text,
        "poster": posterData,
      });

      await Dio().post(
        "https://pencarijawabankaisen.my.id/pencari2_ridwan_api/film_create.php",
        data: formData,
      );

      Navigator.pop(context, true);
    } catch (e) {
      print("Error Detail: $e");
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal mengunggah data")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Film Baru")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Preview & Pick Image
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150, width: double.infinity,
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(10)),
                  child: _localFile != null
                      ? Image.file(_localFile!, fit: BoxFit.cover)
                      : const Center(child: Icon(Icons.add_a_photo, size: 40)),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(controller: urlController, decoration: const InputDecoration(labelText: "Atau masukkan URL Poster")),

              const Divider(height: 30),

              TextFormField(controller: titleController, decoration: const InputDecoration(labelText: "Judul Film"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
              const SizedBox(height: 10),

              // TEXTFIELD TAMBAHAN: GENRE
              TextFormField(controller: genreController, decoration: const InputDecoration(labelText: "Genre (Action, Drama, dll)"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
              const SizedBox(height: 10),

              // TEXTFIELD TAMBAHAN: RATING
              TextFormField(
                  controller: ratingController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Rating (Contoh: 4.5)", prefixIcon: Icon(Icons.star, color: Colors.orange)),
                  validator: (v) => v!.isEmpty ? "Wajib diisi" : null
              ),
              const SizedBox(height: 10),

              TextFormField(controller: descController, maxLines: 3, decoration: const InputDecoration(labelText: "Deskripsi")),
              const SizedBox(height: 30),

              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(onPressed: _submitFilm, child: const Text("Simpan Film"))
            ],
          ),
        ),
      ),
    );
  }
}