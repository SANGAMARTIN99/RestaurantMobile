import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';

class RestService {
  static Future<String?> getMenuItemImage(String itemId) async {
    try {
      final token = AuthService.getAccessToken();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/menu-items/$itemId/image/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['image_url'];
      }
    } catch (e) {
      print('Error fetching menu item image: $e');
    }
    return null;
  }
}
