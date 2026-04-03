import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../resources/constants/constants.dart';

class AuthService {
  static const FlutterSecureStorage secureStorage = FlutterSecureStorage();
  static Future<Map<String, dynamic>> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = await secureStorage.read(key: 'authToken');
      final String url = logOutUrl;
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        // Clear stored credentials
        await prefs.remove('authToken');
        await prefs.remove('userid');
        // Navigate to login screen
        Get.offAllNamed('/loginScreen');

        // Return success response
        return {
          'success': true,
          'message': 'Logged out successfully',
        };
      } else {
        // API returned error but still clear local data and navigate
        await prefs.remove('authToken');
        await prefs.remove('userid');
        Get.offAllNamed('/loginScreen');
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ?? 'Logout failed',
        };
      }
    } catch (e) {
      // Even if API fails, clear local data and navigate
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('authToken');
        await prefs.remove('userid');
      } catch (_) {
        // Ignore prefs errors
      }
      Get.offAllNamed('/loginScreen');
      return {
        'success': false,
        'message': 'Logout completed with errors: ${e.toString()}',
      };
    }
  }
}
//token = await _secureStorage.read(key: 'authToken');