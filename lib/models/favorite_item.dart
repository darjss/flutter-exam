import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteItem {
  final int productId;
  final String title;
  final double price;
  final String image;
  final DateTime addedAt;

  FavoriteItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.addedAt,
  });

  factory FavoriteItem.fromFirestore(Map<String, dynamic> data) {
    return FavoriteItem(
      productId: data['productId'] as int,
      title: data['title'] as String,
      price: (data['price'] as num).toDouble(),
      image: data['image'] as String,
      addedAt: (data['addedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'image': image,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }
}
