import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_colors.dart';
import '../../api/queries.dart';
import '../../api/auth_service.dart';

class ChefDashboard extends StatefulWidget {
  const ChefDashboard({super.key});

  @override
  State<ChefDashboard> createState() => _ChefDashboardState();
}

class _ChefDashboardState extends State<ChefDashboard> {
  final user = AuthService.getUser();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Kitchen Console',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
      body: Query(
        options: QueryOptions(
          document: gql(Queries.getChefDashboard),
          pollInterval: const Duration(seconds: 10),
        ),
        builder:
            (
              QueryResult result, {
              VoidCallback? refetch,
              FetchMore? fetchMore,
            }) {
              if (result.hasException)
                return Center(child: Text(result.exception.toString()));
              if (result.isLoading)
                return const Center(child: CircularProgressIndicator());

              final data = result.data?['chefDashboard'];
              if (data == null)
                return const Center(child: Text('No kitchen data'));

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildQuickActions(),
                    const SizedBox(height: 24),
                    _buildStatsGrid(
                      data['orderStats'],
                      data['lowInventory'].length,
                    ),
                    const SizedBox(height: 24),
                    _buildCharts(data['orderStats']),
                    const SizedBox(height: 24),
                    _buildRecentTickets(data['activeTickets']),
                    const SizedBox(height: 24),
                    _buildInventoryAlerts(data['lowInventory']),
                  ],
                ),
              );
            },
      ),
    );
  }

  Widget _buildHeader() {
    return Text(
      'Welcome back, Chef ${user?['firstName']}',
      style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
    ).animate().fadeIn().slideX();
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        _buildActionCard('KDS', Icons.kitchen, AppColors.primary),
        const SizedBox(width: 12),
        _buildActionCard('Inventory', Icons.inventory, Colors.blue),
        const SizedBox(width: 12),
        _buildActionCard('Menu', Icons.restaurant_menu, Colors.green),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ).animate().scale();
  }

  Widget _buildStatsGrid(Map stats, int lowStock) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Pending', '${stats['pendingCount']}', Colors.orange),
        _buildStatCard('Preparing', '${stats['preparingCount']}', Colors.blue),
        _buildStatCard('Ready', '${stats['readyCount']}', Colors.green),
        _buildStatCard('Low Stock', '$lowStock', Colors.red),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildCharts(Map stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Distribution',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    color: Colors.orange,
                    value: (stats['pendingCount'] as int).toDouble(),
                    radius: 30,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    color: Colors.blue,
                    value: (stats['preparingCount'] as int).toDouble(),
                    radius: 30,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    color: Colors.green,
                    value: (stats['readyCount'] as int).toDouble(),
                    radius: 30,
                    showTitle: false,
                  ),
                ],
                centerSpaceRadius: 40,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegend('Pending', Colors.orange),
              const SizedBox(width: 12),
              _buildLegend('Preparing', Colors.blue),
              const SizedBox(width: 12),
              _buildLegend('Ready', Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildRecentTickets(List tickets) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Active Tickets',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 12),
        ...tickets.take(5).map((t) => _buildTicketCard(t)).toList(),
      ],
    );
  }

  Widget _buildTicketCard(Map ticket) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(Icons.receipt_long, color: AppColors.primary),
        ),
        title: Text(ticket['orderItem']['menuItem']['name']),
        subtitle: Text(
          'ID: #${ticket['id'].toString().substring(ticket['id'].toString().length - 4)}',
        ),
        trailing: Text(
          ticket['createdAt'].toString().split('T').last.substring(0, 5),
        ),
      ),
    );
  }

  Widget _buildInventoryAlerts(List items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Inventory Alerts',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 12),
        ...items
            .map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.red[100]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    Text(
                      '${item['quantityInStock']} ${item['unit']} left',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ],
    );
  }
}
