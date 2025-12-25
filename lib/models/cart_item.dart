import 'package:cloud_firestore/cloud_firestore.dart';

class CartItem {
  final int productId;
  final String title;
  final double price;
  final String image;
  final int quantity;
  final DateTime addedAt;

  CartItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
    required this.addedAt,
  });

  factory CartItem.fromFirestore(Map<String, dynamic> data) {
    return CartItem(
      productId: data['productId'] as int,
      title: data['title'] as String,
      price: (data['price'] as num).toDouble(),
      image: data['image'] as String,
      quantity: data['quantity'] as int,
      addedAt: (data['addedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'image': image,
      'quantity': quantity,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      title: title,
      price: price,
      image: image,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt,
    );
  }

  double get totalPrice => price * quantity;
}
