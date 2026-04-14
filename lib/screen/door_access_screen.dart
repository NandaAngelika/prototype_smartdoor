import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'daftar_pengguna.dart';
import 'tambah_pengguna.dart';

class DoorAccessScreen extends StatefulWidget {
  const DoorAccessScreen({super.key});

  @override
  State<DoorAccessScreen> createState() => _DoorAccessScreenState();
}

class _DoorAccessScreenState extends State<DoorAccessScreen> {
  bool isDoorOpen = false;
  final String espIp = "192.168.1.10"; // IP ESP kontrol

  Future<void> getDoorStatus() async {
    try {
      final url = Uri.parse("http://$espIp/door_status");
      final response = await http.get(url).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final status = response.body.trim();
        setState(() {
          isDoorOpen = (status == "1");
        });
      }
    } catch (e) {
      debugPrint("Gagal ambil status pintu: $e");
    }
  }

  Future<void> toggleDoor() async {
    final int newState = isDoorOpen ? 0 : 1;
    try {
      final url = Uri.parse("http://$espIp/relay_manual?state=$newState");
      final response = await http.get(url).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        setState(() {
          isDoorOpen = !isDoorOpen;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
            Text(isDoorOpen ? "✅ Pintu Terbuka" : "🔒 Pintu Tertutup"),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal mengubah status pintu")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    getDoorStatus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.colorScheme.primary,
        title: Text(
          "Door Access",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onPrimary,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              color: theme.colorScheme.onPrimary),
          onPressed: () => Navigator.pop(context),
          tooltip: "Kembali",
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            _menuTile(
              icon: Icons.person_add_alt_1,
              title: "Tambah Pengguna",
              subtitle: "Registrasi pengguna baru",
              color1: theme.colorScheme.primaryContainer,
              color2: theme.colorScheme.primary,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TambahPenggunaPage()),
              ),
            ),
            const SizedBox(height: 16),
            _menuTile(
              icon: Icons.groups,
              title: "Daftar Pengguna",
              subtitle: "Lihat semua pengguna terdaftar",
              color1: theme.colorScheme.secondaryContainer,
              color2: theme.colorScheme.secondary,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DaftarPenggunaPage()),
              ),
            ),
            const SizedBox(height: 24),

            // ==== TOGGLE PINTU ====
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDoorOpen
                      ? [Colors.greenAccent.shade200, Colors.green.shade600]
                      : [Colors.redAccent.shade200, Colors.red.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color:
                    (isDoorOpen ? Colors.green : Colors.red).withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(3, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    isDoorOpen ? "Pintu Terbuka" : "Pintu Tertutup",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Toggle + teks kiri-kanan
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Tutup",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),

                      GestureDetector(
                        onTap: toggleDoor,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          width: 100,
                          height: 46,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isDoorOpen
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                              width: 2.5,
                            ),
                          ),
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 300),
                            alignment: isDoorOpen
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isDoorOpen
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(2, 3),
                                  )
                                ],
                              ),
                              child: Icon(
                                isDoorOpen ? Icons.lock_open : Icons.lock,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),
                      Text(
                        "Buka",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  Icon(
                    isDoorOpen ? Icons.door_front_door : Icons.door_back_door,
                    size: 60,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color1,
    required Color color2,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color1, color2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: color1.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(3, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 42, color: Colors.white),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white70, size: 18),
          ],
        ),
      ),
    );
  }
}
