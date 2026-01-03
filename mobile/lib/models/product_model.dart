class Product {
  final int id;
  final int companyId;
  final int? categoryId;
  final int? supplierId;
  final String sku;
  final String name;
  final String? description;
  final String? barcode;
  final int currentStock;
  final int reorderPoint;
  final String? categoryName;
  final String? supplierName;

  Product({
    required this.id,
    required this.companyId,
    this.categoryId,
    this.supplierId,
    required this.sku,
    required this.name,
    this.description,
    this.barcode,
    required this.currentStock,
    required this.reorderPoint,
    this.categoryName,
    this.supplierName,
  });

  bool get isLowStock => currentStock <= reorderPoint;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      companyId: json['company_id'] as int,
      categoryId: json['category_id'] as int?,
      supplierId: json['supplier_id'] as int?,
      sku: json['sku'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      barcode: json['barcode'] as String?,
      currentStock: json['current_stock'] as int,
      reorderPoint: json['reorder_point'] as int,
      categoryName: json['category_name'] as String?,
      supplierName: json['supplier_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sku': sku,
      'name': name,
      'description': description,
      'barcode': barcode,
      'category_id': categoryId,
      'supplier_id': supplierId,
      'current_stock': currentStock,
      'reorder_point': reorderPoint,
    };
  }
}

