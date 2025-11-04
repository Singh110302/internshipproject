import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/providers/wallet_service.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({
    super.key, 
    required this.amount, 
    this.promoCode,
    this.txnRef,
    this.newBalance,
  });

  final double amount;
  final String? promoCode;
  final String? txnRef;
  final double? newBalance;

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late final TextEditingController _amountController;
  String _selectedMethod = 'Card';
  DateTime? _successDate;
  bool _hasCompleted = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.amount.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Transaction',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600,fontSize: 18),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter Amount',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500,fontSize: 16),
            ),
            const SizedBox(height: 14),
            ///Input Amount
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _amountController,
                enabled: !_hasCompleted,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  prefix: Text(
                    '  ₹  ',
                    style: TextStyle(
                      fontSize: 20,          // Increase size
                      fontWeight: FontWeight.w700, // Make bold
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            Text(
              'Select',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500,fontSize: 16),
            ),
            const SizedBox(height: 12),
            ///Choice Oo Payment
            Row(
              mainAxisAlignment: MainAxisAlignment.center, // Evenly space chips
              children: ['Card', 'UPI', 'Bank'].map((method) {
                final isSelected = _selectedMethod == method;
                return SizedBox(
                  width: 110,
                  child: ChoiceChip(
                    label: Text(
                      method,
                      style: GoogleFonts.poppins(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFF1A5A0A),
                    onSelected: _hasCompleted
                        ? null
                        : (_) => setState(() => _selectedMethod = method),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_hasCompleted || _isLoading) ? null : _onConfirm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Color(0xFFF7F9F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.black54),
                        ),
                      )
                    : Text(
                        'Confirm & Proceed',
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 30),
            if (_hasCompleted) _buildSuccessSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessSummary() {
    final date = _successDate!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Success',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A5A0A),
          ),
        ),
        const SizedBox(height: 12),
        _buildDetailRow('Amount', '₹ ${_amountController.text}'),
        _buildDetailRow('Method', _selectedMethod),
        if (widget.promoCode != null)
          _buildDetailRow('Promo Code', widget.promoCode!),
        _buildDetailRow('Date', _formatDate(date)),
        _buildDetailRow('Status', 'Success'),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              final navigator = Navigator.of(context);
              navigator.pop();
              navigator.pop();
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: Color(0xFF1A5A0A)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Back to Wallet',
              style: GoogleFonts.poppins(
                color: const Color(0xFF1A5A0A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(color: Colors.grey[700]),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _onConfirm() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount.')),
      );
      return;
    }

    // Set loading state
    setState(() {
      _isLoading = true;
    });

    try {
      // Get auth token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      // Call the add money API
      final result = await context.read<WalletService>().addMoney(
        amount: amount,
        description: "Wallet top-up via ${_selectedMethod.toLowerCase()}",
        token: token,
      );

      // Update UI to show success
      setState(() {
        _hasCompleted = true;
        _successDate = DateTime.now();
        _isLoading = false;
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? 'Wallet updated successfully!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Reset loading state
      setState(() {
        _isLoading = false;
      });

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to add money: ${e.toString()}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  static String _formatDate(DateTime date) {
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = monthNames[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }
}
