import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatRepository {
  static const String _baseUrl =
      'https://unspeedily-unmelodramatic-allison.ngrok-free.dev';
  static const String _apiKey = 'changeme123';

  Future<String> sendMessage(String message) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/chat'),
            headers: {'Content-Type': 'application/json', 'x-api-key': _apiKey},
            body: jsonEncode({'sender': 'user', 'message': message}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data['reply'] ?? 'No response from bot';
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid API key');
      } else if (response.statusCode == 502) {
        throw Exception('Service temporarily unavailable');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: $e');
    } on Exception {
      rethrow;
    }
  }
}
