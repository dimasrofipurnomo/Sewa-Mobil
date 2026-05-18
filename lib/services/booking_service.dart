import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:modul6_api/config/api_config.dart';
import 'package:modul6_api/models/booking_model.dart';
import 'package:modul6_api/services/auth_service.dart';

class BookingService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<BookingModel>> getBookings({int limit = 100, int page = 1}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}?limit=$limit&page=$page');
    final response = await http.get(url, headers: await _headers());
    final body = json.decode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];
      final List bookingsJson = data is Map ? (data['bookings'] ?? []) : data;
      return bookingsJson.map((json) => BookingModel.fromJson(json)).toList();
    } else if (response.statusCode == 401) {
      AuthService.forceLogout();
      throw Exception('Sesi berakhir, silakan login kembali');
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil data pemesanan');
    }
  }

  static Future<BookingModel> createBooking(BookingModel booking) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final response = await http.post(
      url,
      headers: await _headers(),
      body: json.encode(booking.toJson()),
    );
    final body = json.decode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = body['data'];
      return BookingModel.fromJson(data is Map && data.containsKey('booking') ? data['booking'] : data);
    } else {
      throw Exception(body['message'] ?? 'Gagal membuat pemesanan');
    }
  }

  static Future<void> cancelBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/cancel');
    final response = await http.put(url, headers: await _headers());
    if (response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['message'] ?? 'Gagal membatalkan pemesanan');
    }
  }

  static Future<void> confirmBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/confirm');
    final response = await http.put(url, headers: await _headers());
    if (response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['message'] ?? 'Gagal mengonfirmasi pemesanan');
    }
  }

  static Future<void> completeBooking(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/complete');
    final response = await http.put(url, headers: await _headers());
    if (response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['message'] ?? 'Gagal menyelesaikan pemesanan');
    }
  }

  static Future<bool> checkAvailability(String carId, DateTime start, DateTime end) async {
    String formatDate(DateTime date) => 
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$carId/availability?startDate=${formatDate(start)}&endDate=${formatDate(end)}'
    );
    
    final response = await http.get(url, headers: await _headers());
    final body = json.decode(response.body);
    
    if (response.statusCode == 200) {
      return body['data']['isAvailable'] as bool? ?? false;
    } else {
      throw Exception(body['message'] ?? 'Gagal mengecek ketersediaan mobil');
    }
  }
}
