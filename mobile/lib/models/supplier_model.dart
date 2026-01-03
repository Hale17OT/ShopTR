class Supplier {
  final int id;
  final int companyId;
  final String name;
  final String? contactInfo;

  Supplier({
    required this.id,
    required this.companyId,
    required this.name,
    this.contactInfo,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'] as int,
      companyId: json['company_id'] as int,
      name: json['name'] as String,
      contactInfo: json['contact_info'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'contact_info': contactInfo,
    };
  }
}

