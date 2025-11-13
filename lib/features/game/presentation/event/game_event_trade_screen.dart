import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/models/game_event.dart';
import '../../../../core/state/app_state.dart';
import '../../widgets/realtime_order_book_table.dart';
import 'event_complete.dart';
import 'event_details_screen.dart';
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
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xFFE9FDE9),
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
                            max: 1000,
                            divisions: 9,
                            onChanged: (value) =>
                                setState(() => _quantity = value),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            child: Divider(color: _yesBlue),
                          ),
                          _SummaryRow(
                            invested: totalInvested,
                            returns: potentialReturn,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Use real-time orderbook instead of static data
                  RealtimeOrderBookTable(
                    eventId: widget.eventId,
                  ),
                  const SizedBox(height: 18),

               /*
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


                */
                  _SwipeButton(
                    direction: _direction,
                    amount: totalInvested,
                    eventId: widget.eventId,
                    price: _price,
                    quantity: _quantity,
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
                  'assets/game/g_logo_new.png',
                  width: 20,
                  height: 20,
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
      padding: const EdgeInsets.symmetric(horizontal: 8),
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
                icon: Icons.remove_outlined,
                color: Color(0xFFE9FDE9),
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
                icon: Icons.add_outlined,
                color: Color(0xFFE9FDE9),
                onTap: () => onChanged(
                  (value + (divisions != null ? 1 : 0.5)).clamp(min, max),
                ),
              ),
            ],
          ),
          
          // Add preset buttons after quantity slider
          if (title == 'Quantity') ...[
            const SizedBox(height: 12),
            _PresetQuantityButtons(
              onQuantitySelected: (selectedQuantity) {
                onChanged(selectedQuantity.clamp(min, max));
              },
            ),
          ],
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
                'assets/game/g_logo_new.png',
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 4),
              Text(
                value.toStringAsFixed(1),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _yesBlue,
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

  Widget _buildValueControls({
    required String label,
    required double currentValue,
    required double min,
    required double max,
    required Color accentColor,
    required bool isEnabled,
    required ValueChanged<double> onValueChanged,
    required bool
    isPriceControl,
  })
  {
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
class _SwipeButton extends StatefulWidget {
  const _SwipeButton({
    required this.direction,
    required this.amount,
    required this.eventId,
    required this.price,
    required this.quantity,
    required this.onConfirm,
  });

  final GameDirection direction;
  final double amount;
  final String eventId;
  final double price;
  final double quantity;
  final VoidCallback onConfirm;

  @override
  State<_SwipeButton> createState() => _SwipeButtonState();
}

class _SwipeButtonState extends State<_SwipeButton> with TickerProviderStateMixin {
  double _dragDistance = 0;
  bool _isDragging = false;
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _dragDistance = 0;
      _isDragging = true;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      // Only add positive horizontal movement (swiping right)
      if (details.delta.dx > 0) {
        _dragDistance += details.delta.dx;
        _dragDistance = _dragDistance.clamp(0.0, 120.0); // Max swipe distance
      }
      _isDragging = true;
    });
    print('Pan update - distance: $_dragDistance, delta: ${details.delta.dx}'); // Debug print
  }

  void _onPanEnd(DragEndDetails details) {
    print('Swipe ended with distance: $_dragDistance'); // Debug print
    if (_dragDistance > 80) { // Reduced threshold for easier triggering
      print('Swipe completed! Navigating to EventDetailsScreen'); // Debug print
      // Complete the swipe - navigate immediately without waiting for animation
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EventDetailsScreen(
            eventId: widget.eventId,
            direction: widget.direction,
            price: widget.price,
            quantity: widget.quantity,
          ),
        ),
      );
      // Reset state
      setState(() {
        _dragDistance = 0;
        _isDragging = false;
      });
      _animationController.reset();
    } else {
      print('Swipe distance not sufficient, resetting'); // Debug print
      // Reset the swipe
      setState(() {
        _dragDistance = 0;
        _isDragging = false;
      });
      _animationController.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.direction == GameDirection.yes ? _yesBlue : _noRed;
    final label = widget.direction == GameDirection.yes
        ? 'Swipe For Yes'
        : 'Swipe For No';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final buttonWidth = constraints.maxWidth;
          final progress = _dragDistance / 80.0;
          
          return Container(
            height: 60,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Background progress indicator
                Container(
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      stops: [0.0, progress.clamp(0.0, 1.0), 1.0],
                      colors: [
                        color.withOpacity(0.8),
                        color.withOpacity(0.8), 
                        color,
                      ],
                    ),
                  ),
                ),
                
                // Main button content
                Positioned.fill(
                  child: GestureDetector(
                    onPanStart: _onPanStart,
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    onTap: () {
                      print('Button tapped! Navigating to EventDetailsScreen'); // Debug print
                      // Simple tap functionality as fallback
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EventDetailsScreen(
                            eventId: widget.eventId,
                            direction: widget.direction,
                            price: widget.price,
                            quantity: widget.quantity,
                          ),
                        ),
                      );
                      widget.onConfirm();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          // Double chevron icon in a circle
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: _isDragging ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: const Offset(2, 2),
                                ),
                              ] : [],
                            ),
                            child: Transform.translate(
                              offset: Offset(_dragDistance * 0.7, 0),
                              child: Icon(
                                Icons.keyboard_double_arrow_right,
                                color: color,
                                size: 24,
                              ),
                            ),
                          ),
                          
                          // Expanded text area
                          Expanded(
                            child: Center(
                              child: Text(
                                label,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
          'assets/game/g_logo_new.png',
          width: 20,
          height: 20,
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


class _PresetQuantityButtons extends StatelessWidget {
  const _PresetQuantityButtons({
    required this.onQuantitySelected,
  });

  final ValueChanged<double> onQuantitySelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _PresetButton(
          label: '10',
          onTap: () => onQuantitySelected(10),
        ),
        _PresetButton(
          label: '100',
          onTap: () => onQuantitySelected(100),
        ),
        _PresetButton(
          label: '500',
          onTap: () => onQuantitySelected(500),
        ),
        _PresetButton(
          label: '1000',
          onTap: () => onQuantitySelected(1000),
        ),
        _PresetButton(
          label: '',
          onTap: () {
            // Settings functionality
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Settings coming soon!'),
                duration: Duration(seconds: 1),
              ),
            );
          },
          isSettings: true,
        ),
      ],
    );
  }
}
class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.label,
    required this.onTap,
    this.isSettings = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isSettings;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isSettings ? 12 : 18,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey,
            width: 1,
          ),
        ),
        child: isSettings
            ? Icon(
                Icons.settings,
                color: Colors.black,
                size: 18,
              )
            : Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
      ),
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
          color:_lightpink,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: color),
      ),
    );
  }
}