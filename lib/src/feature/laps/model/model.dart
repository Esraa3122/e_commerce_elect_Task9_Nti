class ModelLapCategory {
  const ModelLapCategory({
    required this.id,
    required this.name,
    required this.status,
    required this.image,
    required this.description,
    required this.category,
    required this.price,
  });
  final String id, name, status, image, description, category;
  final num price;

  factory ModelLapCategory.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] as String?)?.trim();
    return ModelLapCategory(
      id: json['_id'] as String,
      name: name == null || name.isEmpty ? 'Laptop' : name,
      status: json['status'] as String? ?? '',
      image: json['image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Laptops',
      price: json['price'] as num,
    );
  }
}
