import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart'; // Source of CartItem and CatalogCategory
import '../../cart/presentation/cart_screen.dart';
import '../../order/presentation/order_&_wishlist_screen.dart';
import '../../../screens/product_detail_screen.dart'; // Ensure this file exists or remove the import if not needed.
import '../../profile/presentation/profile_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import '../../catalog/presentation/category_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../game/presentation/game_dashboard_screen.dart';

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
    const HomeTab(),
    const GameDashboardScreen(),
    const WalletScreen(),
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

  // 1. Home Tab
  Widget getHomeTabContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20,20,20,10,),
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
                      image:  DecorationImage(
                        image: AssetImage(
                          'assets/profile1.png',
                        ),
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
                Consumer<AppState>(
                  builder: (context, appState, _) {
                    return _buildCircleIcon(
                      Icons.notifications_none,
                      badgeCount: appState.unreadNotificationCount,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const NotificationsScreen(),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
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

          const SizedBox(height: 10),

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
                    // Left side: Category text
                    Text(
                      'Category',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    Row(
                      children: [
                        Text(
                          'View all',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(
                          width: 1,
                        ), // 👈 reduces space between text & icon
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF1A73E8),
                            border: Border.all(color: const Color(0xFF1A73E8)),
                          ),
                          child: const Icon(
                            Icons.chevron_right,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildCategoryCard(
                        title: 'NOTEBOOKS',
                        imageAsset: 'assets/books.png',
                        backgroundColor: Colors.transparent,
                        category: CatalogCategory.books,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildCategoryCard(
                        title: 'STONES',
                        imageAsset: 'assets/gemstones.png',
                        backgroundColor: Colors.transparent,
                        category: CatalogCategory.stones,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// 50% Off Banner(green section)
          Container(
            height: 170,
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
          const SizedBox(height: 20),

          // Top 10 Items (Placeholder for horizontal list)
          _buildItemSection('Top 10 Items', _products),
          const SizedBox(height: 20),

          // Recently Viewed (Placeholder for horizontal list)
          _buildItemSection('Recently Viewed', _products.reversed.toList()),
          const SizedBox(height: 20),

          /// Spin the Wheel Banner (Yellow section)
          Container(
            height: 170,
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

          const SizedBox(height: 20),
          // Trending Items (Placeholder for horizontal list)
          _buildItemSection('Trending Items', _products),

          const SizedBox(height: 40), // Ensure space above bottom nav
        ],
      ),
    );
  }

  // Helper for creating the circular icons (Wallet and Notification)
  Widget _buildCircleIcon(
    IconData icon, {
    VoidCallback? onTap,
    int badgeCount = 0,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300, width: 1.5),
              color: Colors.white,
            ),
            child: Icon(icon, color: Colors.black87, size: 24),
          ),
          if (badgeCount > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEB4D8A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 1),
                ),
                child: Text(
                  badgeCount > 9 ? '9+' : badgeCount.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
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
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CategoryScreen(category: category)),
        );
      },
      child: Container(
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
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {},
                child: Row(
                  children: [
                    Text(
                      'View all',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF1A73E8),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1A73E8),
                        border: Border.all(
                          color: const Color(0xFF1A73E8),
                          width: 1.3,
                        ),
                      ),
                      child: const Icon(
                        Icons.chevron_right,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 260, // Height for horizontal list items
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 16 : 8,
                  right: index == products.length - 1 ? 16 : 8,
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
                  relatedProducts: _products,
                ),
              ),
            );
          },
          child: Container(
            width: 160, // reduced width for tighter layout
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
                            'assets/notebook.png',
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
                                product['rating'].toString(),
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${product['price']}',
                              style: GoogleFonts.poppins(
                                fontSize: 14 * textScale,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF111111),
                              ),
                            ),
                            SizedBox(width: 6 * spacingScale),
                            Text(
                              '₹${product['mrp']}',
                              style: GoogleFonts.poppins(
                                fontSize: 13 * textScale,
                                color: const Color(0xFF8A8A8A),
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            SizedBox(width: 24 * spacingScale),
                            Text(
                              product['discount'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 13 * textScale,
                                color: const Color(0xFF535353),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product['title'] as String,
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

      bottomNavigationBar: _BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: SizedBox(
        height: 92,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.grey.shade300, width: 1.2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _NavButton(
                    assetIconPath: 'assets/home_icon.png',
                    label: 'Home',
                    isActive: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  const SizedBox(width: 88), // space for center button
                  _NavButton(
                    assetIconPath: 'assets/wallet_das.png',
                    label: 'Wallet',
                    isActive: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: GestureDetector(
                onTap: () => onTap(1),
                child: Column(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF1E1F24),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/g_logo1.png',
                          width: 44,
                          height: 44,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Game',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _primaryDark,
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
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    this.assetIconPath,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String? assetIconPath;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = isActive ? _primaryDark : _inActiveIconColor;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (assetIconPath != null)
            Image.asset(
              assetIconPath!,
              width: 20,
              height: 20,
              color: color,
              colorBlendMode: BlendMode.srcIn,
            )
          else
            Icon(Icons.circle, size: 28, color: color),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 38,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF59C08C), Color(0xFF3AAD6B)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.centerRight,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0D3F23),
            ),
          ),
        ),
        Positioned(
          left: -18,
          top: 0,
          bottom: 0,
          child: ClipPath(
            clipper: _BadgeNotchClipper(),
            child: Container(
              width: 56,
              decoration: const BoxDecoration(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _BadgeNotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - 20, 0)
      ..quadraticBezierTo(
        size.width,
        size.height / 2,
        size.width - 20,
        size.height,
      )
      ..lineTo(0, size.height)
      ..quadraticBezierTo(20, size.height / 2, 0, 0)
      ..close();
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
