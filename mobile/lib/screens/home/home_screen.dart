import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/product_model.dart';
import '../../widgets/bottom_nav_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final authState = ref.read(authProvider);
    if (authState is! AuthenticatedAuthState) return;

    try {
      final data = await ApiService.getDashboard(authState.user.companyId);
      setState(() {
        _dashboardData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading dashboard: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState is AuthenticatedAuthState ? authState.user : null;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 32,
              height: 32,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(width: 12),
            const Text('Dashboard'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                user?.firstName[0].toUpperCase() ?? '',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User Info Card
                    if (user != null)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                                child: Text(
                                  user.firstName[0].toUpperCase(),
                                  style: const TextStyle(color: Colors.black),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.fullName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      user.roleName,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    // Low Stock Section
                    const Text(
                      'Low Stock Alert',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _dashboardData?['low_stock'] != null &&
                            (_dashboardData!['low_stock'] as List).isNotEmpty
                        ? ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount:
                                (_dashboardData!['low_stock'] as List).length,
                            itemBuilder: (context, index) {
                              final product = Product.fromJson(
                                _dashboardData!['low_stock'][index],
                              );
                              final isDarkMode = Theme.of(context).brightness ==
                                  Brightness.dark;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                color: isDarkMode
                                    ? Colors.red.shade900.withOpacity(0.3)
                                    : Colors.red.shade50,
                                child: ListTile(
                                  leading: Icon(
                                    Icons.warning,
                                    color: isDarkMode
                                        ? Colors.red.shade300
                                        : Colors.red,
                                  ),
                                  title: Text(
                                    product.name,
                                    style: TextStyle(
                                      color: isDarkMode ? Colors.white : null,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'SKU: ${product.sku}',
                                    style: TextStyle(
                                      color:
                                          isDarkMode ? Colors.grey[300] : null,
                                    ),
                                  ),
                                  trailing: Text(
                                    'Stock: ${product.currentStock}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isDarkMode
                                          ? Colors.red.shade300
                                          : Colors.red,
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        : Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'No low stock items',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                          ),
                    const SizedBox(height: 24),
                    // Recent Activity
                    const Text(
                      'Recent Activity',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _dashboardData?['recent_activity'] != null &&
                            (_dashboardData!['recent_activity'] as List)
                                .isNotEmpty
                        ? ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount:
                                (_dashboardData!['recent_activity'] as List)
                                    .length,
                            itemBuilder: (context, index) {
                              final activity =
                                  _dashboardData!['recent_activity'][index];
                              final isDarkMode = Theme.of(context).brightness ==
                                  Brightness.dark;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: Icon(
                                    activity['type'] == 'In'
                                        ? Icons.add_circle
                                        : Icons.remove_circle,
                                    color: activity['type'] == 'In'
                                        ? (isDarkMode
                                            ? Colors.green.shade400
                                            : Colors.green.shade700)
                                        : (isDarkMode
                                            ? Colors.red.shade400
                                            : Colors.red.shade700),
                                  ),
                                  title: Text(
                                      activity['product_name'] ?? 'Unknown'),
                                  subtitle: Text(
                                    '${activity['first_name']} ${activity['last_name']} - ${activity['quantity']} units',
                                  ),
                                  trailing: Text(
                                    activity['type'],
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: activity['type'] == 'In'
                                          ? (isDarkMode
                                              ? Colors.green.shade400
                                              : Colors.green.shade900)
                                          : (isDarkMode
                                              ? Colors.red.shade400
                                              : Colors.red.shade700),
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        : Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'No recent activity',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }
}
