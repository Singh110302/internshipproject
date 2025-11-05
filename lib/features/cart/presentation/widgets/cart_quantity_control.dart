import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../data/cart_service.dart';

class CartQuantityControl extends StatelessWidget {
  final String itemId;
  final int quantity;
  final Color primaryColor;
  final bool showLabel;

  const CartQuantityControl({
    super.key,
    required this.itemId,
    required this.quantity,
    this.primaryColor = const Color(0xFF0B5B29),
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CartService>(
      builder: (context, cart, child) {
        final isLoading = cart.isLoading;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLabel) ...[
              Text(
                'Quantity:',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(width: 8),
            ],
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: primaryColor),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildIconButton(
                    onPressed: () => _handleDecrement(context, cart),
                    icon: Icons.remove,
                    isLoading: false,
                    context: context,
                  ),
                  Container(
                    constraints: const BoxConstraints(minWidth: 36),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        vertical: BorderSide(color: primaryColor),
                      ),
                    ),
                    child: Text(
                      quantity.toString(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  _buildIconButton(
                    onPressed: isLoading ? null : () => _handleIncrement(context, cart),
                    icon: Icons.add,
                    isLoading: isLoading,
                    context: context,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildIconButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required bool isLoading,
    required BuildContext context,
  }) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: isLoading
            ? const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
          ),
        )
            : Icon(icon, size: 16),
        color: primaryColor,
      ),
    );
  }

  Future<void> _handleIncrement(BuildContext context, CartService cart) async {
    try {
      await cart.incrementItem(itemId);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to update quantity: ${e.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleDecrement(BuildContext context, CartService cart) async {
    try {
      await cart.decrementItem(itemId);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to update quantity: ${e.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}