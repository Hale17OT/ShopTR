import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/product_model.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final int productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  Product? _product;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    final authState = ref.read(authProvider);
    if (authState is! AuthenticatedAuthState) return;

    try {
      final data = await ApiService.getProduct(authState.user.companyId, widget.productId);
      setState(() {
        _product = Product.fromJson(data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading product: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState is AuthenticatedAuthState ? authState.user : null;
    final canUpdate = user?.hasPermission('products', 'update') ?? false;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
          tooltip: 'Back',
        ),
        title: const Text('Product Details'),
        actions: [
          if (canUpdate)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.go('/products/edit/${widget.productId}'),
              tooltip: 'Edit Product',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _product == null
              ? const Center(child: Text('Product not found'))
              : RefreshIndicator(
                  onRefresh: _loadProduct,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Header Card
                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: _product!.isLowStock
                                      ? Colors.red
                                      : Theme.of(context).colorScheme.primary,
                                  child: const Icon(
                                    Icons.shopping_bag,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _product!.name,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'SKU: ${_product!.sku}',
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
                        const SizedBox(height: 16),
                        // Stock Information Card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Stock Information',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Builder(
                                  builder: (context) {
                                    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
                                    return _buildInfoRow(
                                      'Current Stock',
                                      _product!.currentStock.toString(),
                                      _product!.isLowStock 
                                          ? (isDarkMode ? Colors.red.shade400 : Colors.red.shade700)
                                          : (isDarkMode ? Colors.green.shade400 : Colors.green.shade900),
                                    );
                                  },
                                ),
                                const SizedBox(height: 8),
                                _buildInfoRow(
                                  'Reorder Point',
                                  _product!.reorderPoint.toString(),
                                  Colors.orange,
                                ),
                                if (_product!.isLowStock) ...[
                                  const SizedBox(height: 12),
                                  Builder(
                                    builder: (context) {
                                      final isDarkMode = Theme.of(context).brightness == Brightness.dark;
                                      return Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: isDarkMode 
                                              ? Colors.red.shade900.withOpacity(0.3)
                                              : Colors.red.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: isDarkMode 
                                                ? Colors.red.shade700 
                                                : Colors.red.shade200,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.warning,
                                              color: isDarkMode 
                                                  ? Colors.red.shade300 
                                                  : Colors.red,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Low Stock Alert',
                                                style: TextStyle(
                                                  color: isDarkMode 
                                                      ? Colors.red.shade300 
                                                      : Colors.red[900],
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Product Details Card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Product Details',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (_product!.description != null &&
                                    _product!.description!.isNotEmpty) ...[
                                  _buildInfoRow(
                                    'Description',
                                    _product!.description!,
                                    null,
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                if (_product!.categoryName != null) ...[
                                  _buildInfoRow(
                                    'Category',
                                    _product!.categoryName!,
                                    null,
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                if (_product!.supplierName != null) ...[
                                  _buildInfoRow(
                                    'Supplier',
                                    _product!.supplierName!,
                                    null,
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                if (_product!.barcode != null &&
                                    _product!.barcode!.isNotEmpty) ...[
                                  _buildInfoRow(
                                    'Barcode',
                                    _product!.barcode!,
                                    null,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (canUpdate) ...[
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  context.go('/products/edit/${widget.productId}'),
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit Product'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildInfoRow(String label, String value, Color? valueColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: valueColor ?? Colors.black87,
              fontWeight: valueColor != null ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

