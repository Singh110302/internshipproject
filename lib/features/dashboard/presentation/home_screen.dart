import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/game/presentation/gamezone/game_zone_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/state/app_state.dart';
import '../../cart/data/cart_service.dart';
import '../../cart/presentation/cart_screen.dart';
import '../../../screens/product_detail_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import '../../catalog/presentation/category_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../common/widgets/primary_bottom_nav.dart';
import '../../product/data/providers/product_service.dart';
import '../../address/data/providers/address_service.dart';
import '../../profile/presentation/Address/address_form_screen.dart';
import '../../profile/presentation/Address/address_list_screen.dart';
import '../../wallet/data/providers/wallet_service.dart';
import '../../search/presentation/search_results_screen.dart';

// Colors
const Color _primaryDark = Color(0xFF1A5A0A);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.initialIndex = 0});

  final int initialIndex;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;
  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _widgetOptions = <Widget>[
      const HomeTab(),
      const GameZoneScreen(),
      WalletScreen(
        onClose: () {
          if (!mounted) return;
          setState(() => _selectedIndex = 0);
        },
      ),
    ];
    _selectedIndex = widget.initialIndex.clamp(0, _widgetOptions.length - 1);
  }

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

  /// Get current location and create address automatically
  Future<void> _getCurrentLocationAndCreateAddress(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Text(
              'Getting your location...',
              style: GoogleFonts.poppins(),
            ),
          ],
        ),
      ),
    );

    try {
      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context.mounted) {
          Navigator.of(context).pop(); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Location services are disabled. Please enable them.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Check location permission
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (context.mounted) {
            Navigator.of(context).pop(); // Close loading dialog
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Location permission denied',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (context.mounted) {
          Navigator.of(context).pop(); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Location permissions permanently denied. Please enable in settings.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        
        // Navigate to address form with location pre-filled
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddressFormScreen(
              location: {
                'latitude': position.latitude,
                'longitude': position.longitude,
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error getting location: ${e.toString()}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget getHomeTabContentWithProducts(
    BuildContext context, 
    List<Map<String, dynamic>> products,
    Widget Function({
      required String title,
      required String imageAsset, 
      required Color backgroundColor,
      required CatalogCategory category,
    }) buildCategoryCard,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (context.mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      );
                    }
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[200],
                      image: DecorationImage(
                        image: AssetImage('assets/profile1.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Consumer2<AddressService, CartService>(
                  builder: (context, addressService, cartService, _) {
                    final selectedAddress = cartService.selectedAddress;
                    final address = selectedAddress != null
                        ? selectedAddress.city.isNotEmpty 
                            ? selectedAddress.city 
                            : 'Unknown'
                        : 'Select Location';

                    return GestureDetector(
                      onTap: () async {
                        // If there are saved addresses, show address list
                        if (addressService.addresses.isNotEmpty) {
                          final result = await Navigator.of(context).push<String>(
                            MaterialPageRoute(
                              builder: (_) => const AddressListScreen(isSelectMode: true),
                            ),
                          );
                          
                          // If an address was selected, update cart
                          if (result != null && context.mounted) {
                            try {
                              await context.read<CartService>().selectAddress(result);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Address selected',
                                      style: GoogleFonts.poppins(),
                                    ),
                                    backgroundColor: _primaryDark,
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Failed to select address: ${e.toString()}',
                                      style: GoogleFonts.poppins(),
                                    ),
                                    backgroundColor: Colors.red,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          }
                        } else {
                          // No saved addresses, directly fetch current location
                          await _getCurrentLocationAndCreateAddress(context);
                        }
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 22,
                            color: Color(0xFF414141),
                          ),
                          SizedBox(width: 4),
                          Text(
                            address,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey.shade700
                            ),
                          ),
                          SizedBox(width: 6),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 26,
                            color: Color(0xFF414141),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Spacer(),
                Consumer<CartService>(
                  builder: (context, cartService, _) {
                    return _buildCircleIcon(
                      icon: Image.asset('assets/icons/cart.png', width: 26, height: 26),
                      badgeCount: cartService.itemCount,
                      onTap: () {
                        if (context.mounted) {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const CartScreen()),
                          );
                        }
                      },
                    );
                  },
                ),

                const SizedBox(width: 10),

                Consumer<AppState>(
                  builder: (context, appState, _) {
                    return _buildCircleIcon(
                      icon: Image.asset('assets/icons/nortification.png', width: 26, height: 26),
                      badgeCount: appState.unreadNotificationCount,
                      onTap: () async {
                        if (context.mounted) {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),


          SizedBox(height: 10),
          /// Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 4.0,
            ),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SearchResultsScreen(searchQuery: ''),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                   Image.asset('assets/icons/search.png',height: 30,
                   width: 30,),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Search "Books, Stones"',
                        style: GoogleFonts.poppins(
                          color: Colors.grey.shade500,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const Icon(Icons.mic, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),


          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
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
                  ],
                ),

                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: buildCategoryCard(
                        title: 'NOTEBOOKS',
                        imageAsset: 'assets/books.png',
                        backgroundColor: Colors.transparent,
                        category: CatalogCategory.books,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: buildCategoryCard(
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
                  SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '50% OFF on',
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          color: Color(0xFF022551),
                          fontWeight: FontWeight.w500
                        ),
                      ),
                      Text(
                        'Stones',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          color: Color(0xFF022551),
                          fontWeight: FontWeight.w500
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
                            fontSize: 16,
                            fontWeight:FontWeight.w700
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
          _buildItemSection('Top Items', products),
          const SizedBox(height: 20),
          // Recently Viewed (Placeholder for horizontal list)
          _buildItemSection('Recently Viewed', products.reversed.toList()),
          const SizedBox(height: 20),

          /// Spin the Wheel Banner (Yellow section)
          Container(
            height: 170,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(
                0xFFE5B865,
              ), // Adjusted yellow/brown background
            ),
            child: Row(
              children: [
                SizedBox(width:20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Spine the',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        color: Color(0xFF022551),
                      ),
                    ),
                    Text(
                      'wheel',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        
                        color: Color(0xFF022551),
                      ),
                    ),
                    const SizedBox(height: 5),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryDark,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Spin now',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 20),
                // Placeholder for the spin wheel imageFlexible(
                   Image.asset(
                    'assets/wheel2.png',
                    height: 220,
                    width: 220,
                    fit: BoxFit.contain,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          // Trending Items (Placeholder for horizontal list)
          _buildItemSection('Trending Items', products),

          const SizedBox(height: 40), // Ensure space above bottom nav
        ],
      ),
    );
  }

  // Helper for creating the circular icons (Wallet and Notification)
  Widget _buildCircleIcon({
    required Widget icon,
    required int badgeCount,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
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
            child: icon,
          ),
          if (badgeCount > 0)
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
                  badgeCount.toString(),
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


  // Helper for Category Card (removed from _HomeScreenState)

  // Helper for Item Section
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
                child: _buildProductCard(context, products[index], products),
              );
            },
          ),
        ),
      ],
    );
  }

  // Helper for a single Product Card
  Widget _buildProductCard(BuildContext context, Map<String, dynamic> product, List<Map<String, dynamic>> allProducts) {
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
          cardHeight * 0.40,
          cardHeight * 0.22,
          cardHeight * 0.55,
        );

        final double contentTopPadding = clampValue(cardHeight * 0.001, 3, 16);
        final double spacingScale = clampValue(cardHeight / 200, 0.2, 1.0);
        final double textScale = clampValue(cardHeight / 200, 0.60, 1.0);
        final double buttonBottomPadding = clampValue(
          cardHeight * 0.027,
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
            if (context.mounted) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(
                    product: product,
                    relatedProducts: allProducts,
                  ),
                ),
              );
            }
          },
          child: Container(
            width: 160, // reduced width for tighter layout
            height: 140,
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
                        const SizedBox(height: 2),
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
                      onPressed: () async {
                        try {
                          final productId = product['_id']?.toString() ?? product['id']?.toString();
                          print('[HomeScreen] Adding product to cart: ${product['title']}');
                          print('[HomeScreen] Product ID: $productId');
                          print('[HomeScreen] Product brand: ${product['brandName']}');
                          
                          if (productId == null || productId.isEmpty) {
                            throw Exception('Product ID not found in product data');
                          }

                          print('[HomeScreen] Calling CartService.addToCart with ID: $productId');
                          await context.read<CartService>().addToCart(productId);
                          print('[HomeScreen] Successfully added to cart');

                          // Check cart service for any errors
                          final cartService = context.read<CartService>();
                          if (cartService.error != null) {
                            throw Exception('Cart service error: ${cartService.error}');
                          }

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
                          print('[HomeScreen] Error adding to cart: $e');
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Use a SafeArea to ensure content starts below the status bar
      body: SafeArea(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: PrimaryBottomNav(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

// Placeholder for the Home Tab widget content
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  @override
  void initState() {
    super.initState();
    _loadProducts();
    // Schedule cart loading after the build is complete to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCart();
      _loadAddresses();
      _loadWallet();
    });
  }

  Future<void> _loadProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (mounted) {
        await context.read<ProductService>().loadProducts(token: token);
      }
    } catch (e) {
      debugPrint('Error loading products: $e');
      if (mounted) {
        // Show error to user in release mode
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load products: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _loadProducts,
            ),
          ),
        );
      }
    }
  }

  Future<void> _loadCart() async {
    try {
      if (mounted) {
        await context.read<CartService>().loadCart();
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
      // Cart loading errors are handled silently as it's not critical for home screen
    }
  }

  Future<void> _loadAddresses() async {
    try {
      if (mounted) {
        await context.read<AddressService>().loadAddresses();
      }
    } catch (e) {
      debugPrint('Error loading addresses: $e');
      // Address loading errors are handled silently as it's not critical for home screen
    }
  }

  Future<void> _loadWallet() async {
    try {
      if (mounted) {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        await context.read<WalletService>().loadWallet(token: token);
      }
    } catch (e) {
      debugPrint('Error loading wallet: $e');
      // Wallet loading errors are handled silently as it's not critical for home screen
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductService>(
      builder: (context, productService, child) {
        // Show loading state
        if (productService.isLoading && productService.products.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        // Show error state with retry
        if (productService.error != null && productService.products.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Failed to load products',
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _loadProducts,
                  child: Text('Retry', style: GoogleFonts.poppins()),
                ),
              ],
            ),
          );
        }

        // Convert Product objects to Map format for existing UI
        final products = productService.products.map((product) {
          return {
            '_id': product.id,
            'id': product.id,
            'title': product.productName,
            'price': product.mrp,
            'mrp': product.mrp,
            'discount': product.discount,
            'discountLabel': product.discount.isNotEmpty ? '${product.discount} OFF' : '',
            'rating': 4.5, // Default rating if not in API
            'reviews': 0,
            'image': 'assets/notebook.png',
            'description': product.description,
            'brandName': product.brandName,
            'stock': product.stock,
            'category': product.category?.name ?? 'Uncategorized', // Handle null category
          };
        }).toList();

        return _HomeScreenState().getHomeTabContentWithProducts(
          context, 
          products,
          _buildCategoryCard,
        );
      },
    );
  }

  // Helper for Category Card (moved from _HomeScreenState to fix context issue)
  Widget _buildCategoryCard({
    required String title,
    required String imageAsset,
    required Color backgroundColor,
    required CatalogCategory category,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CategoryScreen(category: category)),
          );
        }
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
}