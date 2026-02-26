class ApiConfig {
  // Use 10.0.2.2 for Android Emulator, or the actual IP for a physical device
  // Since the user has a physical Pixel 5, I'll use the local IP or let them configure it.
  // For now, I'll use 127.0.0.1 and provide a way to override.
  static const String baseUrl = "http://192.168.1.152:8000";
  static const String graphqlEndpoint = "$baseUrl/graphql/";
}
