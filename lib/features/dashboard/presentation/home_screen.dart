import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart'; // Source of CartItem and CatalogCategory
import '../../cart/presentation/cart_screen.dart';
import '../../../screens/order_&_wishlist_screen.dart';
import '../../../screens/product_detail_screen.dart'; // Ensure this file exists or remove the import if not needed.
import '../../profile/presentation/profile_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import '../../catalog/presentation/category_screen.dart';

// Colors
const Color _primaryDark = Color(0xFF1A5A0A); // Deep green for buttons/icons
const Color _activeIconColor = Color(0xFF4CAF50); // Bright green
const Color _inActiveIconColor = Color(0xFFC0C0C0);
const Color _floatingButtonColor = Color(
  0xFF00A381,
); // Teal color for Game button

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0; // Current index for the BottomNavigationBar

  // List of widget pages for the tabs
  final List<Widget> _widgetOptions = <Widget>[
    const HomeTab(), // Placeholder for the actual home screen content
    const CartScreen(),
    const Center(child: Text("Game Screen", style: TextStyle(fontSize: 30))),
    const OrderScreen(),
    const WishlistScreen(),
  ];

  final List<Map<String, dynamic>> _products = [
    {
      'id': 1,
      'title': 'Don Quixote By Sarah Gorge',
      'price': 465,
      'mrp': 500,
      'discount': '20% off',
      'discountLabel': 'Flat 20% OFF',
      'rating': 4.7,
      'reviews': 12,
      'image': 'assets/prontowlogo.png',
      'description':
          'It is a long established fact that a reader will be distracted by the readable content of a page when looking at its layout. The point of using Lorem Ipsum is that it has a more-or-less normal distribution of letters, as opposed to using content here, making it look like readable English. Many desktop publishing packages and web page editors now use Lorem Ipsum as their default model text.',
    },
    {
      'id': 2,
      'title': 'The Stone Collector',
      'price': 325,
      'mrp': 410,
      'discount': '15% off',
      'discountLabel': 'Save 15%',
      'rating': 4.4,
      'reviews': 9,
      'image': 'assets/prontowlogo.png',
      'description':
          'Discover rare stones and their histories in this beautifully illustrated collector’s guide. Perfect for enthusiasts starting their journey or seasoned experts.',
    },
    {
      'id': 3,
      'title': 'Gardening Basics 101',
      'price': 220,
      'mrp': 280,
      'discount': '21% off',
      'discountLabel': 'Special 21% OFF',
      'rating': 4.6,
      'reviews': 7,
      'image': 'assets/prontowlogo.png',
      'description':
          'Bring your home garden to life with easy-to-follow tips, seasonal planting guides, and DIY hacks for balconies or backyards.',
    },
    {
      'id': 4,
      'title': 'Mystery of the Old Manor',
      'price': 510,
      'mrp': 640,
      'discount': '20% off',
      'discountLabel': 'Best Seller',
      'rating': 4.8,
      'reviews': 15,
      'image': 'assets/prontowlogo.png',
      'description':
          'A gripping mystery that follows an unlikely detective uncovering the secrets hidden within the walls of an ancient manor.',
    },
    {
      'id': 5,
      'title': 'Mindful Living',
      'price': 299,
      'mrp': 360,
      'discount': '17% off',
      'discountLabel': 'Limited Time',
      'rating': 4.5,
      'reviews': 6,
      'image': 'assets/prontowlogo.png',
      'description':
          'Learn practical techniques to cultivate mindfulness, reduce stress, and create lasting daily routines that support your wellbeing.',
    },
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // --- Main Tabs Content (Placeholders for complex screens) ---

  // 1. Home Tab (Based on the screenshot)
  Widget getHomeTabContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ------------------------------------------------------------------
          // NEW/UPDATED: Top Header Bar (Profile, Location, Icons)
          // ------------------------------------------------------------------
          Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              30,
              20,
              10,
            ), // Increased top padding for status bar
            child: Row(
              children: [
                // 1. Profile Picture Placeholder
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[200],
                      image: const DecorationImage(
                        image: AssetImage(
                          'assets/profile.png',
                        ), // Replace with actual asset path
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Assuming a default image if no asset is available
                    child: const Center(
                      child: Icon(Icons.person, color: Colors.black54),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // 2. Location Info
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 20,
                      color: Colors.black87,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Noida',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: Colors.black54,
                    ),
                  ],
                ),

                // 3. Spacer to push the right side icons to the edge
                const Spacer(),

                // 4. Right Side Icons (Wallet and Bell/Notification)
                _buildCircleIcon(
                  Icons.account_balance_wallet_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const WalletScreen()),
                    );
                  },
                ), // Wallet Icon
                const SizedBox(width: 10),
                _buildCircleIcon(Icons.notifications_none), // Notification Icon
              ],
            ),
          ),
          const SizedBox(height: 20),
          // ------------------------------------------------------------------
          // Search Bar
          // ------------------------------------------------------------------
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 10.0,
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search "Books, Stones"',
                hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: const Icon(
                  Icons.mic, // Changed to mic icon as per screenshot
                  color: Colors.grey,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15), // Rounded corners
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100], // Light grey background
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 15,
                ), // Adjust padding
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ------------------------------------------------------------------
          // Categories Section (BOOKS | STONES) - Remaining Content
          // ------------------------------------------------------------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Category',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'View all',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildCategoryCard(
                      title: 'BOOKS',
                      imageAsset: 'assets/books.png',
                      backgroundColor: Colors.transparent,
                      // Now using the CatalogCategory type from the import
                      category: CatalogCategory.books,
                    ),
                    _buildCategoryCard(
                      title: 'STONES',
                      imageAsset: 'assets/gemstones.png',
                      backgroundColor: Colors.transparent,
                      // Now using the CatalogCategory type from the import
                      category: CatalogCategory.stones,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 50% Off Banner
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: const Color(0xFF67B799), // Adjusted green background
            ),
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '50% OFF on',
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'STONES',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryDark,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          'Shops STONES',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // REPLACED ICON WITH ASSET IMAGE
                  Image.asset(
                    'assets/icons/diamonds.png', // Using the gemstone asset here
                    height: 130, // Set an appropriate height
                    width: 150, // Set an appropriate width
                    fit: BoxFit.contain,
                    // Fallback to Icon if image asset is not found
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.diamond,
                        size: 60,
                        color: Colors.white,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),

          // Top 10 Items (Placeholder for horizontal list)
          _buildItemSection('Top 10 Items', _products),

          const SizedBox(height: 30),

          // Recently Viewed (Placeholder for horizontal list)
          _buildItemSection('Recently Viewed', _products.reversed.toList()),

          const SizedBox(height: 30),
          // Spin the Wheel Banner (Yellow section)
          Container(
            height: 160,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(
                0xFFE5B865,
              ), // Adjusted yellow/brown background
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Spine the',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        color: _primaryDark,
                      ),
                    ),
                    Text(
                      'wheel',
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: _primaryDark,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryDark,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Text(
                        'Spine now',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Placeholder for the spin wheel image
                const Icon(Icons.casino, size: 60, color: _primaryDark),
              ],
            ),
          ),

          const SizedBox(height: 30),
          // Search by Genre (Horizontal scroll with circular images)
          Padding(
            padding: const EdgeInsets.only(left: 20.0, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Search by Genre',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildGenreCircle('Fiction', Colors.purple[100]!),
                      _buildGenreCircle('Horror', Colors.green[100]!),
                      _buildGenreCircle('Romantic', Colors.red[100]!),
                      _buildGenreCircle('Thriller', Colors.grey[100]!),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Trending Items (Placeholder for horizontal list)
          _buildItemSection('Trending Items', _products),

          const SizedBox(height: 80), // Ensure space above bottom nav
        ],
      ),
    );
  }

  // Helper for creating the circular icons (Wallet and Notification)
  Widget _buildCircleIcon(IconData icon, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
          color: Colors.white,
        ),
        child: Icon(icon, color: Colors.black87, size: 24),
      ),
    );
  }

  // Helper for Category Card
  Widget _buildCategoryCard({
    required String title,
    required String imageAsset,
    required Color backgroundColor,
    required CatalogCategory
    category, // Uses CatalogCategory from app_state.dart
  }) {
    final cardWidth = (MediaQuery.of(context).size.width - 60) / 2;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CategoryScreen(category: category)),
        );
      },
      child: Container(
        width: cardWidth,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return const Icon(Icons.broken_image);
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper for Item Section (Horizontal Scroll)
  Widget _buildItemSection(String title, List<Map<String, dynamic>> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF123462),
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6.0,
                    vertical: 4.0,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'View all',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1A73E8),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: Color(0xFF1A73E8),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 330, // Height for horizontal list items
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 20 : 16,
                  right: index == products.length - 1 ? 20 : 16,
                ),
                child: _buildProductCard(context, products[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  // Helper for a single Product Card
  Widget _buildProductCard(BuildContext context, Map<String, dynamic> product) {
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
        final double titleSpacing = clampValue(cardHeight * 0.015, 2, 10);
        final double discountSpacing = clampValue(cardHeight * 0.01, 1, 8);
        final double ratingSpacing = clampValue(cardHeight * 0.01, 1, 8);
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
        final double textScale = clampValue(cardHeight / 300, 0.65, 1.0);
        final double spacingScale = clampValue(cardHeight / 300, 0.5, 1.0);
        final double buttonFontSize = clampValue(14 * textScale, 11, 14);

        return InkWell(
          onTap: () {
            try {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(
                    product: product,
                    relatedProducts: _products,
                  ),
                ),
              );
            } catch (e) {
              debugPrint(
                'Error navigating: ProductDetailScreen might be missing.',
              );
            }
          },
          child: Container(
            width: 180,
            height: cardHeight,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: imageHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(26),
                        ),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(color: Colors.grey[200]),
                          child: Image.asset(
                            product['image'] as String,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[200],
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: badgeOffset,
                        left: 16,
                        right: 16,
                        child: _DiscountBadge(
                          label: product['discountLabel'] as String,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(18, contentTopPadding, 18, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['title'] as String,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 14 * textScale,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1C1C1C),
                          ),
                        ),
                        SizedBox(height: titleSpacing),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${product['price']}',
                              style: GoogleFonts.poppins(
                                fontSize: 18 * textScale,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF111111),
                              ),
                            ),
                            SizedBox(width: 6 * spacingScale),
                            Text(
                              '₹${product['mrp']}',
                              style: GoogleFonts.poppins(
                                fontSize: 14 * textScale,
                                color: const Color(0xFF8A8A8A),
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: discountSpacing),
                        Text(
                          product['discount'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 13 * textScale,
                            color: const Color(0xFF535353),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Spacer(),
                            const Icon(
                              Icons.star,
                              color: Color(0xFFFFC107),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              product['rating'].toString(),
                              style: GoogleFonts.poppins(
                                fontSize: 12 * textScale,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1C1C1C),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ratingSpacing),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: ratingSpacing),
                Padding(
                  padding: EdgeInsets.fromLTRB(18, 0, 18, buttonBottomPadding),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<AppState>().addItemToCart(
                          CartItem(
                            id: product['id'] as int,
                            name: product['title'] as String,
                            price: (product['price'] as num).toDouble(),
                            mrp: (product['mrp'] as num).toDouble(),
                            rating: (product['rating'] as num).toDouble(),
                            reviews: (product['reviews'] as int?) ?? 0,
                            quantity: 1,
                          ),
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product['title']} added to cart'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF127432),
                        foregroundColor: Colors.white,
                        elevation: 6,
                        padding: EdgeInsets.symmetric(
                          vertical: buttonVerticalPadding,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        textStyle: GoogleFonts.poppins(
                          fontSize: buttonFontSize,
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

  // Helper for Genre Circles
  Widget _buildGenreCircle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(right: 15),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            child: const Center(
              child: Icon(Icons.book_online, color: _primaryDark),
            ), // Icon Placeholder
          ),
          const SizedBox(height: 5),
          Text(title, style: GoogleFonts.poppins(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Use a SafeArea to ensure content starts below the status bar
      body: SafeArea(
        child: _selectedIndex == 0
            ? getHomeTabContent()
            : _widgetOptions.elementAt(_selectedIndex),
      ),

      // Custom Floating Bottom Navigation Bar
      bottomNavigationBar: BottomAppBar(
        shadowColor: Colors.grey,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _buildNavItem(0, Icons.home, 'Home'),
            _buildNavItem(1, Icons.shopping_cart, 'Cart'),
            const SizedBox(width: 40), // Space for Floating Action Button
            _buildNavItem(3, Icons.list_alt, 'Order'),
            _buildNavItem(4, Icons.favorite_border, 'Wishlist'),
          ],
        ),
      ),

      // Floating Action Button for 'Game'
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _onItemTapped(2), // Index 2 is the 'Game' screen
        backgroundColor: _floatingButtonColor,
        shape: const CircleBorder(),
        child: const Icon(Icons.gamepad, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isActive = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? _activeIconColor : _inActiveIconColor,
              size: 24,
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: isActive ? _activeIconColor : _inActiveIconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _BadgeClipper(),
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6FC191), Color(0xFF4CAF78)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _BadgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const double radius = 14;
    const double notchHeight = 10;
    const double notchWidth = 36;
    final Path path = Path();

    path.moveTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    path.lineTo(size.width, size.height - notchHeight - radius);
    path.quadraticBezierTo(
      size.width,
      size.height - notchHeight,
      size.width - radius,
      size.height - notchHeight,
    );
    path.lineTo(size.width / 2 + notchWidth / 2, size.height - notchHeight);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width / 2 - notchWidth / 2,
      size.height - notchHeight,
    );
    path.lineTo(radius, size.height - notchHeight);
    path.quadraticBezierTo(
      0,
      size.height - notchHeight,
      0,
      size.height - notchHeight - radius,
    );
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Placeholder for the Home Tab widget content
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Note: Calling _HomeScreenState().getHomeTabContent() like this is generally an anti-pattern
    // but works here because getHomeTabContent doesn't rely on mutable state properties of _HomeScreenState.
    // If you need stateful logic inside the HomeTab, consider making HomeTab a StatefulWidget
    // or passing the necessary state/logic via arguments or providers.
    return _HomeScreenState().getHomeTabContent();
  }
}
