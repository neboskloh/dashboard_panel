import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/session.dart'; // Make sure this model exists
import 'api_service.dart';

class SessionService {
  //static const String _baseUrl = 'http://192.168.50.163:8500';

  static const String _baseUrl = 'https://frsapi.online';
  static Future<List<Session>> getActiveSessions(String token) async {
    final headers = await ApiService.getAuthHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/sessions/active'),
      headers: headers);
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Session.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load active sessions');
    }
  }

  static Future<void> terminateSession(String sessionId) async {
    final headers = await ApiService.getAuthHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/sessions/terminate'),
      headers: headers,
      body: json.encode({'session_id': sessionId}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to terminate session');
    }
  }
}
