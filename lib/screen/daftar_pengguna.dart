import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'edit_pengguna_page.dart';

class DaftarPenggunaPage extends StatefulWidget {
  const DaftarPenggunaPage({super.key});

  @override
  State<DaftarPenggunaPage> createState() => _DaftarPenggunaPageState();
}

class _DaftarPenggunaPageState extends State<DaftarPenggunaPage> {
  List<Map<String, dynamic>> penggunaList = [];
  bool loading = true;

  final String apiUrl = "http://192.168.1.8/flutter_api/get_pengguna.php";
  final String hapusUrl = "http://192.168.1.8/flutter_api/hapus_pengguna.php";

  @override
  void initState() {
    super.initState();
    fetchPengguna();
  }

  Future<void> fetchPengguna() async {
    setState(() => loading = true);
    try {
      final resp = await http.get(Uri.parse(apiUrl));
      Map<String, dynamic> jsonResp;
      try {
        jsonResp = jsonDecode(resp.body);
      } catch (_) {
        jsonResp = {
          "status": "error",
          "message": resp.body.isNotEmpty ? resp.body : "Respons kosong"
        };
      }

      if (jsonResp['status'] == "success") {
        setState(() {
          penggunaList = List<Map<String, dynamic>>.from(jsonResp['data']);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("⚠️ Gagal ambil data: ${jsonResp['message']}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Koneksi gagal: $e")),
      );
    }
    setState(() => loading = false);
  }

  Future<void> hapusPengguna(String idPengguna) async {
    try {
      final resp = await http.post(
        Uri.parse(hapusUrl),
        body: {"id_pengguna": idPengguna},
      );

      Map<String, dynamic> jsonResp;
      try {
        jsonResp = jsonDecode(resp.body);
      } catch (_) {
        jsonResp = {
          "status": "error",
          "message": resp.body.isNotEmpty ? resp.body : "Respons kosong"
        };
      }

      if (jsonResp['status'] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Pengguna berhasil dihapus")),
        );
        fetchPengguna();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("⚠️ Gagal hapus: ${jsonResp['message']}")),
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        elevation: 2,
        backgroundColor: isDark
            ? Colors.blueGrey.shade900
            : Colors.blue.shade500,
        title: Text(
          "Daftar Pengguna",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: fetchPengguna,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : penggunaList.isEmpty
            ? Center(
          child: Text(
            "Belum ada pengguna",
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: theme.textTheme.bodyMedium?.color
                  ?.withOpacity(0.7),
            ),
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(18),
          itemCount: penggunaList.length,
          itemBuilder: (context, index) {
            final user = penggunaList[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                    Colors.blueGrey.shade900.withOpacity(0.85),
                    Colors.blueGrey.shade800.withOpacity(0.8),
                  ]
                      : [
                    Colors.blue.shade400,
                    Colors.blue.shade700,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.4)
                        : Colors.blue.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(3, 5),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar huruf pertama nama
                  CircleAvatar(
                    radius: 26,
                    backgroundColor:
                    isDark ? Colors.blueGrey.shade700 : Colors.white,
                    child: Text(
                      (user['nama'] ?? "-")
                          .toString()
                          .substring(0, 1)
                          .toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? Colors.white
                            : Colors.blue.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Info user
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user['nama'] ?? "-",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user['email'] ?? "-",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Role: ${user['role'] ?? "-"}",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tombol edit & hapus
                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit,
                            color: Colors.white),
                        tooltip: "Edit",
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditPenggunaPage(
                                idPengguna:
                                user['id_pengguna'].toString(),
                                nama: user['nama'] ?? "",
                                email: user['email'] ?? "",
                                role: user['role'] ?? "",
                              ),
                            ),
                          );
                          if (result == true) {
                            fetchPengguna();
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: Colors.redAccent),
                        tooltip: "Hapus",
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor:
                              theme.colorScheme.surface,
                              title: Text(
                                "Hapus Pengguna",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: theme
                                      .colorScheme.onSurface,
                                ),
                              ),
                              content: Text(
                                "Yakin ingin menghapus ${user['nama']}?",
                                style: GoogleFonts.poppins(
                                  color: theme
                                      .colorScheme.onSurface
                                      .withOpacity(0.8),
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context),
                                  child: const Text("Batal"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    hapusPengguna(
                                        user['id_pengguna']
                                            .toString());
                                  },
                                  child: const Text(
                                    "Hapus",
                                    style: TextStyle(
                                        color: Colors.redAccent),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
