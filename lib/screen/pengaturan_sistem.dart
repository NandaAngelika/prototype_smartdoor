import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../main.dart'; // buat akses themeNotifier

class PengaturanSistem extends StatefulWidget {
  const PengaturanSistem({super.key});

  @override
  State<PengaturanSistem> createState() => _PengaturanSistemState();
}

class _PengaturanSistemState extends State<PengaturanSistem> {
  bool _notifEnabled = true;
  bool _buzzerEnabled = true;
  bool _relayEnabled = true;
  bool _pirEnabled = true;
  double _buzzerDuration = 1.0;

  final String espBaseUrl = "http://192.168.1.10";
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadSettings();

    // 🔁 auto-refresh tiap 2 detik, konsep real-time kayak DoorAccess
    _refreshTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) _loadSettings();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final res = await http
          .get(Uri.parse("$espBaseUrl/status"))
          .timeout(const Duration(seconds: 3));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (!mounted) return;

        setState(() {
          _notifEnabled = data["notif"] == 1;
          _buzzerEnabled = data["buzzer"] == 1;
          _relayEnabled = data["relay"] == 1;
          _pirEnabled = data["pir"] == 1;
          _buzzerDuration = (data["buzzer_duration"] ?? 1).toDouble();
        });
      }
    } catch (e) {
      debugPrint("⚠️ Gagal ambil status ESP: $e");
    }
  }

  Future<void> _toggleSetting(String endpoint, bool value) async {
    try {
      final url = "$espBaseUrl/$endpoint?state=${value ? 1 : 0}";
      await http.get(Uri.parse(url)).timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint("⚠️ Gagal toggle $endpoint: $e");
    }
  }

  Future<void> _setBuzzerDuration(double seconds) async {
    try {
      final url = "$espBaseUrl/buzzer_duration?value=${seconds.toInt()}";
      await http.get(Uri.parse(url)).timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint("⚠️ Gagal set durasi buzzer: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text("Pengaturan Sistem")),
      body: ListView(
        children: [
          _buildSwitchTile(
            title: "Notifikasi",
            value: _notifEnabled,
            endpoint: "notif_manual",
          ),
          _buildSwitchTile(
            title: "Buzzer",
            value: _buzzerEnabled,
            endpoint: "buzzer",
          ),
          _buildBuzzerSlider(),
          _buildSwitchTile(
            title: "Relay Pintu Manual",
            value: _relayEnabled,
            endpoint: "relay_manual",
          ),
          _buildSwitchTile(
            title: "PIR Sensor",
            value: _pirEnabled,
            endpoint: "pir_control",
          ),
          _buildThemeToggle(isDark),
        ],
      ),
    );
  }

  // 🔹 Helper untuk switch
  Widget _buildSwitchTile({
    required String title,
    required bool value,
    required String endpoint,
  }) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: SwitchListTile(
        title: Text(title),
        subtitle: Text(value ? "ON" : "OFF"),
        value: value,
        onChanged: (val) {
          setState(() {
            switch (endpoint) {
              case "notif_manual":
                _notifEnabled = val;
                break;
              case "buzzer":
                _buzzerEnabled = val;
                break;
              case "relay_manual":
                _relayEnabled = val;
                break;
              case "pir_control":
                _pirEnabled = val;
                break;
            }
          });
          _toggleSetting(endpoint, val);
        },
      ),
    );
  }

  // 🔹 Slider untuk durasi buzzer
  Widget _buildBuzzerSlider() {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Column(
        children: [
          ListTile(
            title: const Text("Durasi Buzzer (detik)"),
            subtitle: Text("${_buzzerDuration.toStringAsFixed(1)} s"),
          ),
          Slider(
            min: 0.5,
            max: 5,
            divisions: 9,
            value: _buzzerDuration,
            label: "${_buzzerDuration.toStringAsFixed(1)} s",
            onChanged: (val) {
              setState(() => _buzzerDuration = val);
            },
            onChangeEnd: (val) => _setBuzzerDuration(val),
          ),
        ],
      ),
    );
  }

  // 🔹 Toggle Mode Gelap
  Widget _buildThemeToggle(bool isDark) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: ListTile(
        leading: Icon(
          isDark ? Icons.dark_mode : Icons.light_mode,
          color: isDark ? Colors.amber : Colors.blue,
        ),
        title: const Text("Mode Gelap"),
        subtitle: Text(isDark ? "Aktif" : "Nonaktif"),
        trailing: Switch(
          value: isDark,
          onChanged: (_) {
            themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
          },
        ),
      ),
    );
  }
}
