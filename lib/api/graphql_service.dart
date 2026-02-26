import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'api_config.dart';
import 'auth_service.dart';

class GraphQLService {
  static final HttpLink _httpLink = HttpLink(ApiConfig.graphqlEndpoint);

  static final AuthLink _authLink = AuthLink(
    getToken: () async {
      String? token = AuthService.getAccessToken();
      return token != null ? 'JWT $token' : null;
    },
  );

  static final Link _link = _authLink.concat(_httpLink);

  static ValueNotifier<GraphQLClient> client = ValueNotifier(
    GraphQLClient(
      link: _link,
      cache: GraphQLCache(store: HiveStore()),
    ),
  );

  static Future<void> init() async {
    await initHiveForFlutter();
  }
}
