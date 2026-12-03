class MovmentModel {
  final String id;
  final String productId;
  final String productName;
  final String type; // 'IN' or 'OUT'
  final int quantity;
  final String? notes;
  final DateTime createdAt;

  const MovmentModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    this.notes,
    required this.createdAt,
  });

  bool get isIn => type == 'IN';

  // Supabase embeds the related product inside "products": {"name": "..."}
  // when we request: select=*,products(name)
  factory MovmentModel.fromJson(Map<String, dynamic> json) {
    final product = json['products'] as Map<String, dynamic>?;

    return MovmentModel(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      productName: product?['name'] as String? ?? 'Deleted product',
      type: json['type'] as String,
      quantity: json['quantity'] as int,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}