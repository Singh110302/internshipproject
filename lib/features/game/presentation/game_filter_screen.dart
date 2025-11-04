import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _primaryGreen = Color(0xFF55B32A);
const Color _lightGreen = Color(0xFFE9FDE9);
const Color _darkGreen = Color(0xFF0B5B29);

class _FilterTile extends StatelessWidget {
  const _FilterTile({
    required this.label,
    required this.iconWidget,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Widget iconWidget;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {

    final Color primaryColor = isSelected ? _darkGreen : _primaryGreen;
    final Color labelColor = isSelected ? _darkGreen : Colors.black87;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: _lightGreen,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? _primaryGreen : Colors.grey.shade300,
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
    {'label': 'Best Price', 'value': 'BestPrice', 'iconWidget': Image.asset('assets/game/g_logo_new.png', width: 24, height: 24),},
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
                  isSelected: _selected == filter,
                  onTap: () {
                    _selectFilter(filter);
                  },
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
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
