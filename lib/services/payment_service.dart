import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:modul6_api/config/api_config.dart';
import 'package:modul6_api/models/payment_model.dart';
import 'package:modul6_api/services/auth_service.dart';

class PaymentService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<PaymentModel>> getPayments() async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final response = await http.get(url, headers: await _headers());
    final body = json.decode(response.body);

    if (response.statusCode == 200) {
      final data = body['data'];
      final List paymentsJson = data is Map ? (data['payments'] ?? []) : data;
      return paymentsJson.map((json) => PaymentModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil riwayat pembayaran');
    }
  }

  static Future<PaymentModel> createPayment(PaymentModel payment) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final response = await http.post(
      url,
      headers: await _headers(),
      body: json.encode(payment.toJson()),
    );
    final body = json.decode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = body['data'];
      return PaymentModel.fromJson(data is Map && data.containsKey('payment') ? data['payment'] : data);
    } else {
      throw Exception(body['message'] ?? 'Gagal memproses pembayaran');
    }
  }

  static Future<void> verifyPayment(String id, {String status = 'success', String notes = 'Pembayaran dikonfirmasi'}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$id/verify');
    final response = await http.put(
      url,
      headers: await _headers(),
      body: json.encode({
        'status': status,
        'notes': notes,
      }),
    );
    if (response.statusCode != 200) {
      final body = json.decode(response.body);
      throw Exception(body['message'] ?? 'Gagal memverifikasi pembayaran');
    }
  }
}
