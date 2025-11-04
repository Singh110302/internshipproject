import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../features/cart/data/cart_service.dart';
import '../features/cart/presentation/cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.relatedProducts,
  });

  final Map<String, dynamic> product;
  final List<Map<String, dynamic>> relatedProducts;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late List<String> _gallery;
  int _currentPage = 0;
  int _quantity = 1;
  bool _isFavourite = false;

  @override
  void initState() {
    super.initState();
    _gallery = List<String>.from(
      widget.product['gallery'] ?? [widget.product['image']],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.poppins();
    final suggestions = widget.relatedProducts
        .where((item) => item['id'] != widget.product['id'])
        .toList(growable: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_outlined,
            color: Colors.black87,
            size: 18,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Add to cart',
          style: textTheme.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        actions: [
          Consumer<CartService>(
            builder: (context, cartService, _) {
              return _buildCartIcon(cartService.itemCount);
            },
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroGallery(textTheme),
            const SizedBox(height: 24),
            _buildTitleSection(textTheme),
            const SizedBox(height: 20),
            _buildAboutSection(textTheme),
            const SizedBox(height: 22),
            _buildExchangeBanner(textTheme),
            const SizedBox(height: 22),
            _buildQuantityPicker(textTheme),
            const SizedBox(height: 22),
            _buildPrimaryActions(textTheme),
            const SizedBox(height: 28),
            const Divider(
              color: Colors.grey,
              thickness: 1,
              indent: 0,
              endIndent: 0,
            ),
            _buildConfidenceSection(textTheme),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 28),
              Divider(color: Colors.grey),
              const SizedBox(height: 8),
              Text(
                'You might also like',
                style: textTheme.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 230,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: suggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) =>
                      _SuggestionCard(item: suggestions[index]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeroGallery(TextStyle textTheme) {
    final radius = const BorderRadius.only(
      topLeft: Radius.circular(22),
      topRight: Radius.circular(22),
      bottomLeft: Radius.circular(22),
      bottomRight: Radius.circular(22),
    );
    return Stack(
      children: [
        ClipRRect(
          borderRadius: radius,
          child: AspectRatio(
            aspectRatio: 1.33,
            child: PageView.builder(
              itemCount: _gallery.length,
              onPageChanged: (value) => setState(() => _currentPage = value),
              itemBuilder: (context, index) {
                final image = _gallery[index];
                return Image.asset(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                );
              },
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 15,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _isFavourite = !_isFavourite),
            child: Container(
              height: 44,
              width: 44,
              decoration: const BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Color(0x22000000), blurRadius: 20),
                ],
              ),
              child: Icon(
                _isFavourite ? Icons.favorite : Icons.favorite_border,
                color: _isFavourite
                    ? const Color(0xFFEB4D8A)
                    : Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
        if (_gallery.length > 1)
          Positioned(
            bottom: 14,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _gallery.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: index == _currentPage ? 12 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: index == _currentPage
                        ? const Color(0xFF1A5A0A)
                        : Colors.white70,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTitleSection(TextStyle textTheme) {
    final price = widget.product['price'];
    final mrp = widget.product['mrp'];
    final discount = widget.product['discount'];
    final rating = (widget.product['rating'] as num).toStringAsFixed(1);
    final reviews = widget.product['reviews'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.product['title'] as String,
          style: textTheme.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/icons/prontow_coin.png',
                  height: 16,
                  width: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '$price',
                  style: textTheme.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/icons/prontow_coin.png',
                  height: 15,
                  width: 15,
                  color: Colors.grey,
                ),
                const SizedBox(width: 3),
                Text(
                  '$mrp',
                  style: textTheme.copyWith(
                    fontSize: 16,
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Text(
              discount as String,
              style: textTheme.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            const Spacer(),
            Text(
              '($reviews reviews)',
              style: textTheme.copyWith(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.star, color: Color(0xFFFFC107), size: 18),
            const SizedBox(width: 4),
            Text(
              rating,
              style: textTheme.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAboutSection(TextStyle textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About these ${widget.product['title']}',
          style: textTheme.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.product['description'] as String,
          style: textTheme.copyWith(
            fontSize: 14,
            color: Colors.black87,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildExchangeBanner(TextStyle textTheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        '7 Days Easy Exchange',
        style: textTheme.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildQuantityPicker(TextStyle textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDDDDDD)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _quantity,
              isExpanded: true,
              items: List.generate(5, (index) => index + 1)
                  .map(
                    (value) => DropdownMenuItem<int>(
                      value: value,
                      child: Text(
                        'Quantity: $value',
                        style: textTheme.copyWith(fontSize: 14),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _quantity = value);
                }
              },
              icon: const Icon(Icons.keyboard_arrow_down_rounded,size: 38,),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryActions(TextStyle textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: () async {
            try {
              final productId = widget.product['_id']?.toString() ?? widget.product['id']?.toString();
              print('[ProductDetail] Adding to cart: ${widget.product['title']}');
              print('[ProductDetail] Product ID: $productId');
              
              if (productId == null || productId.isEmpty) {
                throw Exception('Product ID not found');
              }

              // Add the item to cart using CartService
              await context.read<CartService>().addToCart(productId);

              // Check for errors
              final cartService = context.read<CartService>();
              if (cartService.error != null) {
                throw Exception('Cart service error: ${cartService.error}');
              }

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${widget.product['title']} added to cart',
                    ),
                    duration: const Duration(seconds: 1),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (e) {
              print('[ProductDetail] Error adding to cart: $e');
              if (mounted) {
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
            backgroundColor: const Color(0xFF1A5A0A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: const StadiumBorder(),
          ),
          child: Text(
            'Add to cart',
            style: textTheme.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3D5AFE),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: const StadiumBorder(),
          ),
          child: Text(
            'Buy Now',
            style: textTheme.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfidenceSection(TextStyle textTheme) {
    final items = [
      const _ConfidenceItem(
        icon: Icons.local_shipping_outlined,
        label: 'Free Delivery',
      ),
      const _ConfidenceItem(
        icon: Icons.lock_outline,
        label: 'Secure transactions',
      ),
      _ConfidenceItem(icon: Icons.backpack_outlined, label: 'Non-Returnable'),
      const _ConfidenceItem(
        icon: Icons.verified_user_outlined,
        label: 'Warranty Policy',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop with confidence',
          style: textTheme.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 9),
        Wrap(
          runSpacing: 4,
          spacing: 25,
          children: items.map((item) => _ConfidenceTile(item: item)).toList(),
        ),
      ],
    );
  }

  /// Build cart icon with badge for AppBar
  Widget _buildCartIcon(int itemCount) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CartScreen()),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 10,
                  offset: const Offset(2, 3),
                ),
              ],
            ),
            child: Image.asset(
              'assets/icons/cart.png', 
              width: 24, 
              height: 24,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.shopping_cart_outlined,
                size: 24,
                color: Colors.black87,
              ),
            ),
          ),
          if (itemCount > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.redAccent,
                ),
                child: Text(
                  itemCount.toString(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConfidenceItem {
  const _ConfidenceItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class _ConfidenceTile extends StatelessWidget {
  const _ConfidenceTile({required this.item});

  final _ConfidenceItem item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Row(
        children: [
          Container(
            height: 38,
            width: 45,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: Icon(item.icon, size: 20, color: Colors.black),
          ),
          Expanded(
            child: Text(
              item.label,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const _SuggestionCard({required this.item});

  @override
  Widget build(BuildContext context) {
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
        final double badgeOffset = clampValue(imageHeight * 0.1, 4, 14);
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
                  product: item,
                  relatedProducts: const [], // optional
                ),
              ),
            );
          },
          child: Container(
            width: 160,
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFBDBDBD), width: 0.5),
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
                            item['image'] as String,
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

                      // ⭐ Rating Badge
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
                                item['rating'].toString(),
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

                // 🧾 Info Section
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12, contentTopPadding, 12, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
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
                                  '${item['price']}',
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
                                  '${item['mrp']}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13 * textScale,
                                    color: const Color(0xFF8A8A8A),
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),
                            if (item['discount'] != null) ...[
                              SizedBox(width: 6 * spacingScale),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    item['discount'] as String,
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
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['title'] as String,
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
                          final productId = item['_id']?.toString() ?? item['id']?.toString();
                          
                          if (productId == null || productId.isEmpty) {
                            throw Exception('Product ID not found');
                          }

                          await context.read<CartService>().addToCart(productId);

                          final cartService = context.read<CartService>();
                          if (cartService.error != null) {
                            throw Exception('Cart service error: ${cartService.error}');
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${item['title']} added to cart'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to add to cart: ${e.toString()}'),
                              duration: const Duration(seconds: 2),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF127432),
                        foregroundColor: Colors.white,
                        elevation: 5,
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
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

