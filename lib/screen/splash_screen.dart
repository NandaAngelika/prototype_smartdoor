import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../provider/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), _checkRoute);
  }

  Future<void> _checkRoute() async {
    final prefs = await SharedPreferences.getInstance();
    final wifiDone = prefs.getBool("wifi_done") ?? false;

    if (!wifiDone) {
      Navigator.pushReplacementNamed(context, '/wifi_setup');
      return;
    }

    // ✅ Validasi ke ESP dulu
    final ok = await _checkEspStatus();
    if (!ok) {
      await prefs.remove("wifi_done"); // reset flag
      Navigator.pushReplacementNamed(context, '/wifi_setup');
      return;
    }

    // ✅ Kalau ESP oke, lanjut ke login
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.loadFromPrefs();

    if (auth.id != null) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Future<bool> _checkEspStatus() async {
    try {
      final resp = await http
          .get(Uri.parse("http://192.168.1.10/status"))
          .timeout(const Duration(seconds: 3));
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/logo.png', width: 140, height: 140),
            const SizedBox(height: 16),
            Text(
              'SmartDoor',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            )
          ],
        ),
      ),
    );
  }
}
