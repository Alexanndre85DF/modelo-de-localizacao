import 'package:http/http.dart' as http;
import 'dart:convert';

class NetlifyService {
  static Future<bool> submitLocation(double latitude, double longitude, double altitude, double speed) async {
    final url = 'YOUR_NETLIFY_FORM_URL'; // Substitua pela URL do seu formulário Netlify

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'form-name': 'location-form', // Nome do seu formulário no Netlify
          'latitude': latitude,
          'longitude': longitude,
          'altitude': altitude,
          'speed': speed,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Erro ao enviar dados para o Netlify: $e');
      return false;
    }
  }
} 