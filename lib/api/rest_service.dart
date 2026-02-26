import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';

class RestService {
  static Future<String?> getMenuItemImage(String itemId) async {
    try {
      final token = AuthService.getAccessToken();
      final url = '${ApiConfig.baseUrl}/api/menu-items/$itemId/image/';
      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': 'JWT $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String? imageUrl = data['image_url'];
        if (imageUrl != null && !imageUrl.startsWith('http')) {
          imageUrl = '${ApiConfig.baseUrl}$imageUrl';
        }
        return imageUrl;
      } else {
        print('Image Fetch Failed: ${response.statusCode} for $url');
      }
    } catch (e) {
      print('Error fetching menu item image: $e');
    }
    return null;
  }
}
