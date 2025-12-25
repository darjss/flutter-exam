import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/favorite_item.dart';
import '../models/comment.dart';
import '../models/product.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== CART OPERATIONS ====================

  // Get cart items stream for a user
  Stream<List<CartItem>> getCartItems(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CartItem.fromFirestore(doc.data()))
              .toList(),
        );
  }

  // Add item to cart
  Future<void> addToCart(
    String userId,
    Product product, {
    int quantity = 1,
  }) async {
    final cartRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(product.id.toString());

    final doc = await cartRef.get();

    if (doc.exists) {
      // Update quantity if item already exists
      final currentQuantity = doc.data()!['quantity'] as int;
      await cartRef.update({'quantity': currentQuantity + quantity});
    } else {
      // Add new item
      final cartItem = CartItem(
        productId: product.id,
        title: product.title,
        price: product.price,
        image: product.image,
        quantity: quantity,
        addedAt: DateTime.now(),
      );
      await cartRef.set(cartItem.toFirestore());
    }
  }

  // Update cart item quantity
  Future<void> updateCartItemQuantity(
    String userId,
    int productId,
    int quantity,
  ) async {
    if (quantity <= 0) {
      await removeFromCart(userId, productId);
    } else {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(productId.toString())
          .update({'quantity': quantity});
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(String userId, int productId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(productId.toString())
        .delete();
  }

  // Clear entire cart
  Future<void> clearCart(String userId) async {
    final cartRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('cart');
    final snapshot = await cartRef.get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // ==================== FAVORITES OPERATIONS ====================

  // Get favorites stream for a user
  Stream<List<FavoriteItem>> getFavorites(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FavoriteItem.fromFirestore(doc.data()))
              .toList(),
        );
  }

  // Check if product is favorite
  Future<bool> isFavorite(String userId, int productId) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(productId.toString())
        .get();
    return doc.exists;
  }

  // Toggle favorite
  Future<bool> toggleFavorite(String userId, Product product) async {
    final favRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(product.id.toString());

    final doc = await favRef.get();

    if (doc.exists) {
      await favRef.delete();
      return false;
    } else {
      final favoriteItem = FavoriteItem(
        productId: product.id,
        title: product.title,
        price: product.price,
        image: product.image,
        addedAt: DateTime.now(),
      );
      await favRef.set(favoriteItem.toFirestore());
      return true;
    }
  }

  // ==================== COMMENTS OPERATIONS ====================

  // Get comments for a product
  Stream<List<Comment>> getComments(int productId) {
    return _firestore
        .collection('products')
        .doc(productId.toString())
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Comment.fromFirestore(doc)).toList(),
        );
  }

  // Add comment to a product
  Future<void> addComment({
    required int productId,
    required String userId,
    required String userEmail,
    required String text,
  }) async {
    await _firestore
        .collection('products')
        .doc(productId.toString())
        .collection('comments')
        .add({
          'userId': userId,
          'userEmail': userEmail,
          'text': text,
          'createdAt': Timestamp.now(),
        });
  }

  // Delete comment
  Future<void> deleteComment(int productId, String commentId) async {
    await _firestore
        .collection('products')
        .doc(productId.toString())
        .collection('comments')
        .doc(commentId)
        .delete();
  }
}
