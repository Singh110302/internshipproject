import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.category});

  final CatalogCategory category;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late String _selectedFilter;

  @override
  void initState() {
    super.initState();
    final filters = context.read<AppState>().getCatalogFilters(widget.category);
    _selectedFilter = filters.isNotEmpty ? filters.first : '';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final items = appState.getCatalogItems(widget.category);
    final filters = appState.getCatalogFilters(widget.category);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _pageTitle,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(),
            const SizedBox(height: 24),
            Text(
              _sectionTitle,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilters(filters),
                const SizedBox(width: 4),
                Expanded(
                  child: GridView.builder(
                    itemCount: items.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _ProductCard(item: item);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    final colors = widget.category == CatalogCategory.stones
        ? const [Color(0xFF0F172A), Color(0xFF1E293B)]
        : const [Color(0xFF3B82F6), Color(0xFF2563EB)];

    final title = widget.category == CatalogCategory.stones
        ? 'Gem Stones on best prices with 100% Guaranteed!!'
        : 'Get the best deals on notebooks with unbeatable prices and guaranteed satisfaction.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _sectionTitle,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Icon(
            widget.category == CatalogCategory.stones
                ? Icons.diamond
                : Icons.menu_book_outlined,
            size: 48,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(List<String> filters) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 80),
      child: Column(
        children: filters
            .map(
              (filter) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _FilterTile(
              title: filter,
              icon: _filterIcon(filter),
              isSelected: _selectedFilter == filter,
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
            ),
          ),
        )
            .toList(),
      ),
    );
  }

  IconData _filterIcon(String filter) {
    switch (filter) {
      case 'Composition':
        return Icons.auto_awesome;
      case 'By Color Family':
        return Icons.palette_outlined;
      case 'By Zodiac Use':
        return Icons.star_outline;
      case 'By Shape':
        return Icons.category_outlined;
      case 'By Purpose':
        return Icons.track_changes_outlined;
      case 'By Origin':
        return Icons.public_outlined;
      case 'By Binding Type':
        return Icons.library_books_outlined;
      case 'By Size':
        return Icons.crop_5_4_outlined;
      case 'By Page Style':
        return Icons.layers_outlined;
      case 'By Brand':
        return Icons.label_outline;
      default:
        return Icons.tune_outlined;
    }
  }

  String get _pageTitle {
    switch (widget.category) {
      case CatalogCategory.books:
        return 'Notebooks';
      case CatalogCategory.stones:
        return 'Stones';
    }
  }

  String get _sectionTitle {
    switch (widget.category) {
      case CatalogCategory.books:
        return 'Notebooks';
      case CatalogCategory.stones:
        return 'All Gem Stones';
    }
  }
}

class _FilterTile extends StatelessWidget {
  const _FilterTile({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isSelected ? const Color(0xFF1A5A0A).withOpacity(0.08) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF1A5A0A) : Colors.grey.shade300,
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF1A5A0A)),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
//Product card
class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.item});

  final CatalogItem item;

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  image: DecorationImage(
                    image: AssetImage(item.image),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.name,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, size: 10, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  '${item.rating.toStringAsFixed(1)} (${item.reviews} reviews)',
                  style: GoogleFonts.poppins(fontSize: 8, color: Colors.grey[600]),
                ),
              ],
            ),
            // Reduced spacing from 8 to 6 to save 2 pixels
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  '₹${item.price.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A5A0A),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '₹${item.mrp.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
            // Reduced spacing from 10 to 8 to save 2 pixels
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  appState.addCatalogItemToCart(item);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${item.name} added to cart'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A5A0A),
                  padding: EdgeInsets.symmetric(vertical: 8,horizontal: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Add to cart',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
