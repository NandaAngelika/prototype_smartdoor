import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../service/api_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthProvider with ChangeNotifier {
  String? id;
  String? username;
  String? email;
  bool isLoading = false;

  Future<bool> login(String emailInput, String password) async {
    isLoading = true; notifyListeners();

    // Ambil FCM token
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
      print("📱 FCM Token: $fcmToken");
    } catch (e) {
      print("⚠️ Gagal ambil FCM token: $e");
    }

    final res = await ApiService.login(emailInput, password, fcmToken: fcmToken);
    isLoading = false;

    if (res["success"] == true) {
      id = res["id"]?.toString();
      username = res["username"]?.toString();
      email = res["email"]?.toString();
      final sp = await SharedPreferences.getInstance();
      await sp.setString("user_id", id!);
      await sp.setString("username", username!);
      await sp.setString("email", email!);
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<bool> register(String username, String email, String password) async {
    isLoading = true; notifyListeners();
    final res = await ApiService.register(username, email, password);
    isLoading = false;
    notifyListeners();
    return res["success"] == true;
  }

  Future<void> loadFromPrefs() async {
    final sp = await SharedPreferences.getInstance();
    id = sp.getString("user_id");
    username = sp.getString("username");
    email = sp.getString("email");
    notifyListeners();
  }

  Future<bool> updateProfile(String idInput, String newUsername, String newEmail, {String? newPassword}) async {
    final res = await ApiService.updateProfile(idInput, newUsername, newEmail, password: newPassword);
    if (res["success"] == true) {
      id = idInput;
      username = res["data"]?["username"] ?? newUsername;
      email = res["data"]?["email"] ?? newEmail;
      final sp = await SharedPreferences.getInstance();
      await sp.setString("username", username!);
      await sp.setString("email", email!);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove("user_id");
    await sp.remove("username");
    await sp.remove("email");
    id = username = email = null;
    notifyListeners();
  }
}
