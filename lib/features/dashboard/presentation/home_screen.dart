import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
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
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 10), // Increased top padding for status bar
            child: Row(
              children: [
                // 1. Profile Picture Placeholder
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[200],
                      image: const DecorationImage(
                        image: AssetImage('assets/profile.png'), // Replace with actual asset path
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
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, size: 20, color: Colors.black87),
                        const SizedBox(width: 5),
                        Text(
                          'Noida',
                          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                        const Icon(Icons.keyboard_arrow_down, size: 20, color: Colors.black54),
                      ],
                    ),
                  ),
                ),

                // 3. Right Side Icons (Wallet and Bell/Notification)
                const SizedBox(width: 105),
                _buildCircleIcon(
                  Icons.account_balance_wallet_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WalletScreen(),
                      ),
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
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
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
                contentPadding: const EdgeInsets.symmetric(vertical: 15), // Adjust padding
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
                      icon: Icons.book_outlined,
                      color: Colors.red[100]!,
                      category: CatalogCategory.books,
                    ),
                    _buildCategoryCard(
                      title: 'STONES',
                      icon: Icons.diamond_outlined,
                      color: Colors.green[100]!,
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
            height: 140,

            margin: const EdgeInsets.symmetric(horizontal: 25,vertical: 10),
            padding: const EdgeInsets.all(0),
            decoration: BoxDecoration(
              color: const Color(0xFF67B799), // Adjusted green background
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '50% OFF on',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'STONES',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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
                  // Placeholder for the diamond/gem image
                  const Icon(Icons.diamond, size: 60, color: Colors.white),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Top 10 Items (Placeholder for horizontal list)
          _buildItemSection('Top 10 Items', _products),

          // Recently Viewed (Placeholder for horizontal list)
          _buildItemSection('Recently Viewed', _products.reversed.toList()),

          // Spin the Wheel Banner (Yellow section)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              height: 160,
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(
                  0xFFE5B865,
                ), // Adjusted yellow/brown background
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Spine the',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: _primaryDark,
                        ),
                      ),
                      Text(
                        'wheel',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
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
          ),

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
    required IconData icon,
    required Color color,
    required CatalogCategory category,
  }) {
    final cardWidth = (MediaQuery.of(context).size.width - 60) / 2;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CategoryScreen(category: category),
          ),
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
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: Icon(icon, color: _primaryDark, size: 30),
            ),
            const SizedBox(height: 5),
            Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'View all',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.blue),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 250, // Height for horizontal list items
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 20 : 10,
                  right: index == products.length - 1 ? 20 : 0,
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
    return InkWell(
      onTap: () {
        // Ensure ProductDetailScreen is defined or remove this block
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
          debugPrint('Error navigating: ProductDetailScreen might be missing.');
        }
      },
      child: Container(
        width: 150, // Fixed width for horizontal scroll
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: AssetImage(product['image'] as String),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  top: 5,
                  right: 5,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      product['discountLabel'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              product['title'] as String,
              style: GoogleFonts.poppins(fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Text(
                  '₹${product['price']}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: _primaryDark,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  '₹${product['mrp']}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  product['discount'] as String,
                  style: GoogleFonts.poppins(fontSize: 10, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.centerRight,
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
                  backgroundColor: _primaryDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  minimumSize: const Size(0, 25),
                ),
                child: Text(
                  'Add to cart',
                  style: GoogleFonts.poppins(fontSize: 10, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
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
      backgroundColor: Colors.grey[50], // Light background for the overall app
      // Use a SafeArea to ensure content starts below the status bar
      body: SafeArea(
        child: _selectedIndex == 0
            ? getHomeTabContent()
            : _widgetOptions.elementAt(_selectedIndex),
      ),

      // Custom Floating Bottom Navigation Bar
      bottomNavigationBar: BottomAppBar(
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

// Placeholder for the Home Tab widget content
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return _HomeScreenState().getHomeTabContent();
  }
}
