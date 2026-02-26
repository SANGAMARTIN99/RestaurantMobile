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

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background accents
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.05),
              ),
            ),
          ).animate().scale(duration: 2.seconds, curve: Curves.easeInOut),

          SafeArea(
            child: Query(
              options: QueryOptions(
                document: gql(Queries.getAdminDashboardStats),
                pollInterval: const Duration(seconds: 30),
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

                    final data = result.data?['adminDashboardStats'];
                    if (data == null)
                      return Center(
                        child: Text(
                          'Analytics Unavailable',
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
                                _buildHeader(),
                                const SizedBox(height: 35),
                                _buildStatsOverview(data),
                                const SizedBox(height: 40),
                                _buildSectionLabel('REVENUE PERFORMANCE'),
                                const SizedBox(height: 20),
                                _buildRevenueChart(data),
                                const SizedBox(height: 40),
                                _buildSectionLabel('ORDER DISTRIBUTION'),
                                const SizedBox(height: 20),
                                _buildOrderStatusPie(data['orderStats']),
                                const SizedBox(height: 40),
                                _buildSectionLabel('CRITICAL ALERTS'),
                                const SizedBox(height: 20),
                                _buildLowStockTable(data['lowStockItems']),
                                const SizedBox(height: 40),
                                _buildSectionLabel('TOP PERFORMING ITEMS'),
                                const SizedBox(height: 20),
                                _buildPopularItems(data['popularItems']),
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

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ELITE MANAGEMENT',
              style: GoogleFonts.outfit(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                fontSize: 10,
              ),
            ),
            Text(
              'Control Panel',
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
                  Icons.logout_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.outfit(
        color: AppColors.primary,
        fontWeight: FontWeight.w900,
        fontSize: 11,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildStatsOverview(Map data) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          'REVENUE',
          'Tsh ${data['revenueToday']}',
          Icons.payments_rounded,
          AppColors.emerald,
        ),
        _buildStatCard(
          'ORDERS',
          '${data['totalOrders']}',
          Icons.shopping_cart_rounded,
          Colors.blueAccent,
        ),
        _buildStatCard(
          'ACTIVE',
          '${data['activeOrders']}',
          Icons.bolt_rounded,
          Colors.orangeAccent,
        ),
        _buildStatCard(
          'CUSTOMERS',
          '${data['newCustomers']}',
          Icons.group_add_rounded,
          Colors.purpleAccent,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String val, IconData icon, Color color) {
    return GlassCard(
      blur: 20,
      opacity: 0.05,
      borderRadius: 25,
      padding: const EdgeInsets.all(20),
      border: Border.all(color: color.withOpacity(0.15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const Spacer(),
          Text(
            val,
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.outfit(
              color: Colors.white38,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    ).animate().scale(delay: 100.ms, curve: Curves.easeOutBack);
  }

  Widget _buildRevenueChart(Map data) {
    return GlassCard(
      blur: 30,
      opacity: 0.05,
      borderRadius: 30,
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Incomes',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Icon(Icons.more_horiz_rounded, color: Colors.white38),
            ],
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const style = TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        );
                        switch (value.toInt()) {
                          case 0:
                            return const Text('DAY', style: style);
                          case 1:
                            return const Text('WEEK', style: style);
                          case 2:
                            return const Text('MONTH', style: style);
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _barGroup(0, 45, AppColors.emerald),
                  _barGroup(1, 75, AppColors.primary),
                  _barGroup(2, 90, Colors.blueAccent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _barGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 25,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: Colors.white.withOpacity(0.03),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderStatusPie(Map stats) {
    return GlassCard(
      blur: 30,
      opacity: 0.05,
      borderRadius: 30,
      padding: const EdgeInsets.all(30),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 6,
                  centerSpaceRadius: 50,
                  sections: [
                    PieChartSectionData(
                      color: Colors.orangeAccent,
                      value: (stats['pending'] as int).toDouble(),
                      radius: 12,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: Colors.blueAccent,
                      value: (stats['preparing'] as int).toDouble(),
                      radius: 12,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: AppColors.emerald,
                      value: (stats['ready'] as int).toDouble(),
                      radius: 12,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: Colors.purpleAccent,
                      value: (stats['served'] as int).toDouble(),
                      radius: 12,
                      showTitle: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 30),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _legendItem('Pending', Colors.orangeAccent),
              _legendItem('In Cooking', Colors.blueAccent),
              _legendItem('Ready', AppColors.emerald),
              _legendItem('Served', Colors.purpleAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: Colors.white60,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockTable(List items) {
    return GlassCard(
      blur: 20,
      opacity: 0.03,
      borderRadius: 25,
      padding: const EdgeInsets.all(25),
      border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.redAccent,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                'Inventory Critical',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...items
              .take(4)
              .map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'],
                              style: GoogleFonts.outfit(
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'Stock: ${item['quantityInStock']} ${item['unit']}',
                              style: GoogleFonts.outfit(
                                color: Colors.white38,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'REORDER',
                          style: GoogleFonts.outfit(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w900,
                            fontSize: 9,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  Widget _buildPopularItems(List items) {
    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final item = items[index];
          return GlassCard(
            blur: 20,
            opacity: 0.05,
            borderRadius: 25,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    color: Colors.amber,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item['name'],
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      item['category']['name'].toUpperCase(),
                      style: GoogleFonts.outfit(
                        color: Colors.white38,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tsh ${item['price']}',
                      style: GoogleFonts.outfit(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ).animate().slideX(begin: 0.1, duration: 600.ms, curve: Curves.easeOutBack);
  }
}
