class Category {
  final int id;
  final int companyId;
  final String name;

  Category({
    required this.id,
    required this.companyId,
    required this.name,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      companyId: json['company_id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }
}

