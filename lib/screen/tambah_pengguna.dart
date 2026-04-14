import 'dart:typed_data';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dashboard_screen.dart';
import '../main.dart'; // supaya bisa akses themeNotifier

class TambahPenggunaPage extends StatefulWidget {
  TambahPenggunaPage({super.key});

  @override
  State<TambahPenggunaPage> createState() => _TambahPenggunaPageState();
}

class _TambahPenggunaPageState extends State<TambahPenggunaPage> {
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();

  List<Uint8List> capturedImages = [];
  Set<int> selectedIndexes = {};
  bool selectionMode = false;

  bool loading = false;
  bool waitingForTOF = false;
  bool registerModeActive = false;

  AudioPlayer audioPlayer = AudioPlayer();
  final String espCameraIp = "192.168.1.10";

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _roleCtrl.dispose();
    super.dispose();
  }

  Future<void> playDing() async {
    try {
      await audioPlayer.play(AssetSource('sounds/ding.mp3'));
    } catch (e) {
      debugPrint("⚠️ Gagal play ding: $e");
    }
  }

  Future<void> setEspModeRegister() async {
    if (capturedImages.length >= 5) return;
    try {
      final resp = await http.get(Uri.parse("http://$espCameraIp/set_mode?mode=register"));
      if (resp.statusCode == 200) {
        setState(() => registerModeActive = true);
        _showSnack("🔔 Mode REGISTER aktif, tunggu TOF...");
        await playDing();
        startAutoCapture();
      } else {
        _showSnack("⚠️ Gagal masuk mode registrasi (HTTP ${resp.statusCode})");
      }
    } catch (e) {
      _showSnack("⚠️ Tidak bisa terhubung ke ESP Kamera");
    }
  }

  void startAutoCapture() {
    if (waitingForTOF || capturedImages.length >= 5) return;
    waitingForTOF = true;
    setState(() => loading = true);

    Timer.periodic(const Duration(milliseconds: 500), (timer) async {
      if (capturedImages.length >= 5) {
        timer.cancel();
        waitingForTOF = false;
        setState(() {
          loading = false;
          registerModeActive = false;
        });
        return;
      }

      try {
        final resp = await http.get(Uri.parse("http://$espCameraIp/status"));
        if (resp.statusCode == 200 && resp.body.contains('"capture_ready":true')) {
          timer.cancel();
          await captureBatchFromCamera();
          waitingForTOF = false;
          setState(() {
            loading = false;
            registerModeActive = false;
          });
        }
      } catch (_) {}
    });
  }

  Future<void> captureBatchFromCamera() async {
    if (capturedImages.length >= 5) return;
    setState(() => loading = true);

    try {
      int fotosToCapture = 5 - capturedImages.length;
      for (int i = 0; i < fotosToCapture; i++) {
        if (capturedImages.length >= 5) break;

        final resp = await http.get(Uri.parse("http://$espCameraIp/capture_register"));
        if (resp.statusCode == 200) {
          final data = jsonDecode(utf8.decode(resp.bodyBytes));
          final String imgBase64 = data['foto_iris'];
          final Uint8List imgBytes = base64Decode(imgBase64);

          setState(() {
            if (capturedImages.length < 5) {
              capturedImages.add(imgBytes);
            }
          });
        }
        await Future.delayed(const Duration(milliseconds: 150));
      }

      if (capturedImages.isNotEmpty) await playDing();
    } catch (e) {
      debugPrint("⚠️ Gagal capture kamera: $e");
    }
    setState(() => loading = false);
  }

  Future<void> submitToFlask() async {
    if (capturedImages.length != 5) {
      _showSnack("Lengkapi 5 foto iris terlebih dahulu");
      return;
    }

    setState(() => loading = true);

    try {
      List<String> base64Imgs = capturedImages.map((img) => base64Encode(img)).toList();
      final resp = await http.post(
        Uri.parse("http://192.168.1.8:5000/register_user"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nama": _namaCtrl.text,
          "email": _emailCtrl.text,
          "role": _roleCtrl.text,
          "foto_iris_list": base64Imgs,
        }),
      );

      if (resp.statusCode == 200) {
        await playDing();
        _showSnack("✅ Pengguna berhasil disimpan");
        await http.get(Uri.parse("http://$espCameraIp/set_mode?mode=auth"));
        Future.delayed(const Duration(milliseconds: 500), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => DashboardScreen()),
          );
        });
      } else {
        _showSnack("⚠️ Gagal menyimpan (HTTP ${resp.statusCode})");
      }
    } catch (e) {
      _showSnack("⚠️ Tidak bisa terhubung ke server Flask");
    }

    setState(() => loading = false);
  }

  void resetCapture() {
    setState(() {
      capturedImages.clear();
      selectedIndexes.clear();
      selectionMode = false;
      waitingForTOF = false;
      registerModeActive = false;
    });
    http.get(Uri.parse("http://$espCameraIp/reset"));
  }

  void deleteSelected() {
    setState(() {
      capturedImages = [
        for (int i = 0; i < capturedImages.length; i++)
          if (!selectedIndexes.contains(i)) capturedImages[i]
      ];
      selectedIndexes.clear();
      selectionMode = false;
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.colorScheme.primary,
        title: Text(
          selectionMode
              ? "${selectedIndexes.length} foto dipilih"
              : "Tambah Pengguna",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          if (selectionMode)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.white),
              onPressed: deleteSelected,
            ),
          IconButton(
            icon: Icon(
              isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              color: Colors.white,
            ),
            tooltip: isDark ? "Light Mode" : "Dark Mode",
            onPressed: () {
              themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: theme.cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _textField(_namaCtrl, "Nama Lengkap", Icons.person, theme),
                      const SizedBox(height: 12),
                      _textField(_emailCtrl, "Email", Icons.email, theme),
                      const SizedBox(height: 12),
                      _textField(_roleCtrl, "Role / Hak Akses", Icons.security, theme),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Foto Iris (${capturedImages.length}/5)",
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: capturedImages.length,
                  itemBuilder: (_, index) {
                    final isSelected = selectedIndexes.contains(index);
                    return GestureDetector(
                      onLongPress: () {
                        setState(() {
                          selectionMode = true;
                          selectedIndexes.add(index);
                        });
                      },
                      onTap: () {
                        if (selectionMode) {
                          setState(() {
                            if (isSelected) {
                              selectedIndexes.remove(index);
                              if (selectedIndexes.isEmpty) selectionMode = false;
                            } else {
                              selectedIndexes.add(index);
                            }
                          });
                        }
                      },
                      child: Stack(
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.memory(
                                capturedImages[index],
                                fit: BoxFit.cover,
                                width: 100,
                                height: 100,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.check, color: Colors.white, size: 40),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _button(Icons.restart_alt, "Reset", resetCapture,
                          theme.colorScheme.secondary, theme),
                      _button(Icons.save, "Simpan", submitToFlask,
                          capturedImages.length == 5
                              ? Colors.green
                              : theme.disabledColor,
                          theme),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _button(Icons.camera, "Ambil Foto (REGISTER)", setEspModeRegister,
                      (capturedImages.length < 5 && !registerModeActive)
                          ? Colors.orange
                          : theme.disabledColor,
                      theme,
                      fullWidth: true),
                ],
              ),
              if (loading) ...[
                const SizedBox(height: 18),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _textField(TextEditingController ctrl, String label, IconData icon, ThemeData theme) {
    return TextField(
      controller: ctrl,
      style: GoogleFonts.poppins(fontSize: 14, color: theme.colorScheme.onSurface),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: theme.colorScheme.primary),
        labelText: label,
        labelStyle: GoogleFonts.poppins(fontSize: 14, color: theme.colorScheme.onSurface),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: theme.inputDecorationTheme.fillColor ?? theme.cardColor.withOpacity(0.1),
      ),
    );
  }

  Widget _button(IconData icon, String text, VoidCallback? onPressed, Color color, ThemeData theme,
      {bool fullWidth = false}) {
    return SizedBox(
      width: fullWidth ? double.infinity : 150,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          text,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 2,
        ),
      ),
    );
  }
}
