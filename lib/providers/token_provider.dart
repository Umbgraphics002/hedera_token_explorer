import 'package:flutter/material.dart';
import '../models/token.dart';
import '../services/api_service.dart';

class TokenProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Token> tokens = [];
  bool loading = false;
  bool hasMore = true;
  int _currentPage = 1;
  final int _pageSize = 20;

  bool get isLoading => loading;

  get error => null;

  Future<void> loadInitial() async {
    loading = true;
    hasMore = true;
    _currentPage = 1;
    tokens = [];
    notifyListeners();

    try {
      final newTokens =
          await _api.fetchTokensPage(page: _currentPage, limit: _pageSize);
      tokens = newTokens;
      hasMore = newTokens.length == _pageSize;
    } catch (e) {
      debugPrint('Error loading initial tokens: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (loading || !hasMore) return;

    loading = true;
    notifyListeners();

    try {
      _currentPage++;
      final newTokens =
          await _api.fetchTokensPage(page: _currentPage, limit: _pageSize);
      tokens.addAll(newTokens);
      hasMore = newTokens.length == _pageSize;
    } catch (e) {
      debugPrint('Error loading more tokens: $e');
      hasMore = false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void loadMoreTokens() {}

  void loadInitialTokens() {}

  Future getTokenDetails(String id) async {}
}
