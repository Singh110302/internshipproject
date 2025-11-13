import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchService extends ChangeNotifier {
  static const String _recentSearchesKey = 'recent_searches';
  static const int _maxRecentSearches = 10;
  
  List<String> _recentSearches = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  bool get isLoading => _isLoading;
  String? get error => _error;

  SearchService() {
    _loadRecentSearches();
  }

  /// Load recent searches from SharedPreferences
  Future<void> _loadRecentSearches() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final searches = prefs.getStringList(_recentSearchesKey) ?? [];
      _recentSearches = searches;
    } catch (e) {
      _error = 'Failed to load search history: ${e.toString()}';
      debugPrint('Error loading recent searches: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a search query to recent searches
  Future<void> addRecentSearch(String query) async {
    if (query.trim().isEmpty) return;
    
    final trimmedQuery = query.trim();
    
    try {
      // Remove existing occurrence if it exists
      _recentSearches.remove(trimmedQuery);
      
      // Add to the beginning
      _recentSearches.insert(0, trimmedQuery);
      
      // Keep only the maximum number of searches
      if (_recentSearches.length > _maxRecentSearches) {
        _recentSearches = _recentSearches.sublist(0, _maxRecentSearches);
      }
      
      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_recentSearchesKey, _recentSearches);
      
      notifyListeners();
    } catch (e) {
      _error = 'Failed to save search: ${e.toString()}';
      debugPrint('Error adding recent search: $e');
      notifyListeners();
    }
  }

  /// Remove a specific search from recent searches
  Future<void> removeRecentSearch(String query) async {
    try {
      _recentSearches.remove(query);
      
      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_recentSearchesKey, _recentSearches);
      
      notifyListeners();
    } catch (e) {
      _error = 'Failed to remove search: ${e.toString()}';
      debugPrint('Error removing recent search: $e');
      notifyListeners();
    }
  }

  /// Clear all recent searches
  Future<void> clearRecentSearches() async {
    try {
      _recentSearches.clear();
      
      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentSearchesKey);
      
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear searches: ${e.toString()}';
      debugPrint('Error clearing recent searches: $e');
      notifyListeners();
    }
  }

  /// Filter products to show only notebook-related items
  List<Map<String, dynamic>> filterNotebookProducts(List<Map<String, dynamic>> products, String query) {
    // First filter for notebook-related products
    final notebookProducts = products.where((product) {
      final title = product['title']?.toString().toLowerCase() ?? '';
      final description = product['description']?.toString().toLowerCase() ?? '';
      final category = product['category']?.toString().toLowerCase() ?? '';
      final brandName = product['brandName']?.toString().toLowerCase() ?? '';
      
      // Check if product is notebook-related
      return title.contains('notebook') ||
             title.contains('book') ||
             description.contains('notebook') ||
             description.contains('book') ||
             category.contains('notebook') ||
             category.contains('book') ||
             brandName.contains('classmate') ||
             brandName.contains('notebook');
    }).toList();

    // If no query provided, return all notebook products
    if (query.trim().isEmpty) {
      return notebookProducts;
    }

    // Filter notebook products by search query
    final lowerQuery = query.toLowerCase().trim();
    return notebookProducts.where((product) {
      final title = product['title']?.toString().toLowerCase() ?? '';
      final description = product['description']?.toString().toLowerCase() ?? '';
      final brandName = product['brandName']?.toString().toLowerCase() ?? '';
      final category = product['category']?.toString().toLowerCase() ?? '';
      
      return title.contains(lowerQuery) ||
             description.contains(lowerQuery) ||
             brandName.contains(lowerQuery) ||
             category.contains(lowerQuery);
    }).toList();
  }

  /// Clear any errors
  void clearError() {
    _error = null;
    notifyListeners();
  }
}