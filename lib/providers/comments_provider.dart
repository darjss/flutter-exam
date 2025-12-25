import 'dart:async';
import 'package:flutter/material.dart';
import '../models/comment.dart';
import '../services/firestore_service.dart';

class CommentsProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Comment> _comments = [];
  int? _currentProductId;
  StreamSubscription? _subscription;
  bool _isLoading = false;
  String? _error;

  List<Comment> get comments => _comments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void loadComments(int productId) {
    if (_currentProductId == productId) return;

    _currentProductId = productId;
    _subscription?.cancel();
    _comments = [];
    _isLoading = true;
    notifyListeners();

    _subscription = _firestoreService
        .getComments(productId)
        .listen(
          (comments) {
            _comments = comments;
            _isLoading = false;
            notifyListeners();
          },
          onError: (e) {
            _error = e.toString();
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<bool> addComment({
    required int productId,
    required String userId,
    required String userEmail,
    required String text,
  }) async {
    try {
      await _firestoreService.addComment(
        productId: productId,
        userId: userId,
        userEmail: userEmail,
        text: text,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteComment(int productId, String commentId) async {
    try {
      await _firestoreService.deleteComment(productId, commentId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearComments() {
    _subscription?.cancel();
    _comments = [];
    _currentProductId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
