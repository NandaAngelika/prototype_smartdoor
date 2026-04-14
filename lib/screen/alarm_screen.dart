import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AlarmScreen extends StatefulWidget {
  @override
  _AlarmScreenState createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  String status = "OFF"; // default buzzer mati
  final String espIp = "192.168.1.10"; // ganti dengan IP ESP kamu

  Future<void> _toggleBuzzer(bool turnOn) async {
    final url = Uri.parse("http://$espIp/buzzer?state=${turnOn ? '1' : '0'}");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          status = turnOn ? "ON" : "OFF";
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Buzzer ${turnOn ? 'ON' : 'OFF'}")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal mengubah status buzzer (HTTP ${response.statusCode})")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isOn = status == "ON";

    return Scaffold(
      appBar: AppBar(
        title: Text("Alarm Control"),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Status Buzzer: $status",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isOn ? Colors.red : Colors.green,
              ),
            ),
            SizedBox(height: 30),
            ElevatedButton.icon(
              icon: Icon(Icons.volume_up),
              label: Text("ON"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ),
              onPressed: () => _toggleBuzzer(true),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(Icons.volume_off),
              label: Text("OFF"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ),
              onPressed: () => _toggleBuzzer(false),
            ),
          ],
        ),
      ),
    );
  }
}
