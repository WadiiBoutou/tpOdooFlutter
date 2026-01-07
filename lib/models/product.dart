class Product {
  final int id;
  final String name;
  final String? description;
  final double quantity;
  final double minQuantity;
  final bool alertTriggered;

  Product({
    required this.id,
    required this.name,
    this.description,
    required this.quantity,
    required this.minQuantity,
    required this.alertTriggered,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] is bool ? null : json['description'], // Odoo returns false for empty text
      quantity: (json['quantity'] as num).toDouble(),
      minQuantity: (json['min_quantity'] as num).toDouble(),
      alertTriggered: json['alert_triggered'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'min_quantity': minQuantity,
    };
  }
}
