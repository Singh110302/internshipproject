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
              padding: const EdgeInsets.all(20.0),
              child: GridView.builder(
                itemCount: subcategories.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220, // auto responsive
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.85,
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

///Category Options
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
  static final List<_ChipAction> _chipActions = <_ChipAction>[
    const _ChipAction(label:'Filter', icon: Icons.tune_rounded),
    const _ChipAction(label: 'Sort', assetIconPath: 'assets/icons/sort.png'),
    const _ChipAction(label: 'Brands'),
    const _ChipAction(label: 'Price'),
  ];

  late String _selectedFilter;
  
  // Filter state variables
  RangeValues _priceRange = const RangeValues(0, 1000);
  String _sortBy = 'productName'; // Default sort
  String _sortOrder = 'asc';
  Set<String> _selectedBrands = <String>{};
  bool _filtersApplied = false;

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
                  const SizedBox(height: 10),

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

                        // Apply filters to get filtered products
                        final products = productService.applyFilters(
                          minPrice: _priceRange.start,
                          maxPrice: _priceRange.end,
                          brands: _selectedBrands,
                          sortBy: _sortBy,
                          sortOrder: _sortOrder,
                        );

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
                            maxCrossAxisExtent: 160, // responsive
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.75,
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

  // Filter panel methods
  void _showPriceFilterPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Price Range',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Price: ₹${_priceRange.start.round()} - ₹${_priceRange.end.round()}',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              RangeSlider(
                values: _priceRange,
                min: 0,
                max: 2000,
                divisions: 20,
                labels: RangeLabels(
                  '₹${_priceRange.start.round()}',
                  '₹${_priceRange.end.round()}',
                ),
                onChanged: (values) {
                  setModalState(() {
                    _priceRange = values;
                  });
                },
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setModalState(() {
                          _priceRange = const RangeValues(0, 2000);
                        });
                      },
                      child: Text('Reset', style: GoogleFonts.poppins()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _filtersApplied = true;
                        });
                        _applyFilters();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A5A0A),
                      ),
                      child: Text('Apply', style: GoogleFonts.poppins(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSortPanel() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sort By',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...[
              {'label': 'Name (A-Z)', 'sortBy': 'productName', 'sortOrder': 'asc'},
              {'label': 'Name (Z-A)', 'sortBy': 'productName', 'sortOrder': 'desc'},
              {'label': 'Price (Low to High)', 'sortBy': 'mrp', 'sortOrder': 'asc'},
              {'label': 'Price (High to Low)', 'sortBy': 'mrp', 'sortOrder': 'desc'},
              {'label': 'Brand (A-Z)', 'sortBy': 'brandName', 'sortOrder': 'asc'},
            ].map((option) => ListTile(
              title: Text(option['label']!, style: GoogleFonts.poppins()),
              leading: Radio<String>(
                value: '${option['sortBy']}_${option['sortOrder']}',
                groupValue: '${_sortBy}_$_sortOrder',
                onChanged: (value) {
                  setState(() {
                    _sortBy = option['sortBy']!;
                    _sortOrder = option['sortOrder']!;
                    _filtersApplied = true;
                  });
                  _applyFilters();
                  Navigator.pop(context);
                },
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  void _showBrandsPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final productService = context.read<ProductService>();
          final availableBrands = productService.products
              .map((product) => product.brandName)
              .toSet()
              .toList()
            ..sort();

          return Container(
            padding: const EdgeInsets.all(20),
            height: MediaQuery.of(context).size.height * 0.6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Brands',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: availableBrands.length,
                    itemBuilder: (context, index) {
                      final brand = availableBrands[index];
                      return CheckboxListTile(
                        title: Text(brand, style: GoogleFonts.poppins()),
                        value: _selectedBrands.contains(brand),
                        onChanged: (selected) {
                          setModalState(() {
                            if (selected == true) {
                              _selectedBrands.add(brand);
                            } else {
                              _selectedBrands.remove(brand);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setModalState(() {
                            _selectedBrands.clear();
                          });
                        },
                        child: Text('Clear All', style: GoogleFonts.poppins()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _filtersApplied = true;
                          });
                          _applyFilters();
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A5A0A),
                        ),
                        child: Text('Apply', style: GoogleFonts.poppins(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _applyFilters() {
    // Filtering is now handled in the build method using ProductService.applyFilters
    // This method just triggers a rebuild
    setState(() {
      _filtersApplied = true;
    });
  }

  void _clearAllFilters() {
    setState(() {
      _priceRange = const RangeValues(0, 2000);
      _sortBy = 'productName';
      _sortOrder = 'asc';
      _selectedBrands.clear();
      _filtersApplied = false;
    });
    _applyFilters();
  }
}

/// PRODUCT CARD
class _ListingProductCard extends StatefulWidget {
  const _ListingProductCard({required this.item, required this.allItems});

  final Product item;
  final List<Product> allItems;

  @override
  State<_ListingProductCard> createState() => _ListingProductCardState();
}

class _ListingProductCardState extends State<_ListingProductCard> {
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    // Check if product is already in wishlist
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = context.read<AppState>();
      setState(() {
        _isLiked = appState.isInWishlist(widget.item.id);
      });
    });
  }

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardHeight = 120;

        double clampValue(double value, double min, double max) {
          if (value < min) return min;
          if (value > max) return max;
          return value;
        }

        final double imageHeight = clampValue(
          cardHeight * 0.45,
          85,
          85,
        );
        final double contentTopPadding = clampValue(cardHeight * 0.02, 2, 4);
        final double spacingScale = clampValue(cardHeight / 200, 0.9, 0.9);
        final double textScale = clampValue(cardHeight / 200, 0.7, 1.0);


        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            final productPayload = _buildProductPayload(widget.item);
            final relatedProducts = widget.allItems
                .where((other) => other.id != widget.item.id)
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
              width: 135,
              height: cardHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade300, width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 6,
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
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16),),
                          child: Container(
                            width: double.infinity,
                            color: Colors.grey[200],
                            child: Image.asset(
                              'assets/notebook.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey[200],
                                alignment: Alignment.center,
                                child: const Icon(Icons.image_not_supported_outlined, color: Colors.black45,),
                              ),
                            ),
                          ),
                        ),

                        // ⭐ Rating Badge (bottom-right)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 38,
                            height: 16,
                            decoration: const ShapeDecoration(
                              color: Color(0xFFC7FFC9),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.only(topLeft: Radius.circular(6),),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.star, color: Color(0xFFFFC107), size: 13,),
                                const SizedBox(width: 2),
                                Text(
                                  '4.5', // Default rating since Product model doesn't have rating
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
                        
                        Positioned(
                          top: 1,
                          right:1,
                          child: GestureDetector(
                            onTap: () {
                              final appState = context.read<AppState>();
                              setState(() {
                                _isLiked = !_isLiked;
                              });
                              
                              if (_isLiked) {
                                appState.addToWishlist(widget.item.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${widget.item.productName} added to wishlist'),
                                    duration: const Duration(seconds: 2),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              } else {
                                appState.removeFromWishlist(widget.item.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${widget.item.productName} removed from wishlist'),
                                    duration: const Duration(seconds: 2),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                            child: Container(
                              height: 36,
                              width: 36,
                              child: Icon(
                                _isLiked ? Icons.favorite : Icons.favorite_border,
                                color: _isLiked ? const Color(0xFFF31854) : Colors.grey.shade800,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 🧾 Product Info Section
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(5, 5, 10, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6 * spacingScale,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset('assets/icons/prontow_coin.png', height: 13, width: 13),
                                  const SizedBox(width: 2),
                                  Text(
                                    widget.item.mrp.toStringAsFixed(0),
                                    style: GoogleFonts.poppins(
                                      fontSize: 14 * textScale,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF111111),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset('assets/icons/prontow_coin.png', height: 13, width: 13, color: const Color(0xFF8A8A8A)),
                                  const SizedBox(width: 2),
                                  Text(
                                    widget.item.mrp.toStringAsFixed(0),
                                    style: GoogleFonts.poppins(
                                      fontSize: 13 * textScale,
                                      color: const Color(0xFF8A8A8A),
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                widget.item.discount.isNotEmpty ? widget.item.discount : '20% off',
                                style: GoogleFonts.poppins(
                                  fontSize: 13 * textScale,
                                  color: const Color(0xFF535353),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3),
                          Flexible(
                            child: Text(
                              widget.item.productName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 14 * textScale,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1C1C1C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // 🛒 Add to Cart Button
                  Padding(
                    padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            final productId = widget.item.id.toString();
                            if (productId.isEmpty) throw Exception('Product ID missing');
                            await context.read<CartService>().addToCart(productId);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${widget.item.productName} added to cart'),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to add to cart: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF127432),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical:3),
                          minimumSize: const Size(0, 30),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18)
                          ),
                          textStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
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
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color:  Colors.grey.shade300, width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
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
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(22),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    subcategory.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1C1C1C),
                    ),
                  ),
                ),
              ],
            ),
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
        width: 80,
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
          alignment: Alignment.center,
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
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
    final categoryState = context.findAncestorStateOfType<_CategoryListingScreenState>();
    
    // Determine if this filter is active
    bool isActive = false;
    if (categoryState != null) {
      switch (action.label) {
        case 'Sort':
          isActive = categoryState._sortBy != 'productName' || categoryState._sortOrder != 'asc';
          break;
        case 'Brands':
          isActive = categoryState._selectedBrands.isNotEmpty;
          break;
        case 'Price':
          isActive = categoryState._priceRange.start != 0 || categoryState._priceRange.end != 2000;
          break;
        case 'Filter':
          isActive = categoryState._filtersApplied;
          break;
      }
    }
    
    return GestureDetector(
      onTap: () {
        if (categoryState == null) return;
        
        switch (action.label) {
          case 'Sort':
            categoryState._showSortPanel();
            break;
          case 'Brands':
            categoryState._showBrandsPanel();
            break;
          case 'Price':
            categoryState._showPriceFilterPanel();
            break;
          case 'Filter': // Filter icon - clear all filters
            categoryState._clearAllFilters();
            break;
        }
      },
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF1A5A0A)),
          color: isActive ? const Color(0xFF1A5A0A) : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (action.icon != null) ...[
              Icon(action.icon, size: 18, color: isActive ? Colors.white : const Color(0xFF1A5A0A)),
              const SizedBox(width: 4),
            ],
            if (action.assetIconPath != null) ...[
              ColorFiltered(
                colorFilter: isActive 
                    ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                    : const ColorFilter.mode(Color(0xFF1A5A0A), BlendMode.srcIn),
                child: Image.asset(action.assetIconPath!, width: 16, height: 16),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              action.label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: isActive ? Colors.white : const Color(0xFF1A5A0A),
              ),
            ),
          ],
        ),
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
/// A private constructor for creating a chip action with customizable properties.
///
/// This constructor is used to create instances of chip actions that can include
/// a label, an icon, or an asset icon path. The label is required, while the
/// icon and asset icon path are optional.
///
/// Parameters:
/// - [label]: The required text label for the chip action.
/// - [icon]: An optional icon widget to display alongside the label.
/// - [assetIconPath]: An optional path to an asset icon to display alongside the label.
  const _ChipAction({required this.label, this.icon, this.assetIconPath});

  final String label;
  final IconData? icon;
  final String? assetIconPath;
}
