import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../theme/app_colors.dart';
import '../../api/queries.dart';
import '../../api/mutations.dart';
import '../../api/auth_service.dart';
import '../../widgets/premium_toast.dart';
import '../../components/glass_card.dart';
import '../../utils/ui_helpers.dart';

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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background decorative orbs
          Positioned(
            top: -100,
            right: -100,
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
            child: Column(
              children: [
                _buildHeader(),
                _buildTabBar(),
                Expanded(
                  child: Query(
                    options: QueryOptions(
                      document: gql(Queries.getWaiterDashboardData),
                      variables: {'waiterId': _waiterId},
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

                          final data = result.data?['waiterDashboardData'];
                          if (data == null)
                            return Center(
                              child: Text(
                                'Service Unavailable',
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            );

                          return TabBarView(
                            controller: _tabController,
                            physics: const BouncingScrollPhysics(),
                            children: [
                              _buildTablesGrid(data['tables'], refetch),
                              _buildOrdersList(data['orders'], refetch),
                              _buildNotificationsList(
                                data['notifications'],
                                refetch,
                              ),
                            ],
                          );
                        },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Elite Service',
                style: GoogleFonts.outfit(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 12,
                ),
              ),
              Text(
                'Waiter Dashboard',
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
          UIHelpers.buildThemeToggle(),
          UIHelpers.buildLanguageToggle(context),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () async {
              await AuthService.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            child: GlassCard(
              blur: 10,
              opacity: 0.1,
              padding: const EdgeInsets.all(10),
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
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: AppColors.primary,
        ),
        labelStyle: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
        unselectedLabelStyle: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white38,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'TABLES'),
          Tab(text: 'ORDERS'),
          Tab(text: 'ALERTS'),
        ],
      ),
    );
  }

  Widget _buildTablesGrid(List tables, VoidCallback? refetch) {
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 0.85,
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
    Color statusColor;
    switch (status.toLowerCase()) {
      case 'available':
        statusColor = AppColors.emerald;
        break;
      case 'occupied':
        statusColor = Colors.orange;
        break;
      case 'reserved':
        statusColor = Colors.lightBlue;
        break;
      case 'needs_cleaning':
        statusColor = Colors.redAccent;
        break;
      default:
        statusColor = Colors.grey;
    }

    return GlassCard(
      blur: 20,
      opacity: 0.05,
      borderRadius: 25,
      padding: const EdgeInsets.all(16),
      border: Border.all(color: statusColor.withOpacity(0.2), width: 1.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${table['number']}',
                  style: GoogleFonts.outfit(
                    color: statusColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
              Icon(Icons.circle, color: statusColor, size: 10)
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    duration: 1.seconds,
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1.2, 1.2),
                  )
                  .shimmer(),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            'Table ${table['number']}',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            'Capacity: ${table['capacity']}',
            style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12),
          ),
          const Spacer(),
          _buildTableActionButton(status, table['id'], refetch),
        ],
      ),
    ).animate().fadeIn().scale(delay: 100.ms, curve: Curves.easeOutBack);
  }

  Widget _buildTableActionButton(
    String status,
    String tableId,
    VoidCallback? refetch,
  ) {
    if (status == 'needs_cleaning') {
      return _actionButton(
        'CLEAR & READY',
        AppColors.emerald,
        () => _updateTableStatus(tableId, 'available', refetch),
      );
    } else if (status == 'available') {
      return _actionButton(
        'SET OCCUPIED',
        AppColors.primary,
        () => _updateTableStatus(tableId, 'occupied', refetch),
      );
    } else if (status == 'occupied') {
      return _actionButton('VIEW ORDER', Colors.orange, () {});
    }
    return const SizedBox.shrink();
  }

  Widget _actionButton(String label, Color color, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: color.withOpacity(0.3)),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersList(List orders, VoidCallback? refetch) {
    if (orders.isEmpty)
      return Center(
        child: Text(
          'No active orders',
          style: GoogleFonts.outfit(color: Colors.white38),
        ),
      );
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Container(
              margin: const EdgeInsets.only(bottom: 20),
              child: GlassCard(
                blur: 20,
                opacity: 0.05,
                borderRadius: 25,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ORDER #${order['id'].toString().substring(order['id'].toString().length - 4).toUpperCase()}',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        _buildStatusBadge(order['status']),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Table ${order['tableNumber']} • Tsh ${order['total']}',
                      style: GoogleFonts.outfit(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: (order['items'] as List)
                          .map(
                            (item) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${item['quantity']}x ${item['menuItem']['name']}',
                                style: GoogleFonts.outfit(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    if (order['status'] == 'ready') ...[
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child:
                            ElevatedButton(
                                  onPressed: () => _updateOrderStatus(
                                    order['id'],
                                    'served',
                                    refetch,
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.emerald,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: Text(
                                    'MARK AS SERVED',
                                    style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                )
                                .animate(onPlay: (c) => c.repeat())
                                .shimmer(duration: 2.seconds),
                      ),
                    ],
                  ],
                ),
              ),
            )
            .animate()
            .slideX(begin: 0.1, duration: 400.ms, curve: Curves.easeOutBack)
            .fadeIn();
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'ready':
        color = AppColors.emerald;
        break;
      case 'preparing':
        color = Colors.orange;
        break;
      case 'pending':
        color = Colors.amber;
        break;
      case 'served':
        color = Colors.blueAccent;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.outfit(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildNotificationsList(List notifications, VoidCallback? refetch) {
    if (notifications.isEmpty)
      return Center(
        child: Text(
          'No recent alerts',
          style: GoogleFonts.outfit(color: Colors.white38),
        ),
      );
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final n = notifications[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          child: GlassCard(
            blur: 15,
            opacity: 0.03,
            borderRadius: 20,
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n['message'],
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        n['createdAt'] ?? 'Just now',
                        style: GoogleFonts.outfit(
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!n['isRead'])
                  const CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.primary,
                  ),
              ],
            ),
          ),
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
      NotificationService.showToast(
        context,
        result.exception.toString(),
        isError: true,
      );
    } else {
      if (refetch != null) refetch();
      NotificationService.showToast(context, 'Table status updated to $status');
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
      NotificationService.showToast(
        context,
        result.exception.toString(),
        isError: true,
      );
    } else {
      if (refetch != null) refetch();
      NotificationService.showToast(context, 'Order marked as $status');
    }
  }
}
