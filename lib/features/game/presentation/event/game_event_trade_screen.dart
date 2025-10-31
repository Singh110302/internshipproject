import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/models/game_event.dart';
import '../../../../core/state/app_state.dart';
import '../../widgets/order_book_table.dart';
import 'event_complete.dart';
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
    final yesEntries = appState.getOrderBookYes(widget.eventId);
    final noEntries = appState.getOrderBookNo(widget.eventId);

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
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF69CA6D),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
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
                      padding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 8,
                      ),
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
                            onChanged: (value) =>
                                setState(() => _price = value),
                          ),
                          _SliderCard(
                            title: 'Quantity',
                            color: _direction == GameDirection.yes
                                ? _lightpink
                                : _noRed,
                            value: _quantity,
                            min: 1,
                            max: 10,
                            divisions: 9,
                            onChanged: (value) =>
                                setState(() => _quantity = value),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Divider(color: _primaryGreen),
                          ),
                          _SummaryRow(
                            invested: totalInvested,
                            returns: potentialReturn,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  GameOrderBookTable(
                    yesEntries: yesEntries,
                    noEntries: noEntries,
                  ),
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
                    onQuantityChanged: (value) =>
                        setState(() => _quantity = value),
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
    Widget buildOption({
      required String label,
      required double value,
      required bool selected,
      required VoidCallback onTap,
      required Color color,
    }) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? color : Colors.transparent,
              borderRadius: BorderRadius.circular(40),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Image.asset(
                  'assets/g_logo.png',
                  width: 16,
                  height: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  value.toStringAsFixed(1),
                  style: GoogleFonts.poppins(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset("assets/icons/game_logo.png", width: 60, height: 60),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                event.question,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: _primaryGreen,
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
              color: const Color(0xFF69CA6D),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              buildOption(
                label: 'YES',
                value: event.priceYes,
                selected: direction == GameDirection.yes,
                onTap: () => onSwitch(GameDirection.yes),
                color: _yesBlue,
              ),
              buildOption(
                label: 'NO',
                value: event.priceNo,
                selected: direction == GameDirection.no,
                onTap: () => onSwitch(GameDirection.no),
                color: _noRed,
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
                  color: _primaryGreen,
                ),
              ),
              Text(
                value.toString(),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: _primaryGreen,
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
    Widget _buildValueSection(String label, double value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/g_logo.png',
                width: 16,
                height: 16,
              ),
              const SizedBox(width: 4),
              Text(
                value.toStringAsFixed(1),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: _primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: _primaryGreen,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildValueSection('You Put In', invested),
          _buildValueSection('You Get', returns),
        ],
      ),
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
        onHorizontalDragEnd: (_) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => EventCompleteScreen()),
          );
          onConfirm();
        },
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          alignment: Alignment.center,
          child: Text(
            '$label',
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
          'Available Balance:',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF69CA6D),
          ),
        ),
        const SizedBox(width: 6),
        Image.asset(
          'assets/g_logo.png',
          width: 16,
          height: 16,
        ),
        const SizedBox(width: 4),
        Text(
          balance.toStringAsFixed(2),
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF69CA6D),
          ),
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/icons/Info.png',
          height: 20,
          width: 20,
        ),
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
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: color),
      ),
    );
  }
}