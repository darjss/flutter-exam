import 'dart:async';
import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class CartProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<CartItem> _items = [];
  String? _userId;
  StreamSubscription? _subscription;
  bool _isLoading = false;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  void setUser(String? userId) {
    if (_userId == userId) return;

    _userId = userId;
    _subscription?.cancel();

    if (userId != null) {
      _subscription = _firestoreService.getCartItems(userId).listen((items) {
        _items = items;
        notifyListeners();
      });
    } else {
      _items = [];
      notifyListeners();
    }
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    if (_userId == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.addToCart(_userId!, product, quantity: quantity);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    if (_userId == null) return;

    await _firestoreService.updateCartItemQuantity(
      _userId!,
      productId,
      quantity,
    );
  }

  Future<void> removeFromCart(int productId) async {
    if (_userId == null) return;

    await _firestoreService.removeFromCart(_userId!, productId);
  }

  Future<void> clearCart() async {
    if (_userId == null) return;

    await _firestoreService.clearCart(_userId!);
  }

  bool isInCart(int productId) {
    return _items.any((item) => item.productId == productId);
  }

  CartItem? getCartItem(int productId) {
    try {
      return _items.firstWhere((item) => item.productId == productId);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
