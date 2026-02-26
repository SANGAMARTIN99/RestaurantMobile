import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'theme/app_theme.dart';
import 'pages/landing/landing_page.dart';
import 'pages/customer/customer_dashboard.dart';
import 'pages/waiter/waiter_dashboard.dart';
import 'pages/chef/chef_dashboard.dart';
import 'pages/admin/admin_dashboard.dart';
import 'pages/storekeeper/storekeeper_dashboard.dart';
import 'api/graphql_service.dart';
import 'api/auth_service.dart';

import 'services/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.init();
  await GraphQLService.init();

  runApp(const RestaurantApp());
}

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GraphQLProvider(
      client: GraphQLService.client,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: SettingsService.themeMode,
        builder: (context, themeMode, _) {
          return MaterialApp(
            title: 'Restaurant Management System',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: _getInitialPage(),
            routes: {'/landing': (context) => const LandingPage()},
          );
        },
      ),
    );
  }

  Widget _getInitialPage() {
    if (AuthService.isAuthenticated()) {
      final profile = AuthService.getProfile();
      if (profile?['role'] == 'CUSTOMER') {
        return const CustomerDashboard();
      }
      if (profile?['role'] == 'WAITER') {
        return const WaiterDashboard();
      }
      if (profile?['role'] == 'CHEF') {
        return const ChefDashboard();
      }
      if (profile?['role'] == 'ADMIN' || profile?['role'] == 'MANAGER') {
        return const AdminDashboard();
      }
      if (profile?['role'] == 'STOREKEEPER') {
        return const StorekeeperDashboard();
      }
      // Handle other roles
    }
    return const LandingPage();
  }
}
