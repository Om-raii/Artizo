import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows) {
      return "http://localhost:5000/api";
    }
    return "http://10.0.2.2:5000/api";
  }

  final storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data.containsKey("token")) {
        await storage.write(key: "token", value: data["token"]);
      }
      return data;
    } catch (_) {
      return {"message": "Network error"};
    }
  }

  Future<Map<String, dynamic>> signup(
      String name, String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/auth/signup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
        }),
      );
      return jsonDecode(res.body);
    } catch (_) {
      return {"message": "Network error"};
    }
  }

  Future<Map<String, dynamic>> me() async {
    final token = await storage.read(key: "token");
    final res = await http.get(
      Uri.parse("$baseUrl/users/me"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> uploadDocs({
    String? profilePath,
    String? cnicFrontPath,
    String? cnicBackPath,
  }) async {
    final token = await storage.read(key: "token");
    var request =
        http.MultipartRequest('POST', Uri.parse("$baseUrl/users/upload-docs"));

    request.headers['Authorization'] = 'Bearer $token';

    if (profilePath != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'profilePicture',
        profilePath,
        contentType: MediaType('image', 'jpeg'),
      ));
    }
    if (cnicFrontPath != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'cnicFront',
        cnicFrontPath,
        contentType: MediaType('image', 'jpeg'),
      ));
    }
    if (cnicBackPath != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'cnicBack',
        cnicBackPath,
        contentType: MediaType('image', 'jpeg'),
      ));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> adminStats() async {
    final token = await storage.read(key: "token");
    final res = await http.get(
      Uri.parse("$baseUrl/admin/stats"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(res.body);
  }

  Future<List<dynamic>> getAllUsers() async {
    final token = await storage.read(key: "token");
    final res = await http.get(
      Uri.parse("$baseUrl/admin/users"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> toggleUserStatus(
      String userId, bool isActive) async {
    final token = await storage.read(key: "token");
    final res = await http.put(
      Uri.parse("$baseUrl/admin/user/$userId/status"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"isActive": isActive}),
    );
    return jsonDecode(res.body);
  }
}
