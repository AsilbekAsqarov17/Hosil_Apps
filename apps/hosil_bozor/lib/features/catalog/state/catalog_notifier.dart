import 'package:flutter/foundation.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../../../data/repositories/catalog_repository.dart';

enum CatalogStatus { initial, loading, loaded, empty, error }

/// State management controller for Hosil Bozor catalog browsing and discovery.
class CatalogNotifier extends ChangeNotifier {
  final CatalogRepository _repository;

  CatalogStatus _status = CatalogStatus.initial;
  List<CategoryModel> _categories = [];
  String? _selectedCategoryId;
  String _searchQuery = '';

  List<CatalogProductSummary> _products = [];
  int _currentPage = 0;
  bool _hasMore = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  bool _isNetworkError = false;

  CatalogNotifier({required CatalogRepository repository})
      : _repository = repository;

  CatalogStatus get status => _status;
  bool get isLoading => _status == CatalogStatus.loading;
  bool get isLoadingMore => _isLoadingMore;
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  List<CatalogProductSummary> get products => List.unmodifiable(_products);
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;
  bool get isNetworkError => _isNetworkError;

  /// Loads categories and the initial product feed.
  Future<void> init() async {
    _status = CatalogStatus.loading;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      // 1. Fetch categories
      _categories = await _repository.getCategories();

      // 2. Fetch initial products
      await _fetchProductsPage(page: 0, append: false);
    } on HosilNetworkException catch (e) {
      _status = CatalogStatus.error;
      _errorMessage = e.message;
      _isNetworkError = true;
      notifyListeners();
    } on HosilApiException catch (e) {
      _status = CatalogStatus.error;
      _errorMessage = e.error.message;
      _isNetworkError = false;
      notifyListeners();
    } catch (e) {
      _status = CatalogStatus.error;
      _errorMessage = 'Kutilmagan xatolik yuz berdi: $e';
      _isNetworkError = false;
      notifyListeners();
    }
  }

  /// Selects or clears a category filter.
  Future<void> selectCategory(String? categoryId) async {
    if (_selectedCategoryId == categoryId) {
      // Clear category selection if tapped again
      _selectedCategoryId = null;
    } else {
      _selectedCategoryId = categoryId;
    }
    await refresh();
  }

  /// Sets the search query and refreshes products.
  Future<void> setSearchQuery(String query) async {
    if (_searchQuery == query) return;
    _searchQuery = query;
    await refresh();
  }

  /// Refreshes the product list from page 0 using current filters.
  Future<void> refresh() async {
    _status = CatalogStatus.loading;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      await _fetchProductsPage(page: 0, append: false);
    } on HosilNetworkException catch (e) {
      _status = CatalogStatus.error;
      _errorMessage = e.message;
      _isNetworkError = true;
      notifyListeners();
    } on HosilApiException catch (e) {
      _status = CatalogStatus.error;
      _errorMessage = e.error.message;
      _isNetworkError = false;
      notifyListeners();
    } catch (e) {
      _status = CatalogStatus.error;
      _errorMessage = 'Kutilmagan xatolik yuz berdi: $e';
      _isNetworkError = false;
      notifyListeners();
    }
  }

  /// Loads the next page of products if available.
  Future<void> loadNextPage() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      await _fetchProductsPage(page: _currentPage + 1, append: true);
    } catch (_) {
      // Keep existing list on pagination failure
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> _fetchProductsPage({required int page, required bool append}) async {
    final result = await _repository.getProducts(
      categoryId: _selectedCategoryId,
      search: _searchQuery,
      page: page,
      size: 20,
    );

    if (append) {
      _products.addAll(result.content);
    } else {
      _products = result.content;
    }

    _currentPage = result.pageNumber;
    _hasMore = result.hasNextPage;

    if (_products.isEmpty) {
      _status = CatalogStatus.empty;
    } else {
      _status = CatalogStatus.loaded;
    }
    notifyListeners();
  }
}
