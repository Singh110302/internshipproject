import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/state/app_state.dart';
import '../../../screens/product_detail_screen.dart';
import '../../search/presentation/catalog_search_screen.dart';
import '../../cart/data/cart_service.dart';
import '../../product/data/providers/product_service.dart';
import '../../product/data/models/product_models.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.category});

  final CatalogCategory category;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  static const List<String> _filters = <String>[
    'Size',
    'Paper Type',
    'Binding Style',
    'Usage / Purpose',
    'Cover Type',
  ];

  late String _selectedFilter;

  @override
  void initState() {
    super.initState();
    _selectedFilter = _filters.first;
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, List<_Subcategory>> options = _subcategoryOptions(
      widget.category,
    );
    final List<_Subcategory> subcategories =
        options[_selectedFilter] ?? const <_Subcategory>[];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _CategoryAppBar(title: _titleFor(widget.category)),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FilterRail(
            filters: _filters,
            selected: _selectedFilter,
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: GridView.builder(
                itemCount: subcategories.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220, // auto responsive
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final subcategory = subcategories[index];
                  return _SubcategoryCard(
                    subcategory: subcategory,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CategoryListingScreen(
                            category: widget.category,
                            filter: _selectedFilter,
                            subcategory: subcategory.title,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _titleFor(CatalogCategory category) {
    switch (category) {
      case CatalogCategory.books:
        return 'Notebooks';
      case CatalogCategory.stones:
        return 'Gemstones';
    }
  }

  Map<String, List<_Subcategory>> _subcategoryOptions(
    CatalogCategory category,
  ) {
    if (category == CatalogCategory.books) {
      return <String, List<_Subcategory>>{
        'Size': const <_Subcategory>[
          _Subcategory(title: 'A4 Notebooks', image: 'assets/icons/bookcat.png'),
          _Subcategory(title: 'A5 Notebooks', image: 'assets/icons/bookcat1.png'),
          _Subcategory(title: 'B5 Notebooks', image: 'assets/icons/bookcat2.png'),
          _Subcategory(title: 'Pocket Size', image: 'assets/icons/bookcat3.png'),
        ],
        'Paper Type': const <_Subcategory>[
          _Subcategory(title: 'Ruled', image: 'assets/icons/bookcat.png'),
          _Subcategory(title: 'Plain', image: 'assets/icons/bookcat1.png'),
          _Subcategory(title: 'Dotted', image: 'assets/icons/bookcat2.png'),
        ],
        'Binding Style': const <_Subcategory>[
          _Subcategory(title: 'Spiral', image: 'assets/icons/bookcat.png'),
          _Subcategory(title: 'Hardbound', image: 'assets/icons/bookcat1.png'),
          _Subcategory(title: 'Softbound', image: 'assets/icons/bookcat2.png'),
        ],
        'Usage / Purpose': const <_Subcategory>[
          _Subcategory(title: 'School', image: 'assets/icons/bookcat.png'),
          _Subcategory(title: 'Office', image: 'assets/icons/bookcat1.png'),
          _Subcategory(title: 'Personal', image: 'assets/icons/bookcat2.png'),
        ],
        'Cover Type': const <_Subcategory>[
          _Subcategory(title: 'Hard Cover', image: 'assets/icons/bookcat.png'),
          _Subcategory(title: 'Soft Cover', image: 'assets/icons/bookcat1.png'),
        ],
      };
    }

    return <String, List<_Subcategory>>{
      'Size': const <_Subcategory>[
        _Subcategory(title: 'Small Gems', image: 'assets/gems/gem1.png'),
        _Subcategory(title: 'Medium Gems', image: 'assets/gems/gem2.png'),
        _Subcategory(title: 'Large Gems', image: 'assets/gems/gem3.png'),
      ],
      'Paper Type': const <_Subcategory>[
        _Subcategory(title: 'Ruby', image: 'assets/gems/gem4.png'),
        _Subcategory(title: 'Emerald', image: 'assets/gems/gem5.png'),
        _Subcategory(title: 'Sapphire', image: 'assets/gems/gem6.png'),
      ],
      'Binding Style': const <_Subcategory>[
        _Subcategory(title: 'Cabochon Cut', image: 'assets/gems/gem1.png'),
        _Subcategory(title: 'Faceted Cut', image: 'assets/gems/gem2.png'),
      ],
      'Usage / Purpose': const <_Subcategory>[
        _Subcategory(title: 'Jewellery', image: 'assets/gems/gem1.png'),
        _Subcategory(title: 'Healing', image: 'assets/gems/gem2.png'),
      ],
      'Cover Type': const <_Subcategory>[
        _Subcategory(title: 'Premium', image: 'assets/gems/gem7.png'),
        _Subcategory(title: 'Everyday', image: 'assets/gems/gem8.png'),
      ],
    };
  }
}

class CategoryListingScreen extends StatefulWidget {
  const CategoryListingScreen({
    super.key,
    required this.category,
    required this.filter,
    required this.subcategory,
  });

  final CatalogCategory category;
  final String filter;
  final String subcategory;

  @override
  State<CategoryListingScreen> createState() => _CategoryListingScreenState();
}

class _CategoryListingScreenState extends State<CategoryListingScreen> {
  static const List<String> _filters = _CategoryScreenState._filters;
  static const List<_ChipAction> _chipActions = <_ChipAction>[
    _ChipAction(label: 'Filters', icon: Icons.tune_rounded),
    _ChipAction(label: 'Sorted', icon: Icons.sort_rounded),
    _ChipAction(label: 'Brands'),
    _ChipAction(label: 'Price'),
  ];

  late String _selectedFilter;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.filter;
    // Load products when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductService>().loadAllProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _CategoryAppBar(title: widget.subcategory),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FilterRail(
            filters: _filters,
            selected: _selectedFilter,
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _chipActions
                        .map((action) => _ActionChipPill(action: action))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Consumer<ProductService>(
                      builder: (context, productService, child) {
                        // Show loading state
                        if (productService.isLoading && productService.products.isEmpty) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        // Show error state
                        if (productService.error != null && productService.products.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                                const SizedBox(height: 16),
                                Text(
                                  'Failed to load products',
                                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  productService.error!,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.red),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => productService.loadAllProducts(),
                                  child: Text('Retry', style: GoogleFonts.poppins()),
                                ),
                              ],
                            ),
                          );
                        }

                        final products = productService.products;

                        // Show empty state
                        if (products.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
                                const SizedBox(height: 16),
                                Text(
                                  'No products available',
                                  style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          );
                        }

                        // Show products grid
                        return GridView.builder(
                          itemCount: products.length,
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 230, // responsive
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.60,
                          ),
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return _ListingProductCard(
                              item: product,
                              allItems: products,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// PRODUCT CARD
class _ListingProductCard extends StatelessWidget {
  const _ListingProductCard({required this.item, required this.allItems});

  final Product item;
  final List<Product> allItems;

  String _formatDiscountLabel(Product product) {
    final label = product.discount.trim();
    if (label.isNotEmpty) {
      return label;
    }

    // Since we don't have pricing fields separated in the Product model,
    // we'll use the discount string or show a default
    return 'Best price';
  }

  String _buildDescription(Product product) {
    return product.description.isNotEmpty 
        ? product.description
        : '${product.productName} is crafted with premium materials and designed to deliver reliable everyday performance.';
  }

  Map<String, dynamic> _buildProductPayload(Product product) {
    final discount = _formatDiscountLabel(product);

    return {
      'id': product.id,
      '_id': product.id,
      'title': product.productName,
      'price': product.mrp,
      'mrp': product.mrp,
      'discount': discount,
      'discountLabel': discount,
      'rating': 4.5, // Default rating as Product model doesn't have this
      'reviews': 0, // Default reviews
      'image': 'assets/notebook.png',
      'gallery': <String>['assets/notebook.png'],
      'description': _buildDescription(product),
      'brandName': product.brandName,
      'stock': product.stock,
      'category': product.category?.name ?? 'Uncategorized',
    };
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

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
          cardHeight * 0.31,
          cardHeight * 0.55,
        );
        final double badgeOffset = clampValue(imageHeight * 0.1, 4, 14);
        final double contentTopPadding = clampValue(cardHeight * 0.02, 4, 18);
        final double spacingScale = clampValue(cardHeight / 300, 0.6, 1.0);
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
            final productPayload = _buildProductPayload(item);
            final relatedProducts = allItems
                .where((other) => other.id != item.id)
                .take(8)
                .map(_buildProductPayload)
                .toList();

            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  product: productPayload,
                  relatedProducts: relatedProducts,
                ),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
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
                            'assets/notebook.png', // Use default image since Product model has image path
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

                      // ⭐ Rating Badge (bottom-right)
                      Positioned(
                        bottom: badgeOffset,
                        right: badgeOffset,
                        child: Container(
                          width: 44,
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
                                '4.5', // Default rating since Product model doesn't have rating
                                style: GoogleFonts.poppins(
                                  fontSize: 12 * textScale,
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
                    padding: EdgeInsets.fromLTRB(
                      12,
                      contentTopPadding,
                      12,
                      buttonBottomPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/icons/prontow_coin.png',
                                  height: 14,
                                  width: 14,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  item.mrp.toStringAsFixed(0),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14 * textScale,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF111111),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(width: 6 * spacingScale),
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
                                  item.mrp.toStringAsFixed(0),
                                  style: GoogleFonts.poppins(
                                    fontSize: 13 * textScale,
                                    color: const Color(0xFF8A8A8A),
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  item.discount.isNotEmpty ? item.discount : '20% off',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13 * textScale,
                                    color: const Color(0xFF535353),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 15 * textScale,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1C1C1C),
                          ),
                        ),
                        const Spacer(),

                        // 🛒 Add to Cart Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              try {
                                // Debug info
                                debugPrint('Attempting to add item to cart: ${item.productName} (ID: ${item.id})');
                                
                                // Add to cart using CartService only
                                await context.read<CartService>().addToCart(item.id.toString());
                                
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('${item.productName} added to cart'),
                                      duration: const Duration(seconds: 1),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              } catch (e) {
                                // Show error message but don't fall back to local cart
                                debugPrint('Failed to add item to cart: $e');
                                
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to add to cart: ${e.toString()}'),
                                      duration: const Duration(seconds: 2),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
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
                            ),
                            child: Text(
                              'Add to cart',
                              style: GoogleFonts.poppins(
                                fontSize: 15 * textScale,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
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

/// SUBCATEGORY CARD
class _SubcategoryCard extends StatelessWidget {
  const _SubcategoryCard({required this.subcategory, required this.onTap});

  final _Subcategory subcategory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(top: 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE3E3E3), width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  child: Image.asset(
                    subcategory.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[200],
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(22),
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  subcategory.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1C1C1C),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// FILTER RAIL
class _FilterRail extends StatelessWidget {
  const _FilterRail({
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<String> filters;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      shadowColor: Colors.black,
      color: Colors.white,
      child: Container(
        width: 110,
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: ListView(
          children: filters
              .map(
                (filter) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _FilterTile(
                    title: filter,
                    isSelected: selected == filter,
                    onTap: () => onSelected(filter),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _FilterTile extends StatelessWidget {
  const _FilterTile({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFFCFF5D9), Color(0xFFEFFAF2)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: isSelected
              ? BorderRadius.zero
              : const BorderRadius.horizontal(right: Radius.circular(16)),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: const Color(0xFF1F2933),
            ),
          ),
        ),
      ),
    );
  }
}

/// APPBAR
class _CategoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CategoryAppBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.black87),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CatalogSearchScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _ActionChipPill extends StatelessWidget {
  const _ActionChipPill({required this.action});

  final _ChipAction action;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF0F9F57)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (action.icon != null) ...[
            Icon(action.icon, size: 18, color: const Color(0xFF0F9F57)),
            const SizedBox(width: 6),
          ],
          Text(
            action.label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0F9F57),
            ),
          ),
        ],
      ),
    );
  }
}

class _Subcategory {
  const _Subcategory({required this.title, required this.image});

  final String title;
  final String image;
}

class _ChipAction {
  const _ChipAction({required this.label, this.icon});

  final String label;
  final IconData? icon;
}
