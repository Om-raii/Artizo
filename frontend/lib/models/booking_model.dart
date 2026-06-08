import 'service_model.dart';

class Booking {
  final String id;
  final Service service;
  final dynamic
      provider; // keeping dynamic to avoid strict coupling if User model isn't ready
  final dynamic user;
  final DateTime date;
  final String status;
  final String? notes;

  Booking({
    required this.id,
    required this.service,
    this.provider,
    this.user,
    required this.date,
    required this.status,
    this.notes,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['_id'],
      service: Service.fromJson(json['service']),
      provider: json['provider'],
      user: json['user'],
      date: DateTime.parse(json['date']),
      status: json['status'],
      notes: json['notes'],
    );
  }
}
