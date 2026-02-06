import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ApiConfig.dart';
class ApiServices {
  static Future<Map<String, dynamic>> verifyLoginOTP(int userId, int otp) async {
    try {
      final uri = Uri.parse('${ApiConfig.apiBaseUrl}verify/login');
      final body = jsonEncode({
        'user_id': userId,
        'otp': otp,
      });
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      // Check status code
      if (response.statusCode == 200) {
        return responseData;
      } else {
        // Handle error responses
        throw Exception(responseData['message'] ?? 'Failed to verify OTP');
      }
    } catch (e) {
      // Handle any errors
      throw Exception('Error verifying OTP: ${e.toString()}');
    }
  }
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.apiBaseUrl}forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to send OTP: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  static Future<Map<String, dynamic>> verifyOtp(String userId, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.apiBaseUrl}verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to verify OTP: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  static Future<Map<String, dynamic>> updatePassword(String userId, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.apiBaseUrl}update-pass'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'new_password': newPassword}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to update password: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  static Future<http.Response> sendOtp(String email) async {
    final url = Uri.parse("${ApiConfig.apiBaseUrl}forgot-password");
    return await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}));
  }
  static Future<http.Response> storeFcmToken(String userId, String token) async {
    final url = Uri.parse("${ApiConfig.apiBaseUrl}store-fcmtoken");
    return await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'fcm_token': token}));
  }
}
