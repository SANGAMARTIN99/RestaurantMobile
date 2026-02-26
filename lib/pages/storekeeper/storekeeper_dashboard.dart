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

class StorekeeperDashboard extends StatefulWidget {
  const StorekeeperDashboard({super.key});

  @override
  State<StorekeeperDashboard> createState() => _StorekeeperDashboardState();
}

class _StorekeeperDashboardState extends State<StorekeeperDashboard> {
  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background accents
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withOpacity(0.04),
              ),
            ),
          ).animate().scale(duration: 3.seconds, curve: Curves.easeInOut),

          SafeArea(
            child: Query(
              options: QueryOptions(
                document: gql(Queries.getInventoryItems),
                pollInterval: const Duration(minutes: 1),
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
                    if (result.data == null) {
                      return Center(
                        child: Text(
                          'Inventory Data Unavailable',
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

                    final List items = result.data?['inventoryItems'] ?? [];
                    final lowStock = items
                        .where((i) => i['quantityInStock'] <= i['reorderLevel'])
                        .length;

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
                                const SizedBox(height: 35),
                                _buildSummaryCards(items.length, lowStock),
                                const SizedBox(height: 40),
                                _buildSectionLabel('OPERATIONS HUB'),
                                const SizedBox(height: 20),
                                _buildQuickActionGrid(),
                                const SizedBox(height: 40),
                                _buildSectionLabel('STOCK FLUCTUATIONS'),
                                const SizedBox(height: 20),
                                _buildStockTrendChart(),
                                const SizedBox(height: 40),
                                _buildSectionLabel('INVENTORY COMPOSITION'),
                                const SizedBox(height: 20),
                                _buildCategoryComposition(),
                                const SizedBox(height: 40),
                                _buildSectionLabel('RECENT LOGS'),
                                const SizedBox(height: 20),
                                _buildActivityFeed(),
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
              'ELITE INVENTORY',
              style: GoogleFonts.outfit(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                fontSize: 10,
              ),
            ),
            Text(
              'Stock Control',
              style: GoogleFonts.outfit(
                color: Colors.white,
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

  Widget _buildSummaryCards(int total, int low) {
    return Row(
      children: [
        Expanded(
          child: GlassCard(
            blur: 20,
            opacity: 0.05,
            borderRadius: 25,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.inventory_2_rounded,
                    color: Colors.blueAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '$total',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'TOTAL SKUs',
                  style: GoogleFonts.outfit(
                    color: Colors.white38,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ).animate().slideX(begin: -0.1, curve: Curves.easeOutBack),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: GlassCard(
            blur: 20,
            opacity: 0.05,
            borderRadius: 25,
            padding: const EdgeInsets.all(24),
            border: Border.all(color: Colors.redAccent.withOpacity(0.15)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.priority_high_rounded,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '$low',
                  style: GoogleFonts.outfit(
                    color: Colors.redAccent,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'CRITICAL LIST',
                  style: GoogleFonts.outfit(
                    color: Colors.white38,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ).animate().slideX(begin: 0.1, curve: Curves.easeOutBack),
        ),
      ],
    );
  }

  Widget _buildQuickActionGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 2.2,
      children: [
        _actionItem(
          'ADD STOCK',
          Icons.add_circle_outline_rounded,
          AppColors.emerald,
        ),
        _actionItem(
          'DEDUCT',
          Icons.remove_circle_outline_rounded,
          Colors.redAccent,
        ),
        _actionItem(
          'CATALOG',
          Icons.create_new_folder_outlined,
          Colors.purpleAccent,
        ),
        _actionItem('REPORTS', Icons.analytics_outlined, Colors.amberAccent),
      ],
    );
  }

  Widget _actionItem(String label, IconData icon, Color color) {
    return GlassCard(
      blur: 15,
      opacity: 0.03,
      borderRadius: 18,
      padding: EdgeInsets.zero,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.outfit(
                color: Colors.white70,
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockTrendChart() {
    return GlassCard(
      blur: 30,
      opacity: 0.05,
      borderRadius: 30,
      padding: const EdgeInsets.all(25),
      child: SizedBox(
        height: 180,
        child: LineChart(
          LineChartData(
            gridData: const FlGridData(show: false),
            titlesData: const FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: const [
                  FlSpot(0, 3),
                  FlSpot(1, 1.5),
                  FlSpot(2, 4),
                  FlSpot(3, 2.8),
                  FlSpot(4, 5),
                ],
                isCurved: true,
                color: AppColors.primary,
                barWidth: 4,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: AppColors.primary.withOpacity(0.05),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryComposition() {
    return GlassCard(
      blur: 30,
      opacity: 0.05,
      borderRadius: 30,
      padding: const EdgeInsets.all(30),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 160,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 6,
                  centerSpaceRadius: 45,
                  sections: [
                    PieChartSectionData(
                      color: AppColors.emerald,
                      value: 40,
                      radius: 10,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: Colors.orangeAccent,
                      value: 25,
                      radius: 10,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: Colors.blueAccent,
                      value: 20,
                      radius: 10,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: Colors.purpleAccent,
                      value: 15,
                      radius: 10,
                      showTitle: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 30),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _legendItem('Essentials', AppColors.emerald),
              _legendItem('Proteins', Colors.orangeAccent),
              _legendItem('Dairy', Colors.blueAccent),
              _legendItem('Grains', Colors.purpleAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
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

  Widget _buildActivityFeed() {
    final activities = [
      {
        'title': 'Stock Inbound',
        'item': 'Premium Wheat Flour',
        'time': '12m ago',
        'color': AppColors.emerald,
      },
      {
        'title': 'Stock Outbound',
        'item': 'Fresh Tomatoes',
        'time': '45m ago',
        'color': Colors.redAccent,
      },
      {
        'title': 'Alert: Low Stock',
        'item': 'Mozzarella Cheese',
        'time': '2h ago',
        'color': Colors.orangeAccent,
      },
    ];

    return Column(
      children: activities
          .map(
            (act) => Container(
              margin: const EdgeInsets.only(bottom: 15),
              child: GlassCard(
                blur: 20,
                opacity: 0.03,
                borderRadius: 22,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (act['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.history_rounded,
                        color: act['color'] as Color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            act['title'] as String,
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            act['item'] as String,
                            style: GoogleFonts.outfit(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      act['time'] as String,
                      style: GoogleFonts.outfit(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
