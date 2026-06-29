class Product {
  int? id;
  String name;
  double price;
  int quantity;
  String description;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'description': description,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price'].toDouble(),
      quantity: map['quantity'],
      description: map['description'],
    );
  }
}