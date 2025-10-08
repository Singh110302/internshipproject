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
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text(
          'Wallet',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600,fontSize: 18),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAmountInput(),
              const SizedBox(height: 18),
              _buildPromoInput(),
              const SizedBox(height: 12),
              Text(
                'Add Promo Code / Referral Code get 5% extra bonus',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              _buildQuickAmountGrid(),
              const SizedBox(height: 28),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return Center(
      child: Container(
        width: 220, // 🔹 Reduced overall width
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // tighter padding
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🔹 Custom rupee icon from assets
            Container(
              width: 30,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFFF0F2F8),
              ),
              child: Center(
                child: Image.asset(
                  'assets/icons/ruppee_icon.png', // 👈 your custom rupee icon path
                  width: 20,
                  height: 16,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(width: 25),

            /// 🔹 Reduce TextField width even more
            SizedBox(
              width: 140, // reduced width
              child: TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'Enter Amount',
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.black,
                    fontSize: 18,
                  ),
                  contentPadding:
                  const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                ),
                onTap: () => setState(() => _selectedQuickAmount = null),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildPromoInput() {
    return Container(
        decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
         border: Border.all(
           color: Colors.grey.shade400, // ✅ light grey border
        width: 1,                    // ✅ thickness 1
    ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 2),
      child: TextField(
        controller: _promoController,
        decoration: InputDecoration(
          hintText: 'Type your Promo Code / Referral Code',
          border: InputBorder.none,
          hintStyle: GoogleFonts.poppins(color: Colors.black,
          fontSize: 12),
        ),
      ),
    );
  }

/// Builds a grid of quick amount options that can be selected by the user.
///
/// This widget creates a responsive grid of amount options using Wrap widget.
/// Each option is displayed in a styled container with rounded corners and shadow effects.
/// When an option is selected, it updates the selected amount and the amount controller text.
///
/// @return A Widget representing the grid of quick amount options.
  Widget _buildQuickAmountGrid() {
    return Wrap(
      spacing: 18, // Horizontal space between amount containers
      runSpacing: 18, // Vertical space between amount containers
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
            width: 102,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF1A5A0A)
                    : Colors.grey.shade300,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // ✅ Center amount vertically
              children: [
                Text(
                  option.value.toStringAsFixed(0),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                if (option.label != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    margin: const EdgeInsets.only(top: 16),
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F5B11),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                    child: Text(
                      option.label!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }



  Widget _buildSubmitButton() {
    return Center(
      child: SizedBox(
        width: 200,
        child: ElevatedButton(
          onPressed: _onSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4C63FF),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(38),
            ),
            elevation: 4,
          ),
          child: Text(
            'Submit',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 18,
            ),
          ),
        ),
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
