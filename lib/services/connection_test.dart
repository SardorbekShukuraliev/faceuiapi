import 'package:http/http.dart' as http;

class ConnectionTest {
  static const String baseUrl = 'http://192.168.100.222:8000/api';

  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/persons/'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        print('✅ Connection successful! Server is running.');
        return true;
      } else {
        print('❌ Connection failed. Status code: ${response.statusCode}');
        return false;
      }
    } on Exception catch (e) {
      print('❌ Cannot connect to server: $e');
      return false;
    }
  }
}