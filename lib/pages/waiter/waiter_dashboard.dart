import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../theme/app_colors.dart';
import '../../api/queries.dart';
import '../../api/mutations.dart';
import '../../api/auth_service.dart';

class WaiterDashboard extends StatefulWidget {
  const WaiterDashboard({super.key});

  @override
  State<WaiterDashboard> createState() => _WaiterDashboardState();
}

class _WaiterDashboardState extends State<WaiterDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final String _waiterId = AuthService.getUser()?['id'] ?? '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Waiter Dashboard',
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
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.table_bar), text: 'Tables'),
            Tab(icon: Icon(Icons.assignment), text: 'Orders'),
            Tab(icon: Icon(Icons.notifications), text: 'Alerts'),
          ],
        ),
      ),
      body: Query(
        options: QueryOptions(
          document: gql(Queries.getWaiterDashboardData),
          variables: {'waiterId': _waiterId},
          pollInterval: const Duration(seconds: 30),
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

              final data = result.data?['waiterDashboardData'];
              if (data == null)
                return const Center(child: Text('No data available'));

              return TabBarView(
                controller: _tabController,
                children: [
                  _buildTablesGrid(data['tables'], refetch),
                  _buildOrdersList(data['orders'], refetch),
                  _buildNotificationsList(data['notifications'], refetch),
                ],
              );
            },
      ),
    );
  }

  Widget _buildTablesGrid(List tables, VoidCallback? refetch) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: tables.length,
      itemBuilder: (context, index) {
        final table = tables[index];
        return _buildTableCard(table, refetch);
      },
    );
  }

  Widget _buildTableCard(Map<String, dynamic> table, VoidCallback? refetch) {
    String status = table['status'] ?? 'available';
    Color statusColor = status == 'available'
        ? Colors.green
        : (status == 'occupied' ? Colors.blue : Colors.red);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: statusColor.withOpacity(0.3), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    '${table['number']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Icon(Icons.circle, color: statusColor, size: 12),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Table ${table['number']}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              'Capacity: ${table['capacity']}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const Spacer(),
            if (status == 'needs_cleaning')
              _buildActionButon(
                'Clean',
                Colors.green,
                () => _updateTableStatus(table['id'], 'available', refetch),
              ),
            if (status == 'available')
              _buildActionButon(
                'Prepare',
                AppColors.primary,
                () => _updateTableStatus(table['id'], 'occupied', refetch),
              ),
            if (status == 'occupied')
              _buildActionButon('View Order', Colors.blue, () {}),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildActionButon(String label, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _buildOrdersList(List orders, VoidCallback? refetch) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text(
              'Order #${order['id'].toString().substring(order['id'].toString().length - 4)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Table ${order['tableNumber']} • Tsh ${order['total']}'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: (order['items'] as List)
                      .map(
                        (item) => Chip(
                          label: Text(
                            item['menuItem']['name'],
                            style: const TextStyle(fontSize: 10),
                          ),
                          backgroundColor: Colors.grey[200],
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStatusBadge(order['status']),
                if (order['status'] == 'ready')
                  TextButton(
                    onPressed: () =>
                        _updateOrderStatus(order['id'], 'served', refetch),
                    child: const Text(
                      'Serve',
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
              ],
            ),
          ),
        ).animate().slideX();
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'ready':
        color = Colors.green;
        break;
      case 'preparing':
        color = Colors.orange;
        break;
      case 'pending':
        color = Colors.yellow[800]!;
        break;
      case 'served':
        color = Colors.blue;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildNotificationsList(List notifications, VoidCallback? refetch) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final n = notifications[index];
        return ListTile(
          leading: const Icon(
            Icons.notifications_active,
            color: AppColors.primary,
          ),
          title: Text(n['message']),
          subtitle: Text(n['createdAt'] ?? ''),
          trailing: n['isRead']
              ? null
              : const CircleAvatar(radius: 4, backgroundColor: Colors.red),
        );
      },
    );
  }

  Future<void> _updateTableStatus(
    String tableId,
    String status,
    VoidCallback? refetch,
  ) async {
    final client = GraphQLProvider.of(context).value;
    final result = await client.mutate(
      MutationOptions(
        document: gql(Mutations.updateTableStatus),
        variables: {
          'input': {'tableId': tableId, 'status': status},
        },
      ),
    );
    if (result.hasException) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.exception.toString())));
    } else {
      if (refetch != null) refetch();
    }
  }

  Future<void> _updateOrderStatus(
    String orderId,
    String status,
    VoidCallback? refetch,
  ) async {
    final client = GraphQLProvider.of(context).value;
    final result = await client.mutate(
      MutationOptions(
        document: gql(Mutations.updateOrderStatus),
        variables: {
          'input': {'orderId': orderId, 'status': status},
        },
      ),
    );
    if (result.hasException) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.exception.toString())));
    } else {
      if (refetch != null) refetch();
    }
  }
}
