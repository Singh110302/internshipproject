import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/app_state.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const List<String> _statusFilters = ['All', 'Success', 'Pending', 'Failed'];

class TransactionsHistoryScreen extends StatefulWidget {
  const TransactionsHistoryScreen({super.key});

  @override
  State<TransactionsHistoryScreen> createState() => _TransactionsHistoryScreenState();
}

class _TransactionsHistoryScreenState extends State<TransactionsHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _transactionTypes = ['Account', 'Add Cash', 'Withdraw'];
  String _selectedStatus = _statusFilters.first;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _transactionTypes.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactions = context.watch<AppState>().gameTransactions;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Transaction History',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: _primaryGreen,
          ),
        ),
      ),
      body: Column(
        children: [
          ///Tab bar
          Container(
            height: 55,
            color: Color(0xFF69CA6D),
            child: TabBar(
              controller: _tabController,
              indicatorColor:Colors.white,
              labelColor: _primaryGreen,
              unselectedLabelColor: Colors.black54,
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              unselectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              tabs: [
                // Account Tab
                Tab(
                  child: FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/bank.png', // replace with your icon
                          height: 18,
                          width: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        const Text('Account',style: TextStyle(color: Colors.white),),
                      ],
                    ),
                  ),
                ),

                // Add Cash Tab
                Tab(
                  child: FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/wallet_m.png',
                          height: 18,
                          width: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        const Text('Add Cash',style: TextStyle(color: Colors.white),),
                      ],
                    ),
                  ),
                ),

                // Withdraw Tab
                Tab(
                  child: FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/wallet_m.png', // replace with your icon
                          height: 18,
                          width: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        const Text('Withdraw',style: TextStyle(color: Colors.white),),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statusFilters.map((status) {
                final selected = status == _selectedStatus;
                return Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(
                      status,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        color: selected ? Colors.white : _primaryGreen,
                      ),
                    ),
                    selected: selected,
                    selectedColor: Color(0xFF11AE17),
                    backgroundColor: Color(0xFF69CA6D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20), // more circular
                      side: BorderSide(
                        color: Color(0xFF11AE17),
                        width: 2, // border width
                      ),
                    ),
                    onSelected: (_) => setState(() => _selectedStatus = status),
                  ),
                );
              }).toList(),
            ),

          ),
          const SizedBox(height: 20),
          // TabBarView content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _transactionTypes.map((type) {
                // Filter transactions by selected tab and status
                final filtered = transactions.where((tx) {
                  final typeMatch = type == 'Account' || tx.type == type;
                  final statusMatch =
                      _selectedStatus == 'All' || tx.status == _selectedStatus;
                  return typeMatch && statusMatch;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/icons/transaction.png',
                          height: 140,
                          width: 140,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.receipt_long_outlined,
                            size: 140,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return ListView.separated(
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
                      return _TransactionTile(tx: tx);
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemCount: filtered.length,
                  );
                }
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

///Transaction Cards

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx});

  final GameTransaction tx;

  Color _statusColor(String status) {
    switch (status) {
      case 'Success':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Failed':
        return Colors.redAccent;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF3FBF5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7E4D9)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              tx.type == 'Withdraw'
                  ? Icons.outbox_outlined
                  : tx.type == 'Add Cash'
                  ? Icons.account_balance_wallet_outlined
                  : Icons.receipt_long_outlined,
              color: _primaryGreen,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.type,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  tx.createdAt.toString().substring(0, 16),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${tx.amount.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                tx.status,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: _statusColor(tx.status),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
