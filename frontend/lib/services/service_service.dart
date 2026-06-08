import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/service_model.dart';
import 'auth_service.dart';

class ServiceService {
  final String baseUrl = AuthService.baseUrl;
  final storage = const FlutterSecureStorage();

  Future<List<Service>> getAllServices(
      {String? category, String? search}) async {
    try {
      String query = "?";
      if (category != null && category != "All") query += "category=$category&";
      if (search != null) query += "search=$search";

      final res = await http.get(Uri.parse("$baseUrl/services$query"));

      if (res.statusCode == 200) {
        List<dynamic> body = jsonDecode(res.body);
        return body.map((e) => Service.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<bool> createService(Map<String, dynamic> data) async {
    final token = await storage.read(key: "token");
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/services"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token"
        },
        body: jsonEncode(data),
      );
      return res.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}
