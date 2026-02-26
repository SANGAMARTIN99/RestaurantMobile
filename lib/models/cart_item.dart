class CartItem {
  final String id;
  final String name;
  final double price;
  final String? image;
  int quantity;
  final List<dynamic> customizations;
  String? specialInstructions;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.image,
    this.quantity = 1,
    this.customizations = const [],
    this.specialInstructions,
  });

  double get total => price * quantity;
}
