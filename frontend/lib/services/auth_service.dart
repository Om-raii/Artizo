import 'dart:convert';
import 'package:flutter/foundation.dart'; // for kIsWeb and defaultTargetPlatform
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';

/// Service responsible for all authentication‑related HTTP calls.
///
/// It mirrors the original backend API contract – **no endpoint URLs are
/// changed** – and provides a thin wrapper returning `Map<String, dynamic>`
/// for easy consumption by the UI layer.
class AuthService {
  // ---------------------------------------------------------------------
  //  Configuration & utilities
  // ---------------------------------------------------------------------
  /// Base URL taken from the shared `ApiConfig` helper.
  static String get baseUrl => ApiConfig.baseUrl;

  /// Secure storage used to persist the JWT token.
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  /// Centralised response handling – returns the decoded JSON on success or a
  /// map containing `status` and `message` on error.
  Map<String, dynamic> _handleResponse(http.Response res) {
    try {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return data;
      }
      return {
        'status': res.statusCode,
        'message': data['message'] ?? 'Error ${res.statusCode}',
      };
    } catch (_) {
      return {
        'status': res.statusCode,
        'message': 'Invalid response format',
      };
    }
  }

  // ---------------------------------------------------------------------
  //  Public API methods
  // ---------------------------------------------------------------------
  /// Login with email & password.
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && data['token'] != null) {
        await storage.write(key: 'token', value: data['token'] as String);
        return data;
      }
      return _handleResponse(res);
    } catch (e) {
      return {'message': 'Network error: $e'};
    }
  }

  /// Register a new user.
  Future<Map<String, dynamic>> signup(String name, String email, String password, String role, String nic, String phone) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'role': role,
          'nic': nic,
          'phone': phone,
        }),
      );
      // If signup returns a token, store it for immediate use
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && data['token'] != null) {
        await storage.write(key: 'token', value: data['token'] as String);
      }
      return _handleResponse(res);
    } catch (e) {
      return {'message': 'Network error: $e'};
    }
  }

  /// Remove the stored JWT token.
  Future<void> logout() async => await storage.delete(key: 'token');

  /// Retrieve the currently‑authenticated user's profile.
  Future<Map<String, dynamic>?> me() async {
    final token = await storage.read(key: 'token');
    if (token == null) return null;
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/users/me'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Switch the user's role (e.g., provider ↔ client).
  Future<Map<String, dynamic>> switchRole(String targetRole) async {
    final token = await storage.read(key: 'token');
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/users/switch-role'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'targetRole': targetRole}),
      );
      return _handleResponse(res);
    } catch (e) {
      return {'message': 'Role switch failed: $e'};
    }
  }

  /// Upgrade a regular user to a provider.
  Future<Map<String, dynamic>> becomeProvider() async {
    final token = await storage.read(key: 'token');
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/users/become-provider'),
        headers: {'Authorization': 'Bearer $token'},
      );
      return _handleResponse(res);
    } catch (e) {
      return {'message': 'Upgrade failed: $e'};
    }
  }

  /// Request a password‑reset email.
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      return _handleResponse(res);
    } catch (e) {
      return {'message': 'Network error: $e'};
    }
  }

  /// Verify OTP sent to the user’s email.
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'otp': otp}),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && data['token'] != null) {
        await storage.write(key: 'token', value: data['token'] as String);
      }
      return data;
    } catch (e) {
      return {'message': 'Network error: $e'};
    }
  }

  /// Reset password using the OTP code.
  Future<Map<String, dynamic>> resetPassword(
      String email, String otp, String newPassword) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': otp,
          'newPassword': newPassword,
        }),
      );
      return _handleResponse(res);
    } catch (e) {
      return {'message': 'Network error: $e'};
    }
  }

  /// Update profile fields (name, email, etc.).
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final token = await storage.read(key: 'token');
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/users/update'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );
      return _handleResponse(res);
    } catch (e) {
      return {'message': 'Profile update failed: $e'};
    }
  }

  /// Upload profile picture and/or portfolio files.
  ///
  /// `profilePicture` can be a `PickedFile`/`XFile` from image_picker.
  /// `portfolio` is an optional list of such files.
  Future<Map<String, dynamic>> uploadDocs({
    dynamic profilePicture,
    List<dynamic>? portfolio,
  }) async {
    final token = await storage.read(key: 'token');
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/users/upload-docs'));
      request.headers['Authorization'] = 'Bearer $token';

      if (profilePicture != null) {
        if (kIsWeb) {
          request.files.add(http.MultipartFile.fromBytes(
            'profilePicture',
            await profilePicture.readAsBytes(),
            filename: profilePicture.name,
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath(
            'profilePicture',
            profilePicture.path,
          ));
        }
      }

      if (portfolio != null) {
        for (var file in portfolio) {
          if (kIsWeb) {
            request.files.add(http.MultipartFile.fromBytes(
              'portfolio',
              await file.readAsBytes(),
              filename: file.name,
            ));
          } else {
            request.files.add(await http.MultipartFile.fromPath('portfolio', file.path));
          }
        }
      }

      final streamed = await request.send();
      final responseString = await streamed.stream.bytesToString();
      return jsonDecode(responseString) as Map<String, dynamic>;
    } catch (e) {
      return {'message': 'Upload failed: $e'};
    }
  }
}
