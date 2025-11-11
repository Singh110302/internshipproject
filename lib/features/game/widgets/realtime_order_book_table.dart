import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/state/app_state.dart';
import '../data/models/orderbook_models.dart';
import '../data/services/orderbook_websocket_service.dart';

const Color _titleBarColor = Color(0xFFE9FBE3);
const Color _titleBorderColor = Color(0xFFD7E4D9);
const Color _titleTextColor = Color(0xFF0B5B29);
const Color _yesBackground = Color(0xFF2F8CFF);
const Color _yesAccent = Color(0xFF1174F2);
const Color _noBackground = Color(0xFFD0466E);
const Color _noAccent = Color(0xFFCB3157);

class RealtimeOrderBookTable extends StatefulWidget {
  const RealtimeOrderBookTable({
    super.key,
    required this.eventId,
  });

  final String eventId;


  @override
  State<RealtimeOrderBookTable> createState() => _RealtimeOrderBookTableState();
}

class _RealtimeOrderBookTableState extends State<RealtimeOrderBookTable> with TickerProviderStateMixin {
  final OrderBookWebSocketService _webSocketService = OrderBookWebSocketService();
  OrderBookData? _currentData;
  Map<String, AnimationController> _animationControllers = {};
  Map<String, Color> _flashColors = {};
  
  @override
  void initState() {
    super.initState();
    _initializeWebSocket();
  }

  Future<void> _initializeWebSocket() async {
    try {
      await _webSocketService.connect();
      await _webSocketService.subscribeToEvent(widget.eventId);
      
      _webSocketService.orderBookStream.listen((orderBookData) {
        if (mounted) {
          setState(() {
            _updateWithAnimation(orderBookData);
            _currentData = orderBookData;
          });
        }
      });
    } catch (e) {
      debugPrint('Failed to initialize WebSocket: $e');
    }
  }

  void _updateWithAnimation(OrderBookData newData) {
    if (_currentData != null) {
      // Check for changes and trigger animations
      _checkForChanges(_currentData!.yesEntries, newData.yesEntries, 'yes');
      _checkForChanges(_currentData!.noEntries, newData.noEntries, 'no');
    }
  }

  void _checkForChanges(List<OrderBookEntry> oldEntries, List<OrderBookEntry> newEntries, String side) {
    for (int i = 0; i < newEntries.length && i < oldEntries.length; i++) {
      final oldEntry = oldEntries[i];
      final newEntry = newEntries[i];
      final key = '${side}_${newEntry.price}';
      
      // Check for price or quantity changes
      if (oldEntry.price != newEntry.price || oldEntry.quantity != newEntry.quantity) {
        // Determine animation color based on change
        Color flashColor = Colors.yellow;
        if (oldEntry.quantity < newEntry.quantity) {
          flashColor = Colors.green; // Quantity increased
        } else if (oldEntry.quantity > newEntry.quantity) {
          flashColor = Colors.red; // Quantity decreased
        }
        
        _triggerFlashAnimation(key, flashColor);
      }
    }
  }

  void _triggerFlashAnimation(String key, Color color) {
    // Dispose existing controller if any
    _animationControllers[key]?.dispose();
    
    final controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _animationControllers[key] = controller;
    _flashColors[key] = color;
    
    controller.forward().then((_) {
      if (mounted) {
        setState(() {
          _flashColors.remove(key);
        });
        controller.dispose();
        _animationControllers.remove(key);
      }
    });
  }

  // Convert OrderBookEntry to GameOrderBookEntry for compatibility
  List<GameOrderBookEntry> _convertEntries(List<OrderBookEntry> entries) {
    return entries.map((entry) => GameOrderBookEntry(
      price: entry.price,
      quantity: entry.quantity,
    )).toList();
  }

  @override
  void dispose() {
    _webSocketService.disconnect();
    for (final controller in _animationControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentData == null) {
      return _buildLoadingState();
    }

    final yesEntries = _convertEntries(_currentData!.yesEntries);
    final noEntries = _convertEntries(_currentData!.noEntries);

    final headerStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: _titleTextColor,
    );

    final cellStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );

    return Column(
      children: [
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 18,
                ),
                color: _titleBarColor,
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Price', style: headerStyle),
                          RichText(
                            text: TextSpan(
                              text: 'Qty At ',
                              style: headerStyle,
                              children: [
                                TextSpan(
                                  text: '  YES',
                                  style: headerStyle.copyWith(
                                    color: _yesAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Price', style: headerStyle),
                          RichText(
                            text: TextSpan(
                              text: 'Qty At ',
                              style: headerStyle,
                              children: [
                                TextSpan(
                                  text: '  NO',
                                  style: headerStyle.copyWith(color: _noAccent),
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
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _RealtimeOrderBookColumn(
                        entries: yesEntries,
                        side: 'yes',
                        cellStyle: cellStyle,
                        backgroundColor: _yesBackground,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(18),
                        ),
                        flashColors: _flashColors,
                        animationControllers: _animationControllers,
                      ),
                    ),
                    Container(width: 2, color: const Color(0xFF1986FF)),
                    Expanded(
                      child: _RealtimeOrderBookColumn(
                        entries: noEntries,
                        side: 'no',
                        cellStyle: cellStyle,
                        backgroundColor: _noBackground,
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(18),
                        ),
                        flashColors: _flashColors,
                        animationControllers: _animationControllers,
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

  Widget _buildLoadingState() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: _titleBarColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _titleBorderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(_titleTextColor),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'CONNECTING...',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _titleTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: _titleBarColor.withOpacity(0.5),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: _titleTextColor),
                const SizedBox(height: 12),
                Text(
                  'Loading real-time data...',
                  style: GoogleFonts.poppins(
                    color: _titleTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RealtimeOrderBookColumn extends StatelessWidget {
  const _RealtimeOrderBookColumn({
    required this.entries,
    required this.side,
    required this.cellStyle,
    required this.backgroundColor,
    required this.borderRadius,
    required this.flashColors,
    required this.animationControllers,
  });

  final List<GameOrderBookEntry> entries;
  final String side;
  final TextStyle cellStyle;
  final Color backgroundColor;
  final BorderRadius borderRadius;
  final Map<String, Color> flashColors;
  final Map<String, AnimationController> animationControllers;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
      ),
      child: Column(
        children: List.generate(entries.length, (index) {
          final entry = entries[index];
          final isLast = index == entries.length - 1;
          final key = '${side}_${entry.price}';
          final flashColor = flashColors[key];
          final animationController = animationControllers[key];

          Widget rowContent = Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isLast
                      ? backgroundColor
                      : Colors.white.withOpacity(0.5),
                  width: 1,
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.price.toStringAsFixed(1),
                  style: cellStyle.copyWith(color: Colors.white),
                ),
                Text(
                  entry.quantity.toStringAsFixed(0),
                  style: cellStyle.copyWith(color: Colors.white),
                ),
              ],
            ),
          );

          // Add flash animation if there's a color change
          if (flashColor != null && animationController != null) {
            return AnimatedBuilder(
              animation: animationController,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    color: Color.lerp(
                      backgroundColor,
                      flashColor.withOpacity(0.7),
                      1 - animationController.value,
                    ),
                  ),
                  child: rowContent,
                );
              },
            );
          }

          return rowContent;
        }),
      ),
    );
  }
}