import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:wifi_scan/wifi_scan.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class WifiSetupHybridPage extends StatefulWidget {
  const WifiSetupHybridPage({super.key});

  @override
  State<WifiSetupHybridPage> createState() => _WifiSetupHybridPageState();
}

class _WifiSetupHybridPageState extends State<WifiSetupHybridPage> {
  List<WiFiAccessPoint> networks = [];
  String? selectedSsid;
  final TextEditingController passwordController = TextEditingController();
  bool isConnecting = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await askPermissions();
    await scanNetworks();
  }

  Future<void> askPermissions() async {
    if (await Permission.location.request().isGranted) {
      print("✅ Location permission granted");
    } else {
      print("❌ Location permission denied");
    }
  }

  Future<void> scanNetworks() async {
    final can = await WiFiScan.instance.canStartScan();
    if (can != CanStartScan.yes) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cannot scan: $can")),
      );
      return;
    }
    await WiFiScan.instance.startScan();
    final results = await WiFiScan.instance.getScannedResults();
    setState(() => networks = results);
  }

  Future<void> sendWifiConfigToEsp(String ssid, String password) async {
    try {
      final url = Uri.parse("http://192.168.4.1/connect"); // ESP AP IP
      final response = await http.post(
        url,
        body: {"ssid": ssid, "password": password},
      );

      if (response.statusCode == 200) {
        print("✅ WiFi config terkirim ke ESP");
      } else {
        print("❌ ESP gagal terima config: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error kirim WiFi ke ESP: $e");
    }
  }

  Future<void> connectToWifi(String ssid, String password) async {
    setState(() => isConnecting = true);

    try {
      await sendWifiConfigToEsp(ssid, password);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("wifi_done", true);

      if (mounted) {
        Navigator.pushReplacementNamed(context, "/login");
      }
    } catch (e) {
      print("❌ Error connect: $e");
    } finally {
      setState(() => isConnecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [Colors.grey.shade900, Colors.black]
              : [const Color(0xFF89F7FE), const Color(0xFF66A6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Setup WiFi ESP32"),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: scanNetworks,
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: networks.isEmpty
                  ? Center(
                child: Text(
                  "🔍 Tidak ada jaringan ditemukan",
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onBackground,
                    fontSize: 16,
                  ),
                ),
              )
                  : ListView.builder(
                itemCount: networks.length,
                itemBuilder: (context, i) {
                  final net = networks[i];
                  final isSelected = selectedSsid == net.ssid;
                  return Card(
                    color: theme.cardColor,
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: Icon(
                        Icons.wifi,
                        color: isSelected
                            ? Colors.greenAccent
                            : theme.colorScheme.primary,
                      ),
                      title: Text(
                        net.ssid,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text("Signal: ${net.level}",
                          style: theme.textTheme.bodySmall),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                      onTap: () {
                        setState(() => selectedSsid = net.ssid);
                      },
                    ),
                  );
                },
              ),
            ),
            if (selectedSsid != null) ...[
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: theme.cardColor.withOpacity(0.95),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "SSID dipilih: $selectedSsid",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: "Password WiFi",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isConnecting
                            ? null
                            : () => connectToWifi(
                          selectedSsid!,
                          passwordController.text,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                        ),
                        icon: isConnecting
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(Icons.wifi, color: Colors.white),
                        label: Text(
                          isConnecting
                              ? "Menghubungkan..."
                              : "Hubungkan WiFi",
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
