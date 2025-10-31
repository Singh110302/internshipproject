import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _softGreen = Color(0xFFE9FFE4);
const Color _softGreenBorder = Color(0xFF63C56E);
const Color _mutedGreen = Color(0xFF77B87E);

class GameTdsDashboardScreen extends StatelessWidget {
  const GameTdsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 28),
          child: _RoundIconButton(
            icon: Icons.arrow_back_rounded,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Text(
          'TDS Dashboard',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _primaryGreen,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _primarySummaryCard(context),
              const SizedBox(height: 20),
              _secondaryMetricsRow(),
              const SizedBox(height: 18),
              _dateSelectionCard(context),
              const SizedBox(height: 28),
              Text(
                'TDS Transaction History',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _primaryGreen,
                ),
              ),
              const SizedBox(height: 60),
              Center(
                child: Text(
                  'Select Date Range To View History',
                  style: GoogleFonts.poppins(fontSize: 14, color: _mutedGreen,fontWeight: FontWeight.w300),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _primarySummaryCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: _softGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _softGreenBorder, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SummaryRow(
            label: 'Total Deposit',
            value: '₹ 100100',
            caption: 'Total Deposit Till Date For FY 2025-2026',
          ),
          const SizedBox(height: 12),
          const Divider(color: _softGreenBorder, thickness: 1),
          const SizedBox(height: 12),
          _SummaryRow(
            label: 'Total Withdraw',
            value: '₹ 0.00',
            caption: 'Total Withdraw Till Date For FY 2025-2026',
          ),
        ],
      ),
    );
  }

  Widget _secondaryMetricsRow() {
    return Row(
      children: const [
        Expanded(
          child: _MetricTile(title: 'TDS To Be Paid', value: '0.0'),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _MetricTile(title: 'TDS Paid', value: '0.00'),
        ),
      ],
    );
  }

  Widget _dateSelectionCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: _softGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _softGreenBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Row(
            children: const [
              Expanded(child: _DateField(hint: 'From Date')),
              SizedBox(width: 12),
              Expanded(child: _DateField(hint: 'To Date')),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Fetching details coming soon.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF69CA6D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'GET DETAILS',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _primaryGreen,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _primaryGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          caption,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: _mutedGreen,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: _softGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _softGreenBorder, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _primaryGreen,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF69CA6D),
            ),
          ),
        ],
      ),
    );
  }
}
///Date Field
class _DateField extends StatelessWidget {
  const _DateField({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(fontSize: 12, color: Colors.black45),
        filled: true,
        fillColor: Color(0xFFE9FDE9),
        suffixIcon: const Icon(
          Icons.calendar_month_outlined,
          color: _primaryGreen,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF69CA6D)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF69CA6D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _primaryGreen),
        ),
      ),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Date picker coming soon.',
              style: GoogleFonts.poppins(),
            ),
          ),
        );
      },
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: _primaryGreen, size: 18),
        ),
      ),
    );
  }
}
