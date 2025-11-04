import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../product/data/providers/product_service.dart';
import '../../cart/data/cart_service.dart';
import '../../../screens/product_detail_screen.dart';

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
    _filterProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterProducts() {
    final productService = context.read<ProductService>();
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

    if (_currentQuery.isEmpty) {
      _filteredProducts = allProducts;
    } else {
      _filteredProducts = allProducts.where((product) {
        final title = product['title']?.toString().toLowerCase() ?? '';
        final description = product['description']?.toString().toLowerCase() ?? '';
        final brandName = product['brandName']?.toString().toLowerCase() ?? '';
        final category = product['category']?.toString().toLowerCase() ?? '';
        final query = _currentQuery.toLowerCase();
        
        return title.contains(query) || 
               description.contains(query) || 
               brandName.contains(query) ||
               category.contains(query);
      }).toList();
    }
    
    setState(() {});
  }

  void _onSearchChanged(String query) {
    setState(() {
      _currentQuery = query;
    });
    _filterProducts();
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
              hintText: 'Search products...',
              hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
              suffixIcon: _currentQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            color: Colors.grey[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_currentQuery.isNotEmpty) ...[
                  Text(
                    'Search results for "${_currentQuery}"',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  '${_filteredProducts.length} ${_filteredProducts.length == 1 ? 'product' : 'products'} found',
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
            child: _filteredProducts.isEmpty
                ? _buildNoResults()
                : _buildProductGrid(),
          ),
        ],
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
            'No products found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currentQuery.isEmpty
                ? 'Try searching for something'
                : 'Try a different search term',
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