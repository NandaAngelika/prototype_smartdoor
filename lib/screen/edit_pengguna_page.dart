import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditPenggunaPage extends StatefulWidget {
  final String idPengguna;
  final String nama;
  final String email;
  final String role;

  const EditPenggunaPage({
    super.key,
    required this.idPengguna,
    required this.nama,
    required this.email,
    required this.role,
  });

  @override
  State<EditPenggunaPage> createState() => _EditPenggunaPageState();
}

class _EditPenggunaPageState extends State<EditPenggunaPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController namaController;
  late TextEditingController emailController;
  late TextEditingController roleController;

  final String updateUrl = "http://192.168.1.8/flutter_api/update_user.php";

  @override
  void initState() {
    super.initState();
    namaController = TextEditingController(text: widget.nama);
    emailController = TextEditingController(text: widget.email);
    roleController = TextEditingController(text: widget.role);
  }

  Future<void> updateUser() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final resp = await http.post(
        Uri.parse(updateUrl),
        body: {
          "id_pengguna": widget.idPengguna,
          "nama": namaController.text,
          "email": emailController.text,
          "role": roleController.text,
        },
      );

      Map<String, dynamic> jsonResp;
      try {
        jsonResp = jsonDecode(resp.body);
      } catch (_) {
        jsonResp = {"status": "error", "message": resp.body.isNotEmpty ? resp.body : "Respons server kosong"};
      }

      if (jsonResp['status'] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Pengguna berhasil diperbarui")),
        );
        Navigator.pop(context, true); // kembali ke daftar & refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("⚠️ Gagal update: ${jsonResp['message']}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Error koneksi: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Pengguna")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(labelText: "Nama"),
                validator: (val) => val!.isEmpty ? "Nama wajib diisi" : null,
              ),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email"),
                validator: (val) => val!.isEmpty ? "Email wajib diisi" : null,
              ),
              TextFormField(
                controller: roleController,
                decoration: const InputDecoration(labelText: "Role"),
                validator: (val) => val!.isEmpty ? "Role wajib diisi" : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: updateUser,
                child: const Text("Simpan"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
