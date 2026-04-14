import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static String baseUrl = "http://192.168.1.8/flutter_api";
  static Duration _timeout = Duration(seconds: 10);

  static Future<Map<String, dynamic>> post(String path, Map<String, String> body) async {
    final uri = Uri.parse("$baseUrl/$path");
    final resp = await http.post(uri, body: body).timeout(_timeout);
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> register(String username, String email, String password) =>
      post("register.php", {"username": username, "email": email, "password": password});

  static Future<Map<String, dynamic>> login(String email, String password, {String? fcmToken}) {
    final body = {"email": email, "password": password};
    if (fcmToken != null) body["fcm_token"] = fcmToken;
    return post("login.php", body);
  }

  static Future<Map<String, dynamic>?> getProfile(String id) async {
    try {
      final uri = Uri.parse("$baseUrl/get_profile.php?id=$id");
      final resp = await http.get(uri).timeout(_timeout);
      final json = jsonDecode(resp.body);
      if (json is Map && json["status"] == true) return json["data"];
    } catch (e) {
      print("❌ getProfile error: $e");
    }
    return null;
  }

  static Future<Map<String, dynamic>> updateProfile(String id, String username, String email, {String? password}) {
    final body = {"id": id, "username": username, "email": email};
    if (password != null && password.isNotEmpty) body["password"] = password;
    return post("update_profile.php", body);
  }

  static Future<Map<String, dynamic>> tambahPengguna(String nama, String email, String role) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api_pengguna.php"),
        body: {"nama": nama, "email": email, "role": role},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"status": "error", "message": "Server error: ${response.statusCode}"};
      }
    } catch (e) {
      print("❌ tambahPengguna error: $e");
      return {"status": "error", "message": e.toString()};
    }
  }
}
