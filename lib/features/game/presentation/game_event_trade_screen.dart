import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import 'game_event_screen.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _yesBlue = Color(0xFF69CA6D);
const Color _noRed = Color(0xFF69CA6D);
const Color _lightGreen = Color(0xFFE8F8EE);
const Color _lightpink = Color(0xFFCB3157);

class GameEventTradeScreen extends StatefulWidget {
  const GameEventTradeScreen({
    super.key,
    required this.eventId,
    this.initialDirection,
  });

  final String eventId;
  final GameDirection? initialDirection;

  @override
  State<GameEventTradeScreen> createState() => _GameEventTradeScreenState();
}

class _GameEventTradeScreenState extends State<GameEventTradeScreen> {
  late GameDirection _direction;
  double _price = 7.5;
  double _quantity = 2;
  bool _bookProfile = false;
  bool _stopLoss = false;

  @override
  void initState() {
    super.initState();
    _direction = widget.initialDirection ?? GameDirection.yes;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final event = appState.gameEvents.firstWhere(
      (element) => element.id == widget.eventId,
    );

    final totalInvested = _price * _quantity;
    final potentialReturn = totalInvested * 2;

    return Scaffold(
      backgroundColor: Colors.white,
    
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(0xFF69CA6D),
                    borderRadius: BorderRadius.circular(16)
                  ),
                  child: Icon(Icons.close, color: Colors.white,),)
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _EventQuickCard(
                    event: event,
                    direction: _direction,
                    onSwitch: (dir) {
                      setState(() => _direction = dir);
                    },
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
            
                      ),
                      child: Column(
                        children: [
                          _SliderCard(
                            title: 'Price',
                            color: _lightpink,
                            value: _price,
                            min: 5,
                            max: 10,
                            onChanged: (value) => setState(() => _price = value),
                          ),
                          _SliderCard(
                            title: 'Quantity',
                            color: _direction == GameDirection.yes ? _lightpink : _noRed,
                            value: _quantity,
                            min: 1,
                            max: 10,
                            divisions: 9,
                            onChanged: (value) => setState(() => _quantity = value),
                          ),
                          Container(
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Divider(color: _primaryGreen,)),
                          _SummaryRow(invested: totalInvested, returns: potentialReturn),
                        ],
                      ),
                    ),
                  ),
            
                  const SizedBox(height: 20),
                  _OrderBookPreview(eventId: event.id, event: event,),
                  const SizedBox(height: 18),
                  _ProfileToggleCard(
                    title: 'Book Profile',
                    description:
                        'Exit will be placed at set book profile price right after it is completely matched.',
                    enabled: _bookProfile,
                    onChanged: (value) => setState(() => _bookProfile = value),
                    price: _price,
                    quantity: _quantity,
                    onPriceChanged: (value) => setState(() => _price = value),
                    onQuantityChanged: (value) => setState(() => _quantity = value),
                    color: _direction == GameDirection.yes ? _yesBlue : _noRed,
                  ),
                  const SizedBox(height: 16),
                  _ProfileToggleCard(
                    title: 'Stop Loss',
                    description:
                        'Exit will be placed at set stop loss price right after it is completely matched.',
                    enabled: _stopLoss,
                    onChanged: (value) => setState(() => _stopLoss = value),
                    price: _direction == GameDirection.yes
                        ? (_price - 0.5).clamp(0, 20)
                        : (_price + 0.5),
                    quantity: _quantity,
                    color: _direction == GameDirection.yes ? _yesBlue : _noRed,
                    onPriceChanged: (_) {},
                    onQuantityChanged: (_) {},
                    editable: false,
                  ),
                  const SizedBox(height: 24),
                  _SwipeButton(
                    direction: _direction,
                    amount: totalInvested,
                    onConfirm: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => GameEventScreen(eventId: event.id),
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 24),
                  _BalanceFooter(balance: appState.gameBalance),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventQuickCard extends StatelessWidget {
  const _EventQuickCard({
    required this.event,
    required this.direction,
    required this.onSwitch,
  });

  final GameEvent event;
  final GameDirection direction;
  final ValueChanged<GameDirection> onSwitch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset("assets/icons/game_logo.png", width: 60, height: 60,),
            Expanded(
              child: Text(
                event.question,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: _primaryGreen
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Container(
          decoration: BoxDecoration(
            color: _lightGreen,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color:Color(0xFF69CA6D), // choose the border color
              width: 2, // border width
            ),

          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => onSwitch(GameDirection.yes),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: direction == GameDirection.yes
                          ? _yesBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'YES ₹ ${event.priceYes.toStringAsFixed(1)}',
                      style: GoogleFonts.poppins(
                        color: direction == GameDirection.yes
                            ? Colors.white
                            : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => onSwitch(GameDirection.no),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: direction == GameDirection.no
                          ? _noRed
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'NO ₹ ${event.priceNo.toStringAsFixed(1)}',
                      style: GoogleFonts.poppins(
                        color: direction == GameDirection.no
                            ? Colors.white
                            : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.title,
    required this.color,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String title;
  final Color color;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _primaryGreen
                ),
              ),
              Text(
                value.toString(),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                    color: _primaryGreen
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _CircleIconButton(
                icon: Icons.remove,
                color: color,
                onTap: () => onChanged(
                  (value - (divisions != null ? 1 : 0.5)).clamp(min, max),
                ),
              ),
              Expanded(
                child: Slider(
                  value: value,
                  min: min,
                  max: max,
                  activeColor: color,
                  onChanged: onChanged,
                ),
              ),
              _CircleIconButton(
                icon: Icons.add,
                color: color,
                onTap: () => onChanged(
                  (value + (divisions != null ? 1 : 0.5)).clamp(min, max),
                ),
              ),
            ],
          ),

        ],
      ),
    );
  }
}

