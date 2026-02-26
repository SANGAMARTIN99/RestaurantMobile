import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_colors.dart';
import '../../api/queries.dart';
import '../../api/auth_service.dart';
import '../../components/glass_card.dart';
import '../../utils/ui_helpers.dart';

class ChefDashboard extends StatefulWidget {
  const ChefDashboard({super.key});

  @override
  State<ChefDashboard> createState() => _ChefDashboardState();
}

class _ChefDashboardState extends State<ChefDashboard> {
  final user = AuthService.getUser();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background accents
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.withOpacity(0.03),
              ),
            ),
          ).animate().scale(duration: 3.seconds, curve: Curves.easeInOut),

          SafeArea(
            child: Query(
              options: QueryOptions(
                document: gql(Queries.getChefDashboard),
                pollInterval: const Duration(seconds: 15),
              ),
              builder:
                  (
                    QueryResult result, {
                    VoidCallback? refetch,
                    FetchMore? fetchMore,
                  }) {
                    if (result.hasException) {
                      return Center(
                        child: Text(
                          result.exception.toString(),
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      );
                    }
                    if (result.isLoading && result.data == null) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }

                    final data = result.data?['chefDashboard'];
                    if (data == null)
                      return Center(
                        child: Text(
                          'Kitchen Data Unavailable',
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      );

                    return CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTopBar(),
                                const SizedBox(height: 30),
                                _buildHeaderWelcome(),
                                const SizedBox(height: 35),
                                _buildQuickActionHub(),
                                const SizedBox(height: 40),
                                _buildSectionHeader('KITCHEN PERFORMANCE'),
                                const SizedBox(height: 20),
                                _buildStatsGrid(
                                  data['orderStats'],
                                  data['lowInventory'].length,
                                ),
                                const SizedBox(height: 40),
                                _buildSectionHeader('ORDER DISTRIBUTION'),
                                const SizedBox(height: 20),
                                _buildChartsContainer(data['orderStats']),
                                const SizedBox(height: 40),
                                _buildSectionHeader('ACTIVE TICKETS'),
                                const SizedBox(height: 20),
                                _buildRecentTicketsList(data['activeTickets']),
                                const SizedBox(height: 40),
                                _buildSectionHeader('CRITICAL INVENTORY'),
                                const SizedBox(height: 20),
                                _buildInventoryAlertsGrid(data['lowInventory']),
                                const SizedBox(height: 120),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ELITE KITCHEN',
              style: GoogleFonts.outfit(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                fontSize: 10,
              ),
            ),
            Text(
              'Console',
              style: GoogleFonts.outfit(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black87,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Row(
          children: [
            UIHelpers.buildThemeToggle(),
            UIHelpers.buildLanguageToggle(context),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () async {
                await AuthService.logout();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              },
              child: GlassCard(
                blur: 10,
                opacity: 0.1,
                padding: const EdgeInsets.all(12),
                borderRadius: 15,
                child: const Icon(
                  Icons.power_settings_new_rounded,
                  color: Colors.redAccent,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chef ${user?['firstName']}',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ).animate().fadeIn().slideX(begin: -0.1),
        Text(
          'Kitchen is running at 94% efficiency today.',
          style: GoogleFonts.outfit(
            color: Colors.white38,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionHub() {
    return Row(
      children: [
        _actionHubItem('KDS', Icons.tablet_mac_rounded, AppColors.primary),
        const SizedBox(width: 15),
        _actionHubItem('STOCK', Icons.layers_outlined, Colors.blueAccent),
        const SizedBox(width: 15),
        _actionHubItem(
          'MENU',
          Icons.restaurant_menu_rounded,
          AppColors.emerald,
        ),
      ],
    );
  }

  Widget _actionHubItem(String title, IconData icon, Color color) {
    return Expanded(
      child: GlassCard(
        blur: 20,
        opacity: 0.05,
        borderRadius: 25,
        padding: const EdgeInsets.symmetric(vertical: 25),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.outfit(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack);
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        color: AppColors.primary,
        fontWeight: FontWeight.w900,
        fontSize: 11,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildStatsGrid(Map stats, int lowStock) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: 1.6,
      children: [
        _statCard('PENDING', '${stats['pendingCount']}', Colors.orangeAccent),
        _statCard('PREPARING', '${stats['preparingCount']}', Colors.blueAccent),
        _statCard('READY', '${stats['readyCount']}', AppColors.emerald),
        _statCard('LOW STOCK', '$lowStock', Colors.redAccent),
      ],
    );
  }

  Widget _statCard(String label, String val, Color color) {
    return GlassCard(
      blur: 20,
      opacity: 0.03,
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      border: Border.all(color: color.withOpacity(0.15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            val,
            style: GoogleFonts.outfit(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsContainer(Map stats) {
    return GlassCard(
      blur: 30,
      opacity: 0.05,
      borderRadius: 30,
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 8,
                centerSpaceRadius: 60,
                sections: [
                  PieChartSectionData(
                    color: Colors.orangeAccent,
                    value: (stats['pendingCount'] as int).toDouble(),
                    radius: 15,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    color: Colors.blueAccent,
                    value: (stats['preparingCount'] as int).toDouble(),
                    radius: 15,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    color: AppColors.emerald,
                    value: (stats['readyCount'] as int).toDouble(),
                    radius: 15,
                    showTitle: false,
                  ),
                ],
              ),
            ),
          ).animate().rotate(duration: 1.seconds),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _chartLegend('Pending', Colors.orangeAccent),
              const SizedBox(width: 25),
              _chartLegend('Preparing', Colors.blueAccent),
              const SizedBox(width: 25),
              _chartLegend('Ready', AppColors.emerald),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chartLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.outfit(
            color: Colors.white60,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTicketsList(List tickets) {
    if (tickets.isEmpty)
      return Center(
        child: Text(
          'No active cooking tickets',
          style: GoogleFonts.outfit(color: Colors.white38),
        ),
      );
    return Column(
      children: tickets
          .take(5)
          .map(
            (t) => Container(
              margin: const EdgeInsets.only(bottom: 15),
              child: GlassCard(
                blur: 20,
                opacity: 0.03,
                borderRadius: 25,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    t['orderItem']['menuItem']['name'],
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'ID #${t['id'].toString().substring(0, 8).toUpperCase()}',
                    style: GoogleFonts.outfit(
                      color: Colors.white38,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Text(
                    t['createdAt'].toString().split('T').last.substring(0, 5),
                    style: GoogleFonts.outfit(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildInventoryAlertsGrid(List items) {
    if (items.isEmpty)
      return Center(
        child: Text(
          'All stock levels normal',
          style: GoogleFonts.outfit(color: Colors.white38),
        ),
      );
    return Column(
      children: items
          .map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'],
                        style: GoogleFonts.outfit(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Critical Stock Level',
                        style: GoogleFonts.outfit(
                          color: Colors.redAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${item['quantityInStock']} ${item['unit']} left',
                      style: GoogleFonts.outfit(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
