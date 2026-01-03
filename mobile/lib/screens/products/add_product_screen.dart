import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/category_model.dart';
import '../../models/supplier_model.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _skuController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _reorderPointController = TextEditingController(text: '0');

  List<Category> _categories = [];
  List<Supplier> _suppliers = [];
  int? _selectedCategoryId;
  int? _selectedSupplierId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _barcodeController.dispose();
    _stockController.dispose();
    _reorderPointController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final authState = ref.read(authProvider);
    if (authState is! AuthenticatedAuthState) return;

    try {
      final categoriesData = await ApiService.getCategories(authState.user.companyId);
      final suppliersData = await ApiService.getSuppliers(authState.user.companyId);

      setState(() {
        _categories = categoriesData
            .map((json) => Category.fromJson(json))
            .toList();
        _suppliers = suppliersData
            .map((json) => Supplier.fromJson(json))
            .toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  String _generateSKU(String? categoryName) {
    if (categoryName == null || categoryName.isEmpty) {
      return '';
    }
    
    // Get first 4 letters of category name (uppercase, pad if needed)
    final cleanedName = categoryName
        .replaceAll(RegExp(r'[^a-zA-Z]'), '') // Remove non-letters
        .toUpperCase();
    
    final categoryPrefix = cleanedName.length >= 4
        ? cleanedName.substring(0, 4)
        : cleanedName.padRight(4, 'X'); // Pad with X if less than 4 characters
    
    // Generate random 6-digit number
    final random = Random();
    final randomNumber = random.nextInt(900000) + 100000; // 100000-999999
    
    return '$categoryPrefix$randomNumber';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final authState = ref.read(authProvider);
    if (authState is! AuthenticatedAuthState) return;

    try {
      await ApiService.createProduct(
        authState.user.companyId,
        {
          'sku': _skuController.text.trim(),
          'name': _nameController.text.trim(),
          'description': _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          'barcode': _barcodeController.text.trim().isEmpty
              ? null
              : _barcodeController.text.trim(),
          'category_id': _selectedCategoryId,
          'supplier_id': _selectedSupplierId,
          'current_stock': int.parse(_stockController.text),
          'reorder_point': int.parse(_reorderPointController.text),
        },
      );

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product created successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
          tooltip: 'Back',
        ),
        title: const Text('Add Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _skuController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'SKU *',
                  border: const OutlineInputBorder(),
                  helperText: 'Auto-generated from category',
                  suffixIcon: _selectedCategoryId != null
                      ? IconButton(
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Regenerate SKU',
                          onPressed: () {
                            final category = _categories.firstWhere(
                              (c) => c.id == _selectedCategoryId,
                            );
                            setState(() {
                              _skuController.text = _generateSKU(category.name);
                            });
                          },
                        )
                      : null,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a category to generate SKU';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Product Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _barcodeController,
                decoration: const InputDecoration(
                  labelText: 'Barcode/Code',
                  border: OutlineInputBorder(),
                  helperText: 'Optional: Enter product barcode or code',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  border: OutlineInputBorder(),
                  helperText: 'Required for SKU generation',
                ),
                items: [
                  const DropdownMenuItem<int>(
                    value: null,
                    child: Text('None'),
                  ),
                  ..._categories.map((category) => DropdownMenuItem<int>(
                        value: category.id,
                        child: Text(category.name),
                      )),
                ],
                validator: (value) {
                  if (value == null) {
                    return 'Please select a category';
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() {
                    _selectedCategoryId = value;
                    if (value != null) {
                      final category = _categories.firstWhere(
                        (c) => c.id == value,
                      );
                      _skuController.text = _generateSKU(category.name);
                    } else {
                      _skuController.clear();
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedSupplierId,
                decoration: const InputDecoration(
                  labelText: 'Supplier',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<int>(
                    value: null,
                    child: Text('None'),
                  ),
                  ..._suppliers.map((supplier) => DropdownMenuItem<int>(
                        value: supplier.id,
                        child: Text(supplier.name),
                      )),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedSupplierId = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Current Stock',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter stock';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _reorderPointController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Reorder Point',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter reorder point';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

