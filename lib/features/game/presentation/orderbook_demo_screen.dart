import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/realtime_order_book_table.dart';

/// Example screen demonstrating real-time orderbook functionality
class OrderBookDemoScreen extends StatelessWidget {
  const OrderBookDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Real-time OrderBook Demo',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0B5B29),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0B5B29)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Description Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE9FBE3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD7E4D9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Color(0xFF0B5B29),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Real-time OrderBook Features',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0B5B29),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildFeatureItem('📡', 'Live WebSocket connection'),
                  _buildFeatureItem('🔴', 'Connection status indicator'),
                  _buildFeatureItem('⚡', 'Real-time price/quantity updates'),
                  _buildFeatureItem('🎨', 'Visual flash animations for changes'),
                  _buildFeatureItem('🟢', 'Green flash for quantity increases'),
                  _buildFeatureItem('🔴', 'Red flash for quantity decreases'),
                  _buildFeatureItem('🟡', 'Yellow flash for price changes'),
                ],
              ),
            ),
            
            // Real-time OrderBook
            
            const SizedBox(height: 16),
            
            // Status Information
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  Text(
                    'WebSocket Service Status',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mock data simulation running every 2-3 seconds',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF0B5B29),
            ),
          ),
        ],
      ),
    );
  }
}