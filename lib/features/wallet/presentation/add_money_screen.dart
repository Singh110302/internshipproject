import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'transaction_screen.dart';

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _promoController = TextEditingController();

  double? _selectedQuickAmount;

  final List<_QuickAmountOption> _quickAmounts = const [
    _QuickAmountOption(value: 100),
    _QuickAmountOption(value: 300),
    _QuickAmountOption(value: 500, label: '5% Extra'),
    _QuickAmountOption(value: 1000, label: '7% Extra'),
    _QuickAmountOption(value: 3000, label: '10% Extra'),
    _QuickAmountOption(value: 5000, label: '12.5% Extra'),
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Wallet',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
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
            _buildAmountInput(),
            const SizedBox(height: 20),
            _buildPromoInput(),
            const SizedBox(height: 20),
            Text(
              'Add Promo Code / Referral Code get 5% extra bonus',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            _buildQuickAmountGrid(),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B6AF6),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Submit',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildKeypadHint(),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.currency_rupee, size: 20),
            const SizedBox(width: 8),
            Text(
              'Enter your Amount',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              'optional',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: '0',
            prefixText: '₹ ',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          onTap: () => setState(() => _selectedQuickAmount = null),
        ),
      ],
    );
  }

  Widget _buildPromoInput() {
    return TextField(
      controller: _promoController,
      decoration: InputDecoration(
        hintText: 'Type your Promo Code / Referral Code',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildQuickAmountGrid() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _quickAmounts.map((option) {
        final isSelected = _selectedQuickAmount == option.value;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedQuickAmount = option.value;
              _amountController.text = option.value.toStringAsFixed(0);
            });
          },
          child: Container(
            width: 90,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF1A5A0A) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFF1A5A0A) : Colors.grey.shade300,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  '₹${option.value.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                ),
                if (option.label != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    option.label!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: isSelected ? Colors.white : const Color(0xFF1A5A0A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildKeypadHint() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'Use the keypad to enter a custom amount',
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          const Icon(Icons.keyboard_alt_outlined, color: Colors.grey),
        ],
      ),
    );
  }

  void _onSubmit() {
    final amount = double.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount.')),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TransactionScreen(
          amount: amount,
          promoCode: _promoController.text.trim().isEmpty
              ? null
              : _promoController.text.trim(),
        ),
      ),
    );
  }
}

class _QuickAmountOption {
  const _QuickAmountOption({required this.value, this.label});

  final double value;
  final String? label;
}
