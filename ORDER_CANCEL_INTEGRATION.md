# Order Cancel API Integration

## Overview

This document describes the integration of the Order Cancel API into the Flutter application. The API allows users to cancel orders with a reason and receives a complete response with updated order information including tracking timeline.

## API Endpoint

```
POST http://13.61.23.154:5000/api/orders/{orderId}/cancel
```

### Request Format

**Headers:**
```
Content-Type: application/json
Authorization: Bearer {token}
```

**Body:**
```json
{
    "reason": "Change of mind"
}
```

### Response Format

**Success Response (200 OK):**
```json
{
    "status": true,
    "data": {
        "order": {
            "address": {
                "addressId": "69086dc5e9f68740ed52efc4",
                "street": "Lohia Enclave",
                "city": "greater noida",
                "state": "uttar pradesh",
                "zip": "201310",
                "country": "India"
            },
            "tracking": {
                "timeline": [
                    {
                        "status": "Pending",
                        "message": "Order placed and awaiting confirmation",
                        "timestamp": "2025-11-14T07:48:24.017Z",
                        "_id": "6916dec85710313ca556a657"
                    },
                    {
                        "status": "Cancelled",
                        "message": "Order cancelled by user: Change of mind",
                        "timestamp": "2025-11-14T07:50:00.108Z",
                        "_id": "6916df285710313ca556a664"
                    }
                ],
                "estimatedDelivery": null,
                "trackingNumber": null,
                "carrier": null
            },
            "_id": "6916dec85710313ca556a653",
            "user": "69009ed3d7963b1aff455508",
            "items": [
                {
                    "productId": "69120e80e9f68740ed530c11",
                    "productName": "A5 size notebook 350 pages",
                    "quantity": 8,
                    "price": 72.58,
                    "_id": "6916dec85710313ca556a654"
                }
            ],
            "totalPrice": 1085.07,
            "discount": 0,
            "tax": 0,
            "status": "Cancelled",
            "paymentMethod": "razorpay",
            "paymentStatus": "pending",
            "razorpayOrderId": "order_RfXjxD4xGzIqiC",
            "razorpayPaymentId": null,
            "razorpaySignature": null,
            "createdAt": "2025-11-14T07:48:24.019Z",
            "updatedAt": "2025-11-14T07:50:00.108Z",
            "__v": 1
        },
        "refund": null
    },
    "message": "Order cancelled successfully"
}
```

## Implementation

### 1. Data Models

#### OrderCancelResponse
The main response model that wraps the API response:
```dart
class OrderCancelResponse {
  final bool status;
  final OrderCancelData data;
  final String message;
}
```

#### OrderCancelData
Contains the cancelled order and refund information:
```dart
class OrderCancelData {
  final Order order;
  final String? refund;
}
```

#### OrderCancelTimeline
Represents timeline entries in the tracking data:
```dart
class OrderCancelTimeline {
  final String status;
  final String message;
  final DateTime timestamp;
  final String id;
}
```

### 2. Repository Layer

The `OrderRepository` handles the API call:

```dart
Future<OrderCancelResponse> cancelOrder({
  required String orderId,
  required String reason,
  String? token,
}) async {
  // API call implementation
  final json = await apiService.post(
    '/api/orders/$orderId/cancel',
    body: {'reason': reason},
    headers: headers,
  );
  
  return OrderCancelResponse.fromJson(json);
}
```

### 3. Service Layer

The `OrderService` manages state and provides a clean interface:

```dart
Future<bool> cancelOrder({
  required String orderId,
  required String reason,
  String? token,
}) async {
  final response = await repository.cancelOrder(
    orderId: orderId,
    reason: reason,
    token: token,
  );
  
  // Update local order cache
  if (response.status) {
    // Update order status in local cache
    final cancelledOrder = response.data.order;
    // ... update logic
  }
  
  return response.status;
}
```

### 4. UI Integration

#### Enhanced Cancel Dialog

The order tracking screen now includes a comprehensive cancel dialog with multiple reason options:

- Change of mind
- Found a better price elsewhere
- Ordered by mistake
- Product no longer needed
- Delivery too slow
- Payment issues
- Other (with custom text input)

```dart
Future<void> _showCancelOrderDialog(BuildContext context) async {
  // Dialog with reason selection
  // Calls _cancelOrder with selected reason
}
```

#### Cancel Order Flow

1. User clicks "Cancel Order" button
2. Dialog shows with reason selection
3. User selects reason and confirms
4. Loading dialog appears
5. API call is made with reason
6. Success/error message is displayed
7. Order tracking data is refreshed

## Usage Examples

### Basic Cancellation
```dart
final orderService = Provider.of<OrderService>(context, listen: false);
final success = await orderService.cancelOrder(
  orderId: '6916dec85710313ca556a653',
  reason: 'Change of mind',
);
```

### Repository-level Usage
```dart
final response = await orderRepository.cancelOrder(
  orderId: '6916dec85710313ca556a653',
  reason: 'Change of mind',
);

print('Order Status: ${response.data.order.status}');
print('Message: ${response.message}');
```

## Error Handling

The implementation includes comprehensive error handling:

1. **Already Cancelled Orders**: If an order is already cancelled (HTTP 409), it returns a success response
2. **Network Errors**: All network-related errors are caught and properly formatted
3. **Validation Errors**: API validation errors are displayed to the user
4. **Loading States**: Proper loading indicators during API calls

## Testing

### Test Widget
A dedicated test widget is available at:
```
lib/features/order/test/order_cancel_test.dart
```

### Usage Examples
Example usage patterns are documented in:
```
lib/features/order/examples/order_cancel_example.dart
```

## File Structure

```
lib/features/order/
├── data/
│   ├── models/
│   │   └── order_model.dart          # OrderCancelResponse models
│   ├── order_repository.dart         # API integration
│   └── providers/
│       └── order_service.dart        # State management
├── presentation/
│   └── order_tracking_screen.dart    # Enhanced cancel dialog
├── examples/
│   └── order_cancel_example.dart     # Usage examples
└── test/
    └── order_cancel_test.dart        # Test widget
```

## Integration Steps

1. **Models Added**: OrderCancelResponse and related models in order_model.dart
2. **Repository Updated**: cancelOrder method returns structured response
3. **Service Updated**: Enhanced state management for cancelled orders
4. **UI Enhanced**: Better cancel dialog with reason selection
5. **Error Handling**: Comprehensive error scenarios covered
6. **Testing**: Test widget and examples provided

## Key Features

- ✅ **Reason Selection**: Multiple predefined reasons + custom option
- ✅ **Real-time Updates**: Order status updated immediately in UI
- ✅ **Timeline Support**: Tracking timeline includes cancellation entry
- ✅ **Error Recovery**: Handles already-cancelled orders gracefully
- ✅ **Loading States**: Proper UX during API calls
- ✅ **Type Safety**: Strongly typed models for all data structures
- ✅ **State Management**: Integrated with existing OrderService patterns

## Future Enhancements

- **Refund Integration**: Once refund endpoints are available
- **Push Notifications**: Real-time status updates
- **Analytics**: Track cancellation reasons for business insights
- **Batch Operations**: Cancel multiple orders at once