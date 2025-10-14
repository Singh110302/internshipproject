import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'transaction_screen.dart';

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  final TextEditingController _amountController = TextEditingController(
    text: '500',
  );
  final TextEditingController _promoController = TextEditingController();

  double? _selectedQuickAmount = 500;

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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text(
          'Wallet',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAmountInput(),
              const SizedBox(height: 12),
              _buildPromoInput(),
              const SizedBox(height: 18),
              Text(
                '* Add Promo Code / Referral Code get 5% extra bonus',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 22),
              _buildQuickAmountGrid(),
              const SizedBox(height: 30),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Container(
            width: 220,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              textAlign: TextAlign.center,
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: false,
              ),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 24,
                color: Colors.black,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    '₹',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                hintText: 'Amount',
              ),
              onTap: () => setState(() => _selectedQuickAmount = null),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 45,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9C4),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Get',style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF333333),
              ),
              ),
              const SizedBox(width: 8),
              Image.asset(
                'assets/icons/prontow_coin.png',
                width: 25,
                height: 25,
                errorBuilder: (_, __, ___) => const Icon(Icons.card_giftcard),
              ),
              const SizedBox(width: 5),
              Text(
                ' ₹${_amountController.text.isEmpty ? '0' : _amountController.text}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF333333),
                ),

              ),


            ],
           /* const SizedBox(width: 12),
            Text(
              'optional',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),*/
          ),
        ),
      ],
    );
  }

  Widget _buildPromoInput() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(5, 0, 5, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.grey.shade300),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 1),
        child: TextField(
          controller: _promoController,
          decoration: InputDecoration(
            hintText: 'Type your Promo Code / Referral Code',
            border: InputBorder.none,
            hintStyle: GoogleFonts.poppins(color: Colors.black, fontSize: 13),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAmountGrid() {
    return Wrap(
      spacing: 18,
      runSpacing: 18,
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
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF0B5B29)
                    : Colors.grey.shade300,
                width: 1.5,
              ),
            ),

            ///Quick Amount
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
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
                    margin: const EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F5B11),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                    child: Text(
                      option.label!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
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
        width: 240,
        child: ElevatedButton(
          onPressed: _onSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4C63FF),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            elevation: 4,
          ),
          child: Text(
            'Submit',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16,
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
