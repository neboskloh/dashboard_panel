import 'dart:convert';
import 'dart:async';
//import 'dart:nativewrappers/_internal/vm/lib/ffi_native_type_patch.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class ApiService {
  // Update with your server's IP address and port.
  //static const String baseUrl = 'http://192.168.50.163:8500';
  static const String baseUrl = "https://frsapi.online";

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }
  // New helper method to retrieve the raw token string from storage ---
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
        if (token == null) {
      throw Exception('JWT token not found. Please log in.');
  }
      return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
  // Method to store token after login ---
  static Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }
  // static Future<Map<String, String>> getHeaders() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final jwtToken = prefs.getString('jwt_token');

  //   if (jwtToken == null) {
  //     throw Exception('JWT token not found. Please log in.');
  //   }

  //   return {
  //     'Content-Type': 'application/json',
  //     'Authorization': 'Bearer $jwtToken',
  //   };
  // }
    // New heartbeat functions
  static Timer? heartbeatTimer;
  static void startHeartbeat() async {
    // Get the token securely for the heartbeat
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    // If there's no token, we cant't start the heartbeat.
    if (token == null) {
      return;
    }
    // Cancel any existing timer to prevent multiple timers running at once.
    heartbeatTimer?.cancel();
    // Start a new timer that runs every 1 minute.
    heartbeatTimer = Timer.periodic(const Duration(minutes: 1), (_) async {
      try {
        final response = await http.post(
          Uri.parse('$baseUrl/heartbeat'),
          headers: {'Authorization': 'Bearer $token'}, // No need for Content-Type here
        );
        if (response.statusCode != 200) {
          // could add some more sophisticated logic here,
          // like logging the error or stopping the heartbeat if the token is invalid
          print('Heartbeat failed with status: ${response.statusCode}');
        }
      } catch (_) {
        // Ignore errors, maybe due to netowk loss.
        // The next heartbeat will be attempted in 1 minute.
      }
    } );
  }

  static void stopHeartbeat() {
    // Cancel the timer when the user logs out.
    heartbeatTimer?.cancel();
    print('Heartbeat timer stopped.');
  }
  
  static Future<AuthToken> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/token'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'username': username,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      final authToken = AuthToken.fromJson(jsonDecode(response.body));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', authToken.accessToken);
      // start the heartbeat after a successful login
      startHeartbeat();
      return authToken;
           
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  // Method to call the backend logout endpoint and clear the local token.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final jwtToken = prefs.getString('jwt_token');

    if (jwtToken == null){
      // No token to log out. so we are already logged out.
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Authorization': 'Bearer $jwtToken', // user the token for the api call
        },
      );
      // Stop the heartbeat when the user logs out
      stopHeartbeat();

      if (response.statusCode != 200) {
        // Log the failure but still proceed with client-side logout
        print(('Server logout failed with status: ${response.statusCode}'));
      }


    } catch (e) {
      // log the error but still proceed with client-side logout
      print('Error calling logout API: $e');
    } finally {
      // Always remove the local token, regardless of the API call's success
      await prefs.remove('jwt_token');
    }

  }



  static Future<List<User>> getAllUsers() async {
    try {
      final headers = await getAuthHeaders();
      final response = await http.get(Uri.parse('$baseUrl/admin/users/all'), headers: headers);

      if (response.statusCode == 200) {
        List jsonList = jsonDecode(response.body);
        return jsonList.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load users: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching users: $e');
    }
  }

  // --- New method to get the total user count
  static Future<int> getUserCount() async {
    final headers = await getAuthHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/admin/users/count'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['total_users'];
    } else {
      throw Exception('Failed to get user count: ${response.body}');
    }
  }

  static Future<void> createUser(String username, String password, String role) async {
    try {
      final headers = await getAuthHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/users/create'),
        headers: headers,
        body: jsonEncode({'username': username, 'password': password, 'role': role, 'status': false}),
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to create user: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error creating user: $e');
    }
  }

  // static Future<void> updateUserStatus(String username, bool newStatus) async {
  //   try {
  //     final headers = await getHeaders();
  //     final response = await http.put(
  //       Uri.parse('$baseUrl/admin/update_user_status'),
  //       headers: headers,
  //       body: jsonEncode({'username': username, 'status': newStatus}),
  //     );

  //     if (response.statusCode != 200) {
  //       throw Exception('Failed to update status: ${response.body}');
  //     }
  //   } catch (e) {
  //     throw Exception('Error updating status: $e');
  //   }
  // }

  static Future<void> updateUserStatus(String username, bool newStatus) async {
  try {
    final headers = await getAuthHeaders();
    final body = jsonEncode({'username': username, 'status': newStatus});

    final response = await http.patch(
      Uri.parse('$baseUrl/admin/update_user_status'),
      headers: headers,
      body: body,
    );
    
    // Check if the response is a 200 OK
    if (response.statusCode == 200) {
      // Success, no need to do anything
      return;
    } else {
      // Throw a detailed exception if the status code is not 200
      throw Exception('Server responded with status code ${response.statusCode}: ${response.body}');
    }
  } catch (e) {
    // Re-throw with more context to help with debugging
    throw Exception('Error updating status for user "$username": $e');
  }
}

  static Future<void> deleteUser(String username) async {
    try {
      final headers = await getAuthHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/users/delete'),
        headers: headers,
        body: jsonEncode({'username': username}),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete user: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }
}

