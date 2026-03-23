import 'dart:convert';
import 'dart:math';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl =
      "https://script.google.com/macros/s/AKfycbzMFSDq56_l0HTlKVFLNVsVMrX0w-k8xWlFNBHMax9zNiMubPQ_AX5iAeznOXkikPt_jw/exec";

  // 🔑 DEVICE ID
  static Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();

    String? savedId = prefs.getString("device_id");
    if (savedId != null) return savedId;

    final deviceInfo = DeviceInfoPlugin();
    String id = "";

    if (Platform.isAndroid) {
      final info = await deviceInfo.androidInfo;
      id = info.id;
    } else if (Platform.isIOS) {
      final info = await deviceInfo.iosInfo;
      id = info.identifierForVendor ?? "";
    }

    if (id.isEmpty) {
      id = Random().nextInt(999999999).toString();
    }

    await prefs.setString("device_id", id);
    return id;
  }

  // 🔐 LOGIN
  static Future<String> login(String email) async {
    final deviceId = await getDeviceId();

    try {
      final response = await http.get(
        Uri.parse("$baseUrl?email=$email"),
      );

      final data = jsonDecode(response.body);

      if (data == null) return "Utente non trovato";
      if (data["attivo"] != true) return "Utente non attivo";

      final savedDeviceId = data["device_id"];

      // 🟢 PRIMO ACCESSO
      if (savedDeviceId == "" || savedDeviceId == null) {
        await http.post(
          Uri.parse(baseUrl),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "action": "register",
            "row": data["row"],
            "device_id": deviceId,
          }),
        );

        return "OK";
      }

      // 🔐 ACCESSO SUCCESSIVO
      if (savedDeviceId == deviceId) {
        await http.post(
          Uri.parse(baseUrl),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "action": "update_access",
            "row": data["row"],
          }),
        );

        return "OK";
      }

      return "Dispositivo non autorizzato";
    } catch (e) {
      return "Errore di connessione";
    }
  }

// 💾 SALVA SESSIONE
static Future<void> saveSession(String email) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("email", email);
  await prefs.setBool("logged_in", true);
}

// 🔓 LOGOUT
static Future<void> logout() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
}

// 🔍 CHECK LOGIN AUTOMATICO
static Future<bool> isLoggedIn() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool("logged_in") ?? false;
}

// 📧 PRENDI EMAIL
static Future<String?> getSavedEmail() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString("email");
}
}