import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
    _gallery = List<String>.from(widget.product['gallery'] ?? [widget.product['image']]);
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 18),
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
            Divider(color: Colors.grey,),
            _buildConfidenceSection(textTheme),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 28),
              Divider(color: Colors.grey,),
              Text(
                'You might also like',
                style: textTheme.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 230,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: suggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) => _SuggestionCard(item: suggestions[index]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeroGallery(TextStyle textTheme) {
    final radius = BorderRadius.circular(26);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: radius,
          child: AspectRatio(
            aspectRatio: 1.05,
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
          top: 18,
          right: 18,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _isFavourite = !_isFavourite),
            child: Container(
              height: 44,
              width: 44,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Color(0x22000000), blurRadius: 10),
                ],
              ),
              child: Icon(
                _isFavourite ? Icons.favorite : Icons.favorite_border,
                color: _isFavourite ? const Color(0xFFEB4D8A) : Colors.grey.shade600,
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
                    color: index == _currentPage ? const Color(0xFF1A5A0A) : Colors.white70,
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
          style: textTheme.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '₹$price',
              style: textTheme.copyWith(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.black),
            ),
            const SizedBox(width: 8),
            Text(
              '₹$mrp',
              style: textTheme.copyWith(
                fontSize: 16,
                color: Colors.grey,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              discount as String,
              style: textTheme.copyWith(fontSize: 16, fontWeight: FontWeight.w500, color: const Color(0xFF1A5A0A)),
            ),
            const Spacer(),
            Text(
              '($reviews reviews)',
              style: textTheme.copyWith(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.star, color: Color(0xFFFFC107), size: 18),
            const SizedBox(width: 4),
            Text(
              rating,
              style: textTheme.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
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
          style: textTheme.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 10),
        Text(
          widget.product['description'] as String,
          style: textTheme.copyWith(fontSize: 14, color: Colors.black87, height: 1.55),
        ),
      ],
    );
  }

  Widget _buildExchangeBanner(TextStyle textTheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x11000000), blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8ED),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.refresh, color: Color(0xFF1A5A0A)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '7 Days Easy Exchange',
                  style: textTheme.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enjoy easy exchange or replacement within 7 days of delivery.',
                  style: textTheme.copyWith(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityPicker(TextStyle textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quantity',
          style: textTheme.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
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
                      child: Text('Quantity: $value', style: textTheme.copyWith(fontSize: 14)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _quantity = value);
                }
              },
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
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
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${widget.product['title']} added to cart ($_quantity pc)'),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A5A0A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: const StadiumBorder(),
          ),
          child: Text('Add to cart', style: textTheme.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3D5AFE),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: const StadiumBorder(),
          ),
          child: Text('Buy Now', style: textTheme.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildConfidenceSection(TextStyle textTheme) {
    final items = [
      const _ConfidenceItem(icon: Icons.local_shipping_outlined, label: 'Free Delivery'),
      const _ConfidenceItem(icon: Icons.lock_outline, label: 'Secure transactions'),
      _ConfidenceItem(icon: Icons.backpack_outlined, label: 'Non-Returnable',),
      const _ConfidenceItem(icon: Icons.verified_user_outlined, label: 'Warranty Policy'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop with confidence',
          style: textTheme.copyWith(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Wrap(
          runSpacing: 8,
          spacing: 30,
          children: items
              .map(
                (item) => _ConfidenceTile(item: item),
              )
              .toList(),
        ),
      ],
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
      width: 140,
      child: Row(
        children: [
          Container(
            height: 38,
            width: 45,
            decoration: BoxDecoration(

              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, size: 20, color: Colors.black),
          ),
          const SizedBox(width: 10),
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
  const _SuggestionCard({required this.item});

  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.poppins();
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E5E5), width: 1.1),
        boxShadow: const [
          BoxShadow(color: Color(0x11000000), blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: AspectRatio(
              aspectRatio: 0.9,
              child: Image.asset(
                item['image'] as String,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '₹${item['price']}',
                      style: textTheme.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '₹${item['mrp']}',
                      style: textTheme.copyWith(
                        fontSize: 12,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Color(0xFFFFC107)),
                    const SizedBox(width: 4),
                    Text(
                      (item['rating'] as num).toStringAsFixed(1),
                      style: textTheme.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF136422),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: const StadiumBorder(),
                    ),
                    child: Text('Add to cart', style: textTheme.copyWith(fontSize: 12, fontWeight: FontWeight.w500)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
