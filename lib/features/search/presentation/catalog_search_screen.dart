import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/voice_search_service.dart';

class CatalogSearchScreen extends StatefulWidget {
  const CatalogSearchScreen({super.key});

  @override
  State<CatalogSearchScreen> createState() => _CatalogSearchScreenState();
}

class _CatalogSearchScreenState extends State<CatalogSearchScreen> {
  static const List<String> _seedRecentSearches = <String>[
    'A4 notebooks',
    'Classmate notebooks',
    'Ruled notebooks',
  ];

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late List<String> _recentSearches;

  @override
  void initState() {
    super.initState();
    _recentSearches = List<String>.from(_seedRecentSearches);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSubmit(String rawQuery) {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      return;
    }

    setState(() {
      _recentSearches
        ..remove(query)
        ..insert(0, query);
      if (_recentSearches.length > 10) {
        _recentSearches = _recentSearches.sublist(0, 10);
      }
    });
  }

  /// Handle voice search functionality
  static Future<void> _handleVoiceSearch(BuildContext context, VoiceSearchService voiceService) async {
    // Unfocus any active text field
    FocusScope.of(context).unfocus();
    
    if (voiceService.isListening) {
      // Stop listening if already listening
      await voiceService.stopVoiceSearch();
    } else {
      // Start voice search
      await voiceService.startVoiceSearch(
        onResult: (String recognizedWords) {
          // Show success feedback
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.mic, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Voice search: "$recognizedWords"'),
                  ),
                ],
              ),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.green,
            ),
          );
        },
      );
      
      // Show error if voice search failed
      if (voiceService.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(voiceService.error!),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
        voiceService.clearError();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black87),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Text(
          'Search',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SearchField(
                  controller: _controller,
                  focusNode: _focusNode,
                  onSubmitted: _handleSubmit,
                ),
                const SizedBox(height: 32),
                Text(
                  'Recent Searches',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _recentSearches.isEmpty
                      ? const _EmptyRecentSearches()
                      : ListView.separated(
                          itemCount: _recentSearches.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = _recentSearches[index];
                            return _RecentSearchTile(
                              label: item,
                              onTap: () {
                                _controller
                                  ..text = item
                                  ..selection = TextSelection.collapsed(
                                    offset: item.length,
                                  );
                                _focusNode.requestFocus();
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search "Notebooks, Books"',
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF9CA3AF),
        ),
        filled: true,
        fillColor: const Color(0xFFF3F4F6),
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF6B7280)),
        suffixIcon: Consumer<VoiceSearchService>(
          builder: (context, voiceService, child) {
            return IconButton(
              icon: Icon(
                voiceService.isListening ? Icons.mic : Icons.mic_none_rounded,
                color: voiceService.isListening 
                    ? Colors.red 
                    : (voiceService.isAvailable ? const Color(0xFF9CA3AF) : const Color(0xFFE5E5E5)),
              ),
              onPressed: voiceService.isAvailable
                  ? () => _CatalogSearchScreenState._handleVoiceSearch(context, voiceService)
                  : null,
            );
          },
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _RecentSearchTile extends StatelessWidget {
  const _RecentSearchTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            const Icon(Icons.history_rounded, color: Color(0xFF6B7280)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.north_west_rounded, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}

class _EmptyRecentSearches extends StatelessWidget {
  const _EmptyRecentSearches();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No searches yet',
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF9CA3AF),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
