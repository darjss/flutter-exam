import 'dart:async';
import 'package:flutter/material.dart';
import '../models/favorite_item.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class FavoritesProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<FavoriteItem> _items = [];
  String? _userId;
  StreamSubscription? _subscription;
  bool _isLoading = false;

  List<FavoriteItem> get items => _items;
  bool get isLoading => _isLoading;
  int get itemCount => _items.length;

  void setUser(String? userId) {
    if (_userId == userId) return;

    _userId = userId;
    _subscription?.cancel();

    if (userId != null) {
      _subscription = _firestoreService.getFavorites(userId).listen((items) {
        _items = items;
        notifyListeners();
      });
    } else {
      _items = [];
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(Product product) async {
    if (_userId == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.toggleFavorite(_userId!, product);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(int productId) {
    return _items.any((item) => item.productId == productId);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
