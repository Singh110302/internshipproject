import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../product/data/providers/product_service.dart';
import '../../cart/data/cart_service.dart';
import '../../../screens/product_detail_screen.dart';
import '../data/search_service.dart';
import '../data/voice_search_service.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({
    super.key,
    required this.searchQuery,
  });

  final String searchQuery;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _currentQuery = '';
  List<Map<String, dynamic>> _filteredProducts = [];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.searchQuery;
    _currentQuery = widget.searchQuery;
    
    // Add initial search to recent searches if not empty
    if (widget.searchQuery.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<SearchService>().addRecentSearch(widget.searchQuery.trim());
      });
    }
    
    _filterProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterProducts() {
    final productService = context.read<ProductService>();
    final searchService = context.read<SearchService>();
    
    final allProducts = productService.products.map((product) {
      return {
        '_id': product.id,
        'id': product.id,
        'title': product.productName,
        'price': product.mrp,
        'mrp': product.mrp,
        'discount': product.discount,
        'discountLabel': product.discount.isNotEmpty ? '${product.discount} OFF' : '',
        'rating': 4.5,
        'reviews': 0,
        'image': 'assets/notebook.png',
        'description': product.description,
        'brandName': product.brandName,
        'stock': product.stock,
        'category': product.category?.name ?? 'Uncategorized',
      };
    }).toList();

    // Filter to show only notebook products that match the search query
    _filteredProducts = searchService.filterNotebookProducts(allProducts, _currentQuery);
    
    setState(() {});
  }

  void _onSearchChanged(String query) {
    setState(() {
      _currentQuery = query;
    });
    _filterProducts();
    
    // Add to recent searches if not empty
    if (query.trim().isNotEmpty) {
      context.read<SearchService>().addRecentSearch(query.trim());
    }
  }

  /// Handle voice search functionality
  Future<void> _handleVoiceSearch(VoiceSearchService voiceService) async {
    if (voiceService.isListening) {
      // Stop listening if already listening
      await voiceService.stopVoiceSearch();
    } else {
      // Show demo mode indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.mic, color: Colors.white),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('🎤 Demo Mode: Listening... (3 seconds)'),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.blue,
          ),
        );
      }

      // Start voice search
      await voiceService.startVoiceSearch(
        onResult: (String recognizedWords) {
          // Update search field with recognized words
          _searchController.text = recognizedWords;
          _onSearchChanged(recognizedWords);
          
          // Show success feedback
          if (mounted) {
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('✨ Demo recognized: "$recognizedWords"'),
                    ),
                  ],
                ),
                duration: const Duration(seconds: 2),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      );
      
      // Show error if voice search failed
      if (voiceService.error != null && mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.error, color: Colors.white),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Voice Search Demo Error'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  voiceService.error!,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tip: Check microphone permissions in device settings',
                  style: TextStyle(fontSize: 11, color: Colors.white60),
                ),
              ],
            ),
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        voiceService.clearError();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search notebooks...',
              hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Voice search button
                  Consumer<VoiceSearchService>(
                    builder: (context, voiceService, child) {
                      return IconButton(
                        icon: Icon(
                          voiceService.isListening ? Icons.mic : Icons.mic_none,
                          color: voiceService.isListening 
                              ? Colors.red 
                              : (voiceService.isAvailable ? Colors.grey : Colors.grey[400]),
                          size: 20,
                        ),
                        onPressed: voiceService.isAvailable
                            ? () => _handleVoiceSearch(voiceService)
                            : null,
                      );
                    },
                  ),
                  // Clear button
                  if (_currentQuery.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    ),
                ],
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            ),
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        ),
      ),
      body: Column(
        children: [
          // Search results header
          if (_currentQuery.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              color: Colors.grey[50],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Search results for "${_currentQuery}"',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_filteredProducts.length} notebook ${_filteredProducts.length == 1 ? 'product' : 'products'} found',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          
          // Results
          Expanded(
            child: _currentQuery.isEmpty
                ? _buildRecentSearches()
                : _filteredProducts.isEmpty
                    ? _buildNoResults()
                    : _buildProductGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearches() {
    return Consumer<SearchService>(
      builder: (context, searchService, child) {
        final recentSearches = searchService.recentSearches;

        if (searchService.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Searches',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  if (recentSearches.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        searchService.clearRecentSearches();
                      },
                      child: Text(
                        'Clear All',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.red[600],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: recentSearches.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No recent searches',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Search for notebooks to see your history',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: recentSearches.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final search = recentSearches[index];
                          return _buildRecentSearchTile(search);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentSearchTile(String search) {
    return InkWell(
      onTap: () {
        _searchController.text = search;
        _onSearchChanged(search);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Icon(
              Icons.history,
              color: Colors.grey[600],
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                search,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                context.read<SearchService>().removeRecentSearch(search);
              },
              icon: Icon(
                Icons.close,
                color: Colors.grey[500],
                size: 18,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No notebook products found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching for different notebook terms',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65, // Adjusted for home screen card proportions
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: _filteredProducts.length,
        itemBuilder: (context, index) {
          final product = _filteredProducts[index];
          return _buildProductCard(product);
        },
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 300;

        double clampValue(double value, double min, double max) {
          if (value < min) return min;
          if (value > max) return max;
          return value;
        }

        final double imageHeight = clampValue(
          cardHeight * 0.44,
          cardHeight * 0.3,
          cardHeight * 0.55,
        );

        final double contentTopPadding = clampValue(cardHeight * 0.02, 4, 18);
        final double spacingScale = clampValue(cardHeight / 300, 0.5, 1.0);
        final double textScale = clampValue(cardHeight / 300, 0.65, 1.0);
        final double buttonBottomPadding = clampValue(
          cardHeight * 0.025,
          4,
          16,
        );
        final double buttonVerticalPadding = clampValue(
          cardHeight * 0.02,
          4,
          10,
        );

        return InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  product: product,
                  relatedProducts: _filteredProducts
                      .where((p) => p['id'] != product['id'])
                      .take(6)
                      .toList(),
                ),
              ),
            );
          },
          child: Container(
            width: 150, // reduced width for tighter layout
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFBDBDBD), width: .5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🖼️ Image Section
                SizedBox(
                  height: imageHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(22),
                        ),
                        child: Container(
                          width: double.infinity,
                          color: Colors.grey[200],
                          child: Image.asset(
                            product['image'] ?? 'assets/notebook.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[200],
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: Colors.black45,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 🟩 Decorative Corner Tag (bottom-right)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 40,
                          height: 18,
                          clipBehavior: Clip.antiAlias,
                          decoration: const ShapeDecoration(
                            color: Color(0xFFC7FFC9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(6),
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFFFFC107),
                                size: 14,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '4.5', // Default rating for search results
                                style: GoogleFonts.poppins(
                                  fontSize: 11 * textScale,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 🧾 Product Info Section
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12, contentTopPadding, 12, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8 * spacingScale,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/icons/prontow_coin.png',
                                  height: 14,
                                  width: 14,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${product['price']}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14 * textScale,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF111111),
                                  ),
                                ),
                              ],
                            ),
                            if (product['mrp'] != null && product['mrp'] > product['price']) ...[
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/icons/prontow_coin.png',
                                    height: 13,
                                    width: 13,
                                    color: const Color(0xFF8A8A8A),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${product['mrp']}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13 * textScale,
                                      color: const Color(0xFF8A8A8A),
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ),
                              if (product['discount'] != null) ...[
                                Text(
                                  product['discount'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13 * textScale,
                                    color: const Color(0xFF535353),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product['title'] ?? 'Unknown Product',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13 * textScale,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1C1C1C),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 🛒 Add to Cart Button
                Padding(
                  padding: EdgeInsets.fromLTRB(12, 0, 12, buttonBottomPadding),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          final productId = product['_id']?.toString() ?? product['id']?.toString();
                          if (productId == null || productId.isEmpty) {
                            throw Exception('Product ID not found');
                          }

                          await context.read<CartService>().addToCart(productId);

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${product['title']} added to cart'),
                                duration: const Duration(seconds: 1),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to add to cart: ${e.toString()}'),
                                duration: const Duration(seconds: 2),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF127432),
                        foregroundColor: Colors.white,
                        elevation: 5,
                        padding: EdgeInsets.symmetric(
                          vertical: buttonVerticalPadding,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        textStyle: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Add to cart'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}