///
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.invested, required this.returns});

  final double invested;
  final double returns;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Text(
                '₹ ${invested.toStringAsFixed(1)}',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600,color: _primaryGreen),
              ),
              const SizedBox(height: 4),
              Text(
                'You Put In',
                style: GoogleFonts.poppins(fontSize: 12, color: _primaryGreen),
              ),

            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [


              Text(
                '₹ ${returns.toStringAsFixed(1)}',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600,color: _primaryGreen),
              ),
              const SizedBox(height: 4),
              Text(
                'You Get',
                style: GoogleFonts.poppins(fontSize: 12, color: _primaryGreen),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderBookPreview extends StatelessWidget {

  const _OrderBookPreview({required this.eventId, required this.event});

  final String eventId;
  final GameEvent event;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final yesEntries = appState.getOrderBookYes(eventId);
    final noEntries = appState.getOrderBookNo(eventId);

    final headerStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    final cellStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: _lightGreen,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Order Book',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: _primaryGreen,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF078FFF), Color(0xFFCB3157)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [0.5, 0.5], // Half-and-half split
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD7E4D9)),
          ),
          child: Row(
            children: [
              // YES Entries Section
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Price',
                            style: headerStyle.copyWith(color: _yesBlue),
                          ),
                          const SizedBox(height: 6),
                          ...List.generate(
                            yesEntries.length,
                                (i) => Column(
                              children: [
                                Padding(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    yesEntries[i].price.toStringAsFixed(1),
                                    style: cellStyle,
                                  ),
                                ),
                                if (i != yesEntries.length - 1)
                                  const Divider(
                                    color: Colors.white,
                                    thickness: 1,
                                    height: 1,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Qty at YES',
                            style: headerStyle.copyWith(color: _yesBlue),
                          ),
                          const SizedBox(height: 6),
                          ...List.generate(
                            yesEntries.length,
                                (i) => Column(
                              children: [
                                Padding(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    yesEntries[i].quantity.toStringAsFixed(0),
                                    style: cellStyle,
                                  ),
                                ),
                                if (i != yesEntries.length - 1)
                                  const Divider(
                                    color: Colors.white,
                                    thickness: 1,
                                    height: 1,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // NO Entries Section
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Price',
                            style: headerStyle.copyWith(color: _noRed),
                          ),
                          const SizedBox(height: 6),
                          ...List.generate(
                            noEntries.length,
                                (i) => Column(
                              children: [
                                Padding(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    noEntries[i].price.toStringAsFixed(1),
                                    style: cellStyle,
                                  ),
                                ),
                                if (i != noEntries.length - 1)
                                  const Divider(
                                    color: Colors.white,
                                    thickness: 1,
                                    height: 1,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Qty at NO',
                            style: headerStyle.copyWith(color: _noRed),
                          ),
                          const SizedBox(height: 6),
                          ...List.generate(
                            noEntries.length,
                                (i) => Column(
                              children: [
                                Padding(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    noEntries[i].quantity.toStringAsFixed(0),
                                    style: cellStyle,
                                  ),
                                ),
                                if (i != noEntries.length - 1)
                                  const Divider(
                                    color: Colors.white,
                                    thickness: 1,
                                    height: 1,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );

  }
}

class _ProfileToggleCard extends StatelessWidget {
  const _ProfileToggleCard({
    required this.title,
    required this.description,
    required this.enabled,
    required this.onChanged,
    required this.price,
    required this.quantity,
    required this.onPriceChanged,
    required this.onQuantityChanged,
    required this.color,
    this.editable = true,
  });

  final String title;
  final String description;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final double price;
  final double quantity;
  final ValueChanged<double> onPriceChanged;
  final ValueChanged<double> onQuantityChanged;
  final Color color;
  final bool editable;

  // --- Helper Widget: Value/Button Controls (Price & Quantity) ---
  Widget _buildValueControls({
    required String label,
    required double currentValue,
    required double min,
    required double max,
    required Color accentColor,
    required bool isEnabled,
    required ValueChanged<double> onValueChanged,
    required bool
    isPriceControl, // true for Price (+/-), false for Quantity (Edit)
  }) {
    // Button for +/- or Edit
    Widget _buildButton(IconData icon, Color bgColor, VoidCallback? onPressed) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(icon, color: Colors.white, size: 16),
          onPressed: onPressed,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _primaryGreen, // The label text color is the accent green
            ),
          ),

          // Controls Section
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isPriceControl)
                // Minus Button
                _buildButton(
                  Icons.remove,
                  _lightpink, // Red for minus
                  isEnabled
                      ? () => onValueChanged(
                          currentValue > min ? currentValue - 0.5 : min,
                        )
                      : null,
                )
              else
                // Placeholder for alignment (to align the Quantity edit button)
                const SizedBox(width: 30),

              const SizedBox(width: 8),

              // Value Display (Only for Price in this layout)
              if (isPriceControl)
                Text(
                  currentValue.toStringAsFixed(1),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),

              if (isPriceControl) const SizedBox(width: 8),

              if (isPriceControl)
                // Plus Button
                _buildButton(
                  Icons.add,
                  _lightpink, // Accent color for plus
                  isEnabled
                      ? () => onValueChanged(
                          currentValue < max ? currentValue + 0.5 : max,
                        )
                      : null,
                )
              else
                // Edit Button for Quantity
                _buildButton(
                  Icons.edit,
                  _lightpink,
                  // Accent color for edit
                  isEnabled
                      ? () => onValueChanged(currentValue)
                      : null, // onQuantityChanged should ideally trigger a modal/dialog
                ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Helper Widget: Description Box ---
  Widget _buildDescriptionBox(String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: _yesBlue, // Light background for the info box
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _primaryGreen, width: 2),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: _primaryGreen, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Main Build Method ---
  @override
  Widget build(BuildContext context) {
    final bool controlsEnabled = enabled && editable;

    return Container(
      padding: const EdgeInsets.all(18),
      // Light green background from the image
      decoration: BoxDecoration(
        color: const Color(0xFFF0FFF0),
        borderRadius: BorderRadius.circular(18),
        // Faint border
        border: Border.all(color: const Color(0xFFD7E4D9)),
        // Subtle shadow
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ------------------ TOGGLE & TITLE ROW ------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // Leading Icon (Green Circle)
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      height: 20,
                      width: 20,
                      'assets/tranding.png',
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Title Text
                  Text(
                    title,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              // Switch
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: enabled,
                  activeColor: color,
                  onChanged: onChanged,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ------------------ PRICE CONTROLS ------------------
          _buildValueControls(
            label: 'Prize',
            currentValue: price,
            min: 5,
            max: 10,
            accentColor: color,
            isEnabled: controlsEnabled,
            onValueChanged: onPriceChanged,
            isPriceControl: true,
          ),

          // ------------------ QUANTITY CONTROLS ------------------
          _buildValueControls(
            label: 'Quantity',
            currentValue: quantity,
            min: 1,
            max: 10,
            accentColor: color,
            isEnabled: controlsEnabled,
            onValueChanged: onQuantityChanged,
            isPriceControl: false,
          ),

          // ------------------ DESCRIPTION/INFO BOX ------------------
          _buildDescriptionBox(description, color),
        ],
      ),
    );
  }
}

class _MiniSlider extends StatelessWidget {
  const _MiniSlider({
    required this.label,
    required this.color,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.enabled = true,
  });

  final String label;
  final Color color;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: enabled ? color : Colors.grey[300],
          inactiveColor: Colors.grey[300],
          onChanged: enabled ? onChanged : null,
        ),
        Text(
          value.toStringAsFixed(1),
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _SwipeButton extends StatelessWidget {
  const _SwipeButton({
    required this.direction,
    required this.amount,
    required this.onConfirm,
  });

  final GameDirection direction;
  final double amount;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final color = direction == GameDirection.yes ? _yesBlue : _noRed;
    final label = direction == GameDirection.yes
        ? 'Swipe For Yes'
        : 'Swipe For No';

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
      ),
      child: GestureDetector(
        onHorizontalDragEnd: (_) => onConfirm(),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          alignment: Alignment.center,
          child: Text(
            '$label • ₹ ${amount.toStringAsFixed(1)}',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

///Balance
class _BalanceFooter extends StatelessWidget {
  const _BalanceFooter({required this.balance});

  final double balance;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Available Balance:    ₹ ${balance.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF69CA6D),
          ),
        ),
        Image.asset(height: 20, width: 30, 'assets/icons/Info.png'),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(16)
        ),
        child: Icon(icon, color: color),
      ),
    );
  }
}
