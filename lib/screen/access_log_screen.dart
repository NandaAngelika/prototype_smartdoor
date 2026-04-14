import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'live_cctv_screen.dart';
import 'warningscreen.dart';

class AccessLogScreen extends StatefulWidget {
  const AccessLogScreen({super.key});

  @override
  State<AccessLogScreen> createState() => _AccessLogScreenState();
}

class _AccessLogScreenState extends State<AccessLogScreen> {
  List<Map<String, dynamic>> _logs = [];
  bool _loading = false;
  Timer? _timer;

  final String apiUrl = "http://192.168.1.8/flutter_api/get_access_log.php";
  final String deleteUrl = "http://192.168.1.8/flutter_api/delete_log.php";
  final String espUrl = "http://192.168.1.10/status";

  bool _led = false;
  bool _relay = false;
  bool _pirEnabled = false;
  String _mode = "AUTH";

  @override
  void initState() {
    super.initState();
    _fetchAll();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchAll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchAll() async {
    await Future.wait([_fetchLogs(), _fetchEspStatus()]);
  }

  Future<void> _fetchLogs() async {
    setState(() => _loading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final logs = data['data'] as List<dynamic>? ?? [];
        setState(() {
          _logs = logs.map((e) => {
            "id": e['id'],
            "user": e['user'] ?? "-",
            "role": e['role'] ?? "-",
            "timestamp": e['timestamp'] ?? "-"
          }).toList();
        });
      }
    } catch (e) {
      debugPrint("⚠️ Error fetch logs: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _fetchEspStatus() async {
    try {
      final response = await http.get(Uri.parse(espUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _led = data['led'] ?? false;
          _relay = data['relay'] ?? false;
          _mode = data['mode'] ?? "AUTH";
          _pirEnabled = data['pir'] ?? false; // ✅ ambil status PIR
        });
      }
    } catch (e) {
      debugPrint("⚠️ Error fetch ESP status: $e");
    }
  }

  Future<void> _deleteLog(String id) async {
    try {
      final response = await http.post(
        Uri.parse(deleteUrl),
        body: {"id": id},
      );
      if (response.statusCode == 200) {
        setState(() {
          _logs.removeWhere((log) => log['id'] == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🗑️ Log berhasil dihapus")),
        );
      }
    } catch (e) {
      debugPrint("⚠️ Gagal hapus log: $e");
    }
  }

  Future<void> _deleteAllLogs() async {
    try {
      final response = await http.post(Uri.parse(deleteUrl), body: {"all": "1"});
      if (response.statusCode == 200) {
        setState(() => _logs.clear());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🧹 Semua log dihapus")),
        );
      }
    } catch (e) {
      debugPrint("⚠️ Gagal hapus semua log: $e");
    }
  }

  String _formatTimestamp(String ts) {
    try {
      final dt = DateTime.parse(ts);
      return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')} "
          "${dt.day}/${dt.month}/${dt.year}";
    } catch (_) {
      return ts;
    }
  }

  Widget _buildStatusCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Color? color,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color ?? Colors.blue, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Monitoring Akses Iris"),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchAll),
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.red),
            tooltip: "Hapus Semua Log",
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Konfirmasi"),
                  content: const Text("Hapus semua log akses?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _deleteAllLogs();
                      },
                      child: const Text("Hapus"),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam, color: Colors.green),
            tooltip: "Live CCTV",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LiveCctvScreen(streamUrl: "http://192.168.1.10/stream"),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.warning, color: Colors.orange),
            tooltip: "Gerakan Mencurigakan",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WarningScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchAll,
        child: ListView(
          children: [
            _buildStatusCard(
              icon: Icons.sensors,
              title: "Status TOF Sensor",
              subtitle: _led ? "🚶 Ada orang di dekat pintu" : "✅ Tidak ada orang",
              color: _led ? Colors.orange : Colors.green,
            ),
            _buildStatusCard(
              icon: Icons.sensors, // ikon umum untuk sensor
              title: "Status PIR Sensor",
              subtitle: _pirEnabled ? "🟢 PIR Aktif - memantau gerakan" : "⚪ PIR Nonaktif",
              color: _pirEnabled ? Colors.green : Colors.grey,
            ),
            _buildStatusCard(
              icon: Icons.meeting_room,
              title: "Status Pintu",
              subtitle: _relay ? "🔓 Pintu terbuka" : "🔒 Pintu tertutup",
              color: _relay ? Colors.green : Colors.red,
            ),
            _buildStatusCard(
              icon: Icons.settings_remote,
              title: "Mode ESP",
              subtitle: _mode,
              color: Colors.blue,
            ),
            const Divider(thickness: 1),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                "Riwayat Akses",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            ..._logs.map((log) => Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.teal,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(log['user']),
                subtitle: Text("${log['role']} • ${_formatTimestamp(log['timestamp'])}"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteLog(log['id']),
                ),
              ),
            )),
            if (_loading && _logs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
