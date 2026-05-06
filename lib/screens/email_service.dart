import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class EmailService {
  static const String _serviceId = 'service_hzbntdj';
  static const String _templateId = 'template_3cpoxfv';
  static const String _publicKey = 'jdLP0qM8Wrc7L85-y';

  static Future<bool> sendOTP(String email, String name, String otp) async {
    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Origin': 'http://localhost', // Bəzi cihazlarda EmailJS mənşə tələb edir
        },
        body: json.encode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _publicKey,
          'template_params': {
            'email': email,
            'to_name': name.isEmpty ? "İstifadəçi" : name,
            'otp_code': otp,
          }
        }),
      ).timeout(const Duration(seconds: 15)); // 15 saniyə sonra timeout ver

      if (kDebugMode) {
        print("EmailJS Status: ${response.statusCode}");
        print("EmailJS Response: ${response.body}");
      }

      // 200 və ya 201 uğurlu sayılır
      return response.statusCode == 200 || response.statusCode == 201;
      
    } catch (e) {
      if (kDebugMode) print("EmailService Error: $e");
      return false;
    }
  }
}