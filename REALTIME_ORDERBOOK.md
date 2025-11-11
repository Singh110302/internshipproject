# Real-time OrderBook Implementation

## Overview
The real-time orderbook displays live buy/sell orders with automatic updates using WebSocket connections. This implementation replaces static data with streaming data that updates immediately when market conditions change.

## Architecture

### Components

1. **OrderBookWebSocketService** (`lib/features/game/data/services/orderbook_websocket_service.dart`)
   - Manages WebSocket connections to real-time data streams
   - Provides mock simulation for development/testing
   - Handles connection state, reconnection logic, and error handling
   - Streams `OrderBookData` objects with live market data

2. **OrderBook Models** (`lib/features/game/data/models/orderbook_models.dart`)
   - `OrderBookEntry`: Individual buy/sell order (price, quantity)
   - `OrderBookData`: Complete market data (yes/no entries, timestamp)
   - `OrderBookMessage`: WebSocket message types and parsing
   - `OrderBookMessageType`: Enum for different message types

3. **RealtimeOrderBookTable** (`lib/features/game/widgets/realtime_order_book_table.dart`)
   - UI widget that displays live orderbook data
   - Subscribes to WebSocket streams and updates automatically
   - Includes visual animations for price/quantity changes
   - Shows connection status and loading states

## How Real-time Data is Displayed

### 1. Connection Setup
```dart
// WebSocket service connects and subscribes to event
await _webSocketService.connect();
await _webSocketService.subscribeToEvent(widget.eventId);

// Listen to stream for updates
_webSocketService.orderBookStream.listen((orderBookData) {
  setState(() {
    _updateWithAnimation(orderBookData);
    _currentData = orderBookData;
  });
});
```

### 2. Data Flow
```
WebSocket Server → OrderBookWebSocketService → Stream<OrderBookData> → UI Widget → Visual Display
```

### 3. Real-time Features

#### Live Connection Status
- **Green Dot + "LIVE"**: Connected and receiving data
- **Red Dot + "LIVE"**: Connection lost or error
- **Spinner + "CONNECTING..."**: Establishing connection

#### Visual Update Indicators
- **Green Flash**: Quantity increased (more orders at that price)
- **Red Flash**: Quantity decreased (orders filled/cancelled)
- **Yellow Flash**: Price level changed
- **No Animation**: No change in this update

#### Automatic Updates
- Data updates every 2-3 seconds (configurable in service)
- UI rebuilds automatically when new data arrives
- Maintains smooth UX with animation controllers
- Handles edge cases (connection loss, malformed data)

### 4. Implementation in Trade Screen

The `GameEventTradeScreen` was updated to use real-time data:

```dart
// Old static implementation
GameOrderBookTable(
  yesEntries: yesEntries,  // From AppState cache
  noEntries: noEntries,    // From AppState cache
),

// New real-time implementation
RealtimeOrderBookTable(
  eventId: widget.eventId,  // Subscribes to specific event
),
```

## Data Structure

### OrderBook Entry
```dart
class OrderBookEntry {
  final double price;     // Order price (e.g., 7.5)
  final double quantity;  // Number of orders (e.g., 150)
  final DateTime timestamp; // When order was placed
}
```

### Complete OrderBook
```dart
class OrderBookData {
  final String eventId;                    // Event identifier
  final List<OrderBookEntry> yesEntries;   // Buy side orders
  final List<OrderBookEntry> noEntries;    // Sell side orders
  final DateTime lastUpdated;              // Last update timestamp
}
```

### WebSocket Messages
```dart
enum OrderBookMessageType {
  snapshot,    // Complete orderbook state
  update,      // Incremental changes only
  heartbeat,   // Keep-alive ping
  error,       // Error notifications
}
```

## Usage Examples

### Basic Usage
```dart
RealtimeOrderBookTable(
  eventId: 'event_123',
  title: 'Live Market Data',
)
```

### In Trading Screen
```dart
class GameEventTradeScreen extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ... other trading UI ...
        RealtimeOrderBookTable(
          eventId: widget.eventId,
        ),
        // ... trading controls ...
      ],
    );
  }
}
```

### Demo Screen
```dart
// Navigate to demo screen to see real-time updates
Navigator.push(context, MaterialPageRoute(
  builder: (_) => OrderBookDemoScreen(),
));
```

## Configuration

### WebSocket Settings
```dart
// In orderbook_websocket_service.dart
static const String _baseUrl = 'wss://api.prontow.com/ws/orderbook';
static const Duration _reconnectDelay = Duration(seconds: 5);
static const Duration _simulationInterval = Duration(seconds: 2);
```

### Animation Settings
```dart
// Flash animation duration
final controller = AnimationController(
  duration: const Duration(milliseconds: 500),
  vsync: this,
);
```

## Error Handling

### Connection Issues
- Automatic reconnection with exponential backoff
- Visual feedback shows connection status
- Graceful degradation to loading state

### Data Validation
- JSON parsing with error catching
- Fallback to previous data on malformed updates
- Debug logging for troubleshooting

### Memory Management
- Proper disposal of animation controllers
- Stream subscription cleanup
- WebSocket connection closure

## Performance Optimization

### Efficient Updates
- Only animate cells that actually changed
- Use `AnimatedBuilder` for smooth transitions
- Dispose animation controllers after use

### Memory Usage
- Stream broadcast for multiple listeners
- Cache management with size limits
- Garbage collection of old data

## Testing

### Mock Service
The `OrderBookWebSocketService` includes built-in simulation:
- Generates realistic market data changes
- Configurable update frequency
- Predictable test scenarios

### Demo Integration
Run the demo screen to see:
- Live connection establishment
- Real-time data updates
- Visual animation effects
- Connection status changes

## Integration Points

### With Trading Logic
- Real-time prices affect trading calculations
- Order placement uses current market rates
- Portfolio updates reflect live market changes

### With App State
- WebSocket data can sync with global app state
- Cache management for offline scenarios
- State persistence across app lifecycle

## Benefits of Real-time Implementation

1. **Immediate Market Feedback**: Users see market changes instantly
2. **Better Trading Decisions**: Live data helps users make informed choices
3. **Enhanced UX**: Visual animations make changes obvious
4. **Professional Feel**: Live connection status builds user confidence
5. **Scalable Architecture**: WebSocket service supports multiple screens
6. **Offline Resilience**: Graceful handling of connection issues

This implementation transforms static orderbook tables into dynamic, live-updating interfaces that provide real-time market visibility for users.