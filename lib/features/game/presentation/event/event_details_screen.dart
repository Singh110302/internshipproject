import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/models/game_event.dart';
import '../../../../core/state/app_state.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _yesBlue = Color(0xFF2196F3);
const Color _noRed = Color(0xFFE53935);
const Color _lightGreen = Color(0xFFE8F5E8);
const Color _lightBlue = Color(0xFFE3F2FD);
const Color _lightRed = Color(0xFFFFEBEE);

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({
    super.key,
    required this.eventId,
    required this.direction,
    required this.price,
    required this.quantity,
  });

  final String eventId;
  final GameDirection direction;
  final double price;
  final double quantity;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final event = appState.gameEvents.firstWhere(
      (element) => element.id == widget.eventId,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Events Details',
          style: GoogleFonts.poppins(
            color: _primaryGreen,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20,10,20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Card
            _EventCard(event: event),
            
            const SizedBox(height: 20),
            
            // Active Investment Section
            _ActiveInvestmentCard(
              direction: widget.direction,
              price: widget.price,
              quantity: widget.quantity,
            ),
            
            const SizedBox(height: 20),
            
            // YES/NO Toggle
            _InvestmentToggle(direction: widget.direction),
            
            const SizedBox(height: 20),
            
            // Tab Section
            _OrderTabSection(
              tabController: _tabController,
              eventId: widget.eventId,
              direction: widget.direction,
              price: widget.price,
              quantity: widget.quantity,
            ),
          ],
        ),
      ),
    );
  }
}


///Event Cart
class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});
  
  final GameEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _lightGreen,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AUS Vs IND',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: _primaryGreen
                ),
              ),
              Row(
                children: [
                  Image.asset('assets/icons/Group.png',height: 14,width: 14,),
                  const SizedBox(width: 4),
                  Text(
                    '2102 Trades',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/icons/games/t_shirt.png'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  event.question,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color:  _primaryGreen,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _yesBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Yes',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Image.asset(
                          'assets/game/g_logo_new.png',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          event.priceYes.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _noRed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'No',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Image.asset(
                          'assets/game/g_logo_new.png',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          event.priceNo.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



class _ActiveInvestmentCard extends StatelessWidget {
  const _ActiveInvestmentCard({
    required this.direction,
    required this.price,
    required this.quantity,
  });

  final GameDirection direction;
  final double price;
  final double quantity;

  @override
  Widget build(BuildContext context) {
    final totalInvestment = price * quantity;
    final potentialReturns = totalInvestment * 2;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _lightBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Active Investment',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              Row(
                children: [
                  Image.asset(
                    'assets/game/g_logo_new.png',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '665.5',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10),


          Row(

            children: [
              Expanded(

                child: Column(

                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.start ,
                      children: [
                        Image.asset('assets/icons/yes_logo.png',height: 30,width: 30,),
                        SizedBox(width: 10),
                        Image.asset(
                          'assets/game/g_logo_new.png',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          direction == GameDirection.yes ? potentialReturns.toStringAsFixed(1) : '3.82',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: _yesBlue,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 20),
                        Text(
                          '"YES" Returns',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width:60),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '-',
                          style: GoogleFonts.poppins(
                            color: _noRed,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        Image.asset(
                          'assets/game/g_logo_new.png',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          direction == GameDirection.no ? potentialReturns.toStringAsFixed(1) : '5.5',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: _noRed,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '"NO" Returns',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InvestmentToggle extends StatelessWidget {
  const _InvestmentToggle({required this.direction});
  
  final GameDirection direction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: direction == GameDirection.yes ? _yesBlue : Colors.grey.shade200,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                bottomLeft: Radius.circular(8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'YES',
                  style: GoogleFonts.poppins(
                    color: direction == GameDirection.yes ? Colors.white : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (direction == GameDirection.yes) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFFCB3157),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        '1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: direction == GameDirection.no ? _noRed : Colors.grey.shade200,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'NO',
                  style: GoogleFonts.poppins(
                    color: direction == GameDirection.no ? Colors.white : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (direction == GameDirection.no) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFFCB3157),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        '0',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderTabSection extends StatelessWidget {
  const _OrderTabSection({
    required this.tabController,
    required this.eventId,
    required this.direction,
    required this.price,
    required this.quantity,
  });

  final TabController tabController;
  final String eventId;
  final GameDirection direction;
  final double price;
  final double quantity;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TabBar(
            controller: tabController,
            indicator: BoxDecoration(
              color: _yesBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey.shade600,
            labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Matched'),
              Tab(text: 'Unmatched'),
              Tab(text: 'Sold'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Summary Cards
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                value: (price * quantity * 1.6).toStringAsFixed(1),
                label: 'Current Returns',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                value: (price * quantity).toStringAsFixed(1),
                label: 'Investment',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                value: ((price * quantity * 1.8) - (price * quantity)).toStringAsFixed(1),
                label: 'Gains',
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),
        
        // Sell All Orders Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Sell All Orders',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'See All',
                style: GoogleFonts.poppins(
                  color: _yesBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Order Items
        ...List.generate(3, (index) => _OrderItem(
          direction: direction,
          price: price,
          quantity: quantity,
        )),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/game/g_logo_new.png',
                width: 16,
                height: 16,
              ),
              const SizedBox(width: 4),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItem extends StatelessWidget {
  const _OrderItem({
    required this.direction,
    required this.price,
    required this.quantity,
  });

  final GameDirection direction;
  final double price;
  final double quantity;

  @override
  Widget build(BuildContext context) {
    final investment = price * quantity;
    final currentReturns = investment * 1.8;
    final gains = currentReturns - investment;
    
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          // Header Row
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: _primaryGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '${quantity.toInt()} Slots Matched',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Spacer(),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: _yesBlue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  ),
                  child: Text(
                    'Sell',
                    style: GoogleFonts.poppins(
                      color: _yesBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),

            ],
          ),
          
          const SizedBox(height: 12),
          
          // Summary Information Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Investment
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Investment',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Row(
                    children: [
                      Image.asset(
                        'assets/game/g_logo_new.png',
                        width: 12,
                        height: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        investment.toStringAsFixed(1),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              // Current Returns
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Current Returns',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Row(
                    children: [
                      Image.asset(
                        'assets/game/g_logo_new.png',
                        width: 12,
                        height: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        currentReturns.toStringAsFixed(1),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: _yesBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              // Gains
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Gains',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        gains >= 0 ? '+' : '',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: gains >= 0 ? _primaryGreen : _noRed,
                        ),
                      ),
                      Image.asset(
                        'assets/game/g_logo_new.png',
                        width: 12,
                        height: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        gains.toStringAsFixed(1),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: gains >= 0 ? _primaryGreen : _noRed,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Sell Button

        ],
      ),
    );
  }
}