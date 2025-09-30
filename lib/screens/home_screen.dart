import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Colors
const Color _primaryDark = Color(0xFF1A5A0A); // Deep green for buttons/icons
const Color _activeIconColor = Color(0xFF4CAF50); // Bright green
const Color _inActiveIconColor = Color(0xFFC0C0C0);
const Color _floatingButtonColor = Color(0xFF00A381); // Teal color for Game button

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
   // const CartScreen(), // Your second screenshot
    const Center(child: Text("Game Screen", style: TextStyle(fontSize: 30))),
  //  const OrderScreen(), // Your third screenshot
    //const WishlistScreen(), // Your fourth screenshot
  ];

  void _onItemTapped(int index) {
    setState(() {
      // If the Game (middle) button is tapped, stay on the last selected tab,
      // but you might want to show a game screen or modal instead.
      // For now, we just update the index.
      _selectedIndex = index;
    });
  }

  // --- Main Tabs Content (Placeholders for complex screens) ---

  // 1. Home Tab (Based on the screenshot)
  Widget getHomeTabContent() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Top Bar (Location, Search, Icons)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 20),
                const SizedBox(width: 5),
                Text('A-93, sector 125, Noida', style: GoogleFonts.poppins(fontSize: 14)),
                const Spacer(),
                const Icon(Icons.notifications_none, color: _primaryDark),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search "Books, Stones"',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: const Icon(Icons.qr_code_scanner, color: _primaryDark),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Categories Section (BOOKS | STONES)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Category', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('View all', style: GoogleFonts.poppins(fontSize: 14, color: Colors.blue)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildCategoryCard('BOOKS', Icons.book_outlined, Colors.red[100]!),
                    _buildCategoryCard('STONES', Icons.diamond_outlined, Colors.green[100]!),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 50% Off Banner
          Container(
            height: 120,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF67B799), // Adjusted green background
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('50% OFF on', style: GoogleFonts.poppins(fontSize: 16, color: Colors.white)),
                    Text('STONES', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 5),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryDark,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                      ),
                      child: Text('Shops STONES', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
                const Spacer(),
                // Placeholder for the diamond/gem image
                const Icon(Icons.diamond, size: 60, color: Colors.white),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Top 10 Items (Placeholder for horizontal list)
          _buildItemSection('Top 10 Items'),

          // Recently Viewed (Placeholder for horizontal list)
          _buildItemSection('Recently Viewed'),

          // Spin the Wheel Banner (Yellow section)
          Container(
            height: 120,
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFE5B865), // Adjusted yellow/brown background
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Spine the', style: GoogleFonts.poppins(fontSize: 16, color: _primaryDark)),
                    Text('wheel', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: _primaryDark)),
                    const SizedBox(height: 5),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryDark,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                      ),
                      child: Text('Spine now', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
                const Spacer(),
                // Placeholder for the spin wheel image
                const Icon(Icons.casino, size: 60, color: _primaryDark),
              ],
            ),
          ),

          // Search by Genre (Horizontal scroll with circular images)
          Padding(
            padding: const EdgeInsets.only(left: 20.0, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Search by Genre', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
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
          _buildItemSection('Trending Items'),

          const SizedBox(height: 80), // Ensure space above bottom nav
        ],
      ),
    );
  }

  // Helper for Category Card
  Widget _buildCategoryCard(String title, IconData icon, Color color) {
    return Container(
      width: (MediaQuery.of(context).size.width - 60) / 2, // 2 cards with padding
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
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
            child: Icon(icon, color: _primaryDark, size: 30),
          ),
          const SizedBox(height: 5),
          Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // Helper for Item Section (Horizontal Scroll)
  Widget _buildItemSection(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('View all', style: GoogleFonts.poppins(fontSize: 14, color: Colors.blue)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 250, // Height for horizontal list items
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(left: index == 0 ? 20 : 10, right: index == 4 ? 20 : 0),
                child: _buildProductCard(),
              );
            },
          ),
        ),
      ],
    );
  }

  // Helper for a single Product Card
  Widget _buildProductCard() {
    return Container(
      width: 150,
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
              Container(height: 100, color: Colors.grey[200]), // Image Placeholder
              Positioned(
                top: 5, right: 5,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(5)),
                  child: Text('Flat 10% OFF', style: GoogleFonts.poppins(fontSize: 10, color: Colors.white)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text('Don Quixote By Sarah Gorge', style: GoogleFonts.poppins(fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 5),
          Row(
            children: [
              Text('₹465', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: _primaryDark)),
              const SizedBox(width: 5),
              Text('₹500', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey, decoration: TextDecoration.lineThrough)),
              const SizedBox(width: 5),
              Text('20% off', style: GoogleFonts.poppins(fontSize: 10, color: Colors.red)),
            ],
          ),
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryDark,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                minimumSize: const Size(0, 25),
              ),
              child: Text('Add to cart', style: GoogleFonts.poppins(fontSize: 10, color: Colors.white)),
            ),
          ),
        ],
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
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
            child: const Center(child: Icon(Icons.book_online, color: _primaryDark)), // Icon Placeholder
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
      body: _selectedIndex == 0 ? getHomeTabContent() : _widgetOptions.elementAt(_selectedIndex),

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
