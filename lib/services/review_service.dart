import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:modul6_api/config/api_config.dart';
import 'package:modul6_api/models/review_model.dart';
import 'package:modul6_api/services/auth_service.dart';

class ReviewService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<ReviewModel> createReview(ReviewModel review) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/reviews');
    final response = await http.post(
      url,
      headers: await _headers(),
      body: json.encode(review.toJson()),
    );
    final body = json.decode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      return ReviewModel.fromJson(body['data']);
    } else {
      throw Exception(body['message'] ?? 'Gagal membuat ulasan');
    }
  }

  static Future<List<ReviewModel>> getCarReviews(String carId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/reviews?carId=$carId');
    final response = await http.get(url);
    final body = json.decode(response.body);

    if (response.statusCode == 200) {
      final List data = body['data'] is Map ? (body['data']['reviews'] ?? []) : body['data'];
      return data.map((json) => ReviewModel.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Gagal mengambil ulasan');
    }
  }
}
