import 'dart:convert';
import 'package:http/http.dart' as http;

class DisabiliService {
  static const String baseUrl =
      "https://script.google.com/macros/s/AKfycbzMFSDq56_l0HTlKVFLNVsVMrX0w-k8xWlFNBHMax9zNiMubPQ_AX5iAeznOXkikPt_jw/exec";

  static Future<Map<String, dynamic>> checkTarga(String targa) async {
    final response = await http.get(
      Uri.parse("$baseUrl?disabile=${targa.toUpperCase()}"),
    );

    return jsonDecode(response.body);
  }
}