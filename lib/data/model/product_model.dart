class ProductModel {
  final String id;
  final String name;
  final String? description;
  final double price;
  final int quantity;
  final int minQuantity;
  final int? categoryId;
  final String? categoryName;
  final String? imageUrl;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.quantity,
    required this.minQuantity,
    this.categoryId,
    this.categoryName,
    this.imageUrl,
    required this.createdAt,
  });

  // Supabase returns the related category inside "categories": {"name": "..."}
  // when we request: select=*,categories(name)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final category = json['categories'] as Map<String, dynamic>?;

    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      // numeric columns may arrive as int or double, so we convert safely.
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
      minQuantity: json['min_quantity'] as int,
      categoryId: json['category_id'] as int?,
      categoryName: category?['name'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  // Used for insert and update. We do NOT send id, user_id, created_at
  // or updated_at: the database fills them. Quantity is not sent either,
  // because it changes only through stock movements.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'min_quantity': minQuantity,
      'category_id': categoryId,
      'image_url': imageUrl,
    };
  }
}