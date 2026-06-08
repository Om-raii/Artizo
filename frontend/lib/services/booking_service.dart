import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/booking_model.dart';
import 'auth_service.dart';

class BookingService {
  final String baseUrl = AuthService.baseUrl;
  final storage = const FlutterSecureStorage();

  Future<bool> createBooking(
      String serviceId, DateTime date, String notes) async {
    final token = await storage.read(key: "token");
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/bookings"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token"
        },
        body: jsonEncode({
          "serviceId": serviceId,
          "date": date.toIso8601String(),
          "notes": notes
        }),
      );
      return res.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<List<Booking>> getMyBookings() async {
    final token = await storage.read(key: "token");
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/bookings/my-bookings"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (res.statusCode == 200) {
        List<dynamic> body = jsonDecode(res.body);
        return body.map((e) => Booking.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<Booking>> getProviderBookings() async {
    final token = await storage.read(key: "token");
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/bookings/provider-bookings"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (res.statusCode == 200) {
        List<dynamic> body = jsonDecode(res.body);
        return body.map((e) => Booking.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> updateBookingStatus(String id, String status) async {
    final token = await storage.read(key: "token");
    try {
      final res = await http.put(
        Uri.parse("$baseUrl/bookings/$id/status"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token"
        },
        body: jsonEncode({"status": status}),
      );
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
