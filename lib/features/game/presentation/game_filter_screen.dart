import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Note: Colors are defined locally here for completeness,
// but in the full application, they should be defined centrally.
const Color _primaryGreen = Color(0xFF55B32A);
const Color _lightGreen = Color(0xFFE9FDE9);
const Color _cardBorderColor = Color(0xFFBDF8D0);
const Color _darkGreen = Color(0xFF0B5B29);

class _FilterTile extends StatelessWidget {
  const _FilterTile({
    required this.label,
    required this.iconWidget, // <-- UPDATED: Now accepts a generic Widget
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Widget iconWidget;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Determine primary color based on selection status
    final Color primaryColor = isSelected ? _darkGreen : _primaryGreen;
    final Color labelColor = isSelected ? _darkGreen : Colors.black87; // Label color logic updated for better contrast

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          // Use a subtle difference between selected and unselected background
          color: _lightGreen,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? _primaryGreen : Colors.grey.shade300, // Stronger border when selected
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Theme(
              data: Theme.of(context).copyWith(
                iconTheme: IconThemeData(
                  color: primaryColor,
                  size: 24,
                ),
              ),
              child: SizedBox(
                width: 35,
                height: 35,
                child: iconWidget,
              ),
            ),
            const SizedBox(width: 16),

            // 2. Label
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class GameFilterScreen extends StatefulWidget {
  const GameFilterScreen({super.key});

  @override
  State<GameFilterScreen> createState() => _GameFilterScreenState();
}

class _GameFilterScreenState extends State<GameFilterScreen> {


  final List<Map<String, dynamic>> filters = [
    {'label': 'Relevance', 'value': 'Relevance', 'iconWidget': const Icon(Icons.swap_vert),},
    {'label': 'Trending', 'value': 'Trending', 'iconWidget': Image.asset('assets/tranding.png', width: 24, height: 24),},
    {'label': 'Recently Added', 'value': 'RecentlyAdded', 'iconWidget': const Icon(Icons.replay),},
    {'label': 'Best Price', 'value': 'BestPrice', 'iconWidget': Image.asset('assets/g_logo.png', width: 24, height: 24),},
  ];

  Map<String, dynamic>? _selected;

  @override
  void initState() {
    super.initState();
    _selected = filters.first;
  }

  void _selectFilter(Map<String, dynamic> filter) {
    setState(() {
      _selected = filter;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FFF8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7FFF8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_sharp, color: Colors.black87,size: 24,),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          'Filter',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600,fontSize: 16,
              color: const Color(0xFF09580C)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Clear action sets selection back to the first item (Relevance)
              setState(() => _selected = filters.first);
            },
            child: Text(
              'Clear',
              style: GoogleFonts.poppins(color: const Color(0xFF69CA6D)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...filters.map(
                  (filter) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _FilterTile(
                  label: filter['label'] as String,
                  iconWidget: filter['iconWidget'] as Widget,
                  // Check if the current filter map object matches the selected map object
                  isSelected: _selected == filter,
                  onTap: () {
                    // Update the selected state
                    _selectFilter(filter);
                  },
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                // Pass the selected filter map back when "Apply Now" is pressed
                onPressed: () => Navigator.of(context).pop(_selected),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF69CA6D),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Apply Now',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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
