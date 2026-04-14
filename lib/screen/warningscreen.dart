import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WarningScreen extends StatefulWidget {
  const WarningScreen({super.key});

  @override
  State<WarningScreen> createState() => _WarningScreenState();
}

class _WarningScreenState extends State<WarningScreen> {
  List<Map<String, dynamic>> _warnings = [];
  bool _loading = true;
  final String warningApiUrl = "http://192.168.1.8/flutter_api/get_warning.php";

  @override
  void initState() {
    super.initState();
    _fetchWarnings();
  }

  Future<void> _fetchWarnings() async {
    setState(() => _loading = true);
    try {
      final response = await http.get(Uri.parse(warningApiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final warnings = data['data'] as List<dynamic>? ?? [];
        setState(() {
          _warnings = warnings
              .map((e) => {
            "id": e['id'],
            "foto": e['foto'] ?? "",
            "timestamp": e['timestamp'] ?? "-",
          })
              .toList();
        });
      }
    } catch (e) {
      debugPrint("⚠️ Error fetch warnings: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  String _formatTimestamp(String ts) {
    try {
      final dt = DateTime.parse(ts);
      return "${dt.day}/${dt.month}/${dt.year} "
          "${dt.hour.toString().padLeft(2, '0')}:"
          "${dt.minute.toString().padLeft(2, '0')}:"
          "${dt.second.toString().padLeft(2, '0')}";
    } catch (_) {
      return ts;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Scaffold(
      backgroundColor: color.background,
      appBar: AppBar(
        title: const Text("⚠️ Peringatan Gerakan Mencurigakan"),
        centerTitle: true,
        backgroundColor: color.errorContainer.withOpacity(0.9),
        foregroundColor: color.onErrorContainer,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _warnings.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_user,
                size: 64, color: color.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              "Tidak ada pergerakan mencurigakan",
              style: TextStyle(
                color: color.onSurfaceVariant,
                fontSize: 16,
              ),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _fetchWarnings,
        color: color.primary,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: _warnings.length,
          itemBuilder: (context, index) {
            final w = _warnings[index];
            return Card(
              color: theme.cardColor,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              margin: const EdgeInsets.symmetric(
                  vertical: 8, horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (w['foto'].isNotEmpty)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: Image.memory(
                        base64Decode(w['foto']),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 200,
                      ),
                    ),
                  ListTile(
                    leading: Icon(Icons.warning_rounded,
                        color: color.error),
                    title: Text(
                      "Alert #${w['id']}",
                      style: TextStyle(
                        color: color.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Icon(Icons.access_time,
                            size: 16, color: color.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          _formatTimestamp(w['timestamp']),
                          style: TextStyle(
                            color: color.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